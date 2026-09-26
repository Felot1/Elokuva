-- Demo: Elokuva v4 -ominaisuudet (testikohtaus LastLoop-lavasteella). Toimii myös esimerkkinä uusista komennoista.
local t = {}
local function L(r) for _, x in ipairs(r) do table.insert(t, x) end end

L({
	-- alku: vilkutus ja puhe
	{ t = 0, hahmo = "Max2", piilota = true },
	{ t = 0, hahmo = "Max", siirra = "Alku" },
	{ t = 0, hahmo = "Commuter", siirra = "Juliste_Eteen" },
	{ t = 0, hahmo = "Commuter", kaanny = "Max" },
	{ t = 0, kamera = { kohde = "Max", rajaus = "puoli", kulma = "vino" } },
	{ t = 0.1, haivytys = "auki", kesto = 0.4 },
	{ t = 0.3, hahmo = "Max", ele = "vilkuttaa" },
	{ t = 0.3, hahmo = "Max", ilme = "hymy" },
	{ t = 0.6, hahmo = "Max", puhu = "Hi! New tools today.", kesto = 1.6 },

	-- lähikuva, katse kameraan, vine boom
	{ t = 2.2, kamera = { kohde = "Max", rajaus = "lahi", kulma = "edesta" }, siirtyma = "pyyhkaisy_oikea" },
	{ t = 2.4, hahmo = "Max", katse = "kamera" },
	{ t = 2.6, kombo = "vineboom" },
	{ t = 2.6, hahmo = "Max", ilme = "shokki", reaktio = "!" },
	{ t = 2.6, hahmo = "Max", poosi = "kadet_poskille", kesto = 0.15, napakka = true },

	-- olan yli, zombi lähestyy
	{ t = 4.0, kamera = { yli = "Max", kohde = "Commuter", rajaus = "puoli" } },
	{ t = 4.0, hahmo = "Max", poosi = false },
	{ t = 4.0, hahmo = "Max", katse = false },
	{ t = 4.0, hahmo = "Max", ilme = "normaali" },
	{ t = 4.1, hahmo = "Commuter", kavele = "Max", nopeus = 10 },
	{ t = 4.1, hahmo = "Commuter", poosi = "zombi_kadet", kesto = 0.4 },
	{ t = 4.1, hahmo = "Commuter", ilme = "karmiva" },
	{ t = 5.4, hahmo = "Commuter", puhu = "Braaains...", kesto = 1.2, huuto = true },

	-- lyönti, ragdoll ja räjähdys
	{ t = 6.6, kamera = { kohde = "Commuter", rajaus = "laaja", kulma = "vino_vasen" } },
	{ t = 6.8, hahmo = "Max", ele = "lyo" },
	{ t = 7.0, hahmo = "Commuter", ragdoll = true, isku = "Max", voima = 22 },
	{ t = 7.0, kombo = "isku" },
	{ t = 7.0, efekti = "rajahdys", paikka = "Commuter", koko = 0.6 },

	-- pysäytyskuva
	{ t = 8.2, kombo = "pysaytyskuva", kesto = 1.2 },
	{ t = 8.2, teksti = "Me after one punch:", tyyli = "meemi", paikka = "keski", kesto = 1.2, pop = true },

	-- joukko
	{ t = 9.5, valikortti = "MEANWHILE...", kesto = 1.0 },
	{ t = 10.5, joukko = "Max2", maara = 8, paikka = "Juliste_Ohi", sade = 5, kohti = "Max" },
	{ t = 10.5, kamera = { kohde = "Max", rajaus = "koko", kulma = "takaa" } },
	{ t = 10.6, hahmo = "Max2_*", kavele = "Max", nopeus = 7, porrastus = 0.1 },
	{ t = 10.6, hahmo = "Max2_*", poosi = "zombi_kadet", kesto = 0.3 },
	{ t = 11.2, hahmo = "Max", kaanny = "kamera", kesto = 0.3 },
	{ t = 11.5, kamera = { kohde = "Max", rajaus = "lahi", kulma = "ala" } },
	{ t = 11.5, kallistus = 12 },
	{ t = 11.5, hahmo = "Max", vapina = 0.7, ilme = "kauhu" },
	{ t = 11.5, filtteri = "kauhu", kesto = 0.3 },
	{ t = 11.6, hahmo = "Max", reaktio = "kauhu" },

	-- hyppy, hehku, voitto, hidastus
	{ t = 13.0, kallistus = 0 },
	{ t = 13.0, filtteri = false, kesto = 0.2 },
	{ t = 13.0, hahmo = "Max", vapina = 0 },
	{ t = 13.0, kamera = { kohde = "Max", rajaus = "koko", kulma = "vino" }, siirtyma = "zoomi" },
	{ t = 13.2, hahmo = "Max", hohto = "sininen", kesto = 0.4 },
	{ t = 13.2, hahmo = "Max", efekti = "aura", kesto = 2 },
	{ t = 13.4, hahmo = "Max", hyppaa = 5, kesto = 0.8, poly = true },
	{ t = 13.4, aani = "hyppy" },
	{ t = 14.3, hahmo = "Max", poosi = "voitto", kesto = 0.2, napakka = true },
	{ t = 14.3, hahmo = "Max", ilme = "virne" },
	{ t = 14.3, efekti = "shokkiaalto", paikka = "Max" },
	{ t = 14.3, efekti = "konfetti", paikka = "Max" },
	{ t = 14.4, hidastus = 0.25, kesto = 1.2, liuku = 0.2 },
	{ t = 14.4, vauhtiviivat = true, kesto = 1.6 },

	-- meemiloppu
	{ t = 15.2, kombo = "meemiloppu", emoji = "😎", kesto = 2 },
	{ t = 15.3, haivytys = "mustaan", kesto = 2.2 },

	-- v4.1: tavutettu puhe + siansaksa, kuuntelija, reaktiokombot, valaistuksen vaihto, kasvovalo
	{ t = 17.8, valaistus = "ilta", kesto = 0 },
	{ t = 17.8, hahmo = "Max", siirra = "Alku" },
	{ t = 17.8, hahmo = "Max", poosi = false, kesto = 0 },
	{ t = 17.8, hahmo = "Max", ilme = "normaali" },
	{ t = 17.8, hahmo = "Max", kasvovalo = true },
	{ t = 17.8, kamera = { kohde = "Max", rajaus = "puoli", kulma = "vino" } },
	{ t = 17.9, haivytys = "auki", kesto = 0.5 },
	{ t = 18.2, hahmo = "Max", puhu = "Wait... is this REALLY new?", kirjoitus = true },
	{ t = 18.2, hahmo = "Max", ele = "selittaa" },
	{ t = 20.3, kombo = "tajuaa", hahmo = "Max" },
	{ t = 21.2, kamera = { kohde = "Max", rajaus = "lahi", kulma = "edesta" }, siirtyma = "pyyhkaisy_vasen" },
	{ t = 21.3, kombo = "sus", hahmo = "Max", kesto = 0.8 },
	{ t = 22.4, hahmo = "Max", puhu = "Hmm.", ajatus = true, kesto = 1.2 },
	{ t = 22.4, hahmo = "Max", reaktio = "?", puoli = "vasen" },
	{ t = 23.8, valaistus = "yo", kesto = 1.5 },
	{ t = 23.8, kombo = "juoni", hahmo = "Max" },
	{ t = 24.4, hahmo = "Max", puhu = "Hehehe!", siansaksa = "hirvio", huuto = true },
	{ t = 26.2, haivytys = "mustaan", kesto = 0.8 },

	-- v4.2: pehmeä liike (ennakko, jatkoliike, pehmeä kävely), arkieleet, sanoittainen tekstitys
	{ t = 27.2, valaistus = "elokuva", kesto = 0 },
	{ t = 27.2, hahmo = "Max", siirra = "Alku" },
	{ t = 27.2, kamera = { kohde = "Max", rajaus = "koko", kulma = "vino" } },
	{ t = 27.3, haivytys = "auki", kesto = 0.4 },
	{ t = 27.4, teksti = "When you finally understand the homework", sanoittain = 3, tahti = 0.28 },
	{ t = 27.6, hahmo = "Max", ele = "raapii_paata" },
	{ t = 29.0, hahmo = "Max", poosi = "voitto", ennakko = true, napakka = true, pida = 0.8 },
	{ t = 29.0, hahmo = "Max", ilme = "innoissaan" },
	{ t = 30.4, hahmo = "Max", hyppaa = 3, kesto = 0.6, ennakko = true },
	{ t = 31.4, hahmo = "Max", kavele = "Juliste_Eteen", kavelytyyli = "ylpea" },
	{ t = 31.4, kamera = { kohde = "Max", rajaus = "amerikkalainen", kulma = "sivulta", seuraa = true } },
	{ t = 33.5, hahmo = "Max", ele = "hengastyy" },
	{ t = 34.8, hahmo = "Max", esittely = "MAX", teksti = "survived homework", kesto = 1.4 },
	{ t = 36.4, hahmo = "Max", ota = "muki" },
	{ t = 36.5, hahmo = "Max", ele = "juo" },
	{ t = 38.2, hahmo = "Max", ota = "miekka" },
	{ t = 38.6, hahmo = "Max", ele = "lyo" },
	{ t = 38.8, efekti = "iskuruutu" },
	{ t = 39.6, hahmo = "Max", ota = false },
	-- elävä kamera (asetuksissa) ja kahden hahmon kosketus
	{ t = 39.8, hahmo = "Max2_1", kavele = "Max", lahelle = 3 },
	{ t = 39.8, hahmo = "Max2_1", poosi = false },
	{ t = 40.2, kamera = { kohde = "Max", rajaus = "koko", kulma = "sivulta" } },
	{ t = 41.6, hahmo = "Max", kaanny = "Max2_1", kesto = 0.3 },
	{ t = 42.0, kombo = "ylavitonen", hahmo = "Max", toinen = "Max2_1" },
	{ t = 43.0, viesti = "where are you??", lahettaja = "Mom" },
	{ t = 44.0, viesti = "..." , oma = true },
	{ t = 45.2, viesti = "at school 😇", oma = true },
	{ t = 46.2, viesti = "your school called.", lahettaja = "Mom" },
	{ t = 47.4, viestit = false },
	{ t = 47.6, haivytys = "mustaan", kesto = 0.8 },

	-- v4.4: oikea puhe (TTS, rivikohtaiset äänet), jalkeen-ajoitus, kertoja, puhelinsuodin, vertigo, tekstitys sanoittain
	{ t = 48.6, hahmo = "Max", siirra = "Alku" },
	{ t = 48.6, hahmo = "Max", ilme = "normaali" },
	{ t = 48.6, kamera = { kohde = "Max", rajaus = "puoli", kulma = "vino" } },
	{ t = 48.7, haivytys = "auki", kesto = 0.4 },
	{ t = 48.8, kertoja = "This is Max. Today he got a real voice.", tts = "juontaja" },
	{ jalkeen = 0.3, hahmo = "Max", puhu = "Wait... I can TALK now?!", tts = "us_mies", ilme = "yllattynyt" },
	{ t = "+0", hahmo = "Max", ele = "selittaa" },
	{ jalkeen = 0.2, kamera = { kohde = "Max", rajaus = "lahi", kulma = "edesta" }, vertigo = 1.8, kesto = 1.4 },
	{ t = "+0", hahmo = "Max", ilme = "shokki" },
	{ t = "+1.6", hahmo = "Max2_1", puhu = "Bro, you always could.", tts = "sigma", suodin = "puhelin" },
	{ jalkeen = 0.3, hahmo = "Max", puhu = "Hehe... oops 💀", lausu = "Hehe... oops", tts = "orava", tekstitys = "sanoittain" },
	{ jalkeen = 0.2, hahmo = "Max", ilme = "nolo", reaktio = "hiki" },
	{ t = "+1", haivytys = "mustaan", kesto = 0.8 },
})

return {
	asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = true, automaattinen = 1, kasivara = 0.25,
		siansaksa = true, kuuntelijat = true, elavakamera = true, puhe_eleet = true,
		otsikko = "Elokuva v4 <font color='#FF3B3B'>test demo</font>" },
	tapahtumat = t,
}
