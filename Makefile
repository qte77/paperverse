# Paperverse — 3D multi-source paper cloud

.SILENT:
.ONESHELL:
.SHELLFLAGS := -ec
.PHONY: \
	setup setup_uv setup_dev setup_lychee setup_md setup_js \
	lint autofix check_types lint_md lint_links audit \
	test test_cov retest validate \
	typecheck_js test_js build_ui preview screenshots \
	changelog_new changelog_preview changelog_release \
	clean help
.DEFAULT_GOAL := help

VERBOSE ?=
ifndef VERBOSE
  RUFF_QUIET := --quiet
  PYTEST_QUIET := -q --tb=short --no-header
  PYRIGHT_QUIET := > /dev/null
endif

# Override to pin a lychee build, e.g. LYCHEE_URL=.../lychee-v0.18.0-...tar.gz
LYCHEE_URL ?= https://github.com/lycheeverse/lychee/releases/latest/download/lychee-x86_64-unknown-linux-gnu.tar.gz
LYCHEE_BIN ?= $(HOME)/.local/bin/lychee


# MARK: SETUP


setup_uv:  ## Install uv (if missing)
	if command -v uv > /dev/null 2>&1; then
		echo "uv already installed: $$(uv --version)"
	else
		curl --proto '=https' --tlsv1.2 -LsSf https://astral.sh/uv/install.sh | sh
		echo "NOTE: restart your shell or run 'source $$HOME/.local/bin/env'"
	fi

setup_dev: setup_uv  ## uv sync (dev + test groups)
	uv sync

setup_lychee:  ## Install lychee link checker (override LYCHEE_URL / LYCHEE_BIN)
	tmp=$$(mktemp -d)
	trap 'rm -rf "$$tmp"' EXIT
	trap 'exit 130' INT TERM  # dash skips the EXIT trap on a signal
	curl -sSfL $(LYCHEE_URL) | tar xz -C "$$tmp"
	mkdir -p $(dir $(LYCHEE_BIN))
	install -m 755 "$$tmp"/lychee-*/lychee $(LYCHEE_BIN)
	echo "lychee version: $$($(LYCHEE_BIN) --version)"

setup_md:  ## Install markdownlint-cli2 (matches the CI linter)
	npm install -gs markdownlint-cli2
	echo "markdownlint-cli2 version: $$(markdownlint-cli2 --version)"

setup: setup_dev setup_lychee setup_md  ## Full local dev setup


# MARK: QUALITY


lint:  ## ruff check (import sort, complexity C90<=10, security S, docstrings)
	echo "--- lint"
	uv run ruff check $(RUFF_QUIET) .

autofix:  ## ruff format + ruff check --fix
	uv run ruff format $(RUFF_QUIET) . && uv run ruff check --fix $(RUFF_QUIET) .

check_types:  ## pyright type check (src)
	echo "--- check_types"
	uv run pyright src $(PYRIGHT_QUIET)

lint_md:  ## markdownlint-cli2 on all markdown (config: .markdownlint.jsonc)
	echo "--- lint_md"
	markdownlint-cli2 "**/*.md" "!**/.venv/**" "!**/node_modules/**"

lint_links:  ## lychee broken-link checker (network; respects .gitignore)
	echo "--- lint_links"
	lychee --no-progress .

test:  ## pytest
	echo "--- test"
	uv run pytest $(PYTEST_QUIET)

test_cov:  ## pytest with coverage (fails under 90%)
	echo "--- test_cov"
	uv run pytest --cov=src/paperverse --cov-fail-under=90 $(PYTEST_QUIET)

retest:  ## rerun last failed tests only
	uv run pytest --lf -x

audit:  ## pip-audit dependency CVE scan (network; skips the local editable pkg)
	echo "--- audit"
	uv run pip-audit --skip-editable

validate:  ## CI gate: lint + check_types + lint_md + audit + test_cov
	set -e
	$(MAKE) -s lint
	$(MAKE) -s check_types
	$(MAKE) -s lint_md
	$(MAKE) -s audit
	$(MAKE) -s test_cov


