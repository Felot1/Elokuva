-- "Someone Kept Eating My Pizza… So I Hid a Camera" – kertojavideo (n. 32 s). Kertojan ääni (ElevenLabs) ja tekstitys lisätään editissä.
-- Lavaste: olohuone + keittiö, Lavaste_Pizza = avattava jääkaappi (JaakaappiOvi, Jaakaappivalo), pizza 8 palaa (PizzaPala1–8), lappu "THANKS :)".
-- Jääkaappikamera K_Jaakaappi (puhelin jääkaapin perällä) + valvonta-kehys. Yöllä Ketulla ei ole aurinkolaseja (silmät kiinni näkyvät).
-- Koukku: ruutu 0 = mummo tuijottaa suoraan kameraan ja ottaa toisen palan (ennakko 3 AM -kohtauksesta); loppu: mummo iskee silmää -> looppi alkuun.
-- Jääkaappi on leveä kaksiovinen (JaakaappiOvi = vasen, JaakaappiOvi2 = oikea), jotta hahmojen kädet mahtuvat sisään seiniin osumatta.
-- Jokainen hahmo avaa ovet itse: leikkaus kiinni oleviin oviin -> ovet aukeavat -> hahmo astuu Jaakaappi_Taka-pisteestä (askel taaempana)
-- eteen. Ovet pyyhkivät jääkaapin edustan, joten kukaan ei seiso edessä ovien kääntyessä (Taka on kaarien ulkopuolella); auki ovet
-- kääntyvät jääkaapin kyljille.
-- Kohtausten alut ovat taulukossa A; ne sovitetaan kertojan mp3:n lauseisiin.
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
local SYO_JA_KUROTUS = asento({ oKasi = SUU, vKasi = { kohde = "rinta", siirto = V3(-0.2, 1.85, -1.55) }, vartalo = { -10, 0, 0 } })
local SYO_NOSTO = asento({ oKasi = SUU, vKasi = { kohde = "rinta", siirto = V3(-0.5, 1.2, -1.0) }, vartalo = { -10, 0, 0 } })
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

-- kohtausten alut (s)
local A = { koukku = 0, aamu = 2.2, ilta = 4.8, isa = 8.0, aiti = 9.9, mummo = 11.8, sohva = 16.4, nelja = 19.6, syo = 22.7, lappu = 24.5,
	peukku = 25.7, sohva2 = 27.9, loppu = 30.3 }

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
-- hahmo avaa ovet: s = leikkaus (ovet jo kiinni), ovet aukeavat s+0.12…0.42, hahmo astuu eteen s+0.4 ja on perillä n. s+0.7
local function avaa(s, hahmo, opt)
	opt = opt or {}
	r({ t = s + 0.01, hahmo = hahmo, siirra = "Jaakaappi_Taka" })
	r({ t = s + 0.01, hahmo = hahmo, poosi = opt.poosi or false, kesto = 0 }) -- kädet alhaalla, kun ovet kääntyvät
	if opt.ilme then r({ t = s + 0.01, hahmo = hahmo, ilme = opt.ilme, kesto = 0 }) end
	ovi(s + 0.12, true, 0.3)
	r({ t = s + 0.4, hahmo = hahmo, kavele = "Jaakaappi_Eteen", kesto = opt.kesto or 0.3, kavelytyyli = opt.tyyli, reitinhaku = false })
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
r({ t = s + 0.05, fov = 58, liuku = 2.1 })
r({ t = s, valvonta = "03:00:41 AM" })
r({ t = s, filtteri = "valvonta", kesto = 0 })
r({ t = s + 0.01, hahmo = "Mummo", siirra = "Jaakaappi_Eteen" })
r({ t = s + 0.01, hahmo = "Mummo", poosi = SUULLE, kesto = 0, ilme = TUIJOTUS })
r({ t = s + 0.01, hahmo = "Mummo", ota = "pizzapala" })
r({ t = s + 0.01, hahmo = "Mummo", katse = "kamera", kesto = 0 })
r({ t = s + 0.15, hahmo = "Mummo", suu = 0.8 })
r({ t = s + 1.0, hahmo = "Mummo", poosi = SYO_NOSTO, kesto = 0.15 })
r({ t = s + 1.15, hahmo = "Mummo", poosi = SYO_JA_KUROTUS, kesto = 0.2 })
r({ t = s + 1.4, osa = "PizzaPala4", piilota = true })
r({ t = s + 1.4, hahmo = "Mummo", ota = "pizzapala", kasi = "vasen" })
r({ t = s + 1.45, hahmo = "Mummo", poosi = SUULLE, kesto = 0.3 })

