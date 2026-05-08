#!/usr/bin/env python3
"""Run the C++ jet SED engine from a TOML parameter file."""

import argparse
import os
import re
import shutil
import subprocess
import sys
import time
import tomllib
from pathlib import Path


PARAM_SPECS = {
    ("black_hole", "mass_1e6_msun"): ("--mass-1e6-msun", lambda v: v > 0),
    ("accretion", "ion_temperature_k"): ("--ion-temperature-k", lambda v: v > 0),
    ("accretion", "electron_temperature_k"): ("--electron-temperature-k", lambda v: v > 0),
    ("accretion", "beta"): ("--beta", lambda v: 0 < v < 1),
    ("jet", "mass_loss_edd"): ("--mass-loss-edd", lambda v: v > 0),
    ("jet", "half_opening_angle_deg"): ("--half-opening-angle-deg", lambda v: v > 0),
    ("jet", "viewing_angle_deg"): ("--viewing-angle-deg", lambda v: v > 0),
    ("jet", "lorentz_factor"): ("--lorentz-factor", lambda v: v > 1),
    ("jet", "z0_rs"): ("--z0-rs", lambda v: v > 0),
    ("electrons", "p"): ("--p", lambda v: v > 1),
    ("electrons", "epsilon_e"): ("--epsilon-e", lambda v: v > 0),
    ("electrons", "epsilon_b"): ("--epsilon-b", lambda v: v > 0),
    ("electrons", "xi_e"): ("--xi-e", lambda v: v > 0),
}


def repo_root():
    return Path(__file__).resolve().parents[1]


def default_engine():
    root = repo_root()
    candidates = [
        root / "build" / "jet_cpp",
        root / "src" / "jet_cpp",
    ]
    for candidate in candidates:
        if candidate.exists():
            return candidate
    return candidates[0]


def load_params(path):
    with open(path, "rb") as f:
        raw = tomllib.load(f)

    flat = {}
    errors = []
    for (section, name), (_, validator) in PARAM_SPECS.items():
        try:
            value = raw[section][name]
        except KeyError:
            errors.append(f"missing [{section}].{name}")
            continue
        if not isinstance(value, (int, float)):
            errors.append(f"[{section}].{name} must be numeric")
            continue
        value = float(value)
        if not validator(value):
            errors.append(f"[{section}].{name} has invalid value {value:g}")
            continue
        flat[(section, name)] = value

    if errors:
        raise ValueError("; ".join(errors))
    return raw, flat


def write_resolved_toml(path, params, jet_power=None):
    lines = []
    for section in ("black_hole", "accretion", "jet", "electrons"):
        lines.append(f"[{section}]")
        for (param_section, name), value in params.items():
            if param_section == section:
                lines.append(f"{name} = {value:.16g}")
        lines.append("")

    if jet_power is not None:
        lines.append("[diagnostics]")
        lines.append(f"jet_power_erg_s = {jet_power:.16e}")
        lines.append("")

    path.write_text("\n".join(lines), encoding="utf-8")


def build_engine(engine):
    root = repo_root()
    if shutil.which("cmake"):
        subprocess.run(["cmake", "-S", str(root), "-B", str(root / "build")], check=True)
        subprocess.run(["cmake", "--build", str(root / "build")], check=True)
    else:
        subprocess.run(["make", "-C", str(root / "src")], check=True)
        engine = root / "src" / "jet_cpp"
    if not engine.exists():
        raise FileNotFoundError(f"engine was not built at {engine}")
    return engine


def run_engine(engine, params, output):
    cmd = [str(engine), "--output", str(output)]
    for key, (flag, _) in PARAM_SPECS.items():
        cmd.extend([flag, f"{params[key]:.16g}"])
    start = time.perf_counter()
    completed = subprocess.run(cmd, check=True, text=True, capture_output=True)
    elapsed = time.perf_counter() - start

    jet_power = None
    match = re.search(r"Jet power\s*=\s*([0-9.Ee+-]+)", completed.stdout)
    if match:
        jet_power = float(match.group(1))
    return completed.stdout, elapsed, jet_power


def maybe_plot(data_path, par_path, out_path):
    plot_script = Path(__file__).with_name("plot_jet.py")
    if not plot_script.exists():
        return False
    env = os.environ.copy()
    cmd = [
        sys.executable,
        str(plot_script),
        "--data",
        str(data_path),
        "--par",
        str(par_path),
        "--out",
        str(out_path),
    ]
    completed = subprocess.run(cmd, text=True, capture_output=True, env=env)
    if completed.returncode != 0:
        sys.stderr.write("Plot generation skipped or failed:\n")
        sys.stderr.write(completed.stderr)
        return False
    if completed.stdout:
        print(completed.stdout.strip())
    return out_path.exists()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("config", nargs="?", default=str(repo_root() / "configs" / "default.toml"))
    parser.add_argument("--out-dir", default=".")
    parser.add_argument("--engine", default=str(default_engine()))
    parser.add_argument("--build", action="store_true", help="configure and build the C++ engine before running")
    parser.add_argument("--no-plot", action="store_true")
    args = parser.parse_args()

    config_path = Path(args.config)
    out_dir = Path(args.out_dir)
    engine = Path(args.engine)
    out_dir.mkdir(parents=True, exist_ok=True)

    _, params = load_params(config_path)
    if args.build or not engine.exists():
        engine = build_engine(engine)

    data_path = out_dir / "jet.dat"
    toml_path = out_dir / "jet.toml"
    png_path = out_dir / "jet.png"

    stdout, elapsed, jet_power = run_engine(engine, params, data_path)
    write_resolved_toml(toml_path, params, jet_power)
    print(stdout.strip())
    print(f"Created parameter file: {toml_path}")
    print(f"The code took: {elapsed:.3f} wallclock seconds")

    if not args.no_plot:
        if maybe_plot(data_path, toml_path, png_path):
            print(f"Created plot file: {png_path}")


if __name__ == "__main__":
    main()
