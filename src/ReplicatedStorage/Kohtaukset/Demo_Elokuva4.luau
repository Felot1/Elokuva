-- PR #21: vanhat oletukset säilyvät. Uusien poosien/istumisen kokeessa lisää asetuksiin:
-- istuinsovitus=2, poosiversio=2, ikTurva=true, sailytaIstuminen=true, alkukuva=true
-- Uusi kameraelo: kameraElo=0.35; kelloon sidottu käsivara: kasivaraKello=true
-- Kameraosan turvakohde: kameraTurva=true + riville kuvakohteet={"Max"}
-- Osittainen poosi säilyttäen: {t=1,hahmo="Max",poosi={paa={15,0,0}},sailyta=true},
-- Viimeistely: asetukset.katseNopeus=180; T.runko(ajat,{elava=true})
-- {t=0,hahmo="Max",poosi="katsoo_puhelinta"},
-- {t=1,hahmo="Max",reaktio="hiki",reaktiotyyli="sarjakuva2d"},
-- {t=3,lumivyory="Lavaste/Irtotavarat",kohde="Max",kesto=1.2},
-- T.rekvisiitta("puhelin",CFrame.new(0,1,0)); L:teksti(osa,"HELLO",{hehku=true})
-- Testaus: T.testiajo("Demo_Elokuva4", {0.3, 3.3}); T.tormaysvahti("Demo_Elokuva4", 0, 4) clientissä.
-- Runko: T.runko({{alku=0,loppu=2,teksti="Hello"}}, {yhdistaLyhyet=true})
-- TARINAKERRONTA 2026-10-13 (opt-in; esimerkit ovat kommentteja, jotta vanha Demo toimii ilman ulkoisia assetteja):
-- MP3: python3 tools/aanen_sanat.py testi.mp3 "KETTU: I was driving|NAINEN: He hit me" --audacity m.txt --srt m.srt
-- Puhemerkki: T.tuoMerkit("0\t1\tKettu|I was driving\n1\t2\tNainen|He hit me") -- puhuja pysyy merkin kentassa.
-- Aihekohteet: T.runko(T.tuoMerkit(...), {kohteet={she="Nainen",cop="Poliisi",dent="Lommo"},hahmo="Kettu",kertoja="Kettu",kertojaSuu=false,ilmeet=true}) -- Nainen puhuttaessa Nainen, Kettu kertojana ilman suu-rivia.
-- { t=1, kamera={kohde="Lommo",rajaus="insertti"},kuvakohteet={"Lommo"} }, -- auton osan/Modelin lommo tayttaa n. 60% 9:16-leveydesta.
-- { t=2, kamera={kohde="Max",rajaus="lahi",kulma="laaja"} }, -- 95 asteen FOV, suuressa kuvassa koko paa nakyy.
-- Kirjasto.KASVOT.shokki=123 -- vain omistajan hyvaksytty ID; numero 123 on paikkamerkki.
-- { t=3, hahmo="Max",kasvot="shokki" }, -- klassisen paan oma shokki-tarra.
-- { t=3.1,hahmo="Max",ilme="shokki" }, -- vaihtaa myos nimetyn kasvotarran, kun klassinen paa ja ID olemassa.
-- { t=3.2,hahmo="Max",punastu=1,kesto=0.8 }, -- punainen paa palaa takaisin, ilman muutosta muissa hahmoissa.
-- { t=3.8,hahmo="Max",punastu=false }, -- palauttaa paan varin heti.
-- T.hahmoLavasteeseen("Nainen","vastapuoli") -- pohja ServerStorage.Hahmopohjat.Vastapuoli.
-- T.hahmoLavasteeseen("Poliisi","poliisi") -- pohja ServerStorage.Hahmopohjat.Poliisi.
-- T.hahmoLavasteeseen("Lapsi","lapsi") -- pohja ServerStorage.Hahmopohjat.Lapsi.
-- T.hahmoLavasteeseen("S1","sivullinen") -- pohja ServerStorage.Hahmopohjat.Sivullinen.
-- { t=4,sivulliset={"S1","S2"},reagoi="nauraa",kesto=1.2,siemen=42 }, -- sivulliset nauravat pienella eri viiveella; Aanilista crowd laughing.
-- { t=5,sivulliset="Ryhma",reagoi="kuvaa",kesto=1 }, -- Modelin lapsihahmot nostavat puhelimen, jos puhelin olemassa; Aanilista shutter.
-- { t=6,hahmo="Lapsi",paita="Sorry ladies I have too much aura",vari="valkoinen",koko=56 }, -- tarkka teksti paidan etupuolella.
-- { t=7,hahmo="Lapsi",paita=false }, -- paitateksti poistuu ja palautus toimii R-uudelleenkaynnistyksessa.
-- Demo: Elokuva v4 -ominaisuudet (testikohtaus LastLoop-lavasteella). Toimii myös esimerkkinä uusista komennoista.
local t = {}
-- Liike-erä: {t=0,hahmo="Max",kavele="Alku",esteet=true,kadet="rauhallinen",askelNopeus=8},
-- {t=2,hahmo="Max",pitele="Lavaste/Laatikko",asento="vyotaro",kasi="auto"},
-- {t=3,hahmo="Max",irrota=true,pudota=true},
-- {t=4,osa="Lavaste/Laatikko",paikkaan="Max.Kasi",kaari=2,kesto=1},
-- Kameraerä: {t=0,kamera={kohde="Max",rajaus="lahi",kehys=true,marginaali=0.1}},
-- Edit: T.kameraKehys("K_Kaksi", {"Max","Commuter"}, {fov=70})
-- Pinnat ja törmäykset (Edit): T.tarkistaPinnat(); T.esikatselePoosit("Max", {"antautuu_valja", "kadet_poskien_viereen"})
-- local L = T.rakentaja("Lavaste_Koe", nil, {erotaPinnat=true})
-- L:huone("Huone", Vector3.new(0,0,0), Vector3.new(16,10,16), {ovi={seina="etu",turvallinen=true,nimi="Ovi"}})
-- T.ovenKaanto("Lavaste_Koe/Huone/Ovi", {-110, 110})
-- Testiajon asetukset: tormaysvahti=true; tulos workspace:GetAttribute("ElokuvaTormaysraportti").
-- { t=0, osa="Lavaste_Koe/Huone/Ovi", kaanna=-110, kesto=0.3 },
-- { t=1, hahmo="Max", poosi="kadet_poskien_viereen", kesto=0.3 },
-- VEGAS CSV: T.aanilista("Demo_Elokuva4") tulostaa kopioitavan CSV:n.
-- Kuvarytmi: return T.tarkistaTeksti("Demo_Elokuva4")
-- Aanen ennakko: T.aanilista("Demo_Elokuva4", {whooshEnnen=0.02})
-- Kameramallin oma kesto/suunta voittaa vain, jos annat ne riville:
-- { t=0, kamera={kohde="Max",rajaus="puoli"}, kameramalli="huono_uutinen", kesto=1.2 },
-- { t=0, kamera={kohde="Max",rajaus="laaja"}, kameramalli="vauhti" },
-- { t=0, kamera={kohde="Max",rajaus="lahi"}, kameramalli="nosto" },
-- { t=7.125, aaniVihje="Kolikko putoaa lattialle", aaniHaku="coin drop on tile", kesto=0.4 },
-- Eloisuus: { t=0, hahmo="Max", persoona="hermostunut" },
-- { t=1, hahmo="Max", ele="aivastus" }, { t=3, hahmo="Max", ele="lasit_alas" },
-- { t=4, hahmo="Max", kavele={"Alku","Juliste_Eteen"}, kaaret=1.2, kesto=3 },
-- { t=8, hahmo="Max", ele="syo_silmukka" }, { t=10, hahmo="Max", ele=false },
-- Uuden videon pohja Editissä: T.lavastepaketti("kauppakeskus", {paikka=Vector3.new(0,0,0)})
-- T.hahmoLavasteeseen("Kettu","paahenkilo"); T.hahmoLavasteeseen("Vartija","vartija")
-- { t=0, kamera="kauppakeskus_K_Laaja", kuvakohteet={"Kettu","Vartija"} },
-- Lähellä nimettyä Istuin-osaa pelkkä poosi="istuu_rento" sovittaa lantion istuimeen.
-- { t = 4, hahmo = "Max", poosi = "istuu_rento", kesto = 0.4 },
-- { t = 8, hahmo = "Max", irrota = true, valo = false }, -- myöhempien kuvien jatkuvuusraportti
-- Tarkoituksella taustalle jäävä rekvisiitta: irrota=true, jatkuvuus=false.
-- Kameraosan aiotut hahmot: { t = 4, kamera = "K_Kaksi", kuvakohteet = { "Max", "Commuter" } },
-- Client-attribuutit: ElokuvaKuvasarja=true + ElokuvaUudelleen; seuraava otos: ElokuvaKuvasarjaSeuraava=true.
-- Ääneen sidottu osio: asetukset.merkit = { Locked = 14.53 }
-- { osio = "Takauma", t = "@Locked", tapahtumat = {
--     { t = 0, kamera = { kohde = "Max", rajaus = "lahi" } },
--     { t = 0.1, hahmo = "Max", ilme = "shokki" },
-- } },
-- T.kohtaus("Uusi", T.runko(T.tuoMerkit("0\t1.5\tI was scared\n1.6\t3\tI ran"), { hahmo = "Max" }))
-- Oikean tuolin esimerkki (vaihda istuinosan nimi oman lavasteesi nimeksi):
-- { t = 4, hahmo = "Max", istu = "Tuoli_K/Istuin", asento = "lepotuoli", kesto = 0.5 },
-- { t = 6, hahmo = "Max", ele = "haukottelee" }, -- jalat säilyvät istumapohjassa
-- { t = 8, hahmo = "Max", poosi = false }, -- takaisin lepotuolipohjaan
-- { t = 9, hahmo = "Max", nouse = true },
local function L(r) for _, x in ipairs(r) do table.insert(t, x) end end

