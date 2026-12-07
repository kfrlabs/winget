# Lab safety (mandatory)

The lab host may carry business software and configs used by others.

## Forbidden

- Never uninstall, upgrade, or modify business software already present.
- Never run `winget upgrade --all` (scope every upgrade to explicit test IDs).
- Never downgrade without explicit authorization.
- Never restart the server automatically.
- Never modify existing WinGet sources without backup + restore.
- Never modify the GitLab Puppet environment repo or its permanent config.
- Never expose secrets in logs.

## Required before any mutation

1. Full baseline inventory with `scripts/lab-inventory.ps1`: installed
   programs of interest, `winget list` snapshot (best effort),
   `winget source export`, `winget pin list`, `settings.json` content,
   deployed module version. Save output with the run logs.
2. Explicit isolated test packages (must be absent at baseline unless the
   run reinstalls the exact same state). Uninstall a test package only if
   this run installed it and it was absent at baseline.
3. Snapshot restorable state for everything the run may touch:
   sources (`winget source export` file), pins (`winget pin list`),
   `settings.json` copy, package presence. Each mutation step names its
   restore step.
4. No `winget source reset`, no settings wholesale change, no pin change
   on business IDs. Prefer throwaway names/IDs you own; for built-in
   sources follow the CI pattern (remove/add/drift/restore the original
   explicit state) only after backup.

## If it cannot be tested safely

Mark the scenario BLOCKED with the reason (risk, missing backup, platform
block such as `winget configure` `0x80004002`) and propose an isolated
alternative (different package, noop/dry-run, CI Windows runner note).
Never bypass a protection to force a green result.
