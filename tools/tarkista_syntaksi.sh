#!/usr/bin/env bash
# Tarkistaa kaikkien src/-skriptien Luau-syntaksin (ei aja koodia eikä tunne Robloxin API:a).
# Lataa luau-compile-työkalun GitHubista ensimmäisellä kerralla.
set -euo pipefail
cd "$(dirname "$0")/.."

BIN="${LUAU_BIN:-$HOME/.cache/luau}"
if [ ! -x "$BIN/luau-compile" ]; then
	mkdir -p "$BIN"
	curl -sSL -o "$BIN/luau.zip" https://github.com/luau-lang/luau/releases/latest/download/luau-ubuntu.zip
	unzip -o -q "$BIN/luau.zip" -d "$BIN"
fi

virheet=0
while IFS= read -r -d '' f; do
	if ! "$BIN/luau-compile" --null "$f" >/dev/null 2>"$BIN/virhe.txt"; then
		echo "VIRHE: $f"
		cat "$BIN/virhe.txt"
		virheet=$((virheet + 1))
	fi
done < <(find src -name '*.luau' -print0)

if [ "$virheet" -eq 0 ]; then
	echo "Syntaksi OK ($(find src -name '*.luau' | wc -l) tiedostoa)"
else
	echo "$virheet tiedostossa syntaksivirhe"
	exit 1
fi
