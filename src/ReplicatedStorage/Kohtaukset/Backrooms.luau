-- "Never look back in the Backrooms" – Shorts (n. 19 s). Lavaste: Lavaste_Backrooms (Level 0: käytävät A, B, C; kulmat 1 ja 2).
-- Ei puhetta eikä tekstejä: tarina kerrotaan tilanteilla. Ääniefektit editissä (CapCut), ks. äänilista.
-- Kulma 1 = A:n ja B:n kulma (x -4, z 0), Kettu kääntyy siitä vasemmalle. Kulma 2 = B:n ja C:n kulma (x -18, z 0).
return {
	asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = true, laatu = 2, kasvovalot = true,
		elavakamera = true, kasivara = 0.2, turvaalue = true, idle = true, siansaksa = false,
		kansikuva = { hahmo = "Kettu", ilme = "kauhu", poosi = "pelkaa", katse = "kamera", tyyli = "kauhu", nuoli = "Entity",
			muut = { { hahmo = "Entity", poosi = "kurkistaa_v", katse = "Kettu" } },
			kamera = { kohde = "Kettu", rajaus = "puoli", kulma = "edesta", sommittelu = "oikea" } } },
	tapahtumat = {
		-- alkuasetelma: Entity kumarassa käytävän päässä, Kettu kävelee poispäin tietämättään
		{ t = 0, hahmo = "Entity", poosi = "nojaa_eteen", pohja = true, kesto = 0 },
		{ t = 0, hahmo = "Entity", katse = "kamera" },

		-- 0.0 valot räpsähtävät päälle: pitkä käytävä ja Entity sen päässä
		{ t = 0, kamera = "K_Kaytava", liike = "tyonto", kesto = 1.5 },
		{ t = 0, valot = "Loisteputket", valkkyy = 0.7 },
		{ t = 0, valot = "Kaukovalo", valkkyy = 16 },
		{ t = 0.1, haivytys = "auki", kesto = 0.25 },

		-- 1.5 Kettu kävelee varovasti, pysähtyy: jokin on takana
		{ t = 1.5, kamera = { kohde = "Kettu", rajaus = "puoli", kulma = "edesta" } },
		{ t = 1.5, hahmo = "Kettu", kavele = "Kettu_Seis", kesto = 1.0, kavelytyyli = "hiipii" },
		{ t = 1.5, hahmo = "Kettu", ilme = "hermostunut" },
		{ t = 2.5, hahmo = "Kettu", ilme = "sivusilma" },
		{ t = 2.6, hahmo = "Kettu", kaanny = "Entity", kesto = 0.8 },
		{ t = 2.6, hahmo = "Kettu", katse = "Entity", kesto = 0.5 },

		-- 3.5 valot sammuvat – syttyessä Entity on puolimatkassa
		{ t = 3.5, valot = "Loisteputket", sammuta = true },
		{ t = 3.5, valot = "Kaukovalo", sammuta = true },
		{ t = 3.6, hahmo = "Entity", siirra = "Entity_Lahella" },
		{ t = 4.0, valot = "Loisteputket", sytyta = true },
		{ t = 4.0, valot = "Kaukovalo", sytyta = true },
		{ t = 4.0, kamera = { yli = "Kettu", kohde = "Entity" } },
		{ t = 4.0, efekti = "glitch", kesto = 0.25 },
		{ t = 4.0, zoomi = 1.3, kesto = 0.05, palaa = 0.6 },
		{ t = 4.0, heilunta = 1.4, kesto = 0.35 },
		-- 4.6 säpsähdys
		{ t = 4.6, kamera = { kohde = "Kettu", rajaus = "erlahi", kulma = "edesta" } },
		{ t = 4.6, hahmo = "Kettu", ilme = "kauhu" },
		{ t = 4.6, hahmo = "Kettu", poosi = "sapsahdys", napakka = true, kesto = 0.08, pida = 0.35 },
		{ t = 4.62, zoomi = 1.2, kesto = 0.05, palaa = 0.4 },

		-- 5.1 kääntyy ympäri ja lähtee juoksuun, katse eteen (minne juoksee)
		{ t = 5.1, hahmo = "Kettu", kaanny = "Juoksu1", kesto = 0.18 },
		{ t = 5.1, hahmo = "Kettu", katse = "Kulma1" },
		{ t = 5.2, hahmo = "Kettu", juokse = { "Juoksu1", "Kulma1", "Piilo" }, kesto = 1.75 },
		{ t = 5.2, kamera = "K_Jahti", liike = "tyonto", kesto = 0.8 },
		{ t = 5.2, vauhtiviivat = true, kesto = 1.6 },
		{ t = 5.3, hahmo = "Entity", juokse = "Entity_Pysahdys", kesto = 2.0 },
		-- 5.6 vilkaisu olan yli kesken juoksun
		{ t = 5.6, hahmo = "Kettu", katse = "Entity", kesto = 0.15 },
		{ t = 5.95, hahmo = "Kettu", katse = "Kulma1", kesto = 0.12 },
		-- 6.1 kulma: kamera B:ssä, Kettu tarttuu kulmaan ja kääntyy vasemmalle kameraa kohti
		{ t = 5.95, kamera = "K_Kulma1" },
		{ t = 6.2, hahmo = "Kettu", kosketa = Vector3.new(-4.05, 3.8, 0.05), kasi = "vasen", kesto = 0.12, pida = 0.35 },
		{ t = 6.3, hahmo = "Kettu", katse = "Piilo", kesto = 0.1 },
		-- 7.0 selkä seinää vasten, hengittää kiivaasti
		{ t = 6.95, hahmo = "Kettu", kaanny = "Piilo_Suunta", kesto = 0.15 },
		{ t = 7.0, kamera = "K_Piilo" },
		{ t = 7.0, hahmo = "Kettu", poosi = "seinaa_vasten", napakka = true, kesto = 0.12 },
		{ t = 7.0, hahmo = "Kettu", katse = Vector3.new(-2, 4.5, 1), kesto = 0.2 },
		{ t = 7.0, hahmo = "Kettu", ilme = "pelko" },
		{ t = 7.0, heilunta = 0.6, kesto = 0.2 },
		{ t = 7.3, hahmo = "Entity", piilota = true, kesto = 0 },
		{ t = 7.4, hahmo = "Entity", siirra = "Entity_Kurkistus" },
		-- 7.7 käsi suulle: pidättää hengitystä
		{ t = 7.7, hahmo = "Kettu", poosi = "suu_kiinni", kesto = 0.2 },
		{ t = 7.7, hahmo = "Kettu", ilme = "jahmettynyt" },
		{ t = 7.7, kamera = { kohde = "Kettu", rajaus = "puoli", suunta = 40, korkeus = 8, tarkka = true }, liike = "tyonto", kesto = 1.2, maara = 0.2 },

		-- 9.0 kurkistaa varovasti takaisin: käytävä on tyhjä
		{ t = 9.0, hahmo = "Kettu", poosi = "kurkistaa", kesto = 0.5, tyyli = "Sine" },
		{ t = 9.0, hahmo = "Kettu", katse = Vector3.new(0, 4.5, 25), kesto = 0.5 },
		{ t = 9.0, hahmo = "Kettu", ilme = "pelko" },
		{ t = 9.4, kamera = "K_TakaisinA", liike = "tyonto", kesto = 1.1 },

		-- 10.6 helpotus: liukuu seinää pitkin alas
		{ t = 10.6, kamera = "K_Piilo" },
		{ t = 10.6, hahmo = "Kettu", poosi = "kyykky_kevyt", kesto = 0.6, tyyli = "Sine" },
		{ t = 10.6, hahmo = "Kettu", katse = false },
		{ t = 10.6, hahmo = "Kettu", ilme = "helpottunut" },

		-- 11.8 nousee ja jatkaa hiipien kohti seuraavaa kulmaa
		{ t = 11.8, hahmo = "Kettu", poosi = false, kesto = 0.35 },
		{ t = 11.9, hahmo = "Kettu", kaanny = "Kurkistus_Suunta", kesto = 0.35 },
		{ t = 11.9, hahmo = "Kettu", ilme = "normaali" },
		{ t = 12.2, hahmo = "Kettu", kavele = "Askel2", kesto = 1.3, kavelytyyli = "hiipii" },
		{ t = 12.2, kamera = "K_Kurkistus", liike = "tyonto", kesto = 3.0 },
		-- Entity kulman takana: ensin kynnet kulmaan, sitten pää esiin
		{ t = 11.8, hahmo = "Entity", poosi = false, kesto = 0 },
		{ t = 11.8, hahmo = "Entity", nayta = true, kesto = 0 },
		{ t = 11.8, hahmo = "Entity", katse = "Kettu" },
		{ t = 12.4, hahmo = "Entity", kosketa = Vector3.new(-18.05, 6.4, -0.05), kasi = "vasen", kesto = 0.9, pida = 3.0 },
		{ t = 13.5, hahmo = "Entity", poosi = "kurkistaa_v", kesto = 1.3, tyyli = "Sine" },
		{ t = 13.5, hahmo = "Kettu", ilme = "hermostunut" },

		-- 14.9 viivästynyt reaktio
		{ t = 14.9, kamera = { kohde = "Kettu", rajaus = "erlahi", kulma = "edesta" }, liike = "tyonto", kesto = 0.9 },
		{ t = 14.9, hahmo = "Kettu", katse = "Entity", kesto = 0.35 },
		{ t = 14.9, hahmo = "Kettu", ilme = "jahmettynyt" },
		{ t = 15.8, hahmo = "Kettu", ilme = "kauhu" },
		{ t = 15.8, hahmo = "Kettu", poosi = "sapsahdys", napakka = true, kesto = 0.08 },
		{ t = 15.8, zoomi = 1.25, kesto = 0.05, palaa = 0.5 },

		-- 16.2 jumpscare: Entity syöksyy
		{ t = 16.15, hahmo = "Entity", siirra = "Entity_Hyppy" },
		{ t = 16.15, hahmo = "Entity", poosi = "kadet_levalleen", kesto = 0.06 },
		{ t = 16.2, kamera = { kohde = "Entity", rajaus = "erlahi", kulma = "edesta" } },
		{ t = 16.2, kombo = "jumpscare" },
		{ t = 16.2, efekti = "glitch", kesto = 0.45 },
		{ t = 16.7, haivytys = "mustaan", kesto = 0.04 },
		{ t = 16.7, valot = "Loisteputket", sammuta = true },

		-- 16.9 pimeys; valot palaavat: vain aurinkolasit lattialla
		{ t = 16.9, hahmo = { "Kettu", "Entity" }, piilota = true, kesto = 0 },
		{ t = 16.9, osa = "Aurinkolasit", nayta = true, kesto = 0 },
		{ t = 17.9, kamera = "K_Lasit", liike = "tyonto", kesto = 2 },
		{ t = 17.9, valot = "Loisteputket", sytyta = true },
		{ t = 17.9, valot = "Loisteputket", valkkyy = 0.6 },
		{ t = 17.9, haivytys = "auki", kesto = 0.6 },

		-- kansikuvaa varten Kettu käytävään B, Entity kurkistaa kulmalta hänen takanaan
		{ t = 20.0, hahmo = "Kettu", siirra = "Kansi_Kettu" },
		{ t = 20.0, hahmo = "Entity", siirra = "Entity_Kurkistus" },
	},
}
