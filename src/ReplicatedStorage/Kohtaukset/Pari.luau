-- "Find a partner" – koulumeemi (n. 15 s). Hahmot: Max (Kettu), Leo, Tyler, Noah, Mia, Emma, Zoe, Ope.
return {
	asetukset = { pystyruutu = true, kellonaika = 10, aloitaMustasta = false, fov = 70, automaattinen = 2,
		idle = true, kasivara = 0.25, otsikkotila = 0.14,
		otsikko = "When the teacher says <font color='#FFD400'>\"find a partner\"</font>", otsikkotyyli = "tiktok",
		rapytys = true, huulet = true, automaattitarkennus = true },
	tapahtumat = {
		-- Oppilaat istuvat koko videon (pohja = eleet tehdään istuma-asennon päälle)
		{ t = 0, hahmo = { "Max", "Leo", "Tyler", "Noah", "Mia", "Emma", "Zoe" }, poosi = "istuu_rento", pohja = true, kesto = 0 },

		-- 1) Ope taululla (koukku)
		{ t = 0, kamera = { kohde = "Ope", rajaus = "puoli", kulma = "vino" } },
		{ t = 0.1, hahmo = "Ope", poosi = "osoita_ylos", napakka = true, pida = 1.1, ilme = "hymy" },
		{ t = 0.15, hahmo = "Ope", puhu = "Alright class... find a partner!", kesto = 1.3, tekstitys = true, nimi = "Teacher" },
		{ t = 0.9, zoomi = 1.15, kesto = 0.1 },

		-- 2) Max vilkaisee Leota
		{ t = 1.4, kamera = { kohde = "Max", rajaus = "lahi", suunta = 50 }, ajo = 0.4, kesto = 1.1 },
		{ t = 1.5, hahmo = "Max", katse = "Leo", ilme = "omahyvainen" },
		{ t = 1.9, hahmo = "Max", reaktio = "silmat" },

		-- 3) Leo katsoo takaisin
		{ t = 2.4, hahmo = "Leo", katse = "Max", ilme = "virne" },
		{ t = 2.5, kamera = { kohde = "Leo", rajaus = "lahi", suunta = -50 }, siirtyma = "pyyhkaisy_oikea" },
		{ t = 2.95, hahmo = "Leo", ele = "nyokkaa", kerrat = 2 },

		-- 4) Leon silmin: Max nyökkää – diili
		{ t = 3.5, kamera = { pov = "Leo", kohde = "Max" }, zoomi = 2.0, kesto = 0.15 },
		{ t = 3.55, hahmo = "Max", ele = "nyokkaa", kerrat = 2, ilme = "virne" },
		{ t = 3.9, emoji = "🤝", paikka = "keski", koko = 0.3, kesto = 0.7, aani = "ding" },

		-- Muut parit muodostuvat (näkyy kohdassa 7)
		{ t = 4.3, hahmo = "Noah", katse = "Mia", ilme = "hymy" },
		{ t = 4.3, hahmo = "Mia", katse = "Noah", ilme = "hymy" },
		{ t = 4.3, hahmo = "Emma", katse = "Zoe", ilme = "naurava" },
		{ t = 4.3, hahmo = "Zoe", katse = "Emma", ilme = "hymy" },

		-- 5) Tyler vie Leon
		{ t = 4.6, kamera = "K_LeoTyler" },
		{ t = 4.6, hahmo = "Tyler", katse = "Leo", ilme = "virne" },
		{ t = 4.85, hahmo = "Tyler", puhu = "Bro. Partners?", kesto = 1.0, tekstitys = true, nimi = "Tyler" },
		{ t = 5.0, hahmo = "Leo", katse = "Tyler", ilme = "hymy" },
		{ t = 5.6, kamera = { kohde = "Leo", rajaus = "lahi", suunta = 40 } },
		{ t = 5.75, hahmo = "Leo", puhu = "Bet!", kesto = 0.8, tekstitys = true, nimi = "Leo" },
		{ t = 6.1, kamera = "K_LeoTyler" },
		{ t = 6.1, hahmo = "Leo", poosi = "tuuletus_v", napakka = true, pida = 0.8, aani = "litsahdys" },
		{ t = 6.1, hahmo = "Tyler", poosi = "tuuletus", napakka = true, pida = 0.8 },

		-- 6) Max tajuaa
		{ t = 6.6, kamera = { kohde = "Max", rajaus = "erlahi", kulma = "edesta" } },
		{ t = 6.6, kombo = "vineboom" },
		{ t = 6.6, hahmo = "Max", katse = "kamera", ilme = "shokki", reaktio = "!!" },

		-- 7) Kaikilla on jo pari – ope lähtee kävelemään rivin 2 taakse
		{ t = 7.3, hahmo = "Ope", kavele = { "Ope_Kaytava1", "Ope_Kaytava2", "Ope_Takana1", "Ope_Takana" }, nopeus = 11 },
		{ t = 7.6, kamera = "K_Pari1", siirtyma = "pyyhkaisy_vasen" },
		{ t = 7.65, hahmo = { "Noah", "Mia" }, ele = "nyokkaa", kerrat = 2 },
		{ t = 8.1, hahmo = { "Emma", "Zoe" }, katse = "kamera", ilme = "omahyvainen" },
		{ t = 8.2, kamera = "K_Pari2", siirtyma = "pyyhkaisy_oikea" },
		{ t = 8.25, hahmo = "Emma", ele = "nyokkaa", kerrat = 2 },
		{ t = 8.3, hahmo = "Zoe", puhu = "Obviously.", kesto = 0.6, tekstitys = true, nimi = "Zoe" },

		{ t = 8.75, hahmo = { "Emma", "Zoe" }, katse = false },

		-- 8) Surullinen hetki – ope ilmestyy Maxin taakse
		{ t = 8.8, kamera = { kohde = "Max", rajaus = "lahi", kulma = "edesta" }, ajo = 0.5, kesto = 2 },
		{ t = 8.8, hahmo = "Max", ilme = "suru", katse = false },
		{ t = 8.8, filtteri = "kylma", kesto = 0.4 },
		{ t = 8.9, teksti = "*sad violin music*", paikka = "ala", tyyli = "tekstitys", kesto = 1.5 },
		{ t = 9.2, hahmo = "Max", efekti = "kyyneleet" },

		-- 9) Paljastus: Max etualalla, ope seisoo takana
		{ t = 10.7, filtteri = false, kesto = 0.15 },
		{ t = 10.7, kamera = "K_Paljastus" },
		{ t = 10.75, zoomi = 1.2, kesto = 0.1 },
		{ t = 10.7, aani = "boom" },
		{ t = 10.7, hahmo = "Ope", poosi = "kadet_lanteille", napakka = true, ilme = "naurava", katse = "Max" },
		{ t = 10.75, hahmo = "Max", katse = "kamera", ilme = "pelko", reaktio = "!!" },
		{ t = 10.8, hahmo = "Max", vapina = 0.5, kesto = 0.6 },

		-- 10) Ope: "Looks like you're with ME!"
		{ t = 11.35, hahmo = "Max", katse = false },
		{ t = 11.4, kamera = { kohde = "Ope", rajaus = "lahi", suunta = 45, korkeus = -10 } },
		{ t = 11.45, hahmo = "Ope", suu = 1.3 },
		{ t = 11.45, teksti = "LOOKS LIKE YOU'RE WITH <font color='#FF2B2B'>ME!</font>", paikka = "ala", tyyli = "meemi", kesto = 1.4, pop = true },

		-- 11) Loppukuva: ope ahtautuu Maxin viereen
		{ t = 12.9, hahmo = "Ope", siirra = "Ope_Tuoli" },
		{ t = 12.9, hahmo = "Ope", poosi = "istuu_rento", pohja = true, kesto = 0 },
		{ t = 12.9, kamera = "K_Loppu" },
		{ t = 12.9, hahmo = "Max", katse = "kamera", ilme = "tylsistynyt" },
		{ t = 12.95, hahmo = "Ope", katse = "Max", ilme = "naurava" },
		{ t = 13.2, hahmo = "Ope", ele = "vilkuttaa" },
		{ t = 13.9, kombo = "meemiloppu", emoji = "💀", kesto = 1.3 },
	},
}
