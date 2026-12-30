"""First-success costs for fixed drops and a finite sequence of improving odds."""

import argparse
from decimal import Decimal, InvalidOperation


class Attempts:
    """Each chance is conditional on all earlier attempts having failed."""

    def __init__(self, chances):
        if not chances or any(not p.is_finite() or not 0 <= p <= 1 for p in chances):
            raise ValueError("use probabilities from 0 to 1")
        self.tail = chances[-1]
        if 1 - self.tail == 1:
            raise ValueError("final probability must be positive and representable")
        # S(n) is the probability of paying for another try after n attempts.
        self.s = [Decimal(1)]
        for p in chances[:-1]:
            self.s.append(self.s[-1] * (1 - p))
        # Sum S(n) for n >= 0. The repeated last chance gives a geometric tail.
        self.mean = sum(self.s[:-1]) + self.s[-1] / self.tail

    def miss(self, n):
        if n < 0:
            raise ValueError("attempt count must be nonnegative")
        if n < len(self.s):
            return self.s[n]
        return self.s[-1] * (1 - self.tail) ** (n - len(self.s) + 1)

    def mean_paid(self, n):
        """Average attempts paid before success or exhaustion of this budget."""
        if n < 0:
            raise ValueError("attempt count must be nonnegative")
        if n <= len(self.s):
            return sum(self.s[:n], Decimal(0))
        # Sum S(0)..S(n-1), closing the repeated part as a finite geometric sum.
        return sum(self.s[:-1]) + (self.s[-1] - self.miss(n)) / self.tail

    def percentile(self, percent):
        """First whole attempt count reaching at least the requested coverage."""
        if not 0 < percent < 100:
            raise ValueError("percentile must be between 0 and 100")
        remaining = Decimal(100 - percent) / 100
        low, high = 0, len(self.s)
        while self.miss(high) > remaining:
            high *= 2
        while high - low > 1:
            mid = (low + high) // 2
            if self.miss(mid) > remaining:
                low = mid
            else:
                high = mid
        return high


def amount(text):
    try:
        value = Decimal(text)
    except InvalidOperation as exc:
        raise argparse.ArgumentTypeError("expected a decimal number") from exc
    if not value.is_finite() or value < 0:
        raise argparse.ArgumentTypeError("expected a finite nonnegative number")
    return value


def number(value):
    if not value:
        return "0"
    if isinstance(value, int):
        return str(value)
    mantissa, marker, exponent = f"{value:.8g}".partition("e")
    if "." in mantissa:
        mantissa = mantissa.rstrip("0").rstrip(".")
    return mantissa + marker + exponent


def percent(probability, complement):
    # Avoid displaying certainty for very long runs with a nonzero tail.
    if 0 < complement < Decimal("1e-8"):
        return ">99.999999%"
    return number(probability * 100) + "%"


def quantity(count, unit):
    plural = "" if count == 1 else "s"
    return f"{number(count)} {unit}{plural}"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("chances", nargs="+", type=amount,
                        help="fractions such as 0.20 0.30 0.40, last repeats until success")
    parser.add_argument("--tries", required=True, type=int, help="eligible attempts in the budget")
    parser.add_argument("--cost", type=amount, help="resources spent per attempt, including the last")
    parser.add_argument("--minutes", type=amount, help="minutes per attempt, including the last")
    args = parser.parse_args()
    try:
        model = Attempts(args.chances)
        miss = model.miss(args.tries)
    except ValueError as exc:
        parser.error(str(exc))

    def show(label, count):
        values = [label, quantity(count, "attempt")]
        if args.cost is not None:
            values.append(quantity(args.cost * count, "resource"))
        if args.minutes is not None:
            values.append(quantity(args.minutes * count, "minute"))
        print(" | ".join(values))

    print(f"Budget of {quantity(args.tries, 'eligible attempt')}, stop at the first success")
    print(f"Success {percent(1 - miss, miss)} | Still empty {percent(miss, 1 - miss)}")
    show("Mean paid within budget", model.mean_paid(args.tries))
    print("Continuing until first success, final chance repeats")
    show("Mean", model.mean)
    for q in (50, 90, 95):
        show(f"P{q}", model.percentile(q))


if __name__ == "__main__":
    main()
