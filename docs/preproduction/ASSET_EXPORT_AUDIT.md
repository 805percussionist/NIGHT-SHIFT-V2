# A09 | Resource pack exclusions and attribution

The Godot 4.5.1 resource-only ZIP audit in a clean temporary source copy passed. It includes the registered timber and paving maps and their [shipped notice](../../assets/materials/CREDITS.md); none of the pending models, stand-alone art packs, source ZIPs, preview music, proof captures, credentials or unregistered textures made the pack. The Godot ignore markers keep production docs, audit assets, model-planning CSVs, tools and tests out of the editor's resource imports without removing them from Git.

From a fresh disposable copy (not your regular project folder), run:

```sh
cp docs/preproduction/asset_audit_preset.cfg export_presets.cfg
godot --headless --editor --import --path .
godot --headless --path . --export-pack "Resource audit" /tmp/v2-resource-audit.zip
python3 tools/check_asset_pack.py /tmp/v2-resource-audit.zip
```

The verifier checks required runtime material notices, approved original/remapped names and imported resources, and rejects the currently excluded asset/container types and source roots. Approved audio or model types will require a deliberate exception and matching changes to this audit once those files are authorized for release. This is **not an Android build, executable, signed package or release approval**. Apply the same content policy and recheck the eventual package at Q06/Q07/V09.
