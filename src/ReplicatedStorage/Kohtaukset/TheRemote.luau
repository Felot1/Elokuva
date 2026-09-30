-- The Remote (puheeton Kettu-short, noin 19.5 s)
-- Kettu nappaa hopeisen säätimen kuin valtikan, mutta se ohjaa hänen omaa nojatuoliaan.
-- Isä avaa television rauhassa mustalla säätimellä. Äänet lisätään VEGASissa (T.aanilista("TheRemote")).
local V3 = Vector3.new

-- kohtauksen omat poosit (istumapohja + yläkroppa)
local VALTAISTUIN = { koko = true, lantio = { 0, 0, 0, dy = -0.75 }, oLonkka = { 90, 0, 9 }, oPolvi = { -85, 0, 0 }, vLonkka = { 90, 0, -9 }, vPolvi = { -85, 0, 0 },
	vartalo = { 8, 0, 0 }, paa = { 14, 0, 0 },
	oOlka = { 38, 0, 6 }, oKyynar = { 72, 0, 0 }, vOlka = { 22, 0, -4 }, vKyynar = { 40, 0, 0 } }
local OSOITTAA_ISTUEN = { oOlka = { 88, 0, 6 }, oKyynar = { 6, 0, 0 }, paa = { 6, 0, 0 } }
-- nojatuoli kaatuu: lantio 56° taakse selkänojan mukana, jalat jalkatuelle, oikea käsi säätimen kanssa pystyssä
-- (arvot haettu mittaamalla läpäisy tuolin osiin: 0 läpäisyä, rako selkään ~0.3)
local MAKUU_YLOS = { koko = true, lantio = { 56, 0, 0, dy = -0.35, dz = 1.2 }, oLonkka = { 40, 0, 6 }, vLonkka = { 40, 0, -6 }, oPolvi = { -8, 0, 0 }, vPolvi = { -8, 0, 0 },
	paa = { -6, 0, 0 }, oOlka = { 124, 0, 10 }, oKyynar = { 6, 0, 0 }, vOlka = { 5, 0, -14 }, vKyynar = { 10, 0, 0 } }
-- tuoli ponnahtaa takaisin pystyyn: istuu suorassa, vihainen
local PYSTY_VIHAINEN = { koko = true, lantio = { 0, 0, 0, dy = -0.75 }, oLonkka = { 90, 0, 9 }, oPolvi = { -85, 0, 0 }, vLonkka = { 90, 0, -9 }, vPolvi = { -85, 0, 0 },
	vartalo = { -6, 0, 0 }, paa = { -4, 0, 0 }, oOlka = { 40, 0, 6 }, oKyynar = { 60, 0, 0 }, vOlka = { 22, 0, -8 }, vKyynar = { 50, 0, 0 } }
-- luovuttaa: käsi säätimineen valahtaa rinnalle
local LUOVUTTAA = { oKasi = { kohde = "rinta", siirto = V3(0.25, 0.1, -0.45) }, vOlka = { 4, 0, -30 }, vKyynar = { 8, 0, 0 }, paa = { -8, 0, 0 } }
local KUROTTAA = { vartalo = { -45, 0, 0 }, paa = { 25, 0, 0 }, oOlka = { 40, 0, -8 }, oKyynar = { 50, 0, 0 }, vOlka = { 10, 0, -10 } }
local ISA_KUROTTAA = { vartalo = { -32, 0, 0 }, paa = { 10, 0, 0 }, oOlka = { 62, 0, 8 }, oKyynar = { 22, 0, 0 } }
local ISA_PAINAA = { oOlka = { 58, 0, 8 }, oKyynar = { 42, 0, 0 } }

