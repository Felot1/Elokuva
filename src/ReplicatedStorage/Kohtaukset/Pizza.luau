-- "Someone Kept Eating My Pizza… So I Hid a Camera" – kertojavideo (n. 29 s). Kertojan ääni (ElevenLabs, 26.9 s) ja tekstitys lisätään editissä.
-- Lavaste: olohuone + keittiö, Lavaste_Pizza = avattava jääkaappi (JaakaappiOvi, Jaakaappivalo), pizza 8 palaa (PizzaPala1–8), lappu "THANKS :)".
-- Jääkaappikamera K_Jaakaappi (puhelin jääkaapin perällä) + valvonta-kehys. Yöllä Ketulla ei ole aurinkolaseja (silmät kiinni näkyvät).
-- Koukku: ruutu 0 = mummo tuijottaa suoraan kameraan ja ottaa toisen palan (ennakko 3 AM -kohtauksesta); loppu: mummo iskee silmää -> looppi alkuun.
-- Jääkaappi on leveä kaksiovinen (JaakaappiOvi = vasen, JaakaappiOvi2 = oikea), jotta hahmojen kädet mahtuvat sisään seiniin osumatta.
-- Jokainen hahmo avaa ovet itse: leikkaus kiinni oleviin oviin -> ovet aukeavat -> hahmo astuu Jaakaappi_Taka-pisteestä (askel taaempana)
-- eteen. Ovet pyyhkivät jääkaapin edustan, joten kukaan ei seiso edessä ovien kääntyessä (Taka on kaarien ulkopuolella); auki ovet
-- kääntyvät jääkaapin kyljille.
-- Kohtausten alut ovat taulukossa A, sovitettu kertojan äänen lauseisiin (video ja ääni alkavat samasta hetkestä).
local V3 = Vector3.new
local JALAT = { oLonkka = { 25, 0, 4 }, oPolvi = { -40, 0, 0 }, oNilkka = { 15, 0, 0 }, vLonkka = { 25, 0, -4 }, vPolvi = { -40, 0, 0 }, vNilkka = { 15, 0, 0 } }
-- kettu = true: vähemmän kumarassa ja pää ylempänä (otsatukka ei peitä silmiä kameran alta)
local function asento(t, kettu)
	local p = { koko = true, maahan = true, vartalo = { kettu and -12 or -20, 0, 0 }, paa = { kettu and 38 or 26, 0, 0 } }
	for k, v in pairs(JALAT) do p[k] = v end
	for k, v in pairs(t or {}) do p[k] = v end
	return p
