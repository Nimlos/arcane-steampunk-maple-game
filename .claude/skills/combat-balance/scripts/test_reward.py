"""Numerical checks for the balance skill. Run with Python's unittest discovery."""

import unittest
from decimal import Decimal as D

from reward import Attempts, percent


class TestAttempts(unittest.TestCase):
    def test_constant(self):
        drop = Attempts([D("0.05")])
        self.assertEqual(drop.mean, 20)
        self.assertEqual(drop.miss(20), D("0.95") ** 20)
        self.assertEqual([drop.percentile(q) for q in (50, 90, 95)], [14, 45, 59])

    def test_conditional(self):
        gear = Attempts([D("0.2"), D("0.3"), D("0.4")])
        self.assertEqual(gear.mean, D("3.2"))
        self.assertEqual(gear.miss(0), 1)
        self.assertEqual(gear.miss(2), D("0.56"))
        self.assertEqual(gear.miss(5), D("0.12096"))
        self.assertEqual([gear.percentile(q) for q in (50, 90, 95)], [3, 6, 7])

    def test_inclusive_boundary(self):
        drop = Attempts([D("0.50")])
        self.assertEqual(drop.percentile(50), 1)
        self.assertEqual(drop.percentile(75), 2)
        guaranteed = Attempts([D(0), D(1)])
        self.assertEqual(guaranteed.mean, 2)
        self.assertEqual(guaranteed.percentile(99), 2)
        self.assertEqual(guaranteed.miss(2), 0)

    def test_paid_in_budget(self):
        for chances in (["0.05"], ["0.15", "0.25", "0.35", "0.45"], ["0.5", "1"]):
            gear = Attempts(list(map(D, chances)))
            for n in range(10):
                expected = sum(gear.miss(i) for i in range(n))
                self.assertEqual(gear.mean_paid(n), expected)
        self.assertEqual(Attempts([D("0.5")]).mean_paid(2), D("1.5"))

    def test_rare_tail(self):
        rare = Attempts([D("0.0000001")])
        n = rare.percentile(95)
        self.assertGreater(rare.miss(n - 1), D("0.05"))
        self.assertLessEqual(rare.miss(n), D("0.05"))
        miss = rare.miss(1_000_000_000)
        self.assertGreater(miss, 0)
        self.assertNotEqual(percent(1 - miss, miss), "100%")
        self.assertEqual(percent(D(1), D(0)), "100%")

    def test_bad_inputs(self):
        for chances in ([], [D("-1")], [D("NaN")], [D(5)], [D("0.1"), D(0)]):
            with self.assertRaises(ValueError):
                Attempts(chances)
        with self.assertRaises(ValueError):
            Attempts([D("0.2")]).miss(-1)
        with self.assertRaises(ValueError):
            Attempts([D("0.2")]).mean_paid(-1)


if __name__ == "__main__":
    unittest.main()
