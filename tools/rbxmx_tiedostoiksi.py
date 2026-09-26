#!/usr/bin/env python3
"""Pilkkoo Studiosta tallennetun Elokuva_vienti.rbxmx-tiedoston src/-kansioon (Rojo-rakenne).

Käyttö:  python3 tools/rbxmx_tiedostoiksi.py Elokuva_vienti.rbxmx [--src src]

Studiossa vientikansio on ServerStorage > Elokuva_vienti, jonka sisällä on kansiot
ReplicatedStorage (Elokuva, Kohtaukset) ja StarterPlayerScripts (Ohjaaja).
src/ tyhjennetään ja kirjoitetaan uudelleen, jotta Studiosta poistetut skriptit
poistuvat myös reposta (git diff näyttää muutokset).
"""
import argparse
import shutil
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

LAJIT = {"ModuleScript": "", "Script": ".server", "LocalScript": ".client"}


def ominaisuus(item, tag, nimi):
    props = item.find("Properties")
    if props is None:
        return None
    for p in props.findall(tag):
        if p.get("name") == nimi:
            return p.text or ""
    return None


def kirjoita(item, kansio: Path, tilasto, varoitukset):
    luokka = item.get("class")
    nimi = ominaisuus(item, "string", "Name")
    lapset = item.findall("Item")
    attr = ominaisuus(item, "BinaryString", "AttributesSerialize")
    if attr and attr.strip():
        varoitukset.append(f"{kansio / nimi}: attribuutteja ei viety (vain lähdekoodi viedään)")

    if luokka in LAJIT:
        lahde = ominaisuus(item, "ProtectedString", "Source") or ""
        paate = LAJIT[luokka]
        if lapset:
            (kansio / nimi).mkdir(parents=True, exist_ok=True)
            polku = kansio / nimi / f"init{paate}.luau"
        else:
            polku = kansio / f"{nimi}{paate}.luau"
        with open(polku, "w", encoding="utf-8", newline="") as f:
            f.write(lahde)
        tilasto.append((polku, len(lahde)))
        for lapsi in lapset:
            kirjoita(lapsi, kansio / nimi, tilasto, varoitukset)
    elif luokka == "Folder":
        (kansio / nimi).mkdir(parents=True, exist_ok=True)
        for lapsi in lapset:
            kirjoita(lapsi, kansio / nimi, tilasto, varoitukset)
    else:
        varoitukset.append(f"{kansio / nimi}: luokkaa {luokka} ei tueta, ohitettiin")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rbxmx")
    ap.add_argument("--src", default="src")
    a = ap.parse_args()

    juuri = ET.parse(a.rbxmx).getroot()
    vienti = None
    for item in juuri.iter("Item"):
        if item.get("class") == "Folder" and ominaisuus(item, "string", "Name") == "Elokuva_vienti":
            vienti = item
            break
    if vienti is None:
        sys.exit("Elokuva_vienti-kansiota ei löytynyt tiedostosta")

    src = Path(a.src)
    if src.exists():
        shutil.rmtree(src)
    src.mkdir(parents=True)

    tilasto, varoitukset = [], []
    for lapsi in vienti.findall("Item"):
        kirjoita(lapsi, src, tilasto, varoitukset)

    for polku, n in tilasto:
        print(f"{n:>7}  {polku}")
    print(f"Yhteensä {len(tilasto)} skriptiä, {sum(n for _, n in tilasto)} merkkiä")
    for v in varoitukset:
        print("VAROITUS:", v)


if __name__ == "__main__":
    main()
