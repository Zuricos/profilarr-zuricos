#!/usr/bin/env python3
"""Build and check the zuricos PCD without touching a running Profilarr instance."""
import argparse
import hashlib
import json
import math
import re
import shutil
import sqlite3
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
IGNORED_COLUMNS = {"id", "created_at", "updated_at"}
FAMILIES = {
    "formats": {
        "custom_formats": "name", "custom_format_conditions": "custom_format_name",
        "custom_format_tags": "custom_format_name", "custom_format_tests": "custom_format_name",
        **{f"condition_{kind}": "custom_format_name" for kind in (
            "patterns", "languages", "sources", "resolutions", "quality_modifiers",
            "indexer_flags", "sizes", "release_types", "years")},
    },
    "profiles": {
        "quality_profiles": "name", "quality_groups": "quality_profile_name",
        "quality_group_members": "quality_profile_name", "quality_profile_qualities": "quality_profile_name",
        "quality_profile_languages": "quality_profile_name", "quality_profile_tags": "quality_profile_name",
        "quality_profile_custom_formats": "quality_profile_name",
    },
    "regex": {"regular_expressions": "name", "regular_expression_tags": "regular_expression_name"},
    **{table: {table: "name"} for table in (
        "delay_profiles", "radarr_naming", "sonarr_naming", "radarr_media_settings",
        "sonarr_media_settings", "radarr_quality_definitions", "sonarr_quality_definitions", "tags")},
}
# These entity tables have a unique name. Upsert them to preserve their dependents.
NAMED_ENTITIES = {
    "custom_formats", "quality_profiles", "regular_expressions", "tags", "delay_profiles",
    "radarr_naming", "sonarr_naming", "radarr_media_settings", "sonarr_media_settings",
}


def canonical(value):
    return json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":"), allow_nan=False)


def identifier(name):
    if not re.fullmatch(r"[a-z_][a-z_0-9]*", name):
        raise ValueError("Invalid SQL identifier")
    return '"' + name + '"'


def literal(value):
    if value is None:
        return "NULL"
    if isinstance(value, str):
        if "\0" in value:
            raise ValueError("NUL in policy value")
        return "'" + value.replace("'", "''") + "'"
    if isinstance(value, (int, float)) and math.isfinite(value):
        return str(int(value)) if isinstance(value, bool) else str(value)
    raise ValueError("Unsupported policy value")


def sql_files(directory):
    files = list(Path(directory).glob("*.sql"))
    orders = []
    for file in files:
        match = re.match(r"^(\d+)\.", file.name)
        if not match:
            raise ValueError(f"SQL file needs a numeric prefix: {file.name}")
        orders.append(int(match[1]))
    if len(set(orders)) != len(orders):
        raise ValueError("Duplicate SQL operation numbers")
    return sorted(files, key=lambda p: int(p.name.split(".")[0]))


def memory_database():
    db = sqlite3.connect(":memory:")
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys=ON")
    # A configuration operation must never attach or write another database.
    db.set_authorizer(lambda action, *args: sqlite3.SQLITE_DENY if action in (
        sqlite3.SQLITE_ATTACH, sqlite3.SQLITE_DETACH) else sqlite3.SQLITE_OK)
    for function, table in (("qp", "quality_profiles"), ("cf", "custom_formats"),
                            ("dp", "delay_profiles"), ("tag", "tags")):
        def lookup(name, table=table):
            row = db.execute(f"SELECT id FROM {identifier(table)} WHERE name=?", (name,)).fetchone()
            if row is None:
                raise ValueError("Missing referenced entity")
            return row[0]
        db.create_function(function, 1, lookup)
    return db


def schema_database(root=ROOT):
    db = memory_database()
    for file in sql_files(root / "tools/schema/ops"):
        db.executescript(file.read_text())
    return db


def compile_pcd(root=ROOT, *, tweaks=True):
    db = schema_database(root)
    for directory in ("ops", "tweaks") if tweaks else ("ops",):
        for file in sql_files(root / directory):
            try:
                db.executescript(file.read_text())
            except sqlite3.Error as exc:
                raise ValueError(f"Cannot compile {directory}/{file.name}: {type(exc).__name__}") from exc
    if db.execute("PRAGMA foreign_key_check").fetchall():
        raise ValueError("Foreign key violations")
    return db


