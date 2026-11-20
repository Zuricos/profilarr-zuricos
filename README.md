# zuricos German PCD

Profilarr 2.2.0 database derived from [TRaSH PCD's German branch](https://github.com/Dictionarry-Hub/trash-pcd/tree/german). It preserves the supplied configuration: eight Any/FHD × remux × upgrades profiles, six renamed upstream profiles, custom formats and both apps' media settings. Public project branding and custom preset names use `zuricos`. Settings and scores reproduce the supplied 2026-11-19 snapshot; labels and descriptions are normalized to the public name. `German Surround Audio` is present but unscored; a separate Sonarr surround format is not included.

## Source layout

| Path | Role |
| --- | --- |
| `pcd.json` | Profilarr manifest; release version belongs to this database |
| `ops/` | Unmodified upstream TRaSH SQL |
| `policy.json` | Editable customizations, grouped by entity and configuration table |
| `tweaks/0.zuricos.sql` | Generated policy, applied after every upstream operation |
| `upstream.json` | Exact upstream/schema revisions, SQL hashes and configuration fingerprints |
| `tools/pcd.py` | Build, validate, compare a private backup, import upstream updates |
| `tools/schema/` | Pinned schema 1.1.0 for offline validation; Profilarr fetches its declared dependency itself |

Runtime databases, accounts, API keys, backup archives and `.git` metadata from the original instance are excluded. Configure Arr connections separately in each Profilarr installation.

## Edit on the host

Use Python 3.14, standard library only. **Mac — this PCD directory** (`homelab/profilarr/database/`, or the root of a standalone checkout):

```sh
# Mac
python3.14 -B tools/pcd.py build
python3.14 -B tools/pcd.py validate
python3.14 -B -m unittest discover -s tools -p 'test_*.py'
```

Edit `policy.json`, then run those commands. For a score, find the profile under `tables.quality_profile_custom_formats.entities`, then edit the row's `score` for the intended custom format and `arr_type`. Conditions, naming, delay profiles and size definitions have their own table sections. Keep `ops/` unchanged; its hashes protect the upstream copy. Do not edit the generated SQL independently.

Each owned entity contains its complete desired rows, including its child rows. An empty list removes that entity. Unowned upstream entities continue to follow upstream. Named parent rows are upserted so their references survive; owned child collections are replaced in dependency order. Rows use names rather than transient SQLite IDs.

`validate --baseline` additionally checks the fingerprints of the captured public configuration; deliberate policy edits will make that comparison fail. `compare-backup` checks the complete PCD configuration against a sanitized private backup without copying app tables into the source. If a private backup uses different project labels, pass `--replacements /path/to/private-label-map.json`, a JSON object mapping source strings to public labels. The map stays outside this repository; normalization affects comparison only. Configuration fingerprints exclude internal row IDs and timestamps.

Rollback: restore the previous `policy.json` and generated SQL from Git, then validate. Source changes reach an application only after publication, pull and sync.

## Import upstream updates

In the homelab layout, keep a separate upstream checkout at ignored `profilarr/upstream-checkout/`. **Mac — homelab repo root**, first update:

```sh
# Mac
git clone --branch german https://github.com/Dictionarry-Hub/trash-pcd.git profilarr/upstream-checkout
python3.14 -B profilarr/database/tools/pcd.py sync-upstream profilarr/upstream-checkout
```

For later updates, replace the clone command with `git -C profilarr/upstream-checkout pull --ff-only`. A standalone PCD checkout can use any separate clean upstream checkout and `python3.14 -B tools/pcd.py sync-upstream /path/to/checkout`.

The importer requires branch `german` and a clean working tree. It compiles a candidate with our policy, checks every owned entity and foreign key, then replaces the upstream SQL and records its commit. Missing references or a schema dependency change abort before the source is changed. It prints which configuration tables changed. It does not publish or update a running app.

Definitions and regexes that we do not own follow upstream. Scores and quality groups inside our copied profiles remain our explicit policy; upstream score changes do not automatically rebase those copies. Review the upstream diff and update policy deliberately when needed. Review `git diff`, rerun validation/tests, and bump this database's `pcd.json` release version before committing and publishing.

Rollback: restore the previous `ops/` and `upstream.json` together from Git, then validate.

## Repository and consumption

Add `https://github.com/Zuricos/profilarr-zuricos`, branch `main`, as a database in Profilarr. The repository has `pcd.json` at its root. Reading the public database needs no GitHub token; each user configures their own Arr connections separately.

This repository can be used alone or included in a private homelab as a Git submodule at `profilarr/database/`. Keep the local Docker Compose file and private runtime/backup directories outside the submodule. The parent repository pins a specific public commit; it does not automatically follow every public change.

When working through that submodule, commit and push PCD edits in this repository first. Then stage the updated `profilarr/database` commit pointer in homelab and commit/push homelab separately. Fresh homelab checkouts use `git submodule update --init --recursive` to load the pinned source. Source changes still use the same build/validation/update commands above.

Verify the source in the local instance first. For the first NAS migration, retain backups, disable automatic app sync, preview selections, and verify Radarr and Sonarr separately. Never use Cleanup. A Git rollback alone does not undo an Arr sync; restore/resync the previous verified definitions for the affected app.

## Attribution

Original configurations: [TRaSH Guides](https://trash-guides.info). PCD conversion and schema: [Dictionarry](https://github.com/Dictionarry-Hub). Original upstream credits are retained in [UPSTREAM.md](UPSTREAM.md); source revisions are in `upstream.json`. TRaSH's MIT license is in `LICENSE`, and the schema's MIT license is in `tools/schema/LICENSE.txt`.
