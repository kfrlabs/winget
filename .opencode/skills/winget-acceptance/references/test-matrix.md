# Test matrix (adapt to the actually implemented features)

Every scenario: catalog compiles → `puppet apply` converges →
end state matches → second apply is a no-op
(`--detailed-exitcodes` exit 0) → invalid input fails cleanly where
applicable → SYSTEM behavior checked → noop checked where relevant.

## Provider `package/winget`

- Detect installed package; absent package reports absent.
- Install absent package (machine scope: `scope => 'machine'` or
  structured `source/scope/architecture/location/override/installer_type/
  locale` + raw `install_options`/`uninstall_options`).
- Report installed version; pin an exact version; upgrade to a newer
  version; `ensure => present|installed|absent|latest` semantics.
- `--allow-downgrade` marker: only plain `x.y.z` older pins uninstall
  then install; suffixed versions never uninstall; without the marker
  fall back to `install --version` with notice.
- Unavailable package ID / version: clean failure, no partial state.
- WinGet absent: fail closed with a clear message (no phantom reinstalls).
- `winget list` failure mid-run: resource fails instead of reinstalling.
- Idempotence after first convergence; `mark => hold/none` pin mapping.

## Classes and defines

- `winget`: bootstrap + ordering `Class['winget'] -> Package <| |>`;
  first-run bootstrap + package in one catalog converges.
- `winget::packages` (+ Hiera `winget::packages` /
  `winget::packages::entries`): shorthand + full hash, structured flags,
  per-package and class schedules, `hold`, `reboot_resource` wiring,
  duplicate-declaration skip.
- `winget::upgrade`: `exclude`/`only`/`respect_pins`, schedules,
  `reboot_resource`, server-side fallback warning behavior;
  scope to test IDs only on lab.
- `winget::source` / `winget::sources`: add/modify/remove, drift
  convergence in one run, `reset_defaults` guard (backup first),
  `Sensitive` header never in logs.
- `winget::pin`: plain/blocking (`blocking => true`)/gating
  (`version => '1.2.*'`), drift remove+re-add in one run, `ensure absent`.
- `winget::settings`: `config` + `experimental_features` merge,
  wholesale-file semantics (declare every key), SYSTEM profile path.
- `winget::configure`: idempotence via `winget configure test`
  (winget >= 1.6), `https://`/absolute-path guard, timeout.

## Facts, functions, tasks

- Facts `winget_path`, `winget_version`, `winget_upgrades`
  (opt-in `WINGET_UPGRADES_ENABLED=true`), `winget_pins`: shapes as SYSTEM.
- Function `winget::upgrades`: live enumeration under `puppet apply`,
  `undef` + fact fallback server-side, `[]` authoritative when no rows.
- Tasks `winget::list_upgrades` (read-only, JSON `upgrades` key) and
  `winget::upgrade_now` (`ids`/`exclude`/`include_pinned`, per-package
  `failed`, `reboot_required`), invalid input fails closed before winget.

## Transverse

Record per scenario: PASS / FAIL (module|test|env) / BLOCKED + evidence
and logs. Keep proofs and make reruns selective by scenario ID.