def snapshot(db):
    result = {}
    tables = db.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'")
    for (table,) in sorted(tables.fetchall(), key=lambda row: row[0]):
        columns = [row[1] for row in db.execute(f"PRAGMA table_info({identifier(table)})")
                   if row[1] not in IGNORED_COLUMNS]
        select = ", ".join(map(identifier, columns))
        rows = [dict(zip(columns, row)) for row in db.execute(f"SELECT {select} FROM {identifier(table)}")]
        result[table] = sorted(rows, key=canonical)
    return result


def fingerprints(state):
    return {table: {"rows": len(rows), "sha256": hashlib.sha256(canonical(rows).encode()).hexdigest()}
            for table, rows in sorted(state.items())}


def replace_labels(value, replacements):
    """Normalize labels for comparison only; never modify a backup or running DB."""
    if not isinstance(replacements, dict) or any(
            not isinstance(k, str) or not k or not isinstance(v, str) for k, v in replacements.items()):
        raise ValueError("Expected a JSON object of nonempty source labels to replacement strings")

    def visit(item):
        if isinstance(item, str):
            for before, after in replacements.items():
                item = item.replace(before, after)
            return item
        if isinstance(item, list):
            return [visit(child) for child in item]
        if isinstance(item, dict):
            changed = {visit(key): visit(child) for key, child in item.items()}
            if len(changed) != len(item):
                raise ValueError("Label replacements collide")
            return changed
        return item

    state = visit(value)
    if isinstance(state, dict):
        for table, rows in state.items():
            if isinstance(rows, list):
                state[table] = sorted(rows, key=canonical)
    return state


def file_hashes(directory):
    return {file.name: hashlib.sha256(file.read_bytes()).hexdigest() for file in sql_files(directory)}


def check_upstream(root=ROOT):
    lock = json.loads((root / "upstream.json").read_text())
    if file_hashes(root / "ops") != lock["ops_sha256"]:
        raise ValueError("Upstream SQL differs from its lock; keep edits in policy.json")
    if file_hashes(root / "tools/schema/ops") != lock["schema"]["ops_sha256"]:
        raise ValueError("Pinned schema SQL differs from its lock")
    manifest = json.loads((root / "pcd.json").read_text())
    if manifest["dependencies"] != {lock["schema"]["repository"]: lock["schema"]["version"]}:
        raise ValueError("Manifest and pinned schema disagree")
    return lock


def validated_state(root=ROOT):
    check_upstream(root)
    policy = json.loads((root / "policy.json").read_text())
    if (root / "tweaks/0.zuricos.sql").read_text() != render_policy(policy, root):
        raise ValueError("Generated SQL is stale; run tools/pcd.py build")
    state = snapshot(compile_pcd(root))
    for table, spec in policy["tables"].items():
        actual = partition(state[table], spec["scope"])
        for key, rows in spec["entities"].items():
            if actual.get(key, []) != sorted(rows, key=canonical):
                raise ValueError(f"Policy did not apply completely: {table}")
    return state


def partition(rows, column):
    result = {}
    for row in rows:
        result.setdefault(row[column], []).append(row)
    return {key: sorted(values, key=canonical) for key, values in result.items()}


def capture_policy(base, target):
    """Capture complete entity families; omit unrelated upstream definitions."""
    covered = set()
    policy = {"format": 1, "tables": {}}
    for tables in FAMILIES.values():
        changed = set()
        for table, column in tables.items():
            covered.add(table)
            before, after = partition(base[table], column), partition(target[table], column)
            changed.update(key for key in before.keys() | after.keys()
                           if before.get(key, []) != after.get(key, []))
        if not changed:
            continue
        for table, column in tables.items():
            rows = partition(target[table], column)
            policy["tables"][table] = {"scope": column, "entities": {
                key: rows.get(key, []) for key in sorted(changed)}}
    if any(base[t] != target[t] for t in base.keys() - covered):
        raise ValueError("Snapshot changes unsupported reference/test tables")
    return policy


