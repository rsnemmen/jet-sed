# SED Regression Tests

These tests protect the current Fortran SED output against accidental changes.
Install the Python test dependencies from `requirements-test.txt`.

Run the regression suite with:

```sh
python3 -m pytest tests
```

The tests print compact residual statistics for each case and write comparison
artifacts under `build/test-artifacts/sed-regression/`:

- `<case>.png`: fiducial and new SEDs, with residuals in the bottom panel.
- `<case>_residuals.csv`: full per-frequency residual and percent-difference
  table.

When a numerical change is intentional, regenerate the golden fixtures with:

```sh
python3 tests/update_golden.py
```

The golden files are generated from the current `src/jet.f` executable in
temporary directories. They do not use or overwrite root-level `jet.dat`,
`jet.par`, `jet.png`, or files under `examples/`.
