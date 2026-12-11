import unittest
from opening_probe import OPENINGS, compare, simulate


class OpeningProbeTests(unittest.TestCase):
    def test_reproducible_and_accounts_for_every_spawn(self):
        self.assertEqual(compare(42), compare(42))
        for row in compare(42):
            self.assertEqual(row["spawned"], row["killed"] + row["leaked"])
            self.assertEqual(row["closing_cr"], row["budget_cr"] - row["spent_cr"] + row["reward_cr"])

    def test_budget_and_layout_are_enforced(self):
        with self.assertRaises(ValueError):
            simulate(OPENINGS["mixed"], "walkers", seed=42, budget_cr=144)
        with self.assertRaises(ValueError):
            simulate((("repeater", 19, -4.4), ("precision", 19, -4.4)), "walkers", seed=42)

    def test_speed_change_only_changes_simulation_not_budget(self):
        baseline = simulate(OPENINGS["mixed"], "mixed", seed=42)
        fast = simulate(OPENINGS["mixed"], "mixed", seed=42, speed_factor=1.2)
        self.assertEqual(baseline["spent_cr"], fast["spent_cr"])
        self.assertGreaterEqual(fast["leaked"], baseline["leaked"])

    def test_empty_build_rewards_nothing_and_leaks_all(self):
        row = simulate((), "mixed", seed=42)
        self.assertEqual(row["spawned"], row["leaked"])
        self.assertEqual(0, row["reward_cr"])


if __name__ == "__main__":
    unittest.main()