-- 2) "And every morning, they leave me a note." aamu: pimeä laatikko, ovet aukeavat ja valo paljastaa lapun; sitten Keton ärtynyt naama
s = A.aamu
r({ t = s, valvonta = false })
r({ t = s, filtteri = false, kesto = 0 })
r({ t = s, hahmo = "Mummo", ota = false })
r({ t = s, hahmo = "Mummo", katse = false })
r({ t = s, hahmo = "Mummo", siirra = "Piilo_Mummo" })
ovi(s + 0.005, false)
r({ t = s, kamera = "K_Laatikko", fov = 70, kasivara = 0.15, tarkennus = false })
r({ t = s, ajo = 0.5, kesto = 1.2 })
r({ t = s, valot = "Kattovalot", sytyta = true })
r({ t = s, osa = LASIT, nayta = true })
pizza({}, s)
r({ t = s, osa = "Lappu", nayta = true })
r({ t = s + 0.01, hahmo = "Kettu", siirra = "Jaakaappi_Taka" })
ovi(s + 0.15, true, 0.3)
r({ t = s + 1.2, hahmo = "Kettu", siirra = "Jaakaappi_Eteen" })
r({ t = s + 1.2, kamera = JK, fov = 80, kasivara = 0.15, tarkennus = false })
r({ t = s + 1.2, hahmo = "Kettu", poosi = KURKISTUS_K, kesto = 0, ilme = "epaily" })
r({ t = s + 1.7, hahmo = "Kettu", ilme = "vihainen", kesto = 0.2 })
r({ t = s + 1.8, zoomi = 1.12, kesto = 0.08, palaa = 0.6 })

-- 3) "So last night, I hid a camera in the fridge." ilta: uusi pizza, Kettu avaa ovet puhelin kädessä, vie sen perälle laatikon yli,
-- REC alkaa, silmänisku, astuu taakse ja ovet sulkeutuvat
s = A.ilta
r({ t = s, kamera = JK, fov = 80, kasivara = 0.15, tarkennus = false })
r({ t = s, hahmo = "Kettu", siirra = "Jaakaappi_Taka" })
ovi(s + 0.005, false)
r({ t = s, osa = "Lappu", piilota = true })
pizza({ 1, 2, 3, 4, 5, 6, 7, 8 }, s)
r({ t = s + 0.01, hahmo = "Kettu", ota = "puhelin" })
avaa(s, "Kettu", { poosi = PUHELIN_RINTA, ilme = "omahyvainen" })
r({ t = s + 0.75, hahmo = "Kettu", poosi = PUHELIN_NOSTO, kesto = 0.2 })
r({ t = s + 1.0, hahmo = "Kettu", poosi = PUHELIN_PERALLE, kesto = 0.45 })
r({ t = s + 1.9, valvonta = "10:47 PM" })
r({ t = s + 1.9, filtteri = "valvonta", kesto = 0 })
r({ t = s + 1.9, kamera = JK, fov = 90, kasivara = 0, tarkennus = false })
r({ t = s + 1.9, hahmo = "Kettu", ota = false })
r({ t = s + 1.9, hahmo = "Kettu", poosi = KURKISTUS_K, kesto = 0.2, ilme = "virne" })
r({ t = s + 2.3, hahmo = "Kettu", ilme = "iske", kesto = 0.1 })
r({ t = s + 2.45, hahmo = "Kettu", poosi = false, kesto = 0.2 })
r({ t = s + 2.65, hahmo = "Kettu", kavele = "Jaakaappi_Taka", kesto = 0.3, reitinhaku = false })
ovi(s + 2.95, false, 0.22)

