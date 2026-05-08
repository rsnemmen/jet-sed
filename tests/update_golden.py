#!/usr/bin/env python3
"""Regenerate SED golden fixtures from the current Fortran model."""

from __future__ import annotations

import shutil
import tempfile
from pathlib import Path

from sed_cases import GOLDEN_DIR, SED_CASES, build_jet, run_case, write_case_metadata


def main() -> None:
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
