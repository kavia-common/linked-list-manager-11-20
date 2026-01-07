#!/usr/bin/env bash
set -euo pipefail
WORKSPACE_DEFAULT="/home/kavia/workspace/code-generation/linked-list-manager-11-20/linked_list_native_app"
WORKSPACE="${WORKSPACE:-${WORKSPACE_DEFAULT}}"
VENV_PY="$WORKSPACE/.venv/bin/python"
[ -x "$VENV_PY" ] || { echo "ERROR: venv missing at $VENV_PY" >&2; exit 2; }
# Check Python version compatibility for PyQt6 (prebuilt wheels commonly support 3.8+)
PY_VER=$("$VENV_PY" -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")
case "$PY_VER" in
  3.[8-9]|3.1[0-2]) ;;
  *) echo "ERROR: Python $PY_VER may be incompatible with prebuilt PyQt6 wheels; consider using a compatible Python or pin PyQt6" >&2; exit 3;;
esac
# Upgrade packaging tools inside venv
"$VENV_PY" -m pip install --no-cache-dir --upgrade --disable-pip-version-check pip setuptools wheel || { echo "ERROR: failed to upgrade pip/setuptools/wheel" >&2; exit 6; }
# Install requirements (prefer requirements.txt), use --no-cache-dir
if [ -f "$WORKSPACE/requirements.txt" ]; then
  if ! "$VENV_PY" -m pip install --no-cache-dir -r "$WORKSPACE/requirements.txt"; then
    echo "ERROR: pip install from requirements.txt failed; inspect pip output above" >&2
    "$VENV_PY" -m pip --version || true
    exit 4
  fi
else
  if ! "$VENV_PY" -m pip install --no-cache-dir PyQt6; then
    echo "ERROR: pip install PyQt6 failed; check system GUI libs and Python compatibility" >&2
    "$VENV_PY" -m pip --version || true
    exit 5
  fi
fi
# Install pytest for testing
if ! "$VENV_PY" -m pip install --no-cache-dir pytest; then
  echo "ERROR: pip install pytest failed" >&2; exit 7
fi
# Verify PyQt6 import and print version
if ! "$VENV_PY" -c "import PyQt6, sys; print('PyQt6_ok', getattr(PyQt6, '__version__', 'unknown'))"; then
  echo "ERROR: PyQt6 import failed after installation" >&2; exit 8
fi
# Success
echo "Dependencies installed and PyQt6 import verified."
