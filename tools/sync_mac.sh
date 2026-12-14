#!/bin/bash
# Copies the repo (without build outputs) to the Mac mini (~/Github/GMSodium) and optionally runs a script there.
# Usage: tools/sync_mac.sh [command to run in ~/Github/GMSodium, e.g. "bash tools/mac/sd_run_mac.sh"]
set -e
cd "$(dirname "$0")/../.."
tar cf - --exclude=out --exclude='*.dll' --exclude='*.so' --exclude=iOSSourceFromMac GMSodium | ssh macmini 'mkdir -p ~/Github && cd ~/Github && tar xf - 2>/dev/null'
[ -n "${1:-}" ] && ssh macmini "cd ~/Github/GMSodium && $1"
exit 0
