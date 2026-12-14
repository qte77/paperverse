### Fixed

- The weekly `sync-real-feed` workflow now creates its commit and opens its PR with a GitHub
  App token when `SYNC_APP_CLIENT_ID` (variable) and `SYNC_APP_PRIVATE_KEY` (secret) are set,
  so the required CodeQL check runs and the PR can auto-merge. Without them it falls back to
  `GITHUB_TOKEN` and warns in the log and the run summary (#187). That the App's commit shows
  Verified is expected from GitHub's docs, not yet confirmed by a run.

### Security

- The sync is split into two jobs. `validate` fetches the feed and loads it with `uv` and
  `paperverse` under a read-only token and no secret; `commit` mints the write token and runs
  only git, jq and gh on the files `validate` uploaded before loading them. The commit job
  accepts only regular `.jsonl` files in `data/real/{arxiv,biorxiv,medrxiv}/`.

### Added

- The sync also pulls `triage/kb-papers/arxiv-kb.jsonl` from ai-agents-research into
  `data/real/arxiv/` (#187).
