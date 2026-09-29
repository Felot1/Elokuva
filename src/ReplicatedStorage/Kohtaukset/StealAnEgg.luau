-- "I stole the RAREST egg in Steal An Egg" – Shorts (n. 23 s). Lavaste: Lavaste_Munavarkaus (yömetsä, kultainen pesä, tukikohta).
-- Äänet lisätään editissä (CapCut): ks. äänilista käsikirjoituksessa.
return {
	asetukset = { pystyruutu = true, kellonaika = 0, valaistus = "yo", kasvovalot = true, aloitaMustasta = false, laatu = 2,
		elavakamera = true, kasivara = 0.2, turvaalue = true, idle = true,
		otsikko = "I stole the <font color='#FFD400'>RAREST</font> egg 🥚",
		tts = { Kettu = "poika", Guardian = "sigma" },
		kansikuva = { teksti = "RAREST *EGG*", emoji = "🥚", hahmo = "Kettu", ilme = "shokki", poosi = "kantaa", merkki = "!!" } },
	tapahtumat = {
		-- alkuasetelma
		{ t = 0, hahmo = "Guardian", poosi = "istuu_maassa", pohja = true, kesto = 0 },
		{ t = 0, hahmo = "Guardian", ilme = "silmat_kiinni" },
		{ t = 0, hahmo = "Thief", piilota = true, kesto = 0 },

		-- 0.0 koukku: kultamuna
		{ t = 0, kamera = "K_Muna", fov = 55 },
		{ t = 0, efekti = "kimallus", paikka = "KultaMuna", kesto = 1.5 },
		{ t = 0.15, zoomi = 1.25, kesto = 0.06, palaa = 0.9 },
		-- 1.0 Kettu kurkistaa pensaan takaa
		{ t = 1.0, kamera = { kohde = "Kettu", rajaus = "lahi", kulma = "vino" }, siirtyma = "pyyhkaisy_oikea" },
		{ t = 1.0, hahmo = "Kettu", poosi = "kurkistaa", kesto = 0.2 },
		{ t = 1.1, hahmo = "Kettu", katse = "kamera", ilme = "virne" },
		-- 1.6 vartija nukkuu
		{ t = 1.6, kamera = "K_Laaja" },
		{ t = 1.8, hahmo = "Guardian", reaktio = "zzz" },
		-- 3.0 hiiviskely
		{ t = 3.0, kamera = { kohde = "Kettu", rajaus = "koko", kulma = "sivulta", seuraa = true } },
		{ t = 3.0, hahmo = "Kettu", poosi = false },
		{ t = 3.0, hahmo = "Kettu", kavele = { "Kettu_Kierto", "Pesa_Viere" }, kavelytyyli = "hiipii", kesto = 2.0 },
		{ t = 3.0, hahmo = "Kettu", katse = "KultaMuna" },
		{ t = 3.6, hahmo = "Kettu", puhu = "ez.", kesto = 1.0 },
		{ t = 4.2, kamera = { kohde = "Kettu", rajaus = "puoli", kulma = "takavino" }, liike = "tyonto", kesto = 1 },
		-- 5.0 käsi munaan
		{ t = 5.0, kamera = "K_Kasi" },
		{ t = 5.0, hahmo = "Kettu", poosi = "kurottaa_alas", kesto = 0.25 },
		{ t = 5.25, hahmo = "Kettu", pitele = "KultaMuna", kasi = "oikea" },
		{ t = 5.4, pysayta = 0.45 },
		-- 5.8 vartija herää
		{ t = 5.8, kamera = { kohde = "Guardian", rajaus = "erlahi", kulma = "edesta" } },
		{ t = 5.8, hahmo = "Guardian", ilme = "raivo", reaktio = "!!", katse = "Kettu" },
		{ t = 5.85, efekti = "iskuruutu" },
		{ t = 5.85, zoomi = 1.2, kesto = 0.05, palaa = 0.5 },
		{ t = 5.85, heilunta = 2, kesto = 0.35 },
		{ t = 5.95, hahmo = "Guardian", puhu = "MY. EGG.", huuto = true, kesto = 0.9 },
		-- 6.6 takaa-ajo
		{ t = 6.6, hahmo = "Guardian", poosi = false, kesto = 0.2 },
		{ t = 6.6, hahmo = "Kettu", poosi = false, kesto = 0.1 },
		{ t = 6.8, kamera = { kohde = "Kettu", rajaus = "koko", kulma = "sivulta", seuraa = true } },
		{ t = 6.8, hahmo = "Kettu", juokse = "Tukikohta_Sisa", kesto = 3.0 },
		{ t = 6.8, hahmo = "Kettu", ilme = "paniikki" },
		{ t = 6.8, vauhtiviivat = true, kesto = 3 },
		{ t = 6.9, teksti = "RUN", tyyli = "iso", paikka = "keski", kesto = 0.8 },
		{ t = 7.0, hahmo = "Guardian", juokse = "Kilpi_Eteen", kesto = 3.0 },
		{ t = 8.2, kamera = { kohde = "Kettu", rajaus = "amerikkalainen", kulma = "edesta", seuraa = true } },
		{ t = 9.1, kamera = { kohde = "Guardian", rajaus = "puoli", kulma = "edesta", seuraa = true } },
		-- 10.0 tukikohta: kilpi pysäyttää vartijan
		{ t = 10.0, kamera = "K_Tukikohta" },
		{ t = 10.05, hahmo = "Guardian", ragdoll = true, isku = Vector3.new(0, 3, 41), voima = 45 },
		{ t = 10.05, efekti = "shokkiaalto", paikka = "Kilpi" },
		{ t = 10.05, heilunta = 1.5, kesto = 0.3 },
		{ t = 10.2, hahmo = "Kettu", kaanny = "kamera", kesto = 0.3 },
		{ t = 11.0, kamera = { kohde = "Kettu", rajaus = "puoli", kulma = "edesta" } },
		{ t = 11.0, hahmo = "Kettu", ilme = "omahyvainen", katse = "kamera" },
		{ t = 11.1, hahmo = "Kettu", ele = "tuulettaa", kerrat = 2 },
		{ t = 11.1, teksti = "SAFE 😎", tyyli = "meemi", paikka = "keski", kesto = 1.1 },
		-- 12.3 muna hautomossa
		{ t = 12.3, osa = "KultaMuna", piilota = true, kesto = 0 },
		{ t = 12.3, osa = "HautomoMuna", nayta = true, kesto = 0 },
		{ t = 12.3, hahmo = "Kettu", kaanny = "HautomoMuna", kesto = 0 },
		{ t = 12.3, hahmo = "Kettu", katse = "HautomoMuna", ilme = "innoissaan" },
		{ t = 12.3, kamera = "K_Hautomo", liike = "tyonto", kesto = 2 },
		{ t = 12.4, osa = "HautomoMuna", ravista = 1.9 },
		{ t = 12.5, teksti = "LEGENDARY??", tyyli = "meemi", paikka = "keski", kesto = 1.7 },
		-- 14.3 paljastus: tavallinen kana
		{ t = 14.3, efekti = "valahdys" },
		{ t = 14.3, osa = "HautomoMuna", piilota = true, kesto = 0 },
		{ t = 14.3, osa = "Kana", nayta = true, kesto = 0 },
		{ t = 14.3, efekti = "savupilvi", paikka = "Hautomo", koko = 0.6 },
		{ t = 14.35, zoomi = 1.15, kesto = 0.05, palaa = 0.8 },
		{ t = 14.4, teksti = "COMMON 🐔 <font color='#7CFF7C'>+$1/s</font>", tyyli = "meemi", paikka = "keski", kesto = 1.2 },
		-- 15.5 lässähdys
		{ t = 15.5, kamera = { kohde = "Kettu", rajaus = "lahi", kulma = "edesta" } },
		{ t = 15.5, kombo = "kameraan", hahmo = "Kettu", ilme = "bruh", kesto = 0.9 },
		{ t = 16.4, hahmo = "Kettu", ele = "olankohautus" },
		-- 17.0 sillä välin: varas vie lemmikit
		{ t = 17.0, osa = "Lemmikki1", piilota = true, kesto = 0 },
		{ t = 17.0, osa = "Lemmikki2", piilota = true, kesto = 0 },
		{ t = 17.0, osa = "Lemmikki3", piilota = true, kesto = 0 },
		{ t = 17.0, osa = "Lemmikki4", piilota = true, kesto = 0 },
		{ t = 17.0, hahmo = "Thief", nayta = true, kesto = 0 },
		{ t = 17.0, osa = "Pino", nayta = true, kesto = 0 },
		{ t = 17.05, hahmo = "Thief", pitele = "Pino", kasi = "oikea" },
		{ t = 17.2, hahmo = "Thief", juokse = "Varas_Pako", kesto = 3.2 },
		{ t = 17.3, kombo = "tuplakatse", hahmo = "Kettu", kohde = "Jalustat" },
		{ t = 18.3, kamera = "K_Jalustat" },
		{ t = 18.35, teksti = "...while you were gone", tyyli = "meemi", paikka = "keski", kesto = 1.4 },
		-- 19.8 romahdus
		{ t = 19.8, kamera = { kohde = "Kettu", rajaus = "koko", kulma = "ylhaalta" }, liike = "kaari", maara = 70, kesto = 1.8 },
		{ t = 19.8, hahmo = "Kettu", poosi = "polvillaan", napakka = true, kesto = 0.25 },
		{ t = 19.8, hahmo = "Kettu", ilme = "huuto" },
		{ t = 19.9, hahmo = "Kettu", puhu = "NOOOOO", huuto = true, kesto = 1.5 },
		-- 21.6 loppu + kommenttikysymys
		{ t = 21.6, pysayta = 1.4 },
		{ t = 21.6, emoji = "💀", paikka = "keski", kesto = 1.4 },
		{ t = 21.7, teksti = "Steal it back or quit? 👇", tyyli = "meemi", paikka = "ala", kesto = 2.2 },
		-- kansikuvaa varten muna takaisin käteen
		{ t = 23.8, osa = "KultaMuna", nayta = true, kesto = 0 },
		{ t = 23.8, hahmo = "Kettu", pitele = "KultaMuna", kasi = "oikea" },
	},
}
