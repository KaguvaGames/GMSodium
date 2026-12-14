#!/bin/bash
# Copies the repo (without build outputs) to the Windows PC (C:\gmx\sodium\GMSodium).
# Usage: tools/sync_win.sh [script under tools/windows to run there, e.g. sd_build.ps1 or sd_task.ps1]
set -e
cd "$(dirname "$0")/../.."
TAR="$(cygpath -u "${TMP:-/tmp}")/gmsodium_sync.tar"
tar cf "$TAR" --exclude=out --exclude='*.dylib' --exclude='*.so' --exclude=iOSSourceFromMac GMSodium
ssh windowspc 'if not exist C:\gmx\sodium mkdir C:\gmx\sodium' >/dev/null 2>&1
scp -q "$TAR" windowspc:C:/gmx/sodium/gmsodium.tar
ssh windowspc 'cd C:\gmx\sodium && tar xf gmsodium.tar' 2>/dev/null
[ -n "${1:-}" ] && ssh windowspc "powershell -NoProfile -ExecutionPolicy Bypass -File C:\gmx\sodium\GMSodium\tools\windows\$1" 2>/dev/null \
  | grep -v '^\*\*\*\*\|^Windows PowerShell\|^Start time\|^Username\|^RunAs\|^Configuration\|^Machine\|^Host Application\|^Process ID\|^PS\|^BuildVersion\|^CLRVersion\|^WSManStack\|^SerializationVersion\|^Transcript\|^End time'
exit 0
