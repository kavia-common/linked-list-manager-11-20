#!/usr/bin/env bash
set -euo pipefail
WORKSPACE_DEFAULT="/home/kavia/workspace/code-generation/linked-list-manager-11-20/linked_list_native_app"
WORKSPACE="${WORKSPACE:-${WORKSPACE_DEFAULT}}"
[ -x "${WORKSPACE}/start.sh" ] || { echo "start.sh missing; run scaffold-002" >&2; exit 2; }
export DISPLAY=:99
LOG="$WORKSPACE/linked_app.log"
nohup "${WORKSPACE}/start.sh" >>"$LOG" 2>&1 &
echo "STARTED:$! LOG:$LOG"
