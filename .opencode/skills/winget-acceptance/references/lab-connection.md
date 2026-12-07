# Lab connection (read-only checks first)

Target: `adminlocalecritel@172.18.122.203`. OpenVox agent is installed.
The host belongs to an existing Puppet environment staged from GitLab
`clients/software-activities-and-images-management-limited/puppet.git`.

## Preconditions

- Verify SSH connectivity and that `ssh` exists. Never ask for passwords
  or private keys in chat; use the existing SSH setup.
- Identify: Windows Server version (`Win32_OperatingSystem`), PowerShell
  version (`$PSVersionTable`), OpenVox/Puppet agent version
  (`puppet --version`, `facter -p aio_agent_version`), agent config
  (`puppet config print server environment modulepath`),
  active environment, effectively deployed `winget` module version.
- Identify WinGet: resolved path (`facter -p winget_path`), version
  (`facter -p winget_version`), `winget --version` as the SSH user AND as
  SYSTEM (one-shot scheduled task — the agent runs as SYSTEM and a
  per-user Store install is not enough; exit `0xC0000135` means the
  machine-wide VC++ redist / App Runtime is missing).
- Understand temporary dev-module deployment: stage the checkout into a
  temp dir on the lab host and apply with
  `puppet apply --modulepath <staging-dir>`, or overlay one environment
  and revert it. Never modify the GitLab env repo or its permanent config.

## Rules

- Centralize connection in `scripts/ssh-lab.sh` (single host/user config).
- Never print secrets or credentials; keep them out of logs and reports.
- SYSTEM checks go through a one-shot scheduled task (same pattern as the
  CI `acceptance` job), never by changing the agent service account.
