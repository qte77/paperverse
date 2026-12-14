
### Fixed

- The weekly `sync-real-feed` workflow now commits through the GraphQL
  `createCommitOnBranch` mutation instead of an unsigned `git commit` (the `main` ruleset
  requires signatures). GitHub's docs say such commits are signed "if supported"; no run has
  confirmed a Verified sync commit yet. The workflow also loads the
  new data with `paperverse` before committing so a malformed record fails the run.
