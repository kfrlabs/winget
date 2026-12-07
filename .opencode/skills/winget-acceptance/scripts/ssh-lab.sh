#!/bin/sh
# Centralized SSH entry point for the winget lab host.
# Usage: ./ssh-lab.sh -- <remote command...>
#        ./ssh-lab.sh --script ../scripts/lab-inventory.ps1
# Host/user can be overridden with WINGET_LAB_SSH_* env vars.
# Never pass secrets on the command line; they would land in logs.
set -eu
HOST="${WINGET_LAB_SSH_HOST:-172.18.122.203}"
USER="${WINGET_LAB_SSH_USER:-adminlocalecritel}"
SSH_OPTS="${WINGET_LAB_SSH_OPTS:- -o BatchMode=yes -o ConnectTimeout=15}"

if [ "${1:-}" = "--script" ]; then
  shift
  # shellcheck disable=SC2086
  exec ssh $SSH_OPTS "$USER@$HOST" "powershell -NoProfile -ExecutionPolicy Bypass -File -" < "$1"
fi
if [ "${1:-}" = "--" ]; then
  shift
fi
# shellcheck disable=SC2086
exec ssh $SSH_OPTS "$USER@$HOST" "$@"
