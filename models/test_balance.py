import unittest
from balance import dps
class CombatTests(unittest.TestCase):
    def test_example(self):
        self.assertAlmostEqual(dps(20,.5,25,.9),28.8)
    def test_armor(self):
        self.assertLess(dps(20,1,50,1),dps(20,1,0,1))
    def test_invalid(self):
        for args in [(1,0,0,1),(1,1,-1,1),(1,1,0,2)]:
            with self.assertRaises(ValueError):
                dps(*args)
if __name__ == "__main__":
    unittest.main()
