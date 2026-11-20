# Agent instructions

- Use **zuricos** for all project branding: public descriptions, documentation, manifest metadata, preset labels, generated filenames and tool messages. Retain upstream authors' credits and licenses.
- Edit `policy.json`, then regenerate `tweaks/0.zuricos.sql` with `python3.14 -B tools/pcd.py build`.
- Keep `ops/` unchanged except through the upstream importer; preserve the locked schema and upstream hashes.
- Validate with `python3.14 -B tools/pcd.py validate` and `python3.14 -B -m unittest discover -s tools -p 'test_*.py'`.
- Keep runtime databases, credentials, downloaded backups and private label maps outside this repository. Authoring source does not automatically update a running Profilarr instance.
