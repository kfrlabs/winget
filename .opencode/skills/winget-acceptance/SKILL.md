---
name: Winget Acceptance Testing
description: Run real acceptance and integration tests for the kfrlabs/winget Puppet module on the Windows lab server via SSH and the OpenVox/Puppet agent, then fix defects and open a GitHub PR. Use this skill whenever the user mentions winget acceptance tests, lab Windows server testing, OpenVox agent testing, winget provider idempotence, SYSTEM-context testing, or acceptance-test improvements for this module, even if they do not explicitly ask for a skill.
---

# Winget Acceptance Testing

Real acceptance tests for the `winget` Puppet module on the Windows lab host.
Unit tests (`pdk test unit`) and catalog compilation are never sufficient proof.

## Golden rules

1. No destructive action before Phase 1 (repo inventory) and Phase 2
   (read-only lab inventory + protections) are complete and recorded.
2. Lab host may carry business software. Never uninstall, upgrade, or modify
   anything you did not install yourself for the test. Never run
   `winget upgrade --all`. Never mass-modify sources.
3. Never touch the GitLab Puppet environment repo or its permanent config.
   Temporary dev-module deployment only, fully reverted afterwards.
4. Never work on `main`. Never auto-merge the PR. GitHub repo
   `kfrlabs/winget` only. Verify `git remote -v` before any Git operation.
5. Never claim a test passed when it was skipped, blocked, or faked.
   Distinguish: module defect / test defect / environment issue / untestable.

## Workflow

### Phase 0 — Locate the repo and read the references

1. Work in the current checkout (the `winget` module root). Confirm it with
   `git remote -v` (must show `github.com/kfrlabs/winget`).
2. Read `references/module-inventory.md` first, then inventory the repo:
   `README.md`, `REFERENCE.md`, `CHANGELOG.md`, `metadata.json`,
   `manifests/`, `lib/`, `types/`, `tasks/`, `facts`, `functions`,
   `spec/`. Record every resource, class, provider feature, fact,
   function, and Bolt task plus what `spec/` actually covers.
3. Read `references/test-matrix.md` to build the coverage matrix
   (covered / missing / risky). Do not assume existing tests are exhaustive.

### Phase 1 — Read-only lab probe

Read `references/lab-safety.md` and `references/lab-connection.md` before
any SSH contact.

1. Verify SSH (`adminlocalecritel@172.18.122.202`) and capture: Windows
   Server version, PowerShell version, OpenVox/Puppet agent version and
   config, WinGet version, `winget --version` as SYSTEM (scheduled task),
   active Puppet environment, deployed `winget` module version.
2. Use only `scripts/lab-inventory.ps1` (read-only) via
   `scripts/ssh-lab.sh`. It never installs, uninstalls, upgrades, or
   changes sources, pins, or settings.
3. Save the inventory output as the run baseline (see
   `references/lab-safety.md`). Stop if SYSTEM cannot execute winget:
   record as environment blocker, do not work around it with risky fixes.

### Phase 2 — Define protection and staging plan

1. Choose isolated test packages (e.g. the CI probe `7zip.7zip` only if
   absent at baseline; otherwise pick another throwaway package).
   Rule: uninstall a test package only if you installed it and it was
   absent at baseline.
2. Snapshot restorable state: `winget source export`, `winget pin list`,
   `settings.json` content, test-package presence. Every mutation needs
   a documented restore step.
3. Plan temporary deployment of the dev module without touching the
   GitLab environment permanently (staging dir + `--modulepath`, or
   environment overlay reverted at the end). Never commit to the GitLab repo.
4. If a scenario cannot be tested safely, mark it BLOCKED with reason and
   propose an isolated alternative. Never bypass a protection to get green.

### Phase 3 — Build or update the automated suite

Read `references/test-matrix.md` for the full scenario list
(provider `package/winget` ensures, `winget`, `winget::packages`,
`winget::upgrade`, `winget::source(s)`, `winget::pin`, `winget::settings`,
`winget::configure`, facts, functions, Bolt tasks; plus transverse
compile/apply/state/idempotence/noop/SYSTEM checks).

1. Keep lab tests separate from unit tests. Reuse project tooling only:
   OpenVox/PDK, RSpec, Ruby, PowerShell, SSH. No Puppet Core proprietary
   dependency.
2. Every scenario asserts: catalog compiles, apply converges, end state
   matches, second apply is a no-op (exit 0 with `--detailed-exitcodes`),
   invalid input fails cleanly where applicable.
3. Centralize lab connection in `scripts/ssh-lab.sh`. Make reruns
   selective (by tag/ID), clean temp files, and keep logs and proofs.
4. Mirror the CI SYSTEM pattern: `puppet apply` as SYSTEM through a
   one-shot scheduled task (see `.github/workflows/ci.yml` acceptance job).

### Phase 4 — Execute safely and fix iteratively

1. Run in this order: facts read-only → bootstrap → package install/version
   pin/upgrade/uninstall on isolated packages → pins → sources (with
   backup/restore) → settings (with backup/restore) → upgrade class scoped
   to test IDs only → Bolt tasks read-only first.
2. On failure: capture logs, classify (module / test / environment /
   untestable), fix the module if it is at fault, add a non-regression
   test for every module fix, rerun affected tests, then the full suite.
3. Never mask a failure, delete a scenario, or weaken an assertion.
4. Verify `pdk validate`, `pdk test unit`, Pester suites, and
   `REFERENCE.md` freshness after fixes. See `references/fix-and-pr.md`.

### Phase 5 — Compatibility and reporting

1. Do not degrade Puppet 8 / OpenVox 8 / announced Windows Server support.
   Prepare (but do not claim) OpenVox 9 / Puppet 9 evaluation; see
   `references/compat.md`.
2. Produce a report: inventory, coverage matrix, tests run with results and
   logs, defects fixed with non-regression proof, idempotence evidence,
   skipped/blocked tests with reasons, remaining risks.
3. Open a dedicated branch (e.g. `test/acceptance-tests-improvements`)
   and a GitHub PR with `gh`. Title, problems, fixes, new scenarios,
   Windows results, untested items, risks, linked issues. Never push to
   the GitLab env repo. Never merge the PR yourself.

## Bundled resources

- `references/module-inventory.md` — what to inventory and how.
- `references/lab-connection.md` — SSH, agent, WinGet, SYSTEM checks.
- `references/lab-safety.md` — inventories, backups, forbidden ops.
- `references/test-matrix.md` — full scenario matrix.
- `references/compat.md` — Puppet 8 / OpenVox 8 / 9 rules.
- `references/fix-and-pr.md` — correction cycle, Git identity, PR body.
- `scripts/ssh-lab.sh` — centralized SSH entry point (no secrets in logs).
- `scripts/lab-inventory.ps1` — read-only lab baseline probe.