end
-- kädet reisillä, hieman sisäänpäin (eivät osu jääkaapin kylkiin, hyllyihin eivätkä auki oleviin oviin)
local KADET = { oOlka = { -15, 0, -12 }, vOlka = { -15, 0, 12 }, oKyynar = { 25, 0, 0 }, vKyynar = { 25, 0, 0 } }
local VASEN = { vOlka = { -15, 0, 12 }, vKyynar = { 25, 0, 0 } } -- vapaa vasen käsi samoin
-- kurkistaa jääkaappiin (kasvot kameran eteen)
local KURKISTUS = asento(KADET)
local KURKISTUS_K = asento(KADET, true)
-- kurottaa oikealla kädellä pizzalaatikkoon: käsi palojen yläpuolelle (n. 14.85, 4.35, 4.9), ei laatikon pohjan, reunan eikä hyllyn läpi.
-- Siirto on ylävartalon kehyksessä ja hahmon skaalassa; hahmot ovat eri kokoisia, joten jokaisella on oma.
local function vasemmalla(t) for k, v in pairs(VASEN) do t[k] = v end return t end
-- unissakävelijän vasen käsi pysyy koko ajan edessä (ei heilahda hyllyn eikä laatikon läpi asennosta toiseen)
local VASEN_UNI = { vOlka = { 118, 0, 22 }, vKyynar = { 8, 0, 0 } }
local function unessa(t) for k, v in pairs(VASEN_UNI) do t[k] = v end return t end
local function kurotus(siirto, kettu) return asento(vasemmalla({ oKasi = { kohde = "rinta", siirto = siirto } }), kettu) end
local KUROTUS = { Isa = kurotus(V3(-0.45, 0.83, -1.72)), Aiti = kurotus(V3(-0.45, 1.27, -1.61)), Mummo = kurotus(V3(-0.45, 1.55, -1.63)) }
local KUROTUS_K = asento(unessa({ oKasi = { kohde = "rinta", siirto = V3(-0.45, 1.45, -2.05) } }), true)
-- nosto ennen kurotusta: käsi ensin rinnan korkeudelle, sitten ylhäältä laatikkoon (ei heilahda hyllyn reunan läpi)
local NOSTO = asento(vasemmalla({ oKasi = { kohde = "rinta", siirto = V3(-0.4, 1.2, -1.0) } }))
-- pala suun eteen (haistaa / syö)
local SUU = { kohde = "paa", siirto = V3(0.08, -0.35, -0.62) }
-- (vähemmän kumarassa, jotta kyynärpää ei painu hyllyyn eikä laatikkoon)
local SUULLE = asento(vasemmalla({ oKasi = SUU, vartalo = { -10, 0, 0 } }))
local SUULLE_K = asento(unessa({ oKasi = SUU }), true)
-- syö oikealla ja kurottaa vasemmalla toista palaa (mummo)
-- (vasen käsi pysyy kasvojen alapuolella, ettei se peitä kasvoja kameralta: laatikon etureunan yllä n. (14.7, 4.35), nostossa rinnan edessä)
local SYO_JA_KUROTUS = asento({ oKasi = SUU, vKasi = { kohde = "rinta", siirto = V3(-0.38, 1.08, -2.01) }, vartalo = { -10, 0, 0 } })
local SYO_NOSTO = asento({ oKasi = SUU, vKasi = { kohde = "rinta", siirto = V3(-0.58, 0.64, -1.29) }, vartalo = { -10, 0, 0 } })
-- peukku kameralle (käsi kasvojen vieressä, näkyy taustaa vasten)
local PEUKKU = asento(unessa({ oKasi = { kohde = "paa", siirto = V3(0.8, 0.3, -0.6) } }), true)
-- huojunta unissa (kädet edessä vähän ylöspäin ja sisäänpäin, jotta ne mahtuvat hyllyjen ja seinien väliin)
local function huojunta(z) return asento({ vartalo = { -12, 0, z }, oOlka = { 118, 0, -22 }, oKyynar = { 8, 0, 0 }, vOlka = { 118, 0, 22 }, vKyynar = { 8, 0, 0 } }, true) end
local UNI_KURKISTUS = huojunta(0) -- kurkistaa unissa kädet edessä
-- puhelin illalla: rinnan edessä kävellessä, sitten kasvojen eteen ja jääkaapin perälle laatikon yläpuolelle
-- (käsi kulkee hyllyn ja pizzalaatikon yli, ei niiden läpi)
local PUHELIN_RINTA = { oKasi = { kohde = "rinta", siirto = V3(0.45, 0.5, -0.4) } }
local PUHELIN_NOSTO = asento({ oKasi = { kohde = "rinta", siirto = V3(0.45, 1.3, -0.7) } }, true)
local PUHELIN_PERALLE = asento({ oKasi = { kohde = "rinta", siirto = V3(0.45, 1.7, -1.6) } }, true)
-- puhelin vasemmassa kädessä sohvalla (näyttö kohti kasvoja)
local PUHELIN = { vKasi = { kohde = "rinta", siirto = V3(-0.25, 0.05, -0.9) }, paa = { 4, 0, 0 } }
local NAYTTO_KOHTI = CFrame.Angles(0, math.rad(180), 0) -- puhelimen näyttö Kettuun päin
local UNI = { LeftEyeClosed = 1, RightEyeClosed = 1, JawDrop = 0.15 }
local UNI_HYMY = { LeftEyeClosed = 1, RightEyeClosed = 1, LeftLipCornerPuller = 0.9, RightLipCornerPuller = 0.9, LeftCheekRaiser = 0.5, RightCheekRaiser = 0.5 }
local UNI_POSKET = { LeftEyeClosed = 1, RightEyeClosed = 1, LeftCheekPuff = 1, RightCheekPuff = 1, LipsTogether = 1 }
local TUIJOTUS = { LeftBrowLowerer = 0.7, RightBrowLowerer = 0.7, LipPresser = 0.7, LeftEyeClosed = 0.15, RightEyeClosed = 0.15 }
local LASIT = "Accessory (Black Sunglasses)"
local JK = "K_Jaakaappi"

