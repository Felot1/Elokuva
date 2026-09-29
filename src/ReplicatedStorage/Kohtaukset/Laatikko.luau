-- "Kuinka huijata katsojaa" – pahvilaatikko-loop (saumaton). Kettu hiipii laatikossa vartijan ohi museon käytävällä.
-- Saumaton looppi: kamera seuraa laatikkoa jäykästi sivulta. Käytävä toistuu 16 nastan välein ja
-- toinen samanlainen vartija (Vartija2) seisoo 16 nastaa edempänä -> loppuruutu = alkuruutu, laatikko liikkuu koko ajan samaan suuntaan.
-- Laatikko seuraa Kettua skriptillä StarterPlayerScripts > LaatikkoSeuraaja (poosi "…kyykky" = laatikko painuu maahan).
local SEURAA = { kohde = "Kettu", rajaus = "laaja", suunta = 90, korkeus = 8, etaisyys = 17, sommittelu = "vasen", seuraa = true, pehmeys = 0, tarkka = true, lapi = true }
return {
	asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = false, fov = 70, automaattinen = 2,
		idle = true, kasivara = 0, rapytys = true, huulet = true, automaattitarkennus = true },
	tapahtumat = {
		-- 1) seuraava sivukuva: laatikko hiipii kohti vartijaa
		{ t = 0, kamera = SEURAA },
		{ t = 0, hahmo = "Vartija", siirra = "V1_Paikka" },
		{ t = 0, hahmo = "Vartija2", siirra = "V2_Paikka" },
		{ t = 0, hahmo = { "Vartija", "Vartija2" }, ilme = "tylsistynyt" },
		{ t = 0, hahmo = "Kettu", siirra = "K_Alku" },
		{ t = 0, hahmo = "Kettu", poosi = "laatikko_hiipii", kesto = 0, ilme = "normaali" },
		{ t = 0, hahmo = "Kettu", kavele = "K_P1", nopeus = 6, pehmea = false },

		-- 2) vartija kääntyy – laatikko jähmettyy
		{ t = 1.0, hahmo = "Vartija", kaanny = "Kettu", kesto = 0.18, aani = "viuh" },
		{ t = 1.02, hahmo = "Kettu", poosi = "laatikko_kyykky", kesto = 0.06 },
		{ t = 1.04, zoomi = 1.12, kesto = 0.06, palaa = 0.5 },

		-- 3) vartijan olan yli: pelkkä laatikko
		{ t = 1.25, kamera = "K_Yli", ajo = 0.4, kesto = 0.75 },

		-- 4) laatikon sisällä: Kettu kauhuissaan
		{ t = 2.0, kamera = "K_Sisalla", fov = 95, tarkennus = false },
		{ t = 1.95, hahmo = "Kettu", ilme = "kauhu" },

		-- 5) vartijan lähikuva
		{ t = 2.7, kamera = { kohde = "Vartija", rajaus = "lahi", kulma = "edesta", lapi = true }, fov = 70 },
		{ t = 2.7, hahmo = "Vartija", poosi = "paa_kallellaan", kesto = 0.2, ilme = "epaily" },

		-- 6) seuraava kuva: olankohautus, kääntyy takaisin
		{ t = 3.25, kamera = SEURAA },
		{ t = 3.25, hahmo = "Vartija", poosi = "olankohautus", kesto = 0.15, pida = 0.3 },
		{ t = 3.6, hahmo = "Vartija", kaanny = "V1_Eteen", kesto = 0.25 },

		-- 7) laatikko liikahtaa – vartija kääntyy salamana takaisin
		{ t = 3.95, hahmo = "Kettu", poosi = "laatikko_hiipii", kesto = 0.08, ilme = "virne" },
		{ t = 3.95, hahmo = "Kettu", kavele = "K_P2", kesto = 0.2, pehmea = false },
		{ t = 4.15, hahmo = "Vartija", kaanny = "Kettu", kesto = 0.1 },
		{ t = 4.17, hahmo = "Kettu", poosi = "laatikko_kyykky", kesto = 0.05 },
		{ t = 4.18, kombo = "vineboom" },

		-- 8) sivukuva: vartija tuijottaa laatikkoa
		{ t = 4.45, kamera = "K_Sivu", ajo = 0.6, kesto = 0.7 },
		{ t = 4.45, hahmo = "Vartija", poosi = "nojaa_eteen", kesto = 0.3 },

		-- 9) seuraava kuva: vartija luovuttaa, laatikko jatkaa matkaa kohti seuraavaa (samanlaista) vartijaa
		{ t = 5.15, kamera = SEURAA },
		{ t = 5.15, hahmo = "Vartija", poosi = false, kesto = 0.2 },
		{ t = 5.2, hahmo = "Vartija", kaanny = "V1_Eteen", kesto = 0.3, ilme = "tylsistynyt" },
		{ t = 5.6, hahmo = "Kettu", poosi = "laatikko_hiipii", kesto = 0.08, ilme = "normaali" },
		{ t = 5.6, hahmo = "Kettu", kavele = "K_Loppu", nopeus = 6, pehmea = false },

		-- leikkauskohta (Kettu x = -7, sama asema Vartija2:n kohdalla kuin alussa Vartijan kohdalla)
		{ t = 7.067, haivytys = "mustaan", kesto = 0 },
	},
}