# MARK: UI


# Local serve port (overridable) and the Vite base path. Pages builds at
# /paperverse/; preview overrides to / so http.server resolves assets at root.
PORT ?= 8143
UI_BASE ?= /paperverse/
# Both datasets are bundled (demo corpus + curated real feed); the UI's dataset
# toggle picks one at load. Overridable for local builds.
DATA_DIR_DEMO ?= data/demo
DATA_DIR_REAL ?= data/real
# README screenshot capture: the sibling polyfetch-scrape Patchright env + the
# search query used to select a paper (overridable).
POLYFETCH_DIR ?= $(abspath ../polyfetch-scrape)
CAPTURE_SEARCH ?= agent

setup_js:  ## Install ui/ npm devDependencies (npm ci)
	npm --prefix ui ci

typecheck_js:  ## tsc --noEmit in ui/
	npm --prefix ui run typecheck

test_js:  ## vitest run in ui/
	npm --prefix ui test

build_ui: setup_js  ## Generate demo+real data + build ui/ to ui/dist (UI_BASE, default /paperverse/)
	uv run paperverse --data-dir $(DATA_DIR_DEMO) --output ui/public/data/demo
	uv run paperverse --data-dir $(DATA_DIR_REAL) --output ui/public/data/real
	cp ui/node_modules/sql.js-fts5/dist/sql-wasm.wasm ui/public/sql-wasm.wasm
	npm --prefix ui run build -- --base=$(UI_BASE)

preview: UI_BASE := /
preview: build_ui  ## Node-free preview: build ui/ + serve ui/dist on http://localhost:$(PORT) (PORT default 8143)
	echo "Previewing ui/dist on http://localhost:$(PORT)/ (Ctrl-C to stop)"
	uv run python -m http.server $(PORT) --directory ui/dist

screenshots: UI_BASE := /
screenshots: build_ui  ## Recapture README screenshots (oblique 3D + selected paper); needs ../polyfetch-scrape
	set -e
	uv run python -m http.server $(PORT) --directory ui/dist &
	srv=$$!
	trap 'kill $$srv 2>/dev/null' EXIT
	until curl -sf http://localhost:$(PORT)/ > /dev/null 2>&1; do sleep 0.2; done
	uv run --directory $(POLYFETCH_DIR) --with pillow python $(CURDIR)/scripts/capture-readme.py \
		--url http://localhost:$(PORT) --search "$(CAPTURE_SEARCH)"


# MARK: CHANGELOG


changelog_new:  ## create + stage a new changelog fragment under changelog.d/
	uv run scriv create --add

changelog_preview:  ## preview the assembled release entry without consuming fragments
	uv run scriv print

changelog_release:  ## collect fragments into CHANGELOG.md (VERSION=X.Y.Z required); run by the bump workflow
	test -n "$(VERSION)" || (echo "VERSION required, e.g. make changelog_release VERSION=0.1.7"; exit 2)
	uv run scriv collect --version $(VERSION)


# MARK: CLEAN


clean:  ## remove caches
	rm -rf .pytest_cache .ruff_cache .pyright_cache .coverage htmlcov
	find . -name "__pycache__" -type d -exec rm -rf {} +
	find . -name "*.pyc" -delete


# MARK: HELP


help:  ## show available recipes grouped by section
	echo "Usage: make [recipe] [VERBOSE=1]"
	echo ""
	awk '/^# MARK:/ { \
		section = substr($$0, index($$0, ":")+2); \
		printf "\n\033[1m%s\033[0m\n", section \
	} \
	/^[a-zA-Z0-9_-]+:.*?##/ { \
		helpMessage = match($$0, /## (.*)/); \
		if (helpMessage) { \
			recipe = $$1; \
			sub(/:/, "", recipe); \
			printf "  \033[36m%-14s\033[0m %s\n", recipe, substr($$0, RSTART + 3, RLENGTH) \
		} \
	}' $(MAKEFILE_LIST)