-- kohtausten alut (s), sovitettu kertojan ääneen (ElevenLabs, 26.9 s). Repliikit alkavat:
-- 0.0 Every night · 1.96 And every morning · 3.94 So last night · 6.54 One A.M. · 7.64 Dad · 8.71 Two A.M. · 9.90 Mom
-- 11.17 Three A.M. · 12.35 Grandma · 13.50 She saw the camera · 14.68 and took two · 15.97 So it's all of them · 17.45 Then I saw
-- 19.28 It was me · 20.42 Sleepwalking · 21.54 I ate the rest · 22.30 wrote the note · 23.24 and gave the camera · 25.15 (huokaus) I've been
local A = { koukku = 0, aamu = 1.75, ilta = 3.9, isa = 6.45, aiti = 8.65, mummo = 11.1, sohva = 15.9, nelja = 18.85, syo = 21.4, lappu = 22.3,
	peukku = 23.55, sohva2 = 25.1, loppu = 26.95 }

local t = {}
local function r(x) table.insert(t, x) end
local function pizza(nakyvat, aika) -- palat 1–8: listassa olevat näkyviin, muut piiloon
	local n = {}
	for _, i in ipairs(nakyvat) do n[i] = true end
	for i = 1, 8 do
		if n[i] then r({ t = aika, osa = "PizzaPala" .. i, nayta = true }) else r({ t = aika, osa = "PizzaPala" .. i, piilota = true }) end
	end
end
-- ovet auki/kiinni (kaanna on suhteellinen, joten tila pidetään tässä; rivit kirjoitetaan aikajärjestyksessä)
local OVI = 160 -- auki ovet kääntyvät jääkaapin kyljille, eivätkä osu edessä seisovaan
local oviAuki = false -- Studiossa ovet ovat kiinni
local function ovi(aika, auki, kesto)
	if auki == oviAuki then return end
	oviAuki = auki
	r({ t = aika, osa = "JaakaappiOvi", kaanna = auki and -OVI or OVI, kesto = kesto or 0 })
	r({ t = aika, osa = "JaakaappiOvi2", kaanna = auki and OVI or -OVI, kesto = kesto or 0 })
	if auki then
		r({ t = aika, valot = "Jaakaappivalo", sytyta = true })
	else
		r({ t = aika + (kesto or 0), valot = "Jaakaappivalo", sammuta = true })
	end
end
-- hahmo avaa ovet: s = leikkaus (ovet kiinni, hahmo odottaa Jaakaappi_Taka-pisteessä), o = ovien aukeaminen (oletus s+0.12).
-- Ovet aukeavat o…o+0.3, hahmo astuu eteen o+0.28 ja on perillä n. o+0.58. Palauttaa o.
local function avaa(s, hahmo, opt)
	opt = opt or {}
	local o = opt.o or (s + 0.12)
	r({ t = s + 0.01, hahmo = hahmo, siirra = "Jaakaappi_Taka" })
	r({ t = s + 0.01, hahmo = hahmo, poosi = opt.poosi or false, kesto = 0 }) -- kädet alhaalla, kun ovet kääntyvät
	if opt.ilme then r({ t = s + 0.01, hahmo = hahmo, ilme = opt.ilme, kesto = 0 }) end
	ovi(o, true, 0.3)
	r({ t = o + 0.28, hahmo = hahmo, kavele = "Jaakaappi_Eteen", kesto = opt.kesto or 0.3, kavelytyyli = opt.tyyli, reitinhaku = false })
	return o
