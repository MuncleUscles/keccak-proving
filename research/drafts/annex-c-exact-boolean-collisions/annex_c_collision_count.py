"""Count Annex C Boolean collisions via binary minimal polynomials."""
from collections import Counter
import sys

MASKS = (
    0x40C50B, 0x7F79F2, 0x4B4E0A, 0x72740C, 0x5357DA, 0x1D1C9E,
    0x04BE6E, 0x785246, 0x097CDC, 0x109E7E, 0x1F1454, 0x213CFC,
    0x4CFCC8, 0x775770, 0x187386, 0x818A16,
)


def remainder(value, modulus):
    width = modulus.bit_length()
    while value.bit_length() >= width:
        value ^= modulus << (value.bit_length() - width)
    return value


def gcd(a, b):
    while b:
        a, b = b, remainder(a, b)
    return a


def square(value):
    return sum(((value >> i) & 1) << (2 * i) for i in range(value.bit_length()))


def irreducible(modulus, degree):
    # All degrees here are powers of two. Rabin's criterion has one
    # proper prime divisor test (except for degree one).
    x = remainder(2, modulus)
    power = x
    for k in range(1, degree + 1):
        power = remainder(square(power), modulus)
        if 2 * k == degree and gcd(power ^ x, modulus) != 1:
            return False
    return power == x


def collision_witness(modulus):
    pivots = {}
    for index, mask in enumerate(MASKS):
        value, combination = remainder(mask, modulus), 1 << index
        while value:
            pivot = value.bit_length() - 1
            if pivot not in pivots:
                pivots[pivot] = (value, combination)
                break
            other, coefficients = pivots[pivot]
            value ^= other
            combination ^= coefficients
        if value == 0:
            return combination
    return None


def field_count():
    modulus = 0x1100B
    # Independent irreducibility check for this one field representation:
    # a reducible degree-16 polynomial has a monic factor of degree <= 8.
    assert all(remainder(modulus, factor) for factor in range(2, 1 << 9))

    def multiply(a, b):
        result = 0
        while b:
            if b & 1:
                result ^= a
            b >>= 1
            a <<= 1
            if a & 0x10000:
                a ^= modulus
        return result

    terms = [[j for j in range(24) if mask & (1 << j)] for mask in MASKS]
    bad = 0
    for x in range(0x10000):
        powers = [1]
        for _ in range(23):
            powers.append(multiply(powers[-1], x))
        # Rank is 16 exactly when the Boolean evaluation has no collision.
        pivots = [0] * 16
        for coefficients in terms:
            value = 0
            for j in coefficients:
                value ^= powers[j]
            while value:
                index = value.bit_length() - 1
                if not pivots[index]:
                    pivots[index] = value
                    break
                value ^= pivots[index]
            if value == 0:
                bad += 1
                break
    return bad


def main():
    collisions = Counter()
    for degree in (1, 2, 4, 8, 16):
        all_polynomials = 0
        for modulus in range(1 << degree, 2 << degree, 1 if degree == 1 else 2):
            if degree != 1:
                modulus |= 1
            if not irreducible(modulus, degree):
                continue
            all_polynomials += 1
            witness = collision_witness(modulus)
            if witness is not None:
                polynomial = 0
                for index, mask in enumerate(MASKS):
                    if (witness >> index) & 1:
                        polynomial ^= mask
                assert witness and polynomial and remainder(polynomial, modulus) == 0
                collisions[degree] += 1
        print(degree, all_polynomials, collisions[degree], degree * collisions[degree])
    total = sum(d * count for d, count in collisions.items())
    print("total", total)
    if "--cross-check" in sys.argv:
        direct = field_count()
        print("direct field enumeration", direct)
        assert direct == total


if __name__ == "__main__":
    main()
