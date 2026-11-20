import copy
import json
import shutil
import sqlite3
import tempfile
import unittest
from pathlib import Path

import pcd


class PCDTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="zuricos-pcd-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name) / "database"
        shutil.copytree(pcd.ROOT, self.root, ignore=shutil.ignore_patterns("__pycache__", ".git", "deps"))

    def save_policy(self, policy):
        (self.root / "policy.json").write_text(json.dumps(policy))
        (self.root / "tweaks/0.zuricos.sql").write_text(pcd.render_policy(policy, self.root))

    def upstream(self, extra_sql):
        checkout = Path(self.temp.name) / "upstream"
        shutil.copytree(self.root / "ops", checkout / "ops")
        shutil.copyfile(self.root / "pcd.json", checkout / "pcd.json")
        (checkout / "ops/95.test-update.sql").write_text(extra_sql)
        return checkout

    def test_migration_matches_all_captured_configuration_tables(self):
        state = pcd.validated_state(self.root)
        expected = json.loads((self.root / "upstream.json").read_text())["baseline"]
        self.assertEqual(pcd.fingerprints(state), expected)
        self.assertEqual(len(state["quality_profiles"]), 14)
        self.assertEqual(len(state["custom_formats"]), 141)

    def test_host_policy_score_edit_changes_only_that_score(self):
        before = pcd.validated_state(self.root)
        policy = json.loads((self.root / "policy.json").read_text())
        name = "[German] Any + Remux [up]"
        scores = policy["tables"]["quality_profile_custom_formats"]["entities"][name]
        row = next(r for r in scores if r["custom_format_name"] == "x265 (HD)" and r["arr_type"] == "radarr")
        row["score"] = 1234
        self.save_policy(policy)
        actual = pcd.validated_state(self.root)
        expected = copy.deepcopy(before)
        row = next(r for r in expected["quality_profile_custom_formats"] if
                   r["quality_profile_name"] == name and r["custom_format_name"] == "x265 (HD)"
                   and r["arr_type"] == "radarr")
        row["score"] = 1234
        expected["quality_profile_custom_formats"].sort(key=pcd.canonical)
        self.assertEqual(actual, expected)

    def test_upstream_definition_update_preserves_our_policy(self):
        before = pcd.validated_state(self.root)
        checkout = self.upstream("UPDATE regular_expressions SET pattern='AV1-test-pattern' WHERE name='AV1';")
        changed = pcd.sync_files(checkout, "a" * 40, self.root)
        after = pcd.validated_state(self.root)
        self.assertEqual(changed, ["regular_expressions"])
        self.assertEqual(after["quality_profile_custom_formats"], before["quality_profile_custom_formats"])
        regex = next(r for r in after["regular_expressions"] if r["name"] == "AV1")
        self.assertEqual(regex["pattern"], "AV1-test-pattern")
        self.assertEqual(json.loads((self.root / "upstream.json").read_text())["commit"], "a" * 40)

    def test_missing_upstream_dependency_aborts_before_source_changes(self):
        before = {str(p.relative_to(self.root)): p.read_bytes() for p in self.root.rglob("*") if p.is_file()}
        checkout = self.upstream("DELETE FROM regular_expressions WHERE name='AV1';")
        with self.assertRaises(ValueError):
            pcd.sync_files(checkout, "b" * 40, self.root)
        after = {str(p.relative_to(self.root)): p.read_bytes() for p in self.root.rglob("*") if p.is_file()}
        self.assertEqual(after, before)

    def test_schema_upgrade_requires_separate_review(self):
        checkout = self.upstream("SELECT 1;")
        manifest = json.loads((checkout / "pcd.json").read_text())
        manifest["dependencies"] = {"https://github.com/Dictionarry-Hub/schema": "2.0.0"}
        (checkout / "pcd.json").write_text(json.dumps(manifest))
        with self.assertRaisesRegex(ValueError, "schema changed"):
            pcd.sync_files(checkout, "c" * 40, self.root)

    def test_policy_quotes_are_data_and_stale_sql_is_rejected(self):
        policy = json.loads((self.root / "policy.json").read_text())
        rows = policy["tables"]["quality_profiles"]["entities"]["[German] Any [up]"]
        rows[0]["description"] = "Someone's 'quoted' profile; DELETE FROM users;"
        (self.root / "policy.json").write_text(json.dumps(policy))
        with self.assertRaisesRegex(ValueError, "stale"):
            pcd.validated_state(self.root)
        self.save_policy(policy)
        state = pcd.validated_state(self.root)
        actual = next(r for r in state["quality_profiles"] if r["name"] == "[German] Any [up]")
        self.assertEqual(actual["description"], rows[0]["description"])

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