end
-- vanhempi syö: kurkistaa, nostaa käden, kurottaa laatikkoon, ottaa palan ja vie sen suulle (o = ovien aukeaminen)
local function syo(o, hahmo, pala)
	r({ t = o + 0.53, hahmo = hahmo, poosi = KURKISTUS, kesto = 0.12 })
	r({ t = o + 0.68, hahmo = hahmo, poosi = NOSTO, kesto = 0.1 })
	r({ t = o + 0.78, hahmo = hahmo, poosi = KUROTUS[hahmo], kesto = 0.14 })
	r({ t = o + 0.95, osa = "PizzaPala" .. pala, piilota = true })
	r({ t = o + 0.95, hahmo = hahmo, ota = "pizzapala" })
	r({ t = o + 1.02, hahmo = hahmo, poosi = SUULLE, kesto = 0.2 })
end

-- alkuasetelma: yö, huonevalot pois, ovi auki, muut piilossa
r({ t = 0, valot = "Kattovalot", sammuta = true })
r({ t = 0, valot = "Jalkalamppu", sammuta = true })
r({ t = 0, osa = LASIT, piilota = true })
ovi(0, true)
r({ t = 0, hahmo = "Kettu", siirra = "Piilo_Kettu" })
r({ t = 0, hahmo = "Isa", siirra = "Piilo_Isa" })
r({ t = 0, hahmo = "Aiti", siirra = "Piilo_Aiti" })

-- 1) "Every night, someone eats my pizza." KOUKKU: mummo 03:00 tuijottaa kameraan pala kädessä ja ottaa toisen
local s = A.koukku
pizza({ 4, 5, 6, 7, 8 }, s)
r({ t = s, kamera = JK, fov = 66, kasivara = 0, tarkennus = false })
r({ t = s + 0.05, fov = 58, liuku = 1.7 })
r({ t = s, valvonta = "03:00:41 AM" })
r({ t = s, filtteri = "valvonta", kesto = 0 })
r({ t = s + 0.01, hahmo = "Mummo", siirra = "Jaakaappi_Eteen" })
r({ t = s + 0.01, hahmo = "Mummo", poosi = SUULLE, kesto = 0, ilme = TUIJOTUS })
r({ t = s + 0.01, hahmo = "Mummo", ota = "pizzapala" })
r({ t = s + 0.01, hahmo = "Mummo", katse = "kamera", kesto = 0 })
r({ t = s + 0.15, hahmo = "Mummo", suu = 0.8 })
r({ t = s + 0.9, hahmo = "Mummo", poosi = SYO_NOSTO, kesto = 0.15 })
r({ t = s + 1.05, hahmo = "Mummo", poosi = SYO_JA_KUROTUS, kesto = 0.18 })
r({ t = s + 1.28, osa = "PizzaPala4", piilota = true })
r({ t = s + 1.28, hahmo = "Mummo", ota = "pizzapala", kasi = "vasen" })
r({ t = s + 1.33, hahmo = "Mummo", poosi = SUULLE, kesto = 0.25 })

-- 2) "And every morning, they leave me a note." aamu: pimeä laatikko, ovet aukeavat ja valo paljastaa lapun; sitten Keton ärtynyt naama
s = A.aamu
r({ t = s, valvonta = false })
r({ t = s, filtteri = false, kesto = 0 })
r({ t = s, hahmo = "Mummo", ota = false })
r({ t = s, hahmo = "Mummo", katse = false })
r({ t = s, hahmo = "Mummo", siirra = "Piilo_Mummo" })
ovi(s + 0.005, false)
r({ t = s, kamera = "K_Laatikko", fov = 70, kasivara = 0.15, tarkennus = false })
r({ t = s, ajo = 0.5, kesto = 1.4 })
r({ t = s, valot = "Kattovalot", sytyta = true })
r({ t = s, osa = LASIT, nayta = true })
pizza({}, s)
r({ t = s, osa = "Lappu", nayta = true })
r({ t = s + 0.01, hahmo = "Kettu", siirra = "Jaakaappi_Taka" })
ovi(s + 0.15, true, 0.3)
r({ t = s + 1.4, hahmo = "Kettu", siirra = "Jaakaappi_Eteen" })
r({ t = s + 1.4, kamera = JK, fov = 80, kasivara = 0.15, tarkennus = false })
r({ t = s + 1.4, hahmo = "Kettu", poosi = KURKISTUS_K, kesto = 0, ilme = "epaily" })
r({ t = s + 1.65, hahmo = "Kettu", ilme = "vihainen", kesto = 0.15 })
r({ t = s + 1.75, zoomi = 1.12, kesto = 0.08, palaa = 0.5 })

