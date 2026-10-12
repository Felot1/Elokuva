#!/usr/bin/env python3
"""Mittaa voiceover-äänestä puheen alut ja loput energiasta (ei pelkistä tauoista).

Käyttö:
  python3 tools/aanen_sanat.py ääni.mp3                       # segmentit taulukkona
  python3 tools/aanen_sanat.py ääni.mp3 "Rivi 1|Rivi 2|..."   # jakaa repliikit segmenteille
  python3 tools/aanen_sanat.py ääni.mp3 "..." --audacity ulos.txt   # Audacity-labelit (T.tuoMerkit)
  python3 tools/aanen_sanat.py ääni.mp3 --json                # koneluettava tuloste

Menetelmä (sama kuin Kotiintulo-videon korjauksessa, parannuslista #30/#46):
  ffmpeg -> 16 kHz mono wav, 10 ms RMS, kynnys = huippu - 32 dB, alle 120 ms aukot yhdistetään,
  alle 60 ms pätkät pudotetaan. Nollanylitystiheys merkitsee kuiskauksen/huohotuksen (ei sanaa).

Repliikit erotetaan pystyviivalla. Jos segmenttejä on enemmän kuin repliikkejä, segmentit
ryhmitellään repliikeille sanamäärän suhteessa (pisin aukko erottaa repliikit). Tarkista tulos kuulemalla:
tuloste näyttää jokaisen repliikin alun ja lopun.
"""
import argparse
import json
import math
import re
import subprocess
import sys

import numpy as np

SR = 16000
KEHYS = 0.010
KYNNYS_DB = -32.0
YHDISTA_AUKKO = 0.12
MIN_PITUUS = 0.06


def lataa(polku):
    ps = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", polku, "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"],
        capture_output=True,
    )
    if ps.returncode != 0:
        sys.exit("ffmpeg epäonnistui: " + ps.stderr.decode(errors="replace"))
    return np.frombuffer(ps.stdout, dtype=np.int16).astype(np.float32) / 32768.0


def segmentit(x):
    n = int(SR * KEHYS)
    kehykset = len(x) // n
    if kehykset == 0:
        return [], 0.0
    y = x[: kehykset * n].reshape(kehykset, n)
    rms = np.sqrt((y ** 2).mean(axis=1) + 1e-12)
    huippu = rms.max()
    raja = huippu * 10 ** (KYNNYS_DB / 20)
    ylos = rms > raja
    # nollanylitystiheys (1/s): suhu/huohotus on korkea
    zcr = (np.abs(np.diff(np.sign(y), axis=1)) > 0).sum(axis=1) / (n / SR) / 2
    jaksot = []
    alku = None
    for i, a in enumerate(ylos):
        if a and alku is None:
            alku = i
        if not a and alku is not None:
            jaksot.append([alku, i])
            alku = None
    if alku is not None:
        jaksot.append([alku, kehykset])
    # yhdistä lyhyet aukot
    yhd = []
    for j in jaksot:
        if yhd and (j[0] - yhd[-1][1]) * KEHYS < YHDISTA_AUKKO:
            yhd[-1][1] = j[1]
        else:
            yhd.append(j)
    ulos = []
    for a, b in yhd:
        if (b - a) * KEHYS < MIN_PITUUS:
            continue
        ulos.append({
            "alku": round(a * KEHYS, 2),
            "loppu": round(b * KEHYS, 2),
            "taso_db": round(20 * math.log10(rms[a:b].max() / huippu + 1e-9), 1),
            "zcr": int(zcr[a:b].mean()),
        })
    return ulos, len(x) / SR


def jaa_repliikeille(segm, repliikit):
    """Jakaa segmentit repliikeille: valitsee k-1 suurinta aukkoa rajoiksi, kun segmentit ovat > repliikit."""
    k = len(repliikit)
    if len(segm) == k:
        return [[s] for s in segm]
    if len(segm) < k:
        return None
    aukot = sorted(
        ((segm[i + 1]["alku"] - segm[i]["loppu"], i) for i in range(len(segm) - 1)), reverse=True
    )
    rajat = sorted(i for _, i in aukot[: k - 1])
    ryhmat, a = [], 0
    for r in rajat:
        ryhmat.append(segm[a : r + 1])
        a = r + 1
    ryhmat.append(segm[a:])
    return ryhmat


def nimeksi(teksti, kaytetyt):
    sanat = "".join(c if c.isalnum() else " " for c in teksti).split()
    nimi = "_".join(sanat[:3]) or "Rivi"
    if nimi[0].isdigit():
        nimi = "R_" + nimi
    kanta, n = nimi, 1
    while nimi in kaytetyt:
        n += 1
        nimi = f"{kanta}_{n}"
    kaytetyt.add(nimi)
    return nimi


def tulkitse_repliikit(teksti):
    """Vain ISOLLA kirjoitettu NIMI: tulkitaan puhujaksi, muu teksti pysyy ennallaan."""
    tulos = []
    for rivi in teksti.split("|"):
        rivi = rivi.strip()
        if not rivi:
            continue
        osat = re.fullmatch(r"([A-ZÅÄÖ][A-ZÅÄÖ0-9_ -]*):\s*(.+)", rivi)
        if osat:
            puhuja, rivi = osat.group(1).strip().title(), osat.group(2).strip()
        else:
            puhuja = None
        tulos.append({"puhuja": puhuja, "teksti": rivi})
    return tulos