def table_order(db):
    tables = set(snapshot(db))
    result = []
    while tables:
        ready = sorted(t for t in tables if not ({row[2] for row in db.execute(
            f"PRAGMA foreign_key_list({identifier(t)})")} & tables))
        if not ready:
            raise ValueError("Cyclic schema dependencies")
        result.extend(ready)
        tables.difference_update(ready)
    return result


def render_policy(policy, root=ROOT):
    if policy.get("format") != 1:
        raise ValueError("Unsupported policy format")
    schema = schema_database(root)
    scopes = {table: column for family in FAMILIES.values() for table, column in family.items()}
    tables = policy["tables"]
    for table, spec in tables.items():
        if table not in scopes or spec["scope"] != scopes[table]:
            raise ValueError("Unsupported policy table/scope")
        columns = {row[1] for row in schema.execute(f"PRAGMA table_info({identifier(table)})")} - IGNORED_COLUMNS
        for key, rows in spec["entities"].items():
            if not isinstance(key, str) or (table in NAMED_ENTITIES and len(rows) > 1):
                raise ValueError("Invalid entity scope")
            for row in rows:
                if set(row) != columns or row[spec["scope"]] != key:
                    raise ValueError("Invalid policy row")
    order = table_order(schema)
    lines = ["-- Generated from policy.json by tools/pcd.py build. Edit policy.json, then rebuild.",
             "-- Applied after all upstream ops. No runtime state or credentials belong here.", ""]
    for table in reversed(order):
        if table not in tables:
            continue
        spec = tables[table]
        for key, rows in sorted(spec["entities"].items()):
            if table not in NAMED_ENTITIES or not rows:
                lines.append(f"DELETE FROM {identifier(table)} WHERE {identifier(spec['scope'])} = {literal(key)};")
    for table in order:
        if table not in tables:
            continue
        lines.extend(("", f"-- {table}"))
        for key, rows in sorted(tables[table]["entities"].items()):
            for row in sorted(rows, key=canonical):
                columns = sorted(row)
                statement = (f"INSERT INTO {identifier(table)} ({', '.join(map(identifier, columns))}) "
                             f"VALUES ({', '.join(literal(row[c]) for c in columns)})")
                if table in NAMED_ENTITIES:
                    assignments = ", ".join(f"{identifier(c)} = excluded.{identifier(c)}" for c in columns if c != "name")
                    statement += " ON CONFLICT (name) DO " + ("UPDATE SET " + assignments if assignments else "NOTHING")
                lines.append(statement + ";")
    return "\n".join(lines) + "\n"


def backup_database(archive):
    """Read the app DB only, never extract credentials or execute app-table SQL."""
    with tarfile.open(archive) as tar:
        info = json.load(tar.extractfile("data/INFO.json"))
        if info.get("sanitized") is not True or info.get("appVersion") != "2.2.0":
            raise ValueError("Expected a sanitized Profilarr 2.2.0 backup")
        db = sqlite3.connect(":memory:")
        db.deserialize(tar.extractfile("data/profilarr.db").read())
        db.execute("PRAGMA journal_mode=MEMORY")
        if db.execute("PRAGMA integrity_check").fetchone()[0] != "ok":
            raise ValueError("Backup integrity check failed")
        return db


def compile_backup(archive, root=ROOT):
    source = backup_database(archive)
    databases = source.execute("SELECT id FROM database_instances").fetchall()
    if len(databases) != 1:
        raise ValueError("Expected exactly one linked database")
    db = schema_database(root)
    for origin in ("base", "user"):
        rows = source.execute("SELECT sql FROM pcd_ops WHERE database_id=? AND origin=? AND state='published' "
                              "ORDER BY coalesce(sequence,id),id", (databases[0][0], origin))
        for (sql,) in rows:
            db.executescript(sql)
    source.close()
    if db.execute("PRAGMA foreign_key_check").fetchall():
        raise ValueError("Backup configuration has foreign key violations")
    return db


