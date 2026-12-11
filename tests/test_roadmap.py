import copy
import json
import tempfile
import unittest
from pathlib import Path

from tools.roadmap_check import ROADMAP, load_packets, validate_progress


class RoadmapTests(unittest.TestCase):
    def setUp(self):
        self.packets = load_packets(ROADMAP)
        self.progress = json.loads((ROADMAP / "progress.json").read_text())

    def test_live_resume_and_total(self):
        active, ready = validate_progress(self.packets, self.progress)
        self.assertEqual(len(self.packets), 100)
        self.assertIn(active, ready)
        self.assertEqual(active, self.progress["active"])

    def test_unready_resume_is_rejected(self):
        progress = copy.deepcopy(self.progress)
        progress["active"] = "R07"
        with self.assertRaisesRegex(ValueError, "not ready"):
            validate_progress(self.packets, progress)

    def test_done_requires_prior_evidence(self):
        progress = copy.deepcopy(self.progress)
        progress["done"]["W01"] = "claimed without prerequisites"
        with self.assertRaisesRegex(ValueError, "prerequisites remain open"):
            validate_progress(self.packets, progress)

    def test_dependency_cycle_is_rejected(self):
        def packet(key, dep):
            return (f"### {key} | Test\n- **Depends:** {dep}\n- **Owner:** QA\n"
                    "- **Deliverable:** Output\n- **Accept when:** Verified\n")
        with tempfile.TemporaryDirectory() as root:
            path = Path(root)
            (path / "01-cycle.md").write_text(packet("F01", "F02") + packet("F02", "F01"))
            with self.assertRaisesRegex(ValueError, "dependency cycle"):
                load_packets(path)


if __name__ == "__main__":
    unittest.main()
