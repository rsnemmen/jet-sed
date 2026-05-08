# SED Regression Tests

These tests protect the current Fortran SED output against accidental changes.

Run the regression suite with:

```sh
python3 -m unittest discover -s tests
```

When a numerical change is intentional, regenerate the golden fixtures with:

```sh
python3 tests/update_golden.py
```

The golden files are generated from the current `src/jet.f` executable in
temporary directories. They do not use or overwrite root-level `jet.dat`,
`jet.par`, `jet.png`, or files under `examples/`.
