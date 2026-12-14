
### Fixed

- The weekly `sync-real-feed` workflow now commits through the GraphQL
  `createCommitOnBranch` mutation so GitHub signs the sync commit (the `main` ruleset
  requires signatures; the old unsigned `git commit` left sync PRs blocked), and loads the
  new data with `paperverse` before committing so a malformed record fails the run.