-- 3) "So last night, I hid a camera in the fridge." ilta: uusi pizza, Kettu avaa ovet puhelin kädessä, vie sen perälle laatikon yli,
-- REC alkaa heti "fridge"-sanan jälkeen, silmänisku -> leikkaus
s = A.ilta
r({ t = s, kamera = JK, fov = 80, kasivara = 0.15, tarkennus = false })
r({ t = s, hahmo = "Kettu", siirra = "Jaakaappi_Taka" })
ovi(s + 0.005, false)
r({ t = s, osa = "Lappu", piilota = true })
pizza({ 1, 2, 3, 4, 5, 6, 7, 8 }, s)
r({ t = s + 0.01, hahmo = "Kettu", ota = "puhelin" })
avaa(s, "Kettu", { poosi = PUHELIN_RINTA, ilme = "omahyvainen" })
r({ t = s + 0.7, hahmo = "Kettu", poosi = PUHELIN_NOSTO, kesto = 0.15 })
r({ t = s + 0.85, hahmo = "Kettu", poosi = PUHELIN_PERALLE, kesto = 0.35 })
r({ t = s + 1.9, valvonta = "10:47 PM" })
r({ t = s + 1.9, filtteri = "valvonta", kesto = 0 })
r({ t = s + 1.9, kamera = JK, fov = 90, kasivara = 0, tarkennus = false })
r({ t = s + 1.9, hahmo = "Kettu", ota = false })
r({ t = s + 1.9, hahmo = "Kettu", poosi = KURKISTUS_K, kesto = 0.2, ilme = "virne" })
r({ t = s + 2.2, hahmo = "Kettu", ilme = "iske", kesto = 0.1 })

-- 4) "One A.M.… Dad." pimeä kuva ja kello, ovet aukeavat nimen kohdalla; isä syö virnistäen
s = A.isa
r({ t = s, valvonta = "01:00 AM" })
r({ t = s, valot = "Kattovalot", sammuta = true })
r({ t = s, osa = LASIT, piilota = true })
r({ t = s, hahmo = "Kettu", ota = false })
r({ t = s, hahmo = "Kettu", siirra = "Piilo_Kettu" })
ovi(s + 0.005, false)
local o = avaa(s, "Isa", { ilme = "epaily", o = s + 0.75 })
syo(o, "Isa", 1)
r({ t = o + 1.25, hahmo = "Isa", suu = 0.6 }) -- mutustaa (ei käänny: olkapää peittäisi kasvot)

-- 5) "Two A.M.… Mom." äiti tunkee koko palan suuhun
s = A.aiti
r({ t = s, valvonta = "02:00 AM" })
r({ t = s, hahmo = "Isa", ota = false })
r({ t = s, hahmo = "Isa", katse = false })
r({ t = s, hahmo = "Isa", siirra = "Piilo_Isa" })
ovi(s + 0.005, false)
o = avaa(s, "Aiti", { ilme = "hymy", o = s + 0.8 })
syo(o, "Aiti", 2)
r({ t = o + 1.3, hahmo = "Aiti", ota = false })
r({ t = o + 1.3, hahmo = "Aiti", ilme = "tyytyvainen", kesto = 0.1 })
r({ t = o + 1.32, hahmo = "Aiti", suu = 0.4 })

