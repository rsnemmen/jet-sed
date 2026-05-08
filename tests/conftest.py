"""Pytest configuration for SED regression diagnostics."""

from __future__ import annotations

from sed_cases import ARTIFACT_DIR


def pytest_sessionstart(session) -> None:
    border = "=" * 72
    print(
        f"\n{border}\n"
        "SED regression plots and residual tables will be written to:\n"
        f"{ARTIFACT_DIR}\n"
        f"{border}\n"
    )


def pytest_terminal_summary(terminalreporter, exitstatus, config) -> None:
    terminalreporter.write_sep("=", "SED regression artifacts")
    terminalreporter.write_line(f"Plots and residual tables: {ARTIFACT_DIR}")
