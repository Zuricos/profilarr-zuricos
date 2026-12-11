# zuricos German PCD

Profilarr 2.2.0 database derived from [TRaSH PCD's German branch](https://github.com/Dictionarry-Hub/trash-pcd/tree/german). It contains eight Any/FHD × remux × upgrades profiles, six renamed upstream profiles, custom formats and both apps' media settings. Project branding and custom preset names use `zuricos`.

Version 0.2.0 supports **native Profilarr UI authoring**. The immutable initial operation preserves the supplied 2026-11-19 snapshot after public-label normalization. A subsequent native author export restores the intended surround preference: `German Surround Audio` +1500 for Radarr and `German Surround Audio (Sonarr)` +1500 for Sonarr in all eight matrix profiles. A later operation penalises DTS: `DTS (any)` matches any DTS variant in the release title and scores −7000 in all eight matrix profiles for both apps, the five Radarr DTS codec scores are 0, and Sonarr gets the Radarr Atmos scores (TrueHD Atmos +5000, DD+ Atmos and undefined Atmos +3000). A further operation adds `Audio codec unknown` (−3000, both apps, all eight matrix profiles): release titles that name no audio codec lose their head start, so a hidden DTS track no longer looks like an upgrade of an existing DTS file. Imported files are named with their real codec and are not affected. A later operation drops the DTS penalty for players that bitstream DTS: `DTS (any)` and `Audio codec unknown` are unscored (0), the five Radarr DTS codec formats get their TRaSH scores back (DTS:X +4500, DTS-HD MA +2500, DTS-HD HRA +2000, DTS-ES +1500, DTS +1250), and Sonarr gets the same full audio ladder as Radarr. Because the 10000 minimum is only a score sum, another operation adds `German missing` (−35000, both apps, all eight matrix profiles): a release whose parsed languages and title both lack German stays far below the minimum, whatever its audio, remux, resolution or group scores. The database now contains 14 profiles and 145 custom formats. German must be present and the title or filename must explicitly identify surround channels. Unknown channels stay neutral; the channel tag is not tied to a particular language track.

## Author locally, publish, consume elsewhere

The workflow is local Profilarr → edit → review/export to GitHub → other Profilarr instances pull the published PCD. Link `https://github.com/Zuricos/profilarr-zuricos`, branch `main`, in the local authoring instance.

For the owner/editor:

- Supply a GitHub token in the local database's **Personal Access Token** field. Scope it to this repository with **Contents: read and write**. Keep it only in private Profilarr configuration, outside this Git repository.
- Set **Git Author Name** and **Git Author Email** to the public identity for exported commits. A GitHub noreply address can be used.
- Set **Local Ops Only: off**, so edits become publishable base drafts.
- Start with **Sync Strategy: Manual (no auto-sync)** and **Auto Pull: off** while verifying the author workflow.

Edit a profile, format or preset in the local UI, inspect the draft changes, then use the database's Changes export flow to commit/push them. Profilarr works in its own private clone; linking the repository is necessary even for an editor. It does not directly edit a separate host checkout/submodule. The GitHub token and identity enable authoring; a public consumer needs no GitHub token.

Publish or resolve pending drafts before importing upstream changes outside the UI. After a host-side upstream import is published, pull the updated database in local Profilarr before continuing to author. The app's export preflight requires its clone to match the remote branch.

The local author instance does not need any Arr connections. NAS/friend instances link the public PCD and configure their own Arr connections. Review the published configuration before migrating production. Never use Cleanup as part of migration.

## Operation layout

| Path | Role |
| --- | --- |
| `pcd.json` | Database manifest and release version |
| `ops/1.*.sql` through upstream operation numbers | Unmodified, locked TRaSH SQL |
| `ops/1000000.zuricos-baseline.sql` | Initial zuricos definitions, as a published base operation |
| `ops/1000001.pcd-restore-surround-preference-in-german-matrix-profiles.sql` | Native author export adding the Sonarr surround format and both apps' +1500 scores |
| `ops/1000002.pcd-penalise-dts-and-score-atmos-in-sonarr-german-matrix-profiles.sql` | DTS penalty format, Radarr DTS scores to 0, Sonarr Atmos scores |
| `ops/1000003.pcd-penalise-releases-without-an-audio-codec-in-the-title.sql` | Unknown-audio format (−3000) as grab-time guard for the DTS penalty |
| `ops/1000004.pcd-score-audio-by-quality-and-drop-the-dts-penalty-in-german-matrix-profiles.sql` | DTS penalty and unknown-audio guard to 0, TRaSH DTS scores restored, full audio ladder for Sonarr |
| `ops/1000005.pcd-require-german-in-german-matrix-profiles.sql` | `German missing` (−35000): releases without German can no longer reach the minimum |
| Later numbered operations | Subsequent native Profilarr author exports |
| `upstream.json` | Upstream/schema revisions and hashes; immutable initial configuration fingerprints |
| `tools/pcd.py` | Offline validation, backup comparison and upstream import |
| `tools/schema/` | Pinned schema 1.1.0 for offline checks; Profilarr fetches its declared dependency itself |

The reserved author range keeps ordinary new upstream operations before the zuricos baseline and subsequent native edits. Profilarr finds the highest committed operation number and exports the next one. There is no generated policy file or tweak overlay after author drafts. The old `build` command fails explicitly to prevent it from overwriting UI-authored changes.

Keep the initial zuricos operation unchanged. Its SQL captures the migration baseline; future changes are appended as author operations. Runtime databases, credentials, private label maps and backup archives stay outside this repository.

## Check the source

Python 3.14, standard library only. **Mac — this PCD directory**:

```sh
# Mac
python3.14 -B tools/pcd.py validate
python3.14 -B -m unittest discover -s tools -p 'test_*.py'
```

`validate --baseline` compares every semantic configuration table with the initial snapshot. Deliberate author edits can differ from that historical baseline. `compare-backup` compares against a sanitized private backup; `--replacements /path/to/private-label-map.json` normalizes private labels for comparison only. The map stays outside the public repository. Comparisons exclude internal IDs and timestamps.

Tests cover base-draft editing, native export/reload, preservation of UI operations during upstream imports and failure-before-write behavior. The actual authenticated UI publication cycle still requires the owner's token and export action.

Rollback: use the previous published PCD commit. Rolling back source alone does not undo settings already synced into an Arr application.

## Import upstream updates

Maintain a separate clean checkout of the upstream `german` branch. **Mac — homelab repo root**, on first use:

```sh
# Mac
git clone --branch german https://github.com/Dictionarry-Hub/trash-pcd.git profilarr/upstream-checkout
python3.14 -B profilarr/database/tools/pcd.py sync-upstream profilarr/upstream-checkout
```

On later updates, pull that checkout with `git -C profilarr/upstream-checkout pull --ff-only`, then rerun the importer. A standalone PCD checkout can use `python3.14 -B tools/pcd.py sync-upstream /path/to/upstream`.

The importer validates a full candidate before replacing upstream source. It preserves every authored operation byte for byte, checks the pinned schema and rejects rewritten upstream history or namespace collisions. Compilation failures and newly skipped value-guarded author statements stop the import for manual review. This is conservative conflict detection; review the upstream diff before publishing. Definitions that are not customized follow upstream; owned profile choices and scores remain explicit author decisions.

The initial baseline fingerprints remain historical and are not silently replaced by a new upstream result. Review the changed tables, validate/tests, and bump `pcd.json`'s version before committing/pushing a host-side import. Then pull the published result into the authoring instance. Exporting native UI changes does not require running this helper or updating upstream hashes.

Rollback: restore the previous upstream SQL and `upstream.json` together, preserving authored operations, then validate.

## Homelab submodule

This repository can be used independently or as a submodule at `profilarr/database/`. Keep local Compose/runtime/backups outside it. The parent repository pins a specific public commit.

After local Profilarr publishes, update the host submodule checkout to that published commit, validate it, then commit/push the new pointer in homelab. On a fresh checkout, submodules can be detached at their recorded commit; switch to `main` before pulling that branch. Use `git submodule update --init --recursive` to restore the recorded pin. A homelab pointer commit does not itself publish source changes.

## Attribution

Original configurations: [TRaSH Guides](https://trash-guides.info). PCD conversion and schema: [Dictionarry](https://github.com/Dictionarry-Hub). Original credits are retained in [UPSTREAM.md](UPSTREAM.md); exact revisions are in `upstream.json`. TRaSH's MIT license is in `LICENSE`, and the schema's MIT license is in `tools/schema/LICENSE.txt`.
