#!/usr/bin/env bash
# Tarkistaa Kirjaston ristiviittaukset (eleiden poosit, kombot, ilmeiden FACS-nimet) luau-tulkilla. Aja tarkista_syntaksi.sh ensin (lataa luaun).
set -euo pipefail
cd "$(dirname "$0")/.."
BIN="${LUAU_BIN:-$HOME/.cache/luau}"
TMP="$(mktemp -d)"
python3 - "$TMP/testi.luau" <<'PY'
import sys
t = open("tools/tarkista_kirjasto.luau", encoding="utf-8").read()
k = open("src/ReplicatedStorage/Elokuva/Kirjasto.luau", encoding="utf-8").read()
open(sys.argv[1], "w", encoding="utf-8").write(t.replace("--KIRJASTO--", k))
PY
"$BIN/luau" "$TMP/testi.luau"
