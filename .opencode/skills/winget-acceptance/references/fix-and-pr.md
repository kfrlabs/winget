# Correction cycle, Git and PR

## Cycle

1. Analyze code + existing tests; list uncovered features.
2. Define acceptance scenarios; implement missing tests.
3. Execute on lab; capture logs.
4. Classify failures: module defect / test defect / environment issue /
   untestable. Fix the module only if it is at fault.
5. Add a non-regression test per module fix; rerun affected tests, then
   the full feasible suite.
6. Run quality gates: `pdk validate`, `pdk test unit`, Pester,
   `REFERENCE.md` freshness, docs in English.
7. Write the final report (results, idempotence proofs, blocked items,
   risks).

Never mask failures or weaken assertions for green output.

## Git rules (GitHub only)

- Repo: `https://github.com/kfrlabs/winget`. Confirm with
  `git remote -v` before any operation.
- Never work on `main`. Create e.g. `test/acceptance-tests-improvements`.
- Use the personal GitHub identity configured for this repo
  (`github.com`: `kfr-Fran <franck.sallet@gmail.com>` semantics —
  check `git config user.name/email`, fix locally per-repo only).
- Never use the GitLab professional identity; never publish to the GitLab
  Puppet environment repo.
- Use `gh` when available. Never merge the PR yourself.

## PR body must contain

Title (explicit), problems found, fixes, new scenarios, Windows lab
results with logs, untested/blocked items + reasons, risks/limitations,
linked issues. All prose, code, comments, and commits in English.
