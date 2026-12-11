import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from device_matrix_check import check_matrix


class DeviceMatrix(unittest.TestCase):
    def setUp(self):
        self.matrix = json.loads((ROOT / "docs/preproduction/device_matrix.json").read_text())

    def test_baseline_matrix_valid_without_claimed_hardware(self):
        self.assertEqual(check_matrix(self.matrix), [])
        self.assertEqual({row["tier"] for row in self.matrix["devices"]}, {"low", "mid", "high"})

    def test_pass_and_fail_require_evidence(self):
        for state in ("passed", "failed"):
            self.matrix["devices"][0]["status"] = state
            self.assertTrue(check_matrix(self.matrix))

    def test_sample_evidence_is_accepted_only_with_known_actions(self):
        self.matrix["devices"][0].update(
            status="passed", model="Fixture model", os_build="Fixture OS", build_sha="a" * 40,
            run_date="2026-12-11", actions=["cold_launch", "complete_wave"], result="Fixture result",
            measurements={"p95_frame_ms": 29.5, "thermal_note": "Fixture note"})
        self.assertEqual(check_matrix(self.matrix), [])
        self.matrix["devices"][0]["actions"] = ["missing"]
        self.assertTrue(check_matrix(self.matrix))

    def test_duplicate_tiers_and_claims_on_untested_rows_fail(self):
        self.matrix["devices"][0].update(tier="mid", result="unsupported result")
        self.assertTrue(check_matrix(self.matrix))


if __name__ == "__main__":
    unittest.main()
