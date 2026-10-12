"""Ajoitus-CLI:n puhujat, label-vienti ja SRT ilman ffmpeg-riippuvuutta testeissä."""
import contextlib
import importlib.util
import io
import json
import pathlib
import sys
import tempfile
import unittest
from unittest.mock import patch


POLKU = pathlib.Path(__file__).resolve().parents[1] / "tools" / "aanen_sanat.py"
spec = importlib.util.spec_from_file_location("aanen_sanat", POLKU)
audio = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audio)


class AanenSanatTesti(unittest.TestCase):
    def test_puhuja_vaatii_isot_kirjaimet(self):
        self.assertEqual(
            audio.tulkitse_repliikit("KETTU: I ran|This: stays normal|MUMMO: I was happy|Plain text"),
            [
                {"puhuja": "Kettu", "teksti": "I ran"},
                {"puhuja": None, "teksti": "This: stays normal"},
                {"puhuja": "Mummo", "teksti": "I was happy"},
                {"puhuja": None, "teksti": "Plain text"},
            ],
        )
        self.assertEqual(audio.tulkitse_repliikit(" one | two "), [
            {"puhuja": None, "teksti": "one"},
            {"puhuja": None, "teksti": "two"},
        ])

    def test_tekstityslohkot_2_tai_3_sanaa_ja_tasainen_ajastus(self):
        rivit = [{"alku": 2.0, "loppu": 5.0, "teksti": "one two three four five six seven"}]
        lohkot = list(audio.tekstityslohkot(rivit))
        self.assertEqual([s for _, _, s in lohkot], ["one two three", "four five", "six seven"])
        self.assertEqual((lohkot[0][0], lohkot[-1][1]), (2.0, 5.0))
        self.assertAlmostEqual(lohkot[0][1], 2.0 + 3 * 3.0 / 7)
        self.assertEqual(audio.srt_aika(3661.234), "01:01:01,234")

    def _aja(self, args):
        segmentit = [
            {"alku": 0.10, "loppu": 1.10, "taso_db": 0, "zcr": 250},
            {"alku": 1.50, "loppu": 3.50, "taso_db": -3, "zcr": 500},
        ]
        ulos = io.StringIO()
        with patch.object(audio, "lataa", return_value=[]), patch.object(
            audio, "segmentit", return_value=(segmentit, 3.60)
        ), patch.object(sys, "argv", ["aanen_sanat.py", "aani.mp3", *args]), contextlib.redirect_stdout(ulos):
            audio.main()
        return ulos.getvalue()

    def test_audacity_ja_json_sisaltavat_puhujan(self):
        with tempfile.TemporaryDirectory() as d:
            label = pathlib.Path(d) / "labels.txt"
            tulos = self._aja(["KETTU: open door|MUMMO: I ran", "--audacity", str(label), "--json"])
            data = json.loads(tulos)
            self.assertEqual([r["puhuja"] for r in data["repliikit"]], ["Kettu", "Mummo"])
            self.assertEqual([r["teksti"] for r in data["repliikit"]], ["open door", "I ran"])
            self.assertEqual(label.read_text(encoding="utf-8"),
                             "0.100000\t1.100000\tKettu|open door\n1.500000\t3.500000\tMummo|I ran\n")

    def test_srt_aikakoodit_ja_legacy_labelit(self):
        with tempfile.TemporaryDirectory() as d:
            label = pathlib.Path(d) / "labels.txt"
            srt = pathlib.Path(d) / "words.srt"
            self._aja(["one two three four|five six", "--audacity", str(label), "--srt", str(srt)])
            self.assertEqual(label.read_text(encoding="utf-8"),
                             "0.100000\t1.100000\tone two three four\n1.500000\t3.500000\tfive six\n")
            self.assertEqual(srt.read_text(encoding="utf-8"),
                             "1\n00:00:00,100 --> 00:00:00,600\none two\n\n"
                             "2\n00:00:00,600 --> 00:00:01,100\nthree four\n\n"
                             "3\n00:00:01,500 --> 00:00:03,500\nfive six\n\n")

    def test_json_ilman_repliikkeja_on_entisellaan(self):
        data = json.loads(self._aja(["--json"]))
        self.assertEqual(set(data), {"kesto", "segmentit"})
        self.assertEqual(len(data["segmentit"]), 2)


if __name__ == "__main__":
    unittest.main()
