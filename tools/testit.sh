#!/usr/bin/env bash
# Ajaa Elokuvan logiikkatestit luau-tulkilla (ilman Robloxia). Aja tarkista_syntaksi.sh ensin (lataa luaun).
set -euo pipefail
cd "$(dirname "$0")/.."
BIN="${LUAU_BIN:-$HOME/.cache/luau}"
TMP="$(mktemp -d)"
python3 - "$TMP/testit.luau" <<'PY'
import sys
t = open("tools/testit.luau", encoding="utf-8").read()
t = t.replace("--MAT--", open("tools/roblox_mat.luau", encoding="utf-8").read(), 1)
for n in ["init", "Kirjasto", "Ruutu", "Kamera", "Keho", "Ilmaisu", "Efektit", "Aani", "Lavaste", "Tyokalut"]:
    k = open(f"src/ReplicatedStorage/Elokuva/{n}.luau", encoding="utf-8").read()
    t = t.replace(f"--{n}--", k, 1)
import glob, os
kohtaukset = []
for f in sorted(glob.glob("src/ReplicatedStorage/Kohtaukset/*.luau")):
    nimi = os.path.basename(f)[:-5]
    kohtaukset.append(f"\t[\"{nimi}\"] = function()\n" + open(f, encoding="utf-8").read() + "\n\tend,")
t = t.replace("--KOHTAUKSET--", "\n".join(kohtaukset), 1)
open(sys.argv[1], "w", encoding="utf-8").write(t)
PY
"$BIN/luau" "$TMP/testit.luau"
