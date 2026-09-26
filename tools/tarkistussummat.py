#!/usr/bin/env python3
"""Tulostaa jokaisen src/-skriptin Studio-polun ja tarkistussumman (FNV-1a 32).

Samat summat saa Studiosta ajamalla tools/tarkistussummat.luau (execute_luau, Edit).
Vertaamalla nähdään, mitkä skriptit eroavat repon ja Studion välillä.

Käyttö:  python3 tools/tarkistussummat.py [--src src] [--json]
"""
import argparse
import json
from pathlib import Path

JUURET = {"ReplicatedStorage": "ReplicatedStorage", "StarterPlayerScripts": "StarterPlayer.StarterPlayerScripts"}


def fnv(data: bytes) -> int:
    h = 2166136261
    for b in data:
        h ^= b
        h = ((h << 24) + h * 403) & 0xFFFFFFFF
    return h


def studiopolku(polku: Path, src: Path) -> str:
    osat = list(polku.relative_to(src).parts)
    nimi = osat.pop()
    for paate in (".server.luau", ".client.luau", ".luau"):
        if nimi.endswith(paate):
            nimi = nimi[: -len(paate)]
            break
    if nimi != "init":
        osat.append(nimi)
    osat[0] = JUURET.get(osat[0], osat[0])
    return ".".join(osat)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default="src")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()
    src = Path(a.src)
    tulos = dict(sorted((studiopolku(p, src), fnv(p.read_bytes())) for p in src.rglob("*.luau")))
    if a.json:
        print(json.dumps(tulos, indent=1, ensure_ascii=False))
    else:
        for k, v in tulos.items():
            print(f"{v:>10}  {k}")


if __name__ == "__main__":
    main()
