### Changed

- The weekly `sync-real-feed` workflow no longer turns on auto-merge for its PR. A person approves the
  waiting checks and merges; that merge starts the Pages deployment, which a merge made with
  `GITHUB_TOKEN` does not (#187).