-- 6) "Three A.M.… Grandma." ja "She saw the camera… and took two."
s = A.mummo
r({ t = s, valvonta = "03:00 AM" })
r({ t = s, hahmo = "Aiti", siirra = "Piilo_Aiti" })
ovi(s + 0.005, false)
o = avaa(s, "Mummo", { ilme = "normaali", o = s + 0.85 })
syo(o, "Mummo", 3)
r({ t = o + 1.45, hahmo = "Mummo", katse = "kamera", kesto = 0.2, ilme = TUIJOTUS })
r({ t = o + 1.65, fov = 62, liuku = 1.2 })
r({ t = o + 2.35, hahmo = "Mummo", poosi = SYO_NOSTO, kesto = 0.15 })
r({ t = o + 2.5, hahmo = "Mummo", poosi = SYO_JA_KUROTUS, kesto = 0.18 })
r({ t = o + 2.73, osa = "PizzaPala4", piilota = true })
r({ t = o + 2.73, hahmo = "Mummo", ota = "pizzapala", kasi = "vasen" })
r({ t = o + 2.78, hahmo = "Mummo", poosi = SUULLE, kesto = 0.25 })
r({ t = o + 2.9, zoomi = 1.15, kesto = 0.06, palaa = 0.5 })

-- 7) "So it's all of them, right?" sohvalla yöllä, puhelimen valo; "Then I saw four A.M." -> järkytys
s = A.sohva
r({ t = s, valvonta = false })
r({ t = s, filtteri = "valvonta", kesto = 0 })
r({ t = s, hahmo = "Mummo", ota = false })
r({ t = s, hahmo = "Mummo", katse = false })
r({ t = s, hahmo = "Mummo", siirra = "Piilo_Mummo" })
ovi(s + 0.005, false)
r({ t = s, kamera = "K_Sohva", fov = 66, kasivara = 0.2 })
r({ t = s, hahmo = "Kettu", siirra = "Sohva_1" })
r({ t = s, hahmo = "Kettu", poosi = "istuu_rento", pohja = true, kesto = 0 })
r({ t = s, hahmo = "Kettu", poosi = PUHELIN, kesto = 0, ilme = "vihainen" })
r({ t = s, hahmo = "Kettu", ota = "puhelin", kasi = "vasen", siirto = NAYTTO_KOHTI })
r({ t = s, hahmo = "Kettu", kasvovalo = { kirkkaus = 2.2, vari = "#7FA8FF", reuna = false } })
r({ t = s, ajo = 0.3, kesto = 2.3 })
r({ t = s + 2.35, hahmo = "Kettu", ilme = "shokki", kesto = 0.08 })
r({ t = s + 2.4, zoomi = 1.25, kesto = 0.06, palaa = 0.4 })

-- 8) 04:02: ovet aukeavat ja takana seisoo Kettu silmät kiinni ("It was me."), laahustaa eteen ja kumartuu kameran eteen;
-- "Sleepwalking." huojuu, zzz
s = A.nelja
r({ t = s, valvonta = "04:02 AM" })
r({ t = s, filtteri = "valvonta", kesto = 0 })
r({ t = s, kamera = JK, fov = 90, kasivara = 0, tarkennus = false })
r({ t = s, hahmo = "Kettu", ota = false })
r({ t = s, hahmo = "Kettu", kasvovalo = { kirkkaus = 0.35 } })
r({ t = s, hahmo = "Kettu", poosi = false, kesto = 0 })
ovi(s + 0.005, false)
o = avaa(s, "Kettu", { ilme = UNI, tyyli = "zombi", kesto = 0.45, o = s + 0.2 })
r({ t = o + 0.78, hahmo = "Kettu", poosi = UNI_KURKISTUS, kesto = 0.15, ilme = UNI })
r({ t = o + 0.9, fov = 62, liuku = 0.45 })
r({ t = s + 1.55, fov = 90, liuku = 0.25 })
r({ t = s + 1.55, hahmo = "Kettu", poosi = huojunta(8), kesto = 0.35 })
r({ t = s + 1.65, efekti = "zzz", paikka = "Kettu", kesto = 0.9 })
r({ t = s + 2.05, hahmo = "Kettu", poosi = huojunta(-8), kesto = 0.4 })