-- 4) "1 AM… Dad." isä avaa ovet, haistaa palaa ja vilkuilee
s = A.isa
r({ t = s, valvonta = "01:00 AM" })
r({ t = s, valot = "Kattovalot", sammuta = true })
r({ t = s, osa = LASIT, piilota = true })
r({ t = s, hahmo = "Kettu", siirra = "Piilo_Kettu" })
avaa(s, "Isa", { ilme = "epaily" })
r({ t = s + 0.65, hahmo = "Isa", poosi = KURKISTUS, kesto = 0.15 })
r({ t = s + 0.9, hahmo = "Isa", poosi = NOSTO, kesto = 0.12 })
r({ t = s + 1.02, hahmo = "Isa", poosi = KUROTUS.Isa, kesto = 0.16 })
r({ t = s + 1.2, osa = "PizzaPala1", piilota = true })
r({ t = s + 1.2, hahmo = "Isa", ota = "pizzapala" })
r({ t = s + 1.3, hahmo = "Isa", poosi = SUULLE, kesto = 0.25 })
r({ t = s + 1.55, hahmo = "Isa", katse = "Keskusta", kesto = 0.15 })

-- 5) "2 AM… Mom." äiti avaa ovet ja tunkee koko palan suuhun
s = A.aiti
r({ t = s, valvonta = "02:00 AM" })
r({ t = s, hahmo = "Isa", ota = false })
r({ t = s, hahmo = "Isa", katse = false })
r({ t = s, hahmo = "Isa", siirra = "Piilo_Isa" })
ovi(s + 0.005, false)
avaa(s, "Aiti", { ilme = "hymy" })
r({ t = s + 0.65, hahmo = "Aiti", poosi = KURKISTUS, kesto = 0.15 })
r({ t = s + 0.9, hahmo = "Aiti", poosi = NOSTO, kesto = 0.12 })
r({ t = s + 1.02, hahmo = "Aiti", poosi = KUROTUS.Aiti, kesto = 0.16 })
r({ t = s + 1.2, osa = "PizzaPala2", piilota = true })
r({ t = s + 1.2, hahmo = "Aiti", ota = "pizzapala" })
r({ t = s + 1.3, hahmo = "Aiti", poosi = SUULLE, kesto = 0.2 })
r({ t = s + 1.55, hahmo = "Aiti", ota = false })
r({ t = s + 1.55, hahmo = "Aiti", ilme = "tyytyvainen", kesto = 0.1 })
r({ t = s + 1.57, hahmo = "Aiti", suu = 0.4 })

-- 6) "3 AM… Grandma." ja "She saw the camera… and took two."
s = A.mummo
r({ t = s, valvonta = "03:00 AM" })
r({ t = s, hahmo = "Aiti", siirra = "Piilo_Aiti" })
ovi(s + 0.005, false)
avaa(s, "Mummo", { ilme = "normaali" })
r({ t = s + 0.65, hahmo = "Mummo", poosi = KURKISTUS, kesto = 0.15 })
r({ t = s + 1.0, hahmo = "Mummo", poosi = NOSTO, kesto = 0.12 })
r({ t = s + 1.12, hahmo = "Mummo", poosi = KUROTUS.Mummo, kesto = 0.16 })
r({ t = s + 1.3, osa = "PizzaPala3", piilota = true })
r({ t = s + 1.3, hahmo = "Mummo", ota = "pizzapala" })
r({ t = s + 1.4, hahmo = "Mummo", poosi = SUULLE, kesto = 0.3 })
r({ t = s + 2.05, hahmo = "Mummo", katse = "kamera", kesto = 0.25, ilme = TUIJOTUS })
r({ t = s + 2.35, fov = 62, liuku = 1.6 })
r({ t = s + 3.15, hahmo = "Mummo", poosi = SYO_NOSTO, kesto = 0.15 })
r({ t = s + 3.3, hahmo = "Mummo", poosi = SYO_JA_KUROTUS, kesto = 0.2 })
r({ t = s + 3.55, osa = "PizzaPala4", piilota = true })
r({ t = s + 3.55, hahmo = "Mummo", ota = "pizzapala", kasi = "vasen" })
r({ t = s + 3.6, hahmo = "Mummo", poosi = SUULLE, kesto = 0.25 })
r({ t = s + 3.7, zoomi = 1.15, kesto = 0.06, palaa = 0.5 })

-- 7) "So it's all of them, right?" sohvalla yöllä, puhelimen valo; "Then I saw 4 AM."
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
r({ t = s, ajo = 0.3, kesto = 1.8 })
r({ t = s + 1.8, hahmo = "Kettu", ilme = "shokki", kesto = 0.08 })
r({ t = s + 1.85, zoomi = 1.25, kesto = 0.06, palaa = 1.2 })

