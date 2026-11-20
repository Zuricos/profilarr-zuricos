import copy
import json
import shutil
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import pcd


PROFILE = "[German] Any + Remux [up]"
SCORE_EDIT = """UPDATE quality_profile_custom_formats SET score=1234
WHERE quality_profile_name='[German] Any + Remux [up]'
AND custom_format_name='x265 (HD)' AND arr_type='radarr' AND score=1000;
"""


class PCDTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="zuricos-pcd-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name) / "database"
        shutil.copytree(pcd.ROOT, self.root, ignore=shutil.ignore_patterns("__pycache__", ".git", "deps"))

    def exported_operation(self, sql, number=None):
        if number is None:
            number = max(pcd.op_number(p) for p in pcd.sql_files(self.root / "ops")) + 1
        file = self.root / f"ops/{number}.zuricos-test-export.sql"
        file.write_text("-- @operation: export\n-- @entity: batch\n-- @name: zuricos test edit\n\n" + sql)
        return file

    def upstream(self, extra_sql):
        checkout = Path(self.temp.name) / "upstream"
        (checkout / "ops").mkdir(parents=True)
        for file in pcd.sql_files(self.root / "ops"):
            if pcd.op_number(file) < pcd.AUTHOR_OP_START:
                shutil.copyfile(file, checkout / "ops" / file.name)
        shutil.copyfile(self.root / "pcd.json", checkout / "pcd.json")
        (checkout / "ops/95.test-update.sql").write_text(extra_sql)
        return checkout

    def source_bytes(self):
        return {str(p.relative_to(self.root)): p.read_bytes() for p in self.root.rglob("*") if p.is_file()}

    def test_native_base_contains_complete_migration_baseline(self):
        pcd.validated_state(self.root)
        db = pcd.schema_database(self.root)
        self.addCleanup(db.close)
        for file in pcd.sql_files(self.root / "ops"):
            if pcd.op_number(file) <= pcd.AUTHOR_OP_START:
                db.executescript(pcd.operation_sql(file))
        state = pcd.snapshot(db)
        expected = json.loads((self.root / "upstream.json").read_text())["baseline"]
        self.assertEqual(pcd.fingerprints(state), expected)
        self.assertEqual(len(state["quality_profiles"]), 14)
        self.assertEqual(len(state["custom_formats"]), 141)
        self.assertFalse((self.root / "policy.json").exists())
        self.assertEqual(pcd.sql_files(self.root / "tweaks"), [])

    def test_author_draft_export_and_reload_preserve_the_edit(self):
        before = pcd.validated_state(self.root)
        draft_state = pcd.snapshot(pcd.compile_pcd(self.root, drafts=(SCORE_EDIT,)))
        expected = copy.deepcopy(before)
        row = next(r for r in expected["quality_profile_custom_formats"] if
                   r["quality_profile_name"] == PROFILE and r["custom_format_name"] == "x265 (HD)"
                   and r["arr_type"] == "radarr")
        row["score"] = 1234
        expected["quality_profile_custom_formats"].sort(key=pcd.canonical)
        self.assertEqual(draft_state, expected)
        exported = self.exported_operation(SCORE_EDIT)
        self.assertNotIn("@operation", pcd.operation_sql(exported))
        self.assertEqual(pcd.validated_state(self.root), expected)

    def test_upstream_update_preserves_exported_edits_and_authored_files(self):
        self.exported_operation(SCORE_EDIT)
        owned = {p.name: p.read_bytes() for p in pcd.sql_files(self.root / "ops")
                 if pcd.op_number(p) >= pcd.AUTHOR_OP_START}
        before = pcd.validated_state(self.root)
        checkout = self.upstream("UPDATE regular_expressions SET pattern='AV1-test-pattern' WHERE name='AV1';")
        changed = pcd.sync_files(checkout, "a" * 40, self.root)
        after = pcd.validated_state(self.root)
        self.assertEqual(changed, ["regular_expressions"])
        self.assertEqual(after["quality_profile_custom_formats"], before["quality_profile_custom_formats"])
        for name, content in owned.items():
            self.assertEqual((self.root / "ops" / name).read_bytes(), content)

    def test_upstream_guard_conflict_aborts_before_writing(self):
        db = pcd.compile_pcd(self.root)
        original = db.execute("SELECT pattern FROM regular_expressions WHERE name='AV1'").fetchone()[0]
        quoted = "'" + original.replace("'", "''") + "'"
        self.exported_operation("UPDATE regular_expressions SET pattern='UI-owned-AV1' "
                                "WHERE name='AV1' AND pattern=" + quoted + ";")
        before = self.source_bytes()
        checkout = self.upstream("UPDATE regular_expressions SET pattern='upstream-AV1' WHERE name='AV1';")
        with self.assertRaisesRegex(ValueError, "value guard"):
            pcd.sync_files(checkout, "b" * 40, self.root)
        self.assertEqual(self.source_bytes(), before)

    def test_missing_upstream_dependency_aborts_before_writing(self):
        before = self.source_bytes()
        checkout = self.upstream("DELETE FROM regular_expressions WHERE name='AV1';")
        with self.assertRaises(ValueError):
            pcd.sync_files(checkout, "c" * 40, self.root)
        self.assertEqual(self.source_bytes(), before)

    def test_schema_upgrade_requires_separate_review(self):
        checkout = self.upstream("SELECT 1;")
        manifest = json.loads((checkout / "pcd.json").read_text())
        manifest["dependencies"] = {"https://github.com/Dictionarry-Hub/schema": "2.0.0"}
        (checkout / "pcd.json").write_text(json.dumps(manifest))
        with self.assertRaisesRegex(ValueError, "schema changed"):
            pcd.sync_files(checkout, "d" * 40, self.root)

    def test_upstream_rewriting_history_is_rejected(self):
        checkout = self.upstream("SELECT 1;")
        next((checkout / "ops").glob('1.*.sql')).write_text("SELECT 1;")
        with self.assertRaisesRegex(ValueError, "locked history"):
            pcd.sync_files(checkout, "e" * 40, self.root)

    def test_upstream_cannot_use_reserved_author_numbers(self):
        checkout = self.upstream("SELECT 1;")
        (checkout / "ops/1000000.collision.sql").write_text("SELECT 1;")
        with self.assertRaisesRegex(ValueError, "authoring range"):
            pcd.sync_files(checkout, "f" * 40, self.root)

    def test_legacy_builder_cannot_overwrite_author_edits(self):
        self.exported_operation(SCORE_EDIT)
        before = self.source_bytes()
        result = subprocess.run([sys.executable, '-B', str(self.root / 'tools/pcd.py'), 'build'],
                                capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("retired", result.stderr)
        self.assertEqual(self.source_bytes(), before)

    def test_generated_overlay_is_rejected(self):
        (self.root / 'tweaks').mkdir(exist_ok=True)
        (self.root / 'tweaks/0.unwanted.sql').write_text("SELECT 1;")
        with self.assertRaisesRegex(ValueError, "overlays"):
            pcd.validated_state(self.root)

    def test_authored_statement_parser_preserves_semicolons_and_quotes(self):
        exported = self.exported_operation("UPDATE quality_profiles SET description='Someone''s profile; zuricos' "
                                           "WHERE name='[German] Any + Remux [up]';\n" + SCORE_EDIT)
        trace = {}
        state = pcd.validated_state(self.root, trace=trace)
        self.assertEqual([count for (name, _), count in trace.items() if name == exported.name], [1, 1])
        row = next(r for r in state['quality_profiles'] if r['name'] == PROFILE)
        self.assertEqual(row['description'], "Someone's profile; zuricos")

    def test_sql_cannot_attach_a_file(self):
        db = pcd.memory_database()
        self.addCleanup(db.close)
        file = Path(self.temp.name) / "unexpected.db"
        with self.assertRaises(sqlite3.DatabaseError):
            db.execute("ATTACH DATABASE ? AS external", (str(file),))
        self.assertFalse(file.exists())

    def test_comparison_relabels_without_changing_settings_or_input(self):
        original = {"settings": [{"name": "private-example", "score": 1500}]}
        captured = copy.deepcopy(original)
        public = pcd.replace_labels(original, {"private-example": "zuricos"})
        self.assertEqual(public, {"settings": [{"name": "zuricos", "score": 1500}]})
        self.assertEqual(original, captured)

    def test_public_names_and_preset_labels(self):
        manifest = json.loads((self.root / "pcd.json").read_text())
        self.assertEqual(manifest["name"], "zuricos-german")
        state = pcd.validated_state(self.root)
        for table in ("delay_profiles", "radarr_naming", "sonarr_naming",
                      "radarr_media_settings", "sonarr_media_settings",
                      "radarr_quality_definitions", "sonarr_quality_definitions"):
            self.assertTrue(any(row["name"] == "zuricos" for row in state[table]), table)


if __name__ == "__main__":
    unittest.main()
