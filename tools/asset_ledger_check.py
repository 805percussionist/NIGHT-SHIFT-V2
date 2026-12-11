"""Reject asset intake claims without a per-file provenance record."""
import json
from pathlib import Path
import re
import sys

LEDGER = Path(__file__).resolve().parents[1] / "docs/preproduction/asset_ledger.json"


def text(value):
    return isinstance(value, str) and bool(value.strip())


def validate_assets(data):
    rows = data.get("candidates") if isinstance(data, dict) else None
    if not isinstance(rows, list) or not rows:
        return ["Ledger requires source rows"]
    errors, ids = [], set()
    for row in rows:
        if not isinstance(row, dict):
            errors.append("A source row is not an object")
            continue
        ident = row.get("id")
        if not text(ident):
            errors.append("Missing asset ID")
            continue
        if ident in ids:
            errors.append(f"{ident}: duplicate ID")
        ids.add(ident)
        for field in ("name", "credit", "license_evidence", "dependencies", "intended_use", "fallback"):
            if not text(row.get(field)):
                errors.append(f"{ident}: missing {field}")
        evidence, stage = row.get("verification"), row.get("import_state")
        if evidence not in ("direct_file", "metadata_only"):
            errors.append(f"{ident}: invalid verification")
        if evidence == "direct_file" and (not re.fullmatch(r"[a-f0-9]{64}", str(row.get("sha256"))) or type(row.get("bytes")) is not int or row["bytes"] <= 0):
            errors.append(f"{ident}: missing exact file fingerprint")
        if stage not in ("candidate", "hold", "private_probe", "game_import", "release"):
            errors.append(f"{ident}: unknown import state")
        if stage not in ("candidate", "hold") and (evidence != "direct_file" or row.get("license_verified") is not True):
            errors.append(f"{ident}: use without exact verified license")
        if stage in ("game_import", "release"):
            if row.get("redistributable_source") is not True or row.get("dependency_state") != "resolved":
                errors.append(f"{ident}: public import requires source rights and resolved dependencies")
            if not isinstance(row.get("resource_path"), str) or not row["resource_path"].startswith("res://assets/"):
                errors.append(f"{ident}: missing resource path")
    return errors


if __name__ == "__main__":
    ledger = json.loads(LEDGER.read_text(encoding="utf-8"))
    errors = validate_assets(ledger)
    for error in errors:
        print(error, file=sys.stderr)
    if not errors:
        rows = ledger["candidates"]
        print(f"Asset ledger valid: {len(rows)} candidates; {sum(r['import_state'] in ('game_import', 'release') for r in rows)} public imports.")
    sys.exit(bool(errors))