L({
	-- alku: vilkutus ja puhe
	{ t = 0, hahmo = "Max2", piilota = true },
	{ t = 0, hahmo = "Max", siirra = "Alku" },
	{ t = 0, hahmo = "Commuter", siirra = "Juliste_Eteen" },
	{ t = 0, hahmo = "Commuter", kaanny = "Max" },
		{ t = 0, kamera = { kohde = "Max", rajaus = "puoli", kulma = "vino" }, kameramalli = "koukku" },
	{ t = 0.1, haivytys = "auki", kesto = 0.4 },
	{ t = 0.3, hahmo = "Max", ele = "vilkuttaa" },
	{ t = 0.3, hahmo = "Max", ilme = "hymy" },
	{ t = 0.6, hahmo = "Max", puhu = "Hi! New tools today.", kesto = 1.6 },
	{ t = 1.9, hahmo = "Max", poosi = "osoita", ennakointi = true, pida = 0.2 }, -- ennakointi: vastaliike + ylilyönti

	-- lähikuva, katse kameraan, vine boom
		{ t = 2.2, kamera = { kohde = "Max", rajaus = "lahi", kulma = "edesta" }, kameramalli = "tajuaa", siirtyma = "pyyhkaisy_oikea" },
	{ t = 2.4, hahmo = "Max", katse = "kamera" },
	{ t = 2.6, hahmo = "Max", kombo = "vineboom", ilme = "shokki", katse = "kamera", reaktio = "!", aani = "ding" },
	{ t = 2.6, hahmo = "Max", poosi = "kadet_poskille", kesto = 0.15, napakka = true },

	-- olan yli, zombi lähestyy
		{ t = 4.0, kamera = { yli = "Max", kohde = "Commuter", rajaus = "puoli" }, kameramalli = "paljastus" },
	{ t = 4.0, hahmo = "Max", poosi = false },
	{ t = 4.0, hahmo = "Max", katse = false },
	{ t = 4.0, hahmo = "Max", ilme = "normaali" },
	{ t = 4.1, hahmo = "Commuter", kavele = "Max", nopeus = 10 },
	{ t = 4.1, hahmo = "Commuter", poosi = "zombi_kadet", kesto = 0.4 },
	{ t = 4.1, hahmo = "Commuter", ilme = "karmiva" },
	{ t = 5.4, hahmo = "Commuter", puhu = "Braaains...", kesto = 1.2, huuto = true },

	-- lyönti, ragdoll ja räjähdys
		{ t = 6.6, kamera = { kohde = "Commuter", rajaus = "laaja", kulma = "vino_vasen" }, kameramalli = "kaari", huippu = true },
	{ t = 6.8, hahmo = "Max", ele = "lyo" },
	{ t = 7.0, hahmo = "Commuter", ragdoll = true, isku = "Max", voima = 22 },
	{ t = 7.0, kombo = "isku" },
	{ t = 7.0, kombo = "iskuruutu" }, -- anime-isku: hitstop + iskuruudut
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
	{ t = 17.7, hahmo = "Max", siirra = "Alku", leikkauksessa = true },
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
	-- valvontakamera ja pizzapala (kiila-muotoinen esine)
	{ t = 39.0, valvonta = "03:00 AM", nimi = "CAM 2" },
	{ t = 39.0, filtteri = "yonako", kesto = 0 },
	{ t = 39.1, hahmo = "Max", ota = "pizzapala", kasi = "vasen" },
	{ t = 39.55, valvonta = false },
	{ t = 39.55, filtteri = false, kesto = 0 },
	{ t = 39.6, hahmo = "Max", ota = false },
	-- Esine pois näkyvistä valoineen (hahmo pysyy näkyvissä):
	-- { t = 39.6, hahmo = "Max", irrota = true, piilota = true, valo = false },
	-- elävä kamera (asetuksissa) ja kahden hahmon kosketus
	{ t = 39.8, hahmo = "Max2_1", kavele = "Max", lahelle = 3 },
	{ t = 39.8, hahmo = "Max2_1", poosi = false },
		{ t = 40.2, kamera = { kohde = "Max", rajaus = "koko", kulma = "sivulta" }, kameramalli = "valvonta" },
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

	-- v4.5: sarjakuvavalaistus + ääriviivat, ryhmäkuva + kaari, liukuva tarkennus, eepos (kaistat), tuplakatse, glitch, istu/nouse + nosto, katse kameraan
	{ t = "+1.2", valaistus = "sarjakuva", kesto = 0 },
	{ t = "+0", hahmo = "Max", siirra = "Juliste_Eteen" },
	{ t = "+0", hahmo = "Max", kaanny = "Max2_1", kesto = 0 },
	{ t = "+0", hahmo = "Max2_1", kaanny = "Max", kesto = 0 },
	{ t = "+0", hahmo = { "Max", "Max2_1" }, aariviiva = true },
	{ t = "+0", kamera = { kohde = { "Max", "Max2_1" } }, liike = "kaari", kesto = 3, tarkennus = "Max2_1" },
	{ t = "+0.1", haivytys = "auki", kesto = 0.4 },
	{ t = "+0.3", hahmo = "Max2_1", puhu = "Bro... why do we have outlines now?" },
	{ jalkeen = 0.2, tarkennus = "Max", liuku = 0.6 },
	{ t = "+0.3", hahmo = "Max", puhu = "It's called STYLE.", ilme = "omahyvainen" },
	{ t = "+0", kombo = "eepos", kesto = 2 },
	{ jalkeen = 0.4, kamera = { kohde = "Max", rajaus = "lahi", kulma = "vino" } },
	{ t = "+0", kombo = "tuplakatse", hahmo = "Max", kohde = "Max2_1" },
	{ t = "+0.6", efekti = "glitch", kesto = 0.5 },
	{ t = "+1.4", kamera = { kohde = "Max", rajaus = "koko", kulma = "vino" }, liike = "nosto", kesto = 2.5 },
	{ t = "+0", hahmo = "Max", istu = true, asento = "istuu_maassa" },
	{ t = "+0.6", hahmo = "Max", puhu = "I need to sit down." },
	{ t = "+0", hahmo = "Max", ele = "hengastyy" },
	{ jalkeen = 0.3, hahmo = "Max", nouse = true },
	{ t = "+0.5", kamera = { kohde = "Max", rajaus = "puoli", kulma = "edesta" } },
	{ t = "+0", kombo = "kameraan", hahmo = "Max" },
	{ t = "+2", haivytys = "mustaan", kesto = 0.8 },

	-- v4.6: vierellä kävely (walk and talk) + kulkeva ryhmäkuva, vaeltavat taustahahmot, viivästynyt reaktio, makaaminen
	{ t = "+1.2", valaistus = "elokuva", kesto = 0 },
	{ t = "+0", hahmo = "Max", siirra = "Alku" },
	{ t = "+0", hahmo = "Max2_1", siirra = "Alku" },
	{ t = "+0", hahmo = "Max2_*", vaella = true, sade = 9 },
	{ t = "+0", hahmo = "Max2_1", vierella = "Max", puoli = "oikea" },
	{ t = "+0", kamera = { kohde = { "Max", "Max2_1" }, seuraa = true } },
	{ t = "+0.1", haivytys = "auki", kesto = 0.4 },
	{ t = "+0.3", hahmo = "Max", kavele = "Juliste_Eteen" },
	{ t = "+0.4", hahmo = "Max2_1", puhu = "So... we just walk and talk now?" },
	{ jalkeen = 0.3, hahmo = "Max", puhu = "Yeah. It's called cinema." },
	{ jalkeen = 0.4, kamera = { kohde = "Max2_1", rajaus = "lahi", kulma = "vino" } },
	{ t = "+0", kombo = "tajuaa_hitaasti", hahmo = "Max2_1", kohde = "Max", kesto = 1.4 },
	{ t = "+2", kamera = { kohde = "Max", rajaus = "koko", kulma = "vino" }, liike = "nosto", kesto = 2 },
	{ t = "+0", hahmo = "Max", makaa = true },
	{ t = "+0.8", hahmo = "Max", puhu = "Too much cinema." },
	{ jalkeen = 0.5, hahmo = "Max", nouse = true },
	{ t = "+0.8", hahmo = "Max2_*", vaella = false },
	{ t = "+0", haivytys = "mustaan", kesto = 0.8 },
})

