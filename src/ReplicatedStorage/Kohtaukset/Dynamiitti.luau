-- "Kuinka huijata katsojaa" – loop (6.08 s). Kettu sytyttää penkin alla olevan dynamiitin, piiloutuu kulman taakse, lanka sammuu, juoksee takaisin.
-- Loppu (Kettu juoksee kohti kameraa) leikkaa suoraan alkuun (Kettu juoksee kuvaan oikealta) -> saumaton looppi.
return {
	asetukset = { pystyruutu = true, kellonaika = 14, valaistus = "aurinkoinen", aloitaMustasta = false, fov = 70, automaattinen = 2,
		idle = true, kasivara = 0.2, rapytys = true, huulet = true, automaattitarkennus = true },
	tapahtumat = {
		-- pariskunta penkillä koko ajan
		{ t = 0, hahmo = { "Noah", "Mia" }, poosi = "istuu_rento", pohja = true, kesto = 0 },
		{ t = 0, hahmo = "Noah", siirra = "Istuin_V" },
		{ t = 0, hahmo = "Mia", siirra = "Istuin_O" },
		{ t = 0, hahmo = "Noah", katse = "Mia", ilme = "hymy" },
		{ t = 0, hahmo = "Mia", katse = "Noah", ilme = "hymy" },

		-- 1) laaja: Kettu juoksee kuvaan ja sytyttää langan
		{ t = 0, kamera = "K_Penkki" },
		{ t = 0, hahmo = "Kettu", siirra = "Alku" },
		{ t = 0, hahmo = "Kettu", ilme = "virne" },
		{ t = 0, hahmo = "Kettu", juokse = "Sytytys", nopeus = 17 },
		{ t = 0.1, efekti = "sydamet", paikka = Vector3.new(0, 4.6, -0.3), koko = 0.7 },
		{ t = 0.45, hahmo = "Kettu", kaanny = "Lanka_Paa", kesto = 0.08 },
		{ t = 0.47, hahmo = "Kettu", poosi = "kyykky", kesto = 0.15, napakka = true },
		{ t = 0.6, efekti = "tuli", paikka = Vector3.new(1.75, 0.3, -2.75), koko = 0.25, kesto = 0.35 },
		{ t = 0.72, osa = "Kipina", liiku = Vector3.new(0, 6, 0), kesto = 0 },
		{ t = 0.72, efekti = "kipinat", paikka = "Lanka_Paa", koko = 0.4, aani = "suhahdus" },

		-- 2) lähikuva: lanka palaa
		{ t = 0.8, kamera = "K_Lanka" },
		{ t = 0.85, hahmo = "Kettu", ilme = "omahyvainen" },
		{ t = 1.1, kamera = { kohde = "Kettu", rajaus = "lahi", kulma = "vino", korkeus = -8 } },

		-- 3) laaja: Kettu juoksee pois kuvasta oikealle
		{ t = 1.45, kamera = "K_Penkki" },
		{ t = 1.45, hahmo = "Kettu", poosi = false, kesto = 0.1 },
		{ t = 1.47, hahmo = "Kettu", juokse = { "Reitti", "Piilo" }, nopeus = 18 },

		-- 4) kulma: Kettu piiloon, korvat kiinni
		{ t = 1.95, kamera = "K_Kulma" },
		{ t = 2.45, hahmo = "Kettu", kaanny = "kamera", kesto = 0.12 },
		{ t = 2.5, hahmo = "Kettu", poosi = "korvat_kiinni", napakka = true, ilme = "silmat_kiinni" },
		{ t = 2.7, hahmo = "Kettu", vapina = 0.25, kesto = 0.9 },

		-- lanka sammuu (katsoja näkee sen vasta POV:ssa)
		{ t = 3.0, osa = "Kipina", palauta = true },
		{ t = 3.0, osa = "Savuvana", liiku = Vector3.new(0, 6, 0), kesto = 0 },

		-- 5) Kettu kurkistaa kulman takaa
		{ t = 3.6, hahmo = "Kettu", poosi = false, kesto = 0.1, ilme = "epaily" },
		{ t = 3.62, hahmo = "Kettu", kavele = "Kurkistus", nopeus = 9 },
		{ t = 3.95, hahmo = "Kettu", poosi = "kurkistaa", kesto = 0.2 },

		-- 6) POV: lanka ei pala, pariskunta ei huomaa mitään
		{ t = 4.35, kamera = "K_POV", fov = 40, ajo = 1.5, kesto = 0.9 },
		{ t = 4.4, efekti = "sydamet", paikka = Vector3.new(0, 4.6, -0.3), koko = 0.7 },

		-- 7) lähikuva: hämmennys
		{ t = 5.25, kamera = "K_Hammennys", fov = 70 },
		{ t = 5.3, zoomi = 1.25, kesto = 0.08 },
		{ t = 5.25, hahmo = "Kettu", poosi = "paa_kallellaan", kesto = 0.15, ilme = "hammentynyt" },

		-- 8) juoksee takaisin sytyttämään (kohti kameraa) -> looppi alkuun
		{ t = 5.95, hahmo = "Kettu", poosi = false, kesto = 0.08, ilme = "virne" },
		{ t = 5.97, hahmo = "Kettu", juokse = { "Reitti", "Sytytys" }, nopeus = 18, aani = "whoosh" },
		-- leikkauskohta: musta ruutu = loopin loppu (leikkaa musta pois editorissa)
		{ t = 6.08, haivytys = "mustaan", kesto = 0 },
	},
}
