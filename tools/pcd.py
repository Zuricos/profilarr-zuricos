#!/usr/bin/env python3
"""Validate the zuricos PCD and import upstream SQL while preserving UI-authored operations."""
import argparse
import hashlib
import json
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
AUTHOR_OP_START = 1_000_000


def canonical(value):
    return json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":"), allow_nan=False)


def identifier(name):
    if not re.fullmatch(r"[a-z_][a-z_0-9]*", name):
        raise ValueError("Invalid SQL identifier")
    return '"' + name + '"'


def op_number(file):
    match = re.match(r"^(\d+)\.", file.name)
    if not match:
        raise ValueError(f"SQL file needs a numeric prefix: {file.name}")
    return int(match[1])


def sql_files(directory):
    files = list(Path(directory).glob("*.sql"))
    orders = [op_number(file) for file in files]
    if len(set(orders)) != len(orders):
        raise ValueError("Duplicate SQL operation numbers")
    return sorted(files, key=op_number)


def operation_sql(file):
    # Match Profilarr 2.2.0 importBaseOps: strip metadata header lines.
    return "\n".join(line for line in file.read_text().splitlines()
                     if not re.match(r"^--\s*@[a-zA-Z_]+\s*:", line)).strip()


def statements(sql):
    """Use SQLite's parser so semicolons inside strings are preserved."""
    buffer = []
    for char in sql:
        buffer.append(char)
        if char == ";" and sqlite3.complete_statement("".join(buffer)):
            yield "".join(buffer)
            buffer.clear()
    if "".join(buffer).strip():
        yield "".join(buffer)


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
        db.executescript(operation_sql(file))
    return db


def compile_pcd(root=ROOT, *, drafts=(), trace=None):
    """Native author order: schema, published base operations, draft base operations."""
    db = schema_database(root)
    for file in sql_files(root / "ops"):
        try:
            sql = operation_sql(file)
            if trace is not None and op_number(file) > AUTHOR_OP_START:
                for index, statement in enumerate(statements(sql)):
                    before = db.total_changes
                    db.execute(statement)
                    trace[(file.name, index)] = db.total_changes - before
            else:
                db.executescript(sql)
        except sqlite3.Error as exc:
            raise ValueError(f"Cannot compile ops/{file.name}: {type(exc).__name__}") from exc
    for sql in drafts:
        db.executescript(sql)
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


def file_hashes(directory, *, upstream_only=False):
    return {file.name: hashlib.sha256(file.read_bytes()).hexdigest() for file in sql_files(directory)
            if not upstream_only or op_number(file) < AUTHOR_OP_START}


def check_upstream(root=ROOT):
    lock = json.loads((root / "upstream.json").read_text())
    if file_hashes(root / "ops", upstream_only=True) != lock["ops_sha256"]:
        raise ValueError("Upstream SQL differs from its lock; use the upstream importer")
    if file_hashes(root / "tools/schema/ops") != lock["schema"]["ops_sha256"]:
        raise ValueError("Pinned schema SQL differs from its lock")
    manifest = json.loads((root / "pcd.json").read_text())
    if manifest["dependencies"] != {lock["schema"]["repository"]: lock["schema"]["version"]}:
        raise ValueError("Manifest and pinned schema disagree")
    authoring = lock["authoring"]
    if authoring["first_op_number"] != AUTHOR_OP_START:
        raise ValueError("Unexpected authoring operation range")
    bootstrap = root / "ops" / authoring["bootstrap_operation"]
    if bootstrap.name != "1000000.zuricos-baseline.sql" or hashlib.sha256(bootstrap.read_bytes()).hexdigest() != authoring["bootstrap_sha256"]:
        raise ValueError("Initial authoring baseline changed; append an operation instead")
    if sql_files(root / "tweaks") or (root / "policy.json").exists():
        raise ValueError("Generated policy/tweak overlays cannot be used with native UI authoring")
    return lock


def validated_state(root=ROOT, *, trace=None):
    check_upstream(root)
    return snapshot(compile_pcd(root, trace=trace))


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
    """Validate the candidate before writing; preserve all UI-authored operations."""
    lock = check_upstream(root)
    previous_trace = {}
    previous = validated_state(root, trace=previous_trace)
    manifest = json.loads((checkout / "pcd.json").read_text())
    if manifest.get("dependencies") != {lock["schema"]["repository"]: lock["schema"]["version"]}:
        raise ValueError("Upstream schema changed; review and migrate the pinned schema separately")
    incoming = file_hashes(checkout / "ops")
    if any(op_number(file) >= AUTHOR_OP_START for file in sql_files(checkout / "ops")):
        raise ValueError("Upstream operation collides with the reserved authoring range")
    if any(incoming.get(name) != digest for name, digest in lock["ops_sha256"].items()):
        raise ValueError("Upstream rewrote or removed locked history; review manually")
    with tempfile.TemporaryDirectory(prefix="zuricos-pcd-") as directory:
        candidate = Path(directory) / "database"
        shutil.copytree(root, candidate, ignore=shutil.ignore_patterns(".git", "__pycache__", "deps"))
        for file in sql_files(candidate / "ops"):
            if op_number(file) < AUTHOR_OP_START:
                file.unlink()
        for file in sql_files(checkout / "ops"):
            shutil.copyfile(file, candidate / "ops" / file.name)
        lock.update(commit=commit, version=manifest["version"], ops_sha256=incoming)
        (candidate / "upstream.json").write_text(json.dumps(lock, indent=2) + "\n")
        candidate_trace = {}
        state = validated_state(candidate, trace=candidate_trace)
        if any(count > 0 and candidate_trace.get(key, 0) == 0 for key, count in previous_trace.items()):
            raise ValueError("An authored operation no longer matches its value guard; review upstream manually")
        for file in sql_files(checkout / "ops"):
            shutil.copyfile(file, root / "ops" / file.name)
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
    print("Authored operations retained. Review the diff and bump the PCD version before publishing.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("build", help="Removed: use Profilarr's author editor and export")
    validate = commands.add_parser("validate", help="Compile native operations and check foreign keys")
    validate.add_argument("--baseline", action="store_true", help="Require the initial captured configuration")
    compare = commands.add_parser("compare-backup", help="Compare all semantic configuration tables")
    compare.add_argument("archive", type=Path)
    compare.add_argument("--replacements", type=Path, help="Private JSON label map for public configuration")
    sync = commands.add_parser("sync-upstream", help="Import a clean german checkout, preserving UI operations")
    sync.add_argument("checkout", type=Path)
    args = parser.parse_args()
    if args.command == "build":
        raise ValueError("The policy generator is retired; edit and export through local Profilarr")
    if args.command == "sync-upstream":
        sync_upstream(args.checkout.resolve())
        return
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
    print(f"Valid authorable PCD: {len(state['quality_profiles'])} profiles, {len(state['custom_formats'])} custom formats; "
          f"{len(state)} configuration tables checked" + ("; baseline matches" if expected else ""))


if __name__ == "__main__":
    try:
        main()
    except (ValueError, sqlite3.Error, OSError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        sys.exit(1)
