"""A09: verify provenance and exclusions in a Godot resource-only ZIP."""
import argparse
import json
from pathlib import Path, PurePosixPath
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
DISALLOWED_LEAVES = {".env", "export_credentials.cfg"}
DISALLOWED_ROOTS = {"docs", "models", "tests", "tools"}
DISALLOWED_EXTENSIONS = {".zip", ".apk", ".aab", ".keystore", ".jks", ".pem", ".p12", ".psd", ".blend", ".glb", ".gltf", ".wav", ".mp3", ".ogg", ".translation"}


def errors_for(names, approved, required_materials=()):
    errors, present = [], set()
    for original in names:
        if original.endswith("/"):
            continue
        name = original.replace("\\", "/").removeprefix("res://")
        parts = PurePosixPath(name).parts
        leaf = PurePosixPath(name).name
        suffix = PurePosixPath(name).suffix.lower()
        if not parts or name.startswith("/") or ".." in parts or parts[0] in DISALLOWED_ROOTS or leaf.lower() in DISALLOWED_LEAVES or suffix in DISALLOWED_EXTENSIONS:
            errors.append(f"Excluded: {name}")
        if name.startswith("assets/"):
            if name.endswith(".remap"):
                name = name.removesuffix(".remap")
            elif name.endswith(".import"):
                name = name.removesuffix(".import")
            if name not in approved:
                errors.append(f"Unregistered runtime asset: {name}")
            present.add(name)
        if name.startswith(".godot/imported/") and not any(leaf.startswith(PurePosixPath(path).name + "-") for path in approved):
            errors.append(f"Unregistered imported resource: {name}")
    for expected in required_materials:
        if expected not in present:
            errors.append(f"Missing intended resource: {expected}")
    return errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pack", type=Path)
    args = parser.parse_args()
    ledger = json.loads((ROOT / "docs/preproduction/asset_ledger.json").read_text(encoding="utf-8"))
    sources = {r["resource_path"].removeprefix("res://") for r in ledger["candidates"]
               if r["import_state"] in ("game_import", "release") and r["license_verified"] and r["redistributable_source"]}
    materials = {"assets/materials/paving.tres", "assets/materials/timber.tres", "assets/materials/CREDITS.md"}
    with ZipFile(args.pack) as pack:
        names = pack.namelist()
    errors = errors_for(names, sources | materials, materials)
    if not names:
        errors.append("Unexpected empty archive")
    if errors:
        print("\n".join(errors), file=sys.stderr)
    else:
        print(f"A09 pack audit PASS: {len(names)} entries, no excluded or unidentified assets.")
    return int(bool(errors))


if __name__ == "__main__":
    sys.exit(main())