def sync_files(checkout, commit, root=ROOT):
    """Validate a full candidate before replacing any tracked upstream SQL."""
    lock = check_upstream(root)
    previous = validated_state(root)
    manifest = json.loads((checkout / "pcd.json").read_text())
    if manifest.get("dependencies") != {lock["schema"]["repository"]: lock["schema"]["version"]}:
        raise ValueError("Upstream schema changed; review and migrate the pinned schema separately")
    with tempfile.TemporaryDirectory(prefix="zuricos-pcd-") as directory:
        candidate = Path(directory) / "database"
        shutil.copytree(root, candidate, ignore=shutil.ignore_patterns(".git", "__pycache__", "deps"))
        shutil.rmtree(candidate / "ops")
        (candidate / "ops").mkdir()
        for file in sql_files(checkout / "ops"):
            shutil.copyfile(file, candidate / "ops" / file.name)
        lock.update(commit=commit, version=manifest["version"], ops_sha256=file_hashes(candidate / "ops"))
        (candidate / "upstream.json").write_text(json.dumps(lock, indent=2) + "\n")
        state = validated_state(candidate)
        lock["baseline"] = fingerprints(state)
        (candidate / "upstream.json").write_text(json.dumps(lock, indent=2) + "\n")
        # Candidate passes; all mutations below are confined to public PCD source.
        for file in sql_files(candidate / "ops"):
            shutil.copyfile(file, root / "ops" / file.name)
        wanted = {file.name for file in sql_files(candidate / "ops")}
        for file in sql_files(root / "ops"):
            if file.name not in wanted:
                file.unlink()
        shutil.copyfile(candidate / "upstream.json", root / "upstream.json")
    return sorted(table for table in state if previous[table] != state[table])


def sync_upstream(checkout, root=ROOT):
    def git(*arguments):
        result = subprocess.run(["git", "-C", str(checkout), *arguments], capture_output=True, text=True)
        if result.returncode:
            raise ValueError("Cannot inspect upstream Git checkout")
        return result.stdout.strip()
    if git("status", "--porcelain", "--untracked-files=all"):
        raise ValueError("Upstream checkout is dirty")
    if git("branch", "--show-current") != "german":
        raise ValueError("Expected upstream branch german")
    commit = git("rev-parse", "HEAD")
    if not re.fullmatch(r"[0-9a-f]{40}", commit):
        raise ValueError("Unexpected upstream revision")
    changed = sync_files(checkout, commit, root)
    print("Updated upstream source; changed configuration tables: " + (", ".join(changed) or "none"))
    print("Review the Git diff and bump pcd.json's release version before publishing. No app was updated.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("build", help="Render policy.json to tweaks/0.zuricos.sql")
    validate = commands.add_parser("validate", help="Compile SQL and check foreign keys")
    validate.add_argument("--baseline", action="store_true", help="Also require exact captured configuration")
    compare = commands.add_parser("compare-backup", help="Compare all semantic configuration tables")
    compare.add_argument("archive", type=Path)
    compare.add_argument("--replacements", type=Path,
                         help="Private JSON label map for comparing a renamed public configuration")
    sync = commands.add_parser("sync-upstream", help="Import a clean local german checkout; validate before writing")
    sync.add_argument("checkout", type=Path)
    args = parser.parse_args()
    if args.command == "sync-upstream":
        sync_upstream(args.checkout.resolve())
        return
    policy = json.loads((ROOT / "policy.json").read_text())
    generated = render_policy(policy)
    target = ROOT / "tweaks/0.zuricos.sql"
    if args.command == "build":
        target.write_text(generated)
        print("Built tweaks/0.zuricos.sql")
        return
    if target.read_text() != generated:
        raise ValueError("Generated SQL is stale; run tools/pcd.py build")
    state = validated_state()
    expected = None
    if args.command == "compare-backup":
        captured = snapshot(compile_backup(args.archive))
        if args.replacements:
            captured = replace_labels(captured, json.loads(args.replacements.read_text()))
        expected = fingerprints(captured)
    elif args.baseline:
        expected = json.loads((ROOT / "upstream.json").read_text())["baseline"]
    if expected is not None:
        actual = fingerprints(state)
        different = [table for table in actual.keys() | expected.keys() if actual.get(table) != expected.get(table)]
        if different:
            raise ValueError("Configuration differs in: " + ", ".join(sorted(different)))
    print(f"Valid PCD: {len(state['quality_profiles'])} profiles, {len(state['custom_formats'])} custom formats; "
          f"{len(state)} configuration tables checked" + ("; baseline matches" if expected else ""))


if __name__ == "__main__":
    try:
        main()
    except (ValueError, sqlite3.Error, OSError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        sys.exit(1)
