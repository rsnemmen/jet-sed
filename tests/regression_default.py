#!/usr/bin/env python3
"""Regression checks for the default modern C++ jet model."""

import argparse
import math
import subprocess
import tempfile
from pathlib import Path


DEFAULT_ARGS = [
    "--mass-1e6-msun", "3.2e2",
    "--ion-temperature-k", "6.3e11",
    "--electron-temperature-k", "1e9",
    "--beta", "0.9",
    "--mass-loss-edd", "3e-7",
    "--half-opening-angle-deg", "5.73",
    "--viewing-angle-deg", "30",
    "--lorentz-factor", "10",
    "--z0-rs", "10",
    "--p", "2.2",
    "--epsilon-e", "0.1",
    "--epsilon-b", "0.01",
    "--xi-e", "0.1",
]

# Anchors from the legacy Fortran default run. They intentionally use the
# printed precision of jet.dat, not hidden high-precision intermediates.
EXPECTED_ROWS = {
    1: (8.2, 35.9632),
    20: (10.1, 38.3823),
    40: (12.1, 39.8128),
    80: (16.1, 39.8974),
    130: (21.1, 38.8825),
}


def read_spectrum(path):
    rows = []
    with open(path) as f:
        for line in f:
            if line.strip():
                rows.append(tuple(float(part) for part in line.split()))
    return rows


def assert_close(got, expected, tol, label):
    if not math.isfinite(got):
        raise AssertionError(f"{label}: got non-finite value {got}")
    if abs(got - expected) > tol:
        raise AssertionError(f"{label}: got {got}, expected {expected}, tolerance {tol}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--engine", default="src/jet_cpp")
    parser.add_argument("--output", default=None)
    args = parser.parse_args()

    with tempfile.TemporaryDirectory() as tmp:
        out_path = Path(args.output) if args.output else Path(tmp) / "jet.dat"
        completed = subprocess.run(
            [args.engine, "--output", str(out_path), *DEFAULT_ARGS],
            check=True,
            text=True,
            capture_output=True,
        )
        if "Jet power" not in completed.stdout:
            raise AssertionError("engine did not report jet power")

        rows = read_spectrum(out_path)
        if len(rows) != 130:
            raise AssertionError(f"expected 130 spectrum rows, got {len(rows)}")
        for index, expected in EXPECTED_ROWS.items():
            got = rows[index - 1]
            assert_close(got[0], expected[0], 5e-7, f"row {index} log_nu_hz")
            assert_close(got[1], expected[1], 1e-4, f"row {index} log_nu_lnu_erg_s")

    print("default C++ regression passed")


if __name__ == "__main__":
    main()
