.PHONY: all clean test

all:
	@if command -v cmake >/dev/null 2>&1; then \
		cmake -S . -B build; \
		cmake --build build; \
	else \
		$(MAKE) -C src; \
	fi

clean:
	rm -rf build
	$(MAKE) -C src clean

test: all
	@if command -v ctest >/dev/null 2>&1 && [ -d build ]; then \
		ctest --test-dir build --output-on-failure; \
	else \
		python3 tests/regression_default.py --engine src/jet_cpp; \
		python3 -m pytest tests/test_sed_regression.py; \
	fi
