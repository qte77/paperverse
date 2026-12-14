# Contributing

`CONTRIBUTING.md` is the **source of truth for how to work in this project** — for
humans and agents alike. Principles, working rules, testing, and the git/PR
workflow all live here; other docs (e.g. [`AGENTS.md`](AGENTS.md)) point here
rather than restating them.

## Principles

- **KISS** — Simplest solution that works
- **DRY** — Single source of truth; reference, don't duplicate
- **AHA** — Avoid Hasty Abstractions; prefer duplication over the wrong abstraction
- **YAGNI** — Only implement what's requested; no speculative features
- **TDD** — Red-Green-Refactor; test behaviour, not implementation

## Working rules

- **Verify before you use** — only use libraries/APIs that exist (check the
  manifests, docs, or source); never invent or assume one.
- **Resolve ambiguity** — when requirements or context are unclear, ask or
  research; don't guess.
- **Reuse before adding** — prefer existing patterns, utilities, and brand tokens;
  match complexity to the task.
- **Validate before done** — run `make validate` (and `make test_js` for `ui/`) and
  report the result; never claim completion on a red gate.

## Commands

Every dev task is a `Makefile` recipe — run `make help` for the full grouped list
(setup, quality/test gates, UI, changelog). `make setup` gets a fresh checkout
ready. Other docs point here rather than restating the recipes.

## Testing

`make validate` is the full gate and `make test_js` covers `ui/` — `make help`
lists the rest. The rules:

- Write tests **first** (Red → Green → Refactor).
- **Only clear, value-adding tests.** Cover real behaviour and **edge cases** —
  boundaries, empty/zero, malformed input, ordering, determinism, error paths.
- **Never write trivial tests** — asserting a constant, that a constructor ran,
  getters/setters, or anything that just restates the implementation. If a test
  can't fail for a real reason, delete it.
- Tests assert observable behaviour (inputs → outputs/side-effects), not internals.
- Browser/GPU glue a unit test can't meaningfully exercise is verified by type
  checks and a build smoke — not by mock-only tests.
- pytest for logic, Hypothesis for properties, inline-snapshot for structure. No
  BDD, no Gherkin, no feature files.

## Running the UI locally

`make preview` builds `ui/` with a root base path and serves `ui/dist` the way
GitHub Pages does — assets resolve at the server root, matching the deployed site.
For hot-reload against source (not the production bundle), use
`npm --prefix ui run dev`.

## Commits

Conventional commits: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`.
Commit by topic — one logical change per commit. Commits must be signed: `main` requires signed commits.

## Branches & PRs

- Branch off `main`; never commit directly to `main`.
- Open a PR; keep its commits topic-scoped.
- **Merge only when every CI check is green**: squash-merge and delete the branch. `main` requires
  signed commits, so merging unsigned CLI commits is the owner's call.
- Never `paths-ignore` a required check — CodeQL and CodeFactor run on every PR, so
  a skipped required check blocks the merge, and no bypass gets past it.
- If a stale `GH_TOKEN`/`GITHUB_TOKEN` in your environment shadows your `gh auth` credentials, fix
  the environment (remove the stale variable) rather than working around it per command.

## Releasing

SemVer; the version lives only in `pyproject.toml` `[project].version`. `CHANGELOG.md` is
assembled by [scriv](https://scriv.readthedocs.io) from per-PR fragments.

- **Every non-trivial PR adds a changelog fragment.** `make changelog_new` creates one under
  `changelog.d/`; fill in the category (`Added` / `Changed` / `Fixed` / …) and a bullet ending
  with the issue/PR ref. `make changelog_preview` shows the assembled entry.
- **Cutting a release** (maintainer):
  1. Run **bump-my-version** (`patch` / `minor` / `major`) from the Actions tab. It bumps
     `pyproject.toml` + the README badge + `src/paperverse/__init__.py`, **syncs `uv.lock`**,
     collects the fragments into `CHANGELOG.md`, and opens a `chore(release): bump …` PR.
  2. **Run the PR's checks.** It's bot-authored, so its Actions checks idle at `action_required`
     until a real-user event — push any commit to the bump branch, or close + reopen the PR.
     (The `runs/<id>/approve` API is fork-only, so it won't help here.)
  3. Merge on green: squash-merge and delete the branch. **tag-release** then
     fires on `main` and tags the merge commit `vX.Y.Z` (always reachable from `main` — no tag drift).
  4. Optionally run **publish-release** for a GitHub Release with notes from the `CHANGELOG.md`
     block. The default flow is tag-only.

## Decisions

Record architectural decisions as ADRs under
[`docs/decisions/`](docs/decisions/) (MADR format) for any non-obvious or
hard-to-reverse choice.
