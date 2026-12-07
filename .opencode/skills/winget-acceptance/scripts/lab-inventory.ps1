# Read-only lab baseline probe. No installs, uninstalls, upgrades,
# source/pin/setting changes, restarts, or secret output.
# Run as: ssh-lab.sh --script lab-inventory.ps1
$ErrorActionPreference = 'Continue'

function Section($name) { Write-Output "=== $name ===" }

Section 'whoami and host'
whoami
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, BuildNumber, OSArchitecture | Format-List | Out-String | Write-Output
$PSVersionTable | Out-String | Write-Output

Section 'puppet and openvox agent'
try { puppet --version } catch { Write-Output "puppet --version failed: $_" }
try { facter -p aio_agent_version } catch { Write-Output "aio_agent_version failed: $_" }
try { puppet config print server environment modulepath } catch { Write-Output "puppet config failed: $_" }

Section 'winget facts (user context)'
try { facter -p winget_path winget_version } catch { Write-Output "winget facts failed: $_" }
try { facter -p winget_pins } catch { Write-Output "winget_pins failed: $_" }
Write-Output 'winget_upgrades fact is opt-in; default run stays disabled (no source round-trip).'

Section 'winget cli (user context, no changes)'
$winget = (Get-ChildItem -Path 'C:\Program Files\WindowsApps\Microsoft.DesktopAppInstaller_*__8wekyb3d8bbwe\winget.exe' -ErrorAction SilentlyContinue | Select-Object -First 1).FullName
if ($winget) {
  Write-Output "winget.exe: $winget"
  & $winget --version; Write-Output "exit=$LASTEXITCODE"
  & $winget source export 2>&1 | Select-Object -First 40
} else {
  Write-Output 'winget.exe not found under WindowsApps.'
}

Section 'deployed winget module version'
try { puppet config print modulepath } catch { Write-Output "modulepath failed: $_" }

Section 'notes'
Write-Output 'SYSTEM execution, source/pin/settings snapshots, and test-package presence are captured by the scheduled-task SYSTEM probe before any mutation (see lab-safety.md).'
Write-Output 'End of read-only inventory. No changes were made.'
