"""Golden-output regression tests for the Fortran jet SED model."""

from __future__ import annotations

import math
import tempfile
import unittest
from pathlib import Path

from sed_cases import GOLDEN_DIR, SED_CASES, build_jet, iter_data_rows, run_case


class SedRegressionTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        build_jet()

    def test_golden_sed_cases(self) -> None:
        for case in SED_CASES:
            with self.subTest(case=case.name):
                golden_path = GOLDEN_DIR / case.name / "jet.dat"
                self.assertTrue(
                    golden_path.exists(),
                    f"missing golden fixture: {golden_path}",
                )

                with tempfile.TemporaryDirectory(prefix=f"{case.name}-") as tmp:
                    output_dir = Path(tmp)
                    run_case(case, output_dir)
                    actual_path = output_dir / "jet1-2.dat"
                    self.assert_sed_matches_golden(actual_path, golden_path)

    def assert_sed_matches_golden(self, actual_path: Path, golden_path: Path) -> None:
        actual = list(iter_data_rows(actual_path))
        golden = list(iter_data_rows(golden_path))

        self.assertEqual(len(golden), 130)
        self.assertEqual(len(actual), len(golden))
        self.assertEqual(len(golden[0]), 2)

        frequencies = [row[0] for row in actual]
        self.assertTrue(
            all(left < right for left, right in zip(frequencies, frequencies[1:])),
            "frequency grid is not strictly increasing",
        )

        for row_number, (actual_row, golden_row) in enumerate(
            zip(actual, golden), start=1
        ):
            self.assertEqual(len(actual_row), len(golden_row))
            for column, (actual_value, golden_value) in enumerate(
                zip(actual_row, golden_row), start=1
            ):
                self.assert_scalar_matches(
                    actual_value, golden_value, row_number, column
                )

    def assert_scalar_matches(
        self,
        actual: float,
        golden: float,
        row_number: int,
        column: int,
    ) -> None:
        location = f"row {row_number}, column {column}"
        if math.isnan(golden):
            self.assertTrue(math.isnan(actual), f"{location}: expected NaN")
            return

        if math.isinf(golden):
            self.assertTrue(math.isinf(actual), f"{location}: expected infinity")
            self.assertEqual(
                math.copysign(1.0, actual),
                math.copysign(1.0, golden),
                f"{location}: infinity sign changed",
            )
            return

        self.assertTrue(math.isfinite(actual), f"{location}: expected finite value")
        tolerance = max(5e-10, 5e-7 * abs(golden))
        self.assertAlmostEqual(
            actual,
            golden,
            delta=tolerance,
            msg=f"{location}: {actual} != {golden} within {tolerance}",
        )


if __name__ == "__main__":
    unittest.main()
