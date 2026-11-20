# Agent instructions

- Use **zuricos** for all project branding: public descriptions, documentation, manifest metadata, preset labels, generated filenames and tool messages. Retain upstream authors' credits and licenses.
- Local Profilarr is the primary editor. Link this repository in author mode, review draft changes and export/publish them through Profilarr. Do not reintroduce a policy generator or a post-authoring tweak layer.
- Operations below `1000000` are locked upstream TRaSH SQL. `ops/1000000.zuricos-baseline.sql` is the immutable initial zuricos baseline. Append later author operations through Profilarr; do not regenerate the baseline.
- The upstream importer must preserve all zuricos-authored operations at and above `1000000`; retain the pinned schema, upstream hashes and initial baseline fingerprint.
- Validate with `python3.14 -B tools/pcd.py validate` and `python3.14 -B -m unittest discover -s tools -p 'test_*.py'`.
- Keep runtime databases, credentials, downloaded backups and private label maps outside this repository. Authoring source does not automatically update a running Profilarr instance.