-- 8) "It was me." 04:02: ovet aukeavat, takana seisoo Kettu silmät kiinni; laahustaa eteen ja kumartuu kameran eteen
-- "Sleepwalking." huojuu, zzz
s = A.nelja
r({ t = s, valvonta = "04:02 AM" })
r({ t = s, filtteri = "valvonta", kesto = 0 })
r({ t = s, kamera = JK, fov = 90, kasivara = 0, tarkennus = false })
r({ t = s, hahmo = "Kettu", ota = false })
r({ t = s, hahmo = "Kettu", kasvovalo = { kirkkaus = 0.35 } })
r({ t = s, hahmo = "Kettu", poosi = false, kesto = 0 })
ovi(s + 0.005, false)
avaa(s, "Kettu", { ilme = UNI, tyyli = "zombi", kesto = 0.45 })
r({ t = s + 0.9, hahmo = "Kettu", poosi = UNI_KURKISTUS, kesto = 0.15, ilme = UNI })
r({ t = s + 1.05, fov = 62, liuku = 0.5 })
r({ t = s + 1.9, fov = 90, liuku = 0.25 })
r({ t = s + 1.9, hahmo = "Kettu", poosi = huojunta(8), kesto = 0.4 })
r({ t = s + 2.0, efekti = "zzz", paikka = "Kettu", kesto = 1.1 })
r({ t = s + 2.4, hahmo = "Kettu", poosi = huojunta(-8), kesto = 0.5 })

-- 9) "I ate the rest…" nopeasti pala toisensa jälkeen
s = A.syo
for i, x in ipairs({ 0, 0.4, 0.8, 1.2 }) do
	x = s + x
	r({ t = x, hahmo = "Kettu", poosi = KUROTUS_K, kesto = 0.15 })
	r({ t = x + 0.15, osa = "PizzaPala" .. (4 + i), piilota = true })
	r({ t = x + 0.15, hahmo = "Kettu", ota = "pizzapala" })
	r({ t = x + 0.33, hahmo = "Kettu", ota = false })
	if i == 4 then
		r({ t = x + 0.15, hahmo = "Kettu", poosi = SUULLE_K, kesto = 0.15, ilme = UNI_POSKET })
	else
		r({ t = x + 0.15, hahmo = "Kettu", poosi = SUULLE_K, kesto = 0.15 })
	end
end

-- 10) "…wrote the note…" lappu laatikkoon
s = A.lappu
r({ t = s, hahmo = "Kettu", poosi = KUROTUS_K, kesto = 0.3, ilme = UNI })
r({ t = s + 0.4, osa = "Lappu", nayta = true })
r({ t = s + 0.6, hahmo = "Kettu", poosi = UNI_KURKISTUS, kesto = 0.3 })

-- 11) "…and gave the camera a thumbs up." sitten laahustaa pois ja ovet sulkeutuvat
s = A.peukku
r({ t = s, hahmo = "Kettu", poosi = PEUKKU, napakka = true, kesto = 0.2, ilme = UNI_HYMY })
r({ t = s + 0.2, fov = 72, liuku = 1.5 })
r({ t = s + 1.5, hahmo = "Kettu", poosi = false, kesto = 0.15 })
r({ t = s + 1.55, hahmo = "Kettu", kavele = "Jaakaappi_Taka", kesto = 0.35, kavelytyyli = "zombi", reitinhaku = false })
ovi(s + 1.95, false, 0.22)

-- 12) "I've been thanking myself for three weeks." sohva: tyhjä tuijotus ja facepalm
s = A.sohva2
r({ t = s, valvonta = false })
r({ t = s, filtteri = "valvonta", kesto = 0 })
r({ t = s, kamera = "K_Sohva", fov = 66, kasivara = 0.2 })
r({ t = s, hahmo = "Kettu", siirra = "Sohva_1" })
r({ t = s, hahmo = "Kettu", poosi = "istuu_rento", pohja = true, kesto = 0 })
r({ t = s, hahmo = "Kettu", poosi = PUHELIN, kesto = 0, ilme = "tylsistynyt" })
r({ t = s, hahmo = "Kettu", ota = "puhelin", kasi = "vasen", siirto = NAYTTO_KOHTI })
r({ t = s, hahmo = "Kettu", kasvovalo = { kirkkaus = 2.2, vari = "#7FA8FF", reuna = false } })
r({ t = s + 1.1, hahmo = "Kettu", ele = "facepalm" })

-- 13) seuraava yö 03:00: ovet aukeavat ja mummo tuijottaa jo kameraan, astuu eteen ja iskee silmää -> looppi ruutuun 0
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
