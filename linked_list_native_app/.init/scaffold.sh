#!/usr/bin/env bash
set -euo pipefail

WORKSPACE_DEFAULT="/home/kavia/workspace/code-generation/linked-list-manager-11-20/linked_list_native_app"
WORKSPACE="${WORKSPACE:-${WORKSPACE_DEFAULT}}"
mkdir -p "$WORKSPACE" && cd "$WORKSPACE"
[ -x "$WORKSPACE/.venv/bin/python" ] || { echo "venv missing; run env-001" >&2; exit 2; }

# Package layout
mkdir -p "$WORKSPACE/linked_list_app"
cat > "$WORKSPACE/linked_list_app/__init__.py" <<'PY'
"""Linked list manager package"""
PY
cat > "$WORKSPACE/linked_list_app/gui.py" <<'PY'
from PyQt6 import QtWidgets
import sys

# Define functions and avoid creating QApplication at import time
def main():
    app = QtWidgets.QApplication(sys.argv)
    w = QtWidgets.QWidget()
    w.setWindowTitle('Linked List Manager - Dev')
    w.resize(400,200)
    w.show()
    return app.exec()

if __name__ == '__main__':
    sys.exit(main())
PY

# Start wrapper that logs to workspace
cat > "$WORKSPACE/start.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="${WORKSPACE}"
LOG="$WORKSPACE/linked_app.log"
"${WORKSPACE}/.venv/bin/python" "${WORKSPACE}/linked_list_app/gui.py" >>"$LOG" 2>&1
SH
chmod +x "$WORKSPACE/start.sh"

# Minimal requirements file
cat > "$WORKSPACE/requirements.txt" <<'REQ'
# Minimal requirements; pin a compatible PyQt6 version for Ubuntu 24.04 if needed
PyQt6
REQ
