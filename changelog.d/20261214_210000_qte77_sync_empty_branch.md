### Fixed

- The weekly `sync-real-feed` workflow deletes the branch it created when the commit
  mutation returns no commit, instead of leaving an empty branch, and names the branch
  after the run attempt as well, so a re-run does not fail on a branch an earlier attempt
  left behind (#187).
