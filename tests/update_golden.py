#!/usr/bin/env python3
"""Regenerate SED golden fixtures from the current Fortran model."""

from __future__ import annotations

import argparse
import shutil
import sys
import tempfile
from pathlib import Path

from sed_cases import GOLDEN_DIR, SED_CASES, build_jet, run_case, write_case_metadata


CONFIRMATION_PHRASE = "yes, update golden files"


class Color:
    BOLD = "\033[1m"
    RED = "\033[31m"
    YELLOW = "\033[33m"
    RESET = "\033[0m"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Regenerate SED golden fixtures from the current Fortran model."
    )
    parser.add_argument(
        "--yes",
        action="store_true",
        help="skip the interactive confirmation prompt",
    )
    return parser.parse_args()


def colored(text: str, *styles: str) -> str:
    return "".join(styles) + text + Color.RESET


def print_warning() -> None:
    print(
        colored(
            "WARNING: this will overwrite fiducial SED reference files.",
            Color.BOLD,
            Color.RED,
        )
    )
    print(
        colored(
            "Golden fixtures are the regression baseline for scientific output.",
            Color.YELLOW,
        )
    )
    print(
        "This command rewrites "
        f"{GOLDEN_DIR.relative_to(GOLDEN_DIR.parent.parent)}/*/jet.dat "
        "and params.json, including baseline_src_jet_pl."
    )
    print("Only continue after reviewing that the numerical SED change is intentional.")


def confirm_update(skip_prompt: bool) -> None:
    print_warning()
    if skip_prompt:
        return

    response = input(
        f"Type {colored(CONFIRMATION_PHRASE, Color.BOLD)} to continue: "
    )
    if response != CONFIRMATION_PHRASE:
        print("Aborted; golden SED reference files were not changed.", file=sys.stderr)
        raise SystemExit(1)


def main() -> None:
    args = parse_args()
    confirm_update(skip_prompt=args.yes)

    build_jet()
    GOLDEN_DIR.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="jet-golden-") as tmp:
        for case in SED_CASES:
            work_dir = (GOLDEN_DIR / case.name)
            run_dir = tempfile.mkdtemp(prefix=f"{case.name}-", dir=tmp)
            run_case(case, output_dir=Path(run_dir))

            work_dir.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(
                Path(run_dir) / "jet1-2.dat",
                work_dir / "jet.dat",
            )
            write_case_metadata(case, work_dir)
            print(f"updated {work_dir.relative_to(GOLDEN_DIR.parent)}")


if __name__ == "__main__":
    main()
