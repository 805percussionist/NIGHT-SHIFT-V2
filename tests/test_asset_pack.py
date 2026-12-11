import unittest

from tools.check_asset_pack import errors_for


class PackGuardTests(unittest.TestCase):
    def test_expected_maps_and_materials_can_pass(self):
        approved = {"assets/timber.webp", "assets/timber.tres"}
        files = ["assets/timber.webp.import", ".godot/imported/timber.webp-deadbeef.ctex", "assets/timber.tres"]
        self.assertEqual(errors_for(files, approved, {"assets/timber.tres"}), [])

    def test_dry_pack_rejects_private_source_and_unregistered_assets(self):
        files = ["docs/proof.webp", "export_credentials.cfg", "assets/rights_pending.webp",
                 ".godot/imported/rights_pending.webp-abcd.ctex", "assets/audition.ogg",
                 "models/armor.translation", "assets/originals.zip", "assets/crowd.glb"]
        self.assertGreaterEqual(len(errors_for(files, set())), len(files))

    def test_expected_material_cannot_disappear_silently(self):
        self.assertTrue(errors_for([], {"assets/mat.tres"}, {"assets/mat.tres"}))


if __name__ == "__main__":
    unittest.main()
