from copy import deepcopy
import json
from pathlib import Path
import unittest

from tools.asset_ledger_check import validate_assets


class AssetLedgerTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(Path("docs/preproduction/asset_ledger.json").read_text())

    def test_eight_preregistered_candidates_validate(self):
        self.assertEqual(validate_assets(self.data), [])
        self.assertEqual(len([row for row in self.data["candidates"] if not row["id"].startswith("v2-")]), 8)

    def test_holds_and_unconfirmed_licenses_do_not_imply_import(self):
        for key in ("private_probe", "game_import", "release"):
            d = deepcopy(self.data)
            d["candidates"][5]["import_state"] = key
            self.assertTrue(validate_assets(d))

    def test_unknown_redistribution_scope_cannot_enter_public_source(self):
        data = deepcopy(self.data)
        row = data["candidates"][0]
        row.update(import_state="game_import", license_verified=True, redistributable_source=False,
                   dependency_state="resolved", resource_path="res://assets/example.glb")
        self.assertTrue(validate_assets(data))

    def test_metadata_only_does_not_require_hash_and_cannot_be_verified(self):
        data = deepcopy(self.data)
        row = data["candidates"][0]
        row.update(verification="metadata_only", sha256=None, bytes=None, license_verified=False, import_state="candidate")
        self.assertEqual(validate_assets(data), [])
        row["import_state"] = "private_probe"
        self.assertTrue(validate_assets(data))


if __name__ == "__main__":
    unittest.main()
