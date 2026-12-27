### Fixed

- `Makefile`: recipes run with `.SHELLFLAGS := -ec`. Under `.ONESHELL` make checked only a recipe's last command, so `make changelog_release` without `VERSION` still ran `scriv collect --version` with no value, and `setup_lychee` exited 0 after a failed download; now the first failing command stops the recipe, and `setup_lychee` removes its temp directory on any exit (qte77/qte77#262).
