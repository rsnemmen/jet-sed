"""Shared SED regression case definitions and helpers."""

from __future__ import annotations

import json
import subprocess
from dataclasses import dataclass, replace
from pathlib import Path
from typing import Iterable


REPO_ROOT = Path(__file__).resolve().parents[1]
SRC_DIR = REPO_ROOT / "src"
BUILD_BINARY = REPO_ROOT / "build" / "jet_cpp"
SRC_BINARY = SRC_DIR / "jet_cpp"
GOLDEN_DIR = Path(__file__).resolve().parent / "golden"
ARTIFACT_DIR = REPO_ROOT / "build" / "test-artifacts" / "sed-regression"


PARAMETER_ORDER = (
    "m",
    "ti",
    "te",
    "beta",
    "dotmj",
    "phi",
    "theta",
    "gammaj",
    "z0",
    "p",
    "epse",
    "epsb",
    "xie",
)


@dataclass(frozen=True)
class SedCase:
    """A complete parameter set for one jet SED run."""

    name: str
    description: str
    m: str = "3.2d2"
    ti: str = "6.3d11"
    te: str = "1d9"
    beta: str = "0.9"
    dotmj: str = "3d-7"
    phi: str = "5.73d0"
    theta: str = "30d0"
    gammaj: str = "10d0"
    z0: str = "10d0"
    p: str = "2.2d0"
    epse: str = "1d-1"
    epsb: str = "1d-2"
    xie: str = "0.1d0"

    def as_json(self) -> dict[str, object]:
        return {
            "name": self.name,
            "description": self.description,
            "parameters": {name: getattr(self, name) for name in PARAMETER_ORDER},
            "stdin_order": list(PARAMETER_ORDER),
        }

    def cli_args(self) -> list[str]:
        flag_map = {
            "m": "--mass-1e6-msun",
            "ti": "--ion-temperature-k",
            "te": "--electron-temperature-k",
            "beta": "--beta",
            "dotmj": "--mass-loss-edd",
            "phi": "--half-opening-angle-deg",
            "theta": "--viewing-angle-deg",
            "gammaj": "--lorentz-factor",
            "z0": "--z0-rs",
            "p": "--p",
            "epse": "--epsilon-e",
            "epsb": "--epsilon-b",
            "xie": "--xi-e",
        }
        args = []
        for name in PARAMETER_ORDER:
            args.extend([flag_map[name], fortran_float(getattr(self, name))])
        return args


BASELINE = SedCase(
    name="baseline_src_jet_pl",
    description="Current src/jet.pl parameter set.",
)


SED_CASES = (
    BASELINE,
    replace(
        BASELINE,
        name="mdotjet_1e-6",
        description="Higher jet mass-loss rate, following the thesis mdotjet sweep.",
        dotmj="1d-6",
    ),
    replace(
        BASELINE,
        name="p_2p5",
        description="Steeper non-thermal electron power-law index.",
        p="2.5d0",
    ),
    replace(
        BASELINE,
        name="epsb_0p15",
        description="Larger magnetic-field energy fraction.",
        epsb="0.15d0",
    ),
)


def build_jet() -> None:
    subprocess.run(["make"], cwd=REPO_ROOT, check=True)


def jet_binary() -> Path:
    for candidate in (BUILD_BINARY, SRC_BINARY):
        if candidate.exists():
            return candidate
    raise FileNotFoundError("jet_cpp has not been built")


def fortran_float(value: str) -> str:
    return value.replace("d", "e").replace("D", "E")


def run_case(case: SedCase, output_dir: Path) -> subprocess.CompletedProcess[str]:
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / "jet.dat"
    result = subprocess.run(
        [str(jet_binary()), "--output", str(output_path), *case.cli_args()],
        text=True,
        check=True,
        capture_output=True,
    )
    if not output_path.exists():
        raise FileNotFoundError(f"{case.name} did not create {output_path}")
    return result


def write_case_metadata(case: SedCase, directory: Path) -> None:
    metadata_path = directory / "params.json"
    metadata_path.write_text(
        json.dumps(case.as_json(), indent=2, sort_keys=True) + "\n",
        encoding="ascii",
    )


def cases_by_name() -> dict[str, SedCase]:
    return {case.name: case for case in SED_CASES}


def iter_data_rows(path: Path) -> Iterable[tuple[float, float]]:
    with path.open(encoding="ascii") as handle:
        for line_number, line in enumerate(handle, start=1):
            fields = line.split()
            if len(fields) != 2:
                raise ValueError(f"{path}:{line_number} has {len(fields)} columns")
            yield float(fields[0]), float(fields[1])