-- Kameraliikkeet 2026-10-05: kaikki käyttävät kohtauskelloa; uusi leikkaus lopettaa liikkeen.
L({
	{ t = "+1", haivytys = "auki", kesto = 0.2 },
	{ t = "+0", seuranta = "Max", seurantaViive = 0.18, etaisyys = Vector3.new(0,3,10), drift = false },
	{ t = "+0", hahmo = "Max", kavele = "Alku", kesto = 2 },
	{ t = "+2.2", kamera = { kohde = "Max", rajaus = "puoli" }, kaariajo = 30, kesto = 2, drift = false },
	{ t = "+2.2", kamera = { kohde = "Max", rajaus = "puoli" }, pushIn = 0.2, kesto = 1.5 },
	{ t = "+1.7", kamera = { kohde = "Max", rajaus = "lahi" }, pullOut = 0.3, kesto = 1.5 },
	{ t = "+1.7", whipPan = { alku = "Max", loppu = "Max2_1" }, kesto = 0.25, drift = false },
	{ t = "+0.7", kamera = { kohde = "Max", rajaus = "puoli" }, pushIn = 0.25,
		kesto = 2, tyyli = "Linear", nopeusramppi = { alku = 0.2, loppu = 2 } },
	{ t = "+2.2", kamera = { kohde = "Max", rajaus = "puoli" }, dollyZoom = 1.5, kohde = "Max", kesto = 1.5 },
	{ t = "+1.7", kamera = { kohde = "Max", rajaus = "puoli" }, drift = 0.35 },
	-- Osanimet vaihdetaan oman lavasteen kameraosiin. Saman rivin kaari on nastoja alkukameran suunnassa.
	-- { t = "+2", kamera = "K2", liuku = 1.2, tyyli = "Quad", suunta = "In", kaari = Vector3.new(2,1,0) },
	-- { t = "+2", kamera = "K1", liuku = 1.2, tyyli = "Sine", suunta = "Out", kaari = 1 },
	-- { t = "+2", kamera = "K2", liuku = 1.2, tyyli = "Sine", suunta = "InOut", kaari = 1 },
	{ t = "+2", haivytys = "mustaan", kesto = 0.5 },
})

return {
		asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = true, automaattinen = 1, kasivara = 0.25, tyylipohja = "foxblox",
		siansaksa = true, kuuntelijat = true, elavakamera = true, puhe_eleet = true,
		otsikko = "Elokuva v4 <font color='#FF3B3B'>test demo</font>",
		laatu = 2, -- elävämpi animaatio (lomitus, hengitys, silmät, pehmeä kävely ja tärähdys)
		kansikuva = { teksti = "NEW *TOOLS*", emoji = "🔥" } }, -- thumbnail videon loppuun (paras hetki valitaan itse)
	tapahtumat = t,
}
