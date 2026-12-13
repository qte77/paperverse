### Fixed

- The weekly `sync-real-feed` workflow now pushes and opens its PR with a GitHub App token
  when `SYNC_APP_CLIENT_ID` (variable) and `SYNC_APP_PRIVATE_KEY` (secret) are set, so the
  required CodeQL check runs and the PR can auto-merge. Without them it falls back to
  `GITHUB_TOKEN` and warns (#187).

### Added

- The sync also pulls `triage/kb-papers/arxiv-kb.jsonl` from ai-agents-research into
  `data/real/arxiv/` (#187).
