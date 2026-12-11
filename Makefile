# @file Makefile
# @brief Top-level developer & quality-gate driver for cobol-abstract-http.

BUILD_DIR ?= build
COV_BUILD_DIR ?= build-cov
COBC ?= cobc
PYTHON ?= python3

.PHONY: all regen-ffi regen-ffi-check build build-tools fmt fmt-check \
        lint doc-check type-check dialect-check test coverage shields \
        check-all clean

all: build

regen-ffi:
	bash scripts/regen-ffi.sh

regen-ffi-check: regen-ffi
	git diff --exit-code generated/

build:
	cmake -S . -B $(BUILD_DIR) -DCOBOL_ABSTRACT_HTTP_BUILD_TESTING=ON
	cmake --build $(BUILD_DIR) -j4

build-tools:
	mkdir -p bin
	@for t in CAHDOCC:cah-doc-check CAHTYPC:cah-type-check CAHLINT:cah-lint CAHINST:cah-inst CAHCOVC:cah-cov-check; do \
		src="tools/$${t%%:*}.cbl"; \
		out="bin/$${t##*:}"; \
		if [ -f "$$src" ]; then \
			extra=""; \
			if [ -f "tools/cah_tool_io.c" ]; then extra="tools/cah_tool_io.c"; fi; \
			if [ "$${t%%:*}" = "CAHCOVC" ] && [ -f "tools/CAHCOVR.cbl" ]; then extra="$$extra tools/CAHCOVR.cbl"; fi; \
			$(COBC) -x -fstatic-call --fixed -Wall -Wextra -Werror -Wcolumn-overflow -I include -o "$$out" "$$src" $$extra; \
		fi; \
	done

fmt:
	$(PYTHON) scripts/format-code.py

fmt-check:
	$(PYTHON) scripts/format-code.py --check

doc-check: build-tools
	$(PYTHON) scripts/check-c-docs.py
	$(PYTHON) scripts/check-py-quality.py
	./bin/cah-doc-check

type-check: build-tools
	./bin/cah-type-check

dialect-check: build
	ctest --test-dir $(BUILD_DIR) -R "^test_dialect_" --output-on-failure

lint: build-tools
	bash scripts/run-lint.sh

test: build
	ctest --test-dir $(BUILD_DIR) --output-on-failure -j4

coverage: build-tools
	bash scripts/run-coverage.sh

shields:
	$(PYTHON) scripts/update-readme-shields.py

check-all:
	$(MAKE) regen-ffi-check
	$(MAKE) fmt-check
	$(MAKE) lint
	$(MAKE) test
	$(MAKE) coverage
	$(MAKE) shields

clean:
	rm -rf $(BUILD_DIR) $(COV_BUILD_DIR) bin lib docs/html docs/xml .coverage .coverage.*
