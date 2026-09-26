#!/usr/bin/env python3
"""Rakentaa src/-kansiosta Elokuva_tuonti.rbxmx-tiedoston, jonka voi tuoda Studioon (Insert from File).

Käyttö:  python3 tools/tiedostot_rbxmx.py [--src src] [--ulos Elokuva_tuonti.rbxmx]

Rakenne on sama kuin viennissä: Elokuva_tuonti/ReplicatedStorage/... ja StarterPlayerScripts/...
Tuonnin jälkeen Claude kopioi Source-kentät oikeisiin skripteihin ja poistaa kansion.
"""
import argparse
from pathlib import Path
from xml.sax.saxutils import escape

nro = 0


def ref():
    global nro
    nro += 1
    return f"RBX{nro:08X}"


def cdata(s):
    return "<![CDATA[" + s.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def skripti(polku: Path, nimi: str, lapset: str = "") -> str:
    luokka = "LocalScript" if ".client." in polku.name else "Script" if ".server." in polku.name else "ModuleScript"
    lahde = polku.read_text(encoding="utf-8")
    return (f'<Item class="{luokka}" referent="{ref()}"><Properties><string name="Name">{escape(nimi)}</string>'
            f'<ProtectedString name="Source">{cdata(lahde)}</ProtectedString></Properties>{lapset}</Item>')


def kansio(k: Path) -> str:
    init = next((p for p in k.iterdir() if p.name.startswith("init.") and p.suffix == ".luau"), None)
    lapset = "".join(kohde(p) for p in sorted(k.iterdir()) if p != init)
    if init:
        return skripti(init, k.name, lapset)
    return f'<Item class="Folder" referent="{ref()}"><Properties><string name="Name">{escape(k.name)}</string></Properties>{lapset}</Item>'


def kohde(p: Path) -> str:
    if p.is_dir():
        return kansio(p)
    if p.suffix == ".luau":
        nimi = p.name
        for paate in (".server.luau", ".client.luau", ".luau"):
            if nimi.endswith(paate):
                nimi = nimi[: -len(paate)]
                break
        return skripti(p, nimi)
    return ""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default="src")
    ap.add_argument("--ulos", default="Elokuva_tuonti.rbxmx")
    a = ap.parse_args()
    src = Path(a.src)
    sisalto = "".join(kohde(p) for p in sorted(src.iterdir()))
    xml = ('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
           'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">'
           f'<Item class="Folder" referent="{ref()}"><Properties><string name="Name">Elokuva_tuonti</string></Properties>'
           f'{sisalto}</Item></roblox>')
    Path(a.ulos).write_text(xml, encoding="utf-8")
    print(f"Kirjoitettu {a.ulos} ({len(xml)} merkkiä)")


if __name__ == "__main__":
    main()