def srt_aika(sekuntia):
    millit = round(sekuntia * 1000)
    tunnit, millit = divmod(millit, 3600000)
    minuutit, millit = divmod(millit, 60000)
    sekunnit, millit = divmod(millit, 1000)
    return f"{tunnit:02d}:{minuutit:02d}:{sekunnit:02d},{millit:03d}"


def tekstityslohkot(rivit):
    """Enintään 3 sanaa kerrallaan; blokit jakautuvat tasaisesti kunkin repliikin ajalle."""
    for rivi in rivit:
        sanat = rivi["teksti"].split()
        if not sanat or rivi["loppu"] <= rivi["alku"]:
            continue
        maara = math.ceil(len(sanat) / 3)
        perus, ylijaama = divmod(len(sanat), maara)
        alkuindeksi = 0
        for i in range(maara):
            pituus = perus + (i < ylijaama)
            loppuindeksi = alkuindeksi + pituus
            alku = rivi["alku"] + (rivi["loppu"] - rivi["alku"]) * alkuindeksi / len(sanat)
            loppu = rivi["alku"] + (rivi["loppu"] - rivi["alku"]) * loppuindeksi / len(sanat)
            yield alku, loppu, " ".join(sanat[alkuindeksi:loppuindeksi])
            alkuindeksi = loppuindeksi


def kirjoita_srt(polku, rivit):
    with open(polku, "w", encoding="utf-8") as tiedosto:
        for i, (alku, loppu, teksti) in enumerate(tekstityslohkot(rivit), 1):
            tiedosto.write(f"{i}\n{srt_aika(alku)} --> {srt_aika(loppu)}\n{teksti}\n\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("aani")
    ap.add_argument("repliikit", nargs="?", help='repliikit pystyviivalla erotettuna: "Yksi|Kaksi"')
    ap.add_argument("--audacity", metavar="TIEDOSTO", help="kirjoita labelit (alku TAB loppu TAB teksti)")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--srt", metavar="TIEDOSTO", help="kirjoita 2–3 sanan SRT-tekstitykset")
    a = ap.parse_args()

    if a.srt and not a.repliikit:
        ap.error("--srt vaatii repliikit")
    segm, kesto = segmentit(lataa(a.aani))
    if not a.repliikit:
        if a.json:
            print(json.dumps({"kesto": round(kesto, 2), "segmentit": segm}, ensure_ascii=False))
            return
        print(f"Kesto {kesto:.2f} s, {len(segm)} segmenttiä (kynnys {KYNNYS_DB:.0f} dB huipusta)")
        for i, s in enumerate(segm, 1):
            huom = "  (kuiskaus/huohotus?)" if s["zcr"] > 3500 else ""
            print(f"  {i:2d}  {s['alku']:6.2f} – {s['loppu']:6.2f}  {s['taso_db']:6.1f} dB{huom}")
        return

    repliikit = tulkitse_repliikit(a.repliikit)
    ryhmat = jaa_repliikeille(segm, repliikit)
    if ryhmat is None:
        sys.exit(f"Segmenttejä ({len(segm)}) on vähemmän kuin repliikkejä ({len(repliikit)}): "
                 "jaa repliikit käsin tai laske kynnystä (KYNNYS_DB).")
    rivit, kaytetyt = [], set()
    for r, g in zip(repliikit, ryhmat):
        alku, loppu = g[0]["alku"], g[-1]["loppu"]
        nimi = nimeksi(r["teksti"], kaytetyt)
        rivit.append({"alku": alku, "loppu": loppu, "nimi": nimi, **r})
    if a.audacity:
        with open(a.audacity, "w", encoding="utf-8") as f:
            for r in rivit:
                otsake = f'{r["puhuja"]}|' if r["puhuja"] else ""
                f.write(f'{r["alku"]:.6f}\t{r["loppu"]:.6f}\t{otsake}{r["teksti"]}\n')
    if a.srt:
        kirjoita_srt(a.srt, rivit)
    if a.json:
        print(json.dumps({"kesto": round(kesto, 2), "segmentit": segm, "repliikit": rivit}, ensure_ascii=False))
        return
    print(f"Kesto {kesto:.2f} s, {len(segm)} segmenttiä (kynnys {KYNNYS_DB:.0f} dB huipusta)")
    for i, s in enumerate(segm, 1):
        huom = "  (kuiskaus/huohotus?)" if s["zcr"] > 3500 else ""
        print(f"  {i:2d}  {s['alku']:6.2f} – {s['loppu']:6.2f}  {s['taso_db']:6.1f} dB{huom}")
    print("\nRepliikit:")
    for r in rivit:
        teksti = (r["puhuja"] + ": " if r["puhuja"] else "") + r["teksti"]
        print(f'  {r["alku"]:6.2f} – {r["loppu"]:6.2f}  [{r["nimi"]}]  {teksti}')
    if a.audacity:
        print(f"\nKirjoitettu {a.audacity}: Studiossa `T.runko(T.tuoMerkit(teksti))` tekee kohtausrungon.")
    if a.srt:
        print(f"\nKirjoitettu {a.srt}: SRT-tekstitykset.")
    print("\nLuau-merkit (asetukset.merkit):")
    print("merkit = {")
    for r in rivit:
        print(f'\t{r["nimi"]} = {r["alku"]:.2f},')
    print("}")


if __name__ == "__main__":
    main()