-- 9) "I ate the rest…" neljä nopeaa haukkua
s = A.syo
for i = 1, 4 do
	local x = s + (i - 1) * 0.22
	r({ t = x, hahmo = "Kettu", poosi = KUROTUS_K, kesto = 0.09 })
	r({ t = x + 0.09, osa = "PizzaPala" .. (4 + i), piilota = true })
	r({ t = x + 0.09, hahmo = "Kettu", ota = "pizzapala" })
	r({ t = x + 0.2, hahmo = "Kettu", ota = false })
	r({ t = x + 0.09, hahmo = "Kettu", poosi = SUULLE_K, kesto = 0.09, ilme = i == 4 and UNI_POSKET or nil })
end

-- 10) "…wrote the note…" lappu laatikkoon
s = A.lappu
r({ t = s, hahmo = "Kettu", poosi = KUROTUS_K, kesto = 0.18, ilme = UNI })
r({ t = s + 0.25, osa = "Lappu", nayta = true })
r({ t = s + 0.4, hahmo = "Kettu", poosi = UNI_KURKISTUS, kesto = 0.2 })

-- 11) "…and gave the camera a thumbs up." sitten laahustaa pois -> leikkaus
s = A.peukku
r({ t = s, hahmo = "Kettu", poosi = PEUKKU, napakka = true, kesto = 0.2, ilme = UNI_HYMY })
r({ t = s + 0.2, fov = 72, liuku = 1.2 })
r({ t = s + 1.05, hahmo = "Kettu", poosi = false, kesto = 0.15 })
r({ t = s + 1.1, hahmo = "Kettu", kavele = "Jaakaappi_Taka", kesto = 0.35, kavelytyyli = "zombi", reitinhaku = false })

-- 12) "(huokaus) I've been thanking myself for three weeks." sohva: tyhjä tuijotus ja facepalm
s = A.sohva2
r({ t = s, valvonta = false })
r({ t = s, filtteri = "valvonta", kesto = 0 })
r({ t = s, kamera = "K_Sohva", fov = 66, kasivara = 0.2 })
r({ t = s, hahmo = "Kettu", siirra = "Sohva_1" })
ovi(s + 0.005, false)
r({ t = s, hahmo = "Kettu", poosi = "istuu_rento", pohja = true, kesto = 0 })
r({ t = s, hahmo = "Kettu", poosi = PUHELIN, kesto = 0, ilme = "tylsistynyt" })
r({ t = s, hahmo = "Kettu", ota = "puhelin", kasi = "vasen", siirto = NAYTTO_KOHTI })
r({ t = s, hahmo = "Kettu", kasvovalo = { kirkkaus = 2.2, vari = "#7FA8FF", reuna = false } })
r({ t = s + 1.2, hahmo = "Kettu", ele = "facepalm" })

-- 13) seuraava yö 03:00 (ei puhetta): ovet aukeavat ja mummo tuijottaa jo kameraan, astuu eteen ja iskee silmää -> looppi ruutuun 0
s = A.loppu
r({ t = s, valvonta = "03:00:12 AM" })
r({ t = s, filtteri = "valvonta", kesto = 0 })
r({ t = s, kamera = JK, fov = 78, kasivara = 0, tarkennus = false })
r({ t = s + 0.4, fov = 66, liuku = 1.2 })
r({ t = s, hahmo = "Kettu", ota = false })
r({ t = s, hahmo = "Kettu", siirra = "Piilo_Kettu" })
r({ t = s, osa = "Lappu", piilota = true })
pizza({ 4, 5, 6, 7, 8 }, s)
avaa(s, "Mummo", { ilme = TUIJOTUS })
r({ t = s + 0.01, hahmo = "Mummo", katse = "kamera", kesto = 0 })
r({ t = s + 0.7, hahmo = "Mummo", poosi = KURKISTUS, kesto = 0.15 })
r({ t = s + 1.2, hahmo = "Mummo", ilme = "iske", kesto = 0.12 })

return {
	asetukset = { pystyruutu = true, automaattinen = 2, aloitaMustasta = false, kellonaika = 0, laatu = 2, kasvovalot = { kirkkaus = 0.35 }, kasivara = 0.2,
		turvaalue = true, idle = true },
	tapahtumat = t,
}