return {
	asetukset = {
		pystyruutu = true, automaattinen = 1, kellonaika = 20, aloitaMustasta = false, fov = 70, idle = true, kasivara = 0.2,
		otsikko = "POV: You grabbed the remote first", otsikkotyyli = "tiktok",
		musiikki = nil, rapytys = true, huulet = false,
		merkit = { Nappaus = 0.85, Valtikka = 1.75, Isa = 3.2, Istuu = 6.5, Painallus = 8.6, Kaatuu = 9.0,
			IsaPainaa = 12.85, Sarja = 14.2, Loppu = 18.4 },
	},
	tapahtumat = {
		-- alkuasemat
		{ t = 0, hahmo = "Kettu", siirra = "P_Kettu_Alku" },
		{ t = 0, hahmo = "Isa", siirra = "P_Isa_Alku" },
		{ t = 0.02, hahmo = "Isa", poosi = "istuu_rento", kesto = 0.01 },

		-- 1: pöytä ylhäältä, käsi nappaa hopeisen
		{ t = 0, kamera = "K_Poyta", kuvakohteet = { "Kettu" } },
		{ t = 0.4, hahmo = "Kettu", poosi = KUROTTAA, kesto = 0.35, ilme = "virne" },
		{ t = "@Nappaus", hahmo = "Kettu", pitele = "Saadin_Hopea", kasi = "oikea" },
		{ t = "@Nappaus", aaniVihje = "Käsi syöksyy ja nappaa säätimen", aaniHaku = "quick whoosh", kesto = 0.25 },
		{ t = "@Nappaus+0.05", aaniVihje = "Muovinen säädin irtoaa pöydästä", aaniHaku = "plastic grab", kesto = 0.1 },
		{ t = 1.15, hahmo = "Kettu", poosi = false, kesto = 0.3 },

		-- 2: valtikka ylös, alakulma, kultainen valo
		{ t = 1.6, kamera = "K_Valtikka", kuvakohteet = { "Kettu" } },
		{ t = 1.6, hahmo = "Kettu", kaanny = 180, kesto = 0.01 },
		{ t = "@Valtikka", hahmo = "Kettu", poosi = "kasi_ylos", napakka = true, kesto = 0.3, ilme = "omahyvainen" },
		{ t = "@Valtikka", filtteri = "lammin", kesto = 0.4 },
		{ t = "@Valtikka+0.1", efekti = "kimallus", paikka = "Saadin_Hopea", koko = 0.8, kesto = 1.2 },
		{ t = "@Valtikka-0.15", aaniVihje = "Fanfaari alkaa valtikan noususta ja katkeaa painallukseen", aaniHaku = "royal fanfare trumpet", kesto = 6.85 },
		{ t = "@Valtikka+0.05", aaniVihje = "Kultainen kimallus", aaniHaku = "sparkle shimmer", kesto = 0.8 },

		-- 3: Isä kohauttaa ja ottaa mustan säätimen
		{ t = "@Isa", kamera = "K_Isa", kuvakohteet = { "Isa" } },
		{ t = "@Isa", hahmo = "Kettu", poosi = false, kesto = 0.01 },
		{ t = "@Isa", filtteri = false, kesto = 0.05 },
		{ t = "@Isa+0.15", hahmo = "Isa", poosi = "olankohautus", kesto = 0.25, pida = 0.35, ilme = "tylsistynyt" },
		{ t = "@Isa+0.2", aaniVihje = "Olankohautus", aaniHaku = "cloth rustle short", kesto = 0.4 },
		{ t = 3.95, hahmo = "Isa", poosi = ISA_KUROTTAA, kesto = 0.3 },
		{ t = 4.25, hahmo = "Isa", pitele = "Saadin_Musta", kasi = "oikea" },
		{ t = 4.3, hahmo = "Isa", poosi = false, kesto = 0.3, ilme = "normaali" },

		-- 4: Kettu astelee nojatuoliin kuin valtaistuimelle
		{ t = 4.6, kamera = "K_Kulku", kuvakohteet = { "Kettu" } },
		{ t = 4.6, hahmo = "Kettu", kavele = { "P_Kettu_Kierto", "P_Kettu_Kaari", "P_Tuoli_Edessa" }, kesto = 1.35, kavelytyyli = "ylpea" },
		{ t = 5.95, hahmo = "Kettu", istu = "Nojatuoli/Istuin", kesto = 0.45 },
		{ t = "@Istuu", hahmo = "Kettu", poosi = VALTAISTUIN, kesto = 0.35, ilme = "omahyvainen" },
		{ t = 4.6, aaniVihje = "Ylpeät askeleet matolla", aaniHaku = "footsteps on carpet", kesto = 1.6 },
		{ t = "@Istuu-0.2", aaniVihje = "Istuu nahkanojatuoliin", aaniHaku = "leather armchair sit", kesto = 0.4 },

		-- 5: osoittaa televisiota
		{ t = 7.0, kamera = "K_Tuoli_Lahi", kuvakohteet = { "Kettu" } },
		{ t = 7.3, hahmo = "Kettu", poosi = OSOITTAA_ISTUEN, kesto = 0.6, tyyli = "Sine", ilme = "virne" },

		-- 6: peukalo painaa (säädin lähikuvassa), fanfaari katkeaa
		{ t = 8.4, kamera = "K_Nappi", kuvakohteet = { "Kettu" } },
		{ t = "@Painallus", valot = "Saadin_Hopea", vari = { 255, 255, 255 } },
		{ t = "@Painallus", aaniVihje = "Napin klikkaus, fanfaari loppuu tähän", aaniHaku = "remote control button click", kesto = 0.1 },

		-- 7: nojatuoli kaatuu
		{ t = "@Kaatuu", kamera = "K_Kaatuu", kuvakohteet = { "Kettu" } },
		{ t = "@Kaatuu", osa = "Nojatuoli_Selka", kaanna = 56, kesto = 0.32, tyyli = "Quad" },
		{ t = "@Kaatuu+0.05", osa = "Nojatuoli_Jalkatuki", kaanna = 90, kesto = 0.25, tyyli = "Back" },
		{ t = "@Kaatuu", hahmo = "Kettu", poosi = MAKUU_YLOS, kesto = 0.32, tyyli = "Quad", ilme = "shokki" },
		{ t = "@Kaatuu+0.35", heilunta = 1.2, kesto = 0.25 },
		{ t = "@Painallus+0.1", aaniVihje = "Nojatuolin sähkömoottori, huvittavan nopea", aaniHaku = "electric recliner motor", kesto = 1.3 },
		{ t = "@Kaatuu", aaniVihje = "Selkänoja kaatuu", aaniHaku = "fast whoosh", kesto = 0.3 },
		{ t = "@Kaatuu+0.6", aaniVihje = "Jalkatuki tömähtää ylös", aaniHaku = "soft furniture thump", kesto = 0.2 },

		-- 8: makaa ja tuijottaa kattoa
		{ t = 11.2, kamera = "K_Katto", kuvakohteet = { "Kettu" } },
		{ t = 11.2, hahmo = "Kettu", ilme = "hammentynyt" },
		{ t = 11.5, hahmo = "Kettu", ele = "lasit_alas" },
		{ t = 11.4, aaniVihje = "Kiusallinen hiljaisuus: yksi tai kaksi sirkutusta", aaniHaku = "single cricket chirp", kesto = 1.0 },

		-- 9: Isä painaa, televisio syttyy
		{ t = 12.6, kamera = "K_Isa", kuvakohteet = { "Isa" } },
		{ t = "@IsaPainaa-0.15", hahmo = "Isa", poosi = ISA_PAINAA, kesto = 0.15, ilme = "tyytyvainen" },
		{ t = "@IsaPainaa", valot = "Tv", sytyta = true, vari = { 90, 150, 255 } },
		{ t = "@IsaPainaa", osa = "TvKuva", nayta = true },
		{ t = "@IsaPainaa", aaniVihje = "Isän klikkaus", aaniHaku = "remote control button click", kesto = 0.1 },
		{ t = "@IsaPainaa+0.05", aaniVihje = "Television käynnistys", aaniHaku = "tv power on", kesto = 0.5 },

		-- 10: vuorotteleva sarja, tahti kiihtyy
		{ t = "@Sarja", kamera = "K_Laaja", kuvakohteet = { "Kettu", "Isa" } },
		{ t = "@Sarja", hahmo = "Kettu", ele = false },
		-- 1. kanava, tuoli pystyyn
		{ t = 14.7, kyltti = "TvKuva", teksti = "NEWS" },
		{ t = 14.7, valot = "Tv", vari = { 255, 120, 60 } },
		{ t = 14.75, osa = "Nojatuoli_Selka", kaanna = -56, kesto = 0.2 },
		{ t = 14.75, osa = "Nojatuoli_Jalkatuki", kaanna = -90, kesto = 0.2 },
		{ t = 14.75, hahmo = "Kettu", poosi = PYSTY_VIHAINEN, kesto = 0.2, ilme = "vihainen" },
		-- 2. kanava, tuoli makuulle
		{ t = 15.8, kyltti = "TvKuva", teksti = "COOKING" },
		{ t = 15.8, valot = "Tv", vari = { 80, 220, 120 } },
		{ t = 15.85, osa = "Nojatuoli_Selka", kaanna = 56, kesto = 0.18 },
		{ t = 15.85, osa = "Nojatuoli_Jalkatuki", kaanna = 90, kesto = 0.18 },
		{ t = 15.85, hahmo = "Kettu", poosi = MAKUU_YLOS, kesto = 0.18 },
		-- 3. kanava, tuoli pystyyn
		{ t = 16.6, kyltti = "TvKuva", teksti = "SPORTS" },
		{ t = 16.6, valot = "Tv", vari = { 200, 90, 255 } },
		{ t = 16.63, osa = "Nojatuoli_Selka", kaanna = -56, kesto = 0.15 },
		{ t = 16.63, osa = "Nojatuoli_Jalkatuki", kaanna = -90, kesto = 0.15 },
		{ t = 16.63, hahmo = "Kettu", poosi = PYSTY_VIHAINEN, kesto = 0.15, ilme = "raivo" },
		-- 4. kanava, tuoli makuulle
		{ t = 17.2, kyltti = "TvKuva", teksti = "NATURE" },
		{ t = 17.2, valot = "Tv", vari = { 255, 220, 70 } },
		{ t = 17.22, osa = "Nojatuoli_Selka", kaanna = 56, kesto = 0.13 },
		{ t = 17.22, osa = "Nojatuoli_Jalkatuki", kaanna = 90, kesto = 0.13 },
		{ t = 17.22, hahmo = "Kettu", poosi = MAKUU_YLOS, kesto = 0.13 },
		-- 5. kanava, tuoli pystyyn
		{ t = 17.7, kyltti = "TvKuva", teksti = "TOON TIME" },
		{ t = 17.7, valot = "Tv", vari = { 90, 150, 255 } },
		{ t = 17.72, osa = "Nojatuoli_Selka", kaanna = -56, kesto = 0.12 },
		{ t = 17.72, osa = "Nojatuoli_Jalkatuki", kaanna = -90, kesto = 0.12 },
		{ t = 17.72, hahmo = "Kettu", poosi = PYSTY_VIHAINEN, kesto = 0.12 },
		{ t = 17.72, hahmo = "Kettu", vapina = 0.5, kesto = 0.35 },
		-- 6. kanava, tuoli makuulle
		{ t = 18.1, kyltti = "TvKuva", teksti = "NEWS" },
		{ t = 18.1, valot = "Tv", vari = { 255, 120, 60 } },
		{ t = 18.12, osa = "Nojatuoli_Selka", kaanna = 56, kesto = 0.12 },
		{ t = 18.12, osa = "Nojatuoli_Jalkatuki", kaanna = 90, kesto = 0.12 },
		{ t = 18.12, hahmo = "Kettu", poosi = MAKUU_YLOS, kesto = 0.12 },
		-- sarjan äänet: klikkaus aina ennen seurausta
		{ t = 14.68, aaniVihje = "Isän klikkaus 1", aaniHaku = "remote control button click", kesto = 0.1 },
		{ t = 14.7, aaniVihje = "Kanava vaihtuu 1", aaniHaku = "tv channel switch", kesto = 0.15 },
		{ t = 14.75, aaniVihje = "Tuoli pystyyn 1", aaniHaku = "electric recliner motor short", kesto = 0.3 },
		{ t = 15.78, aaniVihje = "Isän klikkaus 2", aaniHaku = "remote control button click", kesto = 0.1 },
		{ t = 15.8, aaniVihje = "Kanava vaihtuu 2", aaniHaku = "tv channel switch", kesto = 0.15 },
		{ t = 15.85, aaniVihje = "Tuoli makuulle 2", aaniHaku = "electric recliner motor short", kesto = 0.28 },
		{ t = 16.58, aaniVihje = "Isän klikkaus 3", aaniHaku = "remote control button click", kesto = 0.1 },
		{ t = 16.6, aaniVihje = "Kanava vaihtuu 3", aaniHaku = "tv channel switch", kesto = 0.15 },
		{ t = 16.63, aaniVihje = "Tuoli pystyyn 3", aaniHaku = "electric recliner motor short", kesto = 0.25 },
		{ t = 17.18, aaniVihje = "Isän klikkaus 4", aaniHaku = "remote control button click", kesto = 0.1 },
		{ t = 17.2, aaniVihje = "Kanava vaihtuu 4", aaniHaku = "tv channel switch", kesto = 0.15 },
		{ t = 17.22, aaniVihje = "Tuoli makuulle 4", aaniHaku = "electric recliner motor short", kesto = 0.23 },
		{ t = 17.68, aaniVihje = "Isän klikkaus 5", aaniHaku = "remote control button click", kesto = 0.1 },
		{ t = 17.7, aaniVihje = "Kanava vaihtuu 5", aaniHaku = "tv channel switch", kesto = 0.15 },
		{ t = 17.72, aaniVihje = "Tuoli pystyyn 5", aaniHaku = "electric recliner motor short", kesto = 0.22 },
		{ t = 18.08, aaniVihje = "Isän klikkaus 6", aaniHaku = "remote control button click", kesto = 0.1 },
		{ t = 18.1, aaniVihje = "Kanava vaihtuu 6", aaniHaku = "tv channel switch", kesto = 0.15 },
		{ t = 18.12, aaniVihje = "Tuoli makuulle 6", aaniHaku = "electric recliner motor short", kesto = 0.22 },

		-- 11: luovuttaa
		{ t = "@Loppu", kamera = "K_Makuu_Lahi", kuvakohteet = { "Kettu" } },
		{ t = "@Loppu+0.25", hahmo = "Kettu", poosi = LUOVUTTAA, kesto = 0.45, tyyli = "Sine", ilme = "vasynyt" },
		{ t = "@Loppu+0.75", hahmo = "Kettu", ele = "lasit_alas" },
		{ t = "@Loppu+0.2", aaniVihje = "Luovutus (valinnainen)", aaniHaku = "cartoon deflate", kesto = 0.6 },
		{ t = 19.5, aaniVihje = "Videon loppu: leikkaa tähän", aaniHaku = "video end cut", kesto = 0 },
	},
}
