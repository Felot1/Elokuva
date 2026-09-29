-- "When you come home after a school fight" – Shorts (n. 22 s). Lavaste: valmis olohuone + kuisti (Lavaste_Ulko).
-- Ei puhetta eikä kuplia: ainoa teksti on otsikko. Äänet lisätään editissä (CapCut), ks. äänilista.
-- Hahmot: Kettu (X-laastari vasemmassa poskessa), Aiti, Isa (sohvalla), Mummo (ruokapöydässä).
return {
	asetukset = { pystyruutu = true, automaattinen = 2, aloitaMustasta = false, kellonaika = 17.9, laatu = 2, kasvovalot = true, kasivara = 0.2, turvaalue = true, idle = true,
		otsikko = "When you come home after a <font color='#FF2B2B'>school fight</font>" },
	tapahtumat = {
		-- alkuasetelma
		{ t = 0, hahmo = "Kettu", siirra = "Kettu_Alku" },
		{ t = 0, hahmo = "Kettu", poosi = "kadet_taskuissa", kesto = 0, ilme = "nolo" },
		{ t = 0, hahmo = "Kettu", katse = "Kettu_Keski" },
		{ t = 0, hahmo = "Kettu", kasvovalo = { kirkkaus = 0.35 } },
		{ t = 0, hahmo = "Aiti", siirra = "Keittio" },
		{ t = 0, hahmo = "Isa", siirra = "Sohva_1" },
		{ t = 0, hahmo = "Isa", poosi = "istuu_rento", pohja = true, kesto = 0 },
		{ t = 0, hahmo = "Isa", katse = "Tv" },
		{ t = 0, hahmo = "Mummo", siirra = "Poyta_3" },
		{ t = 0, hahmo = "Mummo", poosi = "istuu_rento", pohja = true, kesto = 0 },
		{ t = 0, hahmo = "Mummo", ota = "muki", kasi = "oikea" },

		-- 1) 0.0 ovi aukeaa: Kettu laastari poskessa, pää painuksissa, astuu sisään
		{ t = 0, kamera = "K_Ovelta" },
		{ t = 0.1, osa = "Ovi", kaanna = -100, kesto = 0.45 },
		{ t = 0.75, hahmo = "Kettu", kavele = "Kettu_Eteinen", kesto = 0.85, kavelytyyli = "surullinen", reitinhaku = false },

		-- 2) 1.6 äiti keittiössä kääntyy ja järkyttyy
		{ t = 1.6, kamera = "K_Keittio_Aiti" },
		{ t = 1.6, osa = "Ovi", palauta = true, kesto = 0.3 },
		{ t = 1.65, hahmo = "Aiti", kaanny = "Kettu", kesto = 0.25 },
		{ t = 1.92, hahmo = "Aiti", katse = "Kettu" },
		{ t = 2.05, hahmo = "Aiti", poosi = "kadet_poskille", napakka = true, kesto = 0.12, ilme = "shokki" },
		{ t = 2.1, zoomi = 1.25, kesto = 0.06, palaa = 0.6 },

		-- 3) 2.8 Keton silmin: äiti saarnaa, isä sohvalla äidin selän takana
		{ t = 2.8, kamera = { pov = "Kettu", kohde = "Tahtain_POV" } },
		{ t = 2.8, hahmo = "Kettu", siirra = "Kettu_Keski" },
		{ t = 2.8, hahmo = "Kettu", katse = "Aiti" },
		{ t = 2.8, hahmo = "Aiti", siirra = "Aiti_Keski" },
		{ t = 2.8, hahmo = "Aiti", katse = "Kettu" },
		{ t = 2.8, hahmo = "Isa", katse = "Aiti" },
		{ t = 2.83, hahmo = "Aiti", poosi = "kadet_lanteille", kesto = 0, ilme = "vihainen" },
		{ t = 3.1, hahmo = "Aiti", ele = "selittaa", kerrat = 3 },

		-- 4) 4.6 isä varmistaa, ettei äiti näe, ja näyttää salaa peukkua
		{ t = 4.6, kamera = "K_Isa" },
		{ t = 4.6, hahmo = "Isa", ilme = "sivusilma" },
		{ t = 5.0, hahmo = "Isa", katse = "Kettu", kesto = 0.2 },
		{ t = 5.05, hahmo = "Isa", poosi = { oKasi = { kohde = "rinta", siirto = Vector3.new(0.75, 0.85, -1.2) } }, napakka = true, kesto = 0.15, ilme = "virne" },

		-- 5) 5.9 Kettu virnistää pienesti
		{ t = 5.9, kamera = "K_Kettu_Lahi" },
		{ t = 5.9, hahmo = "Kettu", katse = "Isa", ilme = "virne" },

		-- 6) 6.7 äiti hiljenee, silmät kapenevat ja hän kääntyy hitaasti isää kohti
		{ t = 6.7, kamera = "K_Aiti_Lahi" },
		{ t = 6.73, hahmo = "Aiti", ele = false },
		{ t = 6.75, hahmo = "Aiti", poosi = "kadet_lanteille", kesto = 0.2, ilme = "epaily" },
		{ t = 7.15, hahmo = "Aiti", katse = false },
		{ t = 7.2, hahmo = "Aiti", kaanny = "Isa", kesto = 1.1 },
		{ t = 7.5, hahmo = "Aiti", ilme = "vihainen" },

		-- 7) 8.1 isä jäätyy, pudistaa päätään ja laittaa kädet puuskaan
		{ t = 8.1, kamera = "K_Isa_Lahi" },
		{ t = 8.1, hahmo = "Isa", ilme = "jahmettynyt", katse = "Aiti" },
		{ t = 8.5, hahmo = "Isa", ele = "pudistaa" },
		{ t = 8.5, hahmo = "Isa", katse = "Kettu", kesto = 0.15 },
		{ t = 9.2, hahmo = "Isa", poosi = "kadet_ristissa", napakka = true, kesto = 0.1, ilme = "pettynyt" },

		-- 8) 9.5 mummo juo teetä ja huomaa laastarin
		{ t = 9.2, hahmo = "Mummo", ele = "juo" },
		{ t = 9.5, kamera = "K_Mummo" },
		{ t = 10.0, hahmo = "Mummo", katse = "Kettu", kesto = 0.3, ilme = "epaily" },
		{ t = 10.5, kamera = "K_Laastari", tarkennus = false },
		{ t = 10.5, hahmo = "Kettu", katse = "Aiti", ilme = "nolo" },
		{ t = 10.53, zoomi = 1.15, kesto = 0.08, palaa = 0.5 },
		-- 11.1 mummo suuttuu: muki pöytään, pesäpallomaila esiin
		{ t = 11.1, kamera = "K_Mummo_Lahi" },
		{ t = 11.1, hahmo = "Mummo", ilme = "hammasta_purren" },
		{ t = 11.35, hahmo = "Mummo", irrota = true },
		{ t = 11.35, heilunta = 1.2, kesto = 0.2 },
		{ t = 11.38, zoomi = 1.15, kesto = 0.05, palaa = 0.4 },
		{ t = 11.6, hahmo = "Mummo", ota = "pesapallomaila", kasi = "oikea" },
		{ t = 11.65, hahmo = "Mummo", poosi = { oKasi = { kohde = "rinta", siirto = Vector3.new(1.0, 0.45, -0.8) } }, napakka = true, kesto = 0.12, ilme = "raivo" },

		-- 9) 12.4 mummo marssii maila pystyssä olohuoneen poikki ja ulos, ovi paukahtaa
		{ t = 12.4, kamera = "K_Marssi" },
		{ t = 12.4, hahmo = "Mummo", siirra = "Mummo_Marssi" },
		{ t = 12.4, hahmo = { "Aiti", "Kettu" }, kaanny = "Ovi_Edessa", kesto = 0 },
		{ t = 12.42, hahmo = "Mummo", poosi = "kasi_ylos", pohja = false, kesto = 0 },
		{ t = 12.42, hahmo = "Mummo", katse = false },
		{ t = 12.45, hahmo = "Mummo", kavele = { "Ovi_Edessa", "Ovi_Ulko" }, kesto = 2.1, reitinhaku = false },
		{ t = 12.5, hahmo = { "Aiti", "Kettu" }, katse = "Mummo", ilme = "shokki" },
		{ t = 13.55, osa = "Ovi", kaanna = -100, kesto = 0.25 },
		{ t = 14.65, osa = "Ovi", palauta = true, kesto = 0.1 },
		{ t = 14.7, heilunta = 1.6, kesto = 0.3 },
		-- 14.8 äiti ja Kettu tuijottavat ovea
		{ t = 14.8, kamera = "K_Tuijotus" },
		{ t = 14.8, hahmo = { "Aiti", "Kettu" }, katse = "kamera" },
		{ t = 14.9, hahmo = "Mummo", piilota = true, kesto = 0 },
		{ t = 14.92, hahmo = "Mummo", siirra = "Mummo_Piilo" },

		-- 10) 15.4 isä vilkuilee ja hivuttautuu ylös sohvalta
		{ t = 15.4, kamera = "K_Isa" },
		{ t = 15.4, hahmo = "Isa", katse = "Aiti", ilme = "hermostunut" },
		{ t = 15.75, hahmo = "Isa", katse = "Ovi", kesto = 0.2 },
		{ t = 16.0, hahmo = "Isa", poosi = "nojaa_eteen", kesto = 0.3 },
		-- 16.4 isä hiipii sohvapöydän edestä kaukaa Keton ohi (ei läpi) ulos, äiti ja Kettu kääntävät päänsä perässä
		{ t = 16.4, kamera = "K_Marssi" },
		{ t = 16.4, hahmo = "Isa", siirra = "Isa_Alku" },
		{ t = 16.42, hahmo = "Isa", poosi = "hiipii", pohja = false, kesto = 0 },
		{ t = 16.42, hahmo = "Isa", katse = false, ilme = "viaton" },
		{ t = 16.45, hahmo = "Isa", kavele = { "Isa_R3", "Isa_R4", "Ovi_Edessa", "Ovi_Ulko" }, kesto = 2.6, kavelytyyli = "hiipii", reitinhaku = false },
		{ t = 17.0, hahmo = { "Aiti", "Kettu" }, katse = "Isa", kesto = 0.4 },
		{ t = 17.95, osa = "Ovi", kaanna = -100, kesto = 0.25 },
		{ t = 19.1, osa = "Ovi", palauta = true, kesto = 0.3 },

		-- 11) 19.2 äidin facepalm ja loppu
		{ t = 19.2, kamera = "K_Aiti_Loppu" },
		{ t = 19.2, hahmo = "Aiti", katse = false, ilme = "tylsistynyt" },
		{ t = 19.35, hahmo = "Aiti", ele = "facepalm" },
		{ t = 19.9, kombo = "meemiloppu", emoji = "💀", kesto = 2 },
	},
}
