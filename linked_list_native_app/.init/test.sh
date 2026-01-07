#!/usr/bin/env bash
set -euo pipefail

WORKSPACE_DEFAULT="/home/kavia/workspace/code-generation/linked-list-manager-11-20/linked_list_native_app"
WORKSPACE="${WORKSPACE:-${WORKSPACE_DEFAULT}}"
VENV_PY="$WORKSPACE/.venv/bin/python"
[ -x "$VENV_PY" ] || { echo "venv missing" >&2; exit 2; }
cd "$WORKSPACE"
# Create dedicated data dir and sqlite DB idempotently
mkdir -p "$WORKSPACE/.data"
DB_PATH="$WORKSPACE/.data/linked_list.db"
# Use the venv Python to create the sqlite DB
"$VENV_PY" - <<PY
import sqlite3, pathlib
p = pathlib.Path(r"$DB_PATH")
p.parent.mkdir(parents=True, exist_ok=True)
conn = sqlite3.connect(str(p))
conn.execute('CREATE TABLE IF NOT EXISTS nodes(id INTEGER PRIMARY KEY, value TEXT)')
conn.commit(); conn.close()
print('db_created', p)
PY
# Create a smoke test that imports the GUI module safely
mkdir -p "$WORKSPACE/tests"
cat > "$WORKSPACE/tests/test_smoke.py" <<'PY'
import importlib

def test_import_gui_module():
    mod = importlib.import_module('linked_list_app.gui')
    assert hasattr(mod, 'main')
PY
# Run pytest from the virtualenv
"$VENV_PY" -m pytest -q "$WORKSPACE/tests"
