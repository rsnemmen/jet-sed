"""Golden-output regression tests for the Fortran jet SED model."""

from __future__ import annotations

import tempfile
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pytest

from sed_cases import GOLDEN_DIR, REPO_ROOT, SED_CASES, build_jet, run_case


ARTIFACT_DIR = REPO_ROOT / "build" / "test-artifacts" / "sed-regression"


@pytest.fixture(scope="session", autouse=True)
def built_jet() -> None:
    build_jet()


@pytest.mark.parametrize("case", SED_CASES, ids=[case.name for case in SED_CASES])
def test_golden_sed_case(case) -> None:
    golden_path = GOLDEN_DIR / case.name / "jet.dat"
    assert golden_path.exists(), f"missing golden fixture: {golden_path}"

    with tempfile.TemporaryDirectory(prefix=f"{case.name}-") as tmp:
        output_dir = Path(tmp)
        run_case(case, output_dir)
        actual_path = output_dir / "jet1-2.dat"

        comparison = compare_seds(actual_path, golden_path)
        ARTIFACT_DIR.mkdir(parents=True, exist_ok=True)
        write_residual_table(case.name, comparison)
        plot_comparison(case.name, comparison)
        print_summary(case.name, comparison)
        assert_sed_matches_golden(comparison)


def compare_seds(actual_path: Path, golden_path: Path) -> dict[str, np.ndarray]:
    actual = load_sed(actual_path)
    golden = load_sed(golden_path)

    residual_dex = actual[:, 1] - golden[:, 1]
    percent_difference = np.expm1(residual_dex * np.log(10.0)) * 100.0

    return {
        "fiducial": golden,
        "new": actual,
        "residual_dex": residual_dex,
        "percent_difference": percent_difference,
    }


def load_sed(path: Path) -> np.ndarray:
    data = np.genfromtxt(path)
    if data.ndim != 2:
        raise AssertionError(f"{path} did not load as a 2D table")
    return data


def write_residual_table(case_name: str, comparison: dict[str, np.ndarray]) -> None:
    fiducial = comparison["fiducial"]
    new = comparison["new"]
    table = np.column_stack(
        [
            fiducial[:, 0],
            fiducial[:, 1],
            new[:, 1],
            comparison["residual_dex"],
            comparison["percent_difference"],
        ]
    )
    header = (
        "log_nu,fiducial_log_nuLnu,new_log_nuLnu,"
        "residual_dex,percent_difference"
    )
    np.savetxt(
        ARTIFACT_DIR / f"{case_name}_residuals.csv",
        table,
        delimiter=",",
        header=header,
        comments="",
    )


def plot_comparison(case_name: str, comparison: dict[str, np.ndarray]) -> None:
    fiducial = comparison["fiducial"]
    new = comparison["new"]

    fig, (ax_sed, ax_residual) = plt.subplots(
        2,
        1,
        figsize=(8, 6),
        sharex=True,
        gridspec_kw={"height_ratios": [3, 1]},
    )

    ax_sed.plot(fiducial[:, 0], fiducial[:, 1], label="fiducial", lw=1.6)
    ax_sed.plot(new[:, 0], new[:, 1], label="new", lw=1.2, ls="--")
    ax_sed.set_ylabel(r"$\log_{10}(\nu L_\nu)$")
    ax_sed.set_title(case_name)
    ax_sed.grid(True, alpha=0.3, lw=0.5)
    ax_sed.legend()

    ax_residual.axhline(0.0, color="0.3", lw=0.8)
    ax_residual.plot(fiducial[:, 0], comparison["residual_dex"], color="tab:red")
    ax_residual.set_xlabel(r"$\log_{10}(\nu / \mathrm{Hz})$")
    ax_residual.set_ylabel("new - fiducial")
    ax_residual.grid(True, alpha=0.3, lw=0.5)

    fig.tight_layout()
    fig.savefig(ARTIFACT_DIR / f"{case_name}.png", dpi=150)
    plt.close(fig)


def print_summary(case_name: str, comparison: dict[str, np.ndarray]) -> None:
    residual = comparison["residual_dex"]
    percent = comparison["percent_difference"]
    print(
        f"{case_name}: "
        f"max_abs_residual={np.nanmax(np.abs(residual)):.6e} dex, "
        f"rms_residual={np.sqrt(np.nanmean(residual**2)):.6e} dex, "
        f"median_abs_residual={np.nanmedian(np.abs(residual)):.6e} dex, "
        f"max_abs_percent_difference={np.nanmax(np.abs(percent)):.6e}%, "
        f"median_abs_percent_difference={np.nanmedian(np.abs(percent)):.6e}%"
    )


def assert_sed_matches_golden(comparison: dict[str, np.ndarray]) -> None:
    actual = comparison["new"]
    golden = comparison["fiducial"]

    assert len(golden) == 130
    assert actual.shape == golden.shape
    assert golden.shape[1] == 2

    frequencies = actual[:, 0]
    assert np.all(np.diff(frequencies) > 0.0), "frequency grid is not strictly increasing"

    assert np.all(np.isfinite(actual)), "new SED contains non-finite values"
    tolerance = np.maximum(5e-10, 5e-7 * np.abs(golden))
    difference = np.abs(actual - golden)
    mismatches = difference > tolerance
    if np.any(mismatches):
        row_index, column_index = np.argwhere(mismatches)[0]
        row_number = row_index + 1
        column_number = column_index + 1
        raise AssertionError(
            f"row {row_number}, column {column_number}: "
            f"{actual[row_index, column_index]} != {golden[row_index, column_index]} "
            f"within {tolerance[row_index, column_index]}"
        )
