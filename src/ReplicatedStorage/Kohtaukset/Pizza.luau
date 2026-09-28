-- "Someone Kept Eating My Pizza… So I Hid a Camera" – kertojavideo (n. 29 s). Kertojan ääni (ElevenLabs) ja tekstitys lisätään editissä.
-- Lavaste: olohuone + keittiö, Lavaste_Pizza = avattava jääkaappi (JaakaappiOvi, Jaakaappivalo), pizza 8 palaa (PizzaPala1–8), lappu "THANKS :)".
-- Jääkaappikamera K_Jaakaappi (puhelin jääkaapin perällä) + valvonta-kehys. Yöllä Ketulla ei ole aurinkolaseja (silmät kiinni näkyvät).
-- Koukku: ruutu 0 = mummo tuijottaa suoraan kameraan ja ottaa toisen palan (ennakko kohdasta 11.8); loppu: mummo iskee silmää -> looppi alkuun.
-- Ovi pyyhkii jääkaapin edustan: hahmo ei saa seistä edessä, kun ovi kääntyy (siksi ovi avataan leikkauksessa ja suljetaan vasta kun edusta on tyhjä).
-- Ajat ovat arvioita; ne sovitetaan kertojan mp3:n lauseisiin.
local V3 = Vector3.new
local JALAT = { oLonkka = { 25, 0, 4 }, oPolvi = { -40, 0, 0 }, oNilkka = { 15, 0, 0 }, vLonkka = { 25, 0, -4 }, vPolvi = { -40, 0, 0 }, vNilkka = { 15, 0, 0 } }
-- kettu = true: vähemmän kumarassa ja pää ylempänä (otsatukka ei peitä silmiä kameran alta)
local function asento(t, kettu)
	local p = { koko = true, maahan = true, vartalo = { kettu and -12 or -20, 0, 0 }, paa = { kettu and 38 or 26, 0, 0 } }
	for k, v in pairs(JALAT) do p[k] = v end
	for k, v in pairs(t or {}) do p[k] = v end
	return p
end
local KADET = { oOlka = { 15, 0, 10 }, vOlka = { 15, 0, -10 }, oKyynar = { 25, 0, 0 }, vKyynar = { 25, 0, 0 } }
-- kurkistaa jääkaappiin (kasvot kameran eteen)
local KURKISTUS = asento(KADET)
local KURKISTUS_K = asento(KADET, true)
-- kurottaa oikealla kädellä pizzalaatikkoon
local KUROTUS = asento({ oKasi = { kohde = "rinta", siirto = V3(-0.3, -0.7, -1.6) }, vOlka = { 15, 0, -10 }, vKyynar = { 25, 0, 0 } })
local KUROTUS_K = asento({ oKasi = { kohde = "rinta", siirto = V3(-0.3, -0.7, -1.6) }, vOlka = { 15, 0, -10 }, vKyynar = { 25, 0, 0 } }, true)
-- pala suun eteen (haistaa / syö)
local SUU = { kohde = "paa", siirto = V3(0.08, -0.35, -0.62) }
local SUULLE = asento({ oKasi = SUU, vOlka = { 15, 0, -10 }, vKyynar = { 25, 0, 0 } })
local SUULLE_K = asento({ oKasi = SUU, vOlka = { 15, 0, -10 }, vKyynar = { 25, 0, 0 } }, true)
-- syö oikealla ja kurottaa vasemmalla toista palaa (mummo)
local SYO_JA_KUROTUS = asento({ oKasi = SUU, vKasi = { kohde = "rinta", siirto = V3(0.1, -0.7, -1.6) } })
-- peukku kameralle (käsi kasvojen vieressä, näkyy taustaa vasten)
local PEUKKU = asento({ oKasi = { kohde = "paa", siirto = V3(0.8, 0.3, -0.6) }, vOlka = { 15, 0, -10 }, vKyynar = { 25, 0, 0 } }, true)
-- huojunta unissa (kädet edessä)
local function huojunta(z) return asento({ vartalo = { -12, 0, z }, oOlka = { 80, 0, 4 }, oKyynar = { 8, 0, 0 }, vOlka = { 80, 0, -4 }, vKyynar = { 8, 0, 0 } }, true) end
-- puhelin vasemmassa kädessä sohvalla (näyttö kohti kasvoja)
local PUHELIN = { vKasi = { kohde = "rinta", siirto = V3(-0.25, 0.05, -0.9) }, paa = { 4, 0, 0 } }
local NAYTTO_KOHTI = CFrame.Angles(0, math.rad(180), 0) -- puhelimen näyttö Kettuun päin
local UNI = { LeftEyeClosed = 1, RightEyeClosed = 1, JawDrop = 0.15 }
local UNI_HYMY = { LeftEyeClosed = 1, RightEyeClosed = 1, LeftLipCornerPuller = 0.9, RightLipCornerPuller = 0.9, LeftCheekRaiser = 0.5, RightCheekRaiser = 0.5 }
local UNI_POSKET = { LeftEyeClosed = 1, RightEyeClosed = 1, LeftCheekPuff = 1, RightCheekPuff = 1, LipsTogether = 1 }
local TUIJOTUS = { LeftBrowLowerer = 0.7, RightBrowLowerer = 0.7, LipPresser = 0.7, LeftEyeClosed = 0.15, RightEyeClosed = 0.15 }
local LASIT = "Accessory (Black Sunglasses)"
local JK = "K_Jaakaappi"

local t = {}
local function r(x) table.insert(t, x) end
local function pizza(nakyvat, aika) -- palat 1–8: listassa olevat näkyviin, muut piiloon
	local n = {}
	for _, i in ipairs(nakyvat) do n[i] = true end
	for i = 1, 8 do
		if n[i] then r({ t = aika, osa = "PizzaPala" .. i, nayta = true }) else r({ t = aika, osa = "PizzaPala" .. i, piilota = true }) end
	end
end

-- alkuasetelma: yö, huonevalot pois, ovi auki, muut piilossa
r({ t = 0, valot = "Kattovalot", sammuta = true })
r({ t = 0, valot = "Jalkalamppu", sammuta = true })
r({ t = 0, osa = LASIT, piilota = true })
r({ t = 0, osa = "JaakaappiOvi", kaanna = -100, kesto = 0 })
r({ t = 0, valot = "Jaakaappivalo", sytyta = true })
r({ t = 0, hahmo = "Kettu", siirra = "Piilo_Kettu" })
r({ t = 0, hahmo = "Isa", siirra = "Piilo_Isa" })
r({ t = 0, hahmo = "Aiti", siirra = "Piilo_Aiti" })

-- 1) 0.0 "Every night, someone eats my pizza." KOUKKU: mummo 03:00 tuijottaa kameraan pala kädessä ja ottaa toisen
pizza({ 4, 5, 6, 7, 8 }, 0)
r({ t = 0, kamera = JK, fov = 66, kasivara = 0, tarkennus = false })
r({ t = 0.05, fov = 58, liuku = 2.1 })
r({ t = 0, valvonta = "03:00:41 AM" })
r({ t = 0, filtteri = "valvonta", kesto = 0 })
r({ t = 0.01, hahmo = "Mummo", siirra = "Jaakaappi_Eteen" })
r({ t = 0.01, hahmo = "Mummo", poosi = SUULLE, kesto = 0, ilme = TUIJOTUS })
r({ t = 0.01, hahmo = "Mummo", ota = "pizzapala" })
r({ t = 0.01, hahmo = "Mummo", katse = "kamera", kesto = 0 })
r({ t = 0.15, hahmo = "Mummo", suu = 0.8 })
r({ t = 1.0, hahmo = "Mummo", poosi = SYO_JA_KUROTUS, kesto = 0.35 })
r({ t = 1.4, osa = "PizzaPala4", piilota = true })
r({ t = 1.4, hahmo = "Mummo", ota = "pizzapala", kasi = "vasen" })
r({ t = 1.45, hahmo = "Mummo", poosi = SUULLE, kesto = 0.3 })

-- 2) 2.2 "And every morning, they leave me a note." aamu: tyhjä laatikko ja lappu, sitten Keton ärtynyt naama
r({ t = 2.2, valvonta = false })
r({ t = 2.2, filtteri = false, kesto = 0 })
r({ t = 2.2, hahmo = "Mummo", ota = false })
r({ t = 2.2, hahmo = "Mummo", katse = false })
r({ t = 2.2, hahmo = "Mummo", siirra = "Piilo_Mummo" })
r({ t = 2.2, kamera = "K_Laatikko", fov = 70, kasivara = 0.15, tarkennus = false })
r({ t = 2.2, ajo = 0.5, kesto = 1.2 })
r({ t = 2.2, valot = "Kattovalot", sytyta = true })
r({ t = 2.2, osa = LASIT, nayta = true })
pizza({}, 2.2)
r({ t = 2.2, osa = "Lappu", nayta = true })
r({ t = 2.21, hahmo = "Kettu", siirra = "Jaakaappi_Eteen" })
r({ t = 3.4, kamera = JK, fov = 80, kasivara = 0.15, tarkennus = false })
r({ t = 3.4, hahmo = "Kettu", poosi = KURKISTUS_K, kesto = 0, ilme = "epaily" })
r({ t = 3.9, hahmo = "Kettu", ilme = "vihainen", kesto = 0.2 })
r({ t = 4.0, zoomi = 1.12, kesto = 0.08, palaa = 0.6 })

-- 3) 4.8 "So last night, I hid a camera in the fridge." ilta: uusi pizza, puhelin kameraa kohti, REC alkaa, silmänisku, sivuun, ovi kiinni
r({ t = 4.8, kamera = JK, fov = 80, kasivara = 0.15, tarkennus = false })
r({ t = 4.8, osa = "Lappu", piilota = true })
pizza({ 1, 2, 3, 4, 5, 6, 7, 8 }, 4.8)
r({ t = 4.8, hahmo = "Kettu", ota = "puhelin" })
r({ t = 4.8, hahmo = "Kettu", poosi = asento({ oKasi = { kohde = "rinta", siirto = V3(0.25, 0.1, -1.3) } }, true), kesto = 0, ilme = "omahyvainen" })
r({ t = 5.3, hahmo = "Kettu", poosi = asento({ oKasi = { kohde = "rinta", siirto = V3(0.1, 0.05, -1.9) } }, true), kesto = 0.5 })
r({ t = 6.3, valvonta = "10:47 PM" })
r({ t = 6.3, filtteri = "valvonta", kesto = 0 })
r({ t = 6.3, kamera = JK, fov = 90, kasivara = 0, tarkennus = false })
r({ t = 6.3, hahmo = "Kettu", ota = false })
r({ t = 6.3, hahmo = "Kettu", poosi = KURKISTUS_K, kesto = 0.2, ilme = "virne" })
r({ t = 6.7, hahmo = "Kettu", ilme = "iske", kesto = 0.1 })
r({ t = 6.95, hahmo = "Kettu", poosi = false, kesto = 0.15 })
r({ t = 7.0, hahmo = "Kettu", kavele = "Jaakaappi_Sivu", kesto = 0.35, reitinhaku = false })
r({ t = 7.3, osa = "JaakaappiOvi", kaanna = 100, kesto = 0.22 })
r({ t = 7.5, valot = "Jaakaappivalo", sammuta = true })

-- 4) 7.6 "1 AM… Dad." isä haistaa palaa ja vilkuilee
r({ t = 7.6, valvonta = "01:00 AM" })
r({ t = 7.6, valot = "Kattovalot", sammuta = true })
r({ t = 7.6, osa = LASIT, piilota = true })
r({ t = 7.6, hahmo = "Kettu", siirra = "Piilo_Kettu" })
r({ t = 7.6, osa = "JaakaappiOvi", kaanna = -100, kesto = 0 })
r({ t = 7.6, valot = "Jaakaappivalo", sytyta = true })
r({ t = 7.61, hahmo = "Isa", siirra = "Jaakaappi_Eteen" })
r({ t = 7.61, hahmo = "Isa", poosi = KURKISTUS, kesto = 0, ilme = "epaily" })
r({ t = 7.95, hahmo = "Isa", poosi = KUROTUS, kesto = 0.25 })
r({ t = 8.2, osa = "PizzaPala1", piilota = true })
r({ t = 8.2, hahmo = "Isa", ota = "pizzapala" })
r({ t = 8.3, hahmo = "Isa", poosi = SUULLE, kesto = 0.25 })
r({ t = 8.55, hahmo = "Isa", katse = "Keskusta", kesto = 0.15 })

-- 5) 9.0 "2 AM… Mom." äiti tunkee koko palan suuhun
r({ t = 9.0, valvonta = "02:00 AM" })
r({ t = 9.0, hahmo = "Isa", ota = false })
r({ t = 9.0, hahmo = "Isa", katse = false })
r({ t = 9.0, hahmo = "Isa", siirra = "Piilo_Isa" })
r({ t = 9.01, hahmo = "Aiti", siirra = "Jaakaappi_Eteen" })
r({ t = 9.01, hahmo = "Aiti", poosi = KURKISTUS, kesto = 0, ilme = "hymy" })
r({ t = 9.35, hahmo = "Aiti", poosi = KUROTUS, kesto = 0.25 })
r({ t = 9.6, osa = "PizzaPala2", piilota = true })
r({ t = 9.6, hahmo = "Aiti", ota = "pizzapala" })
r({ t = 9.7, hahmo = "Aiti", poosi = SUULLE, kesto = 0.2 })
r({ t = 9.95, hahmo = "Aiti", ota = false })
r({ t = 9.95, hahmo = "Aiti", ilme = "tyytyvainen", kesto = 0.1 })
r({ t = 9.97, hahmo = "Aiti", suu = 0.4 })

-- 6) 10.4 "3 AM… Grandma." ja 11.8 "She saw the camera… and took two."
r({ t = 10.4, valvonta = "03:00 AM" })
r({ t = 10.4, hahmo = "Aiti", siirra = "Piilo_Aiti" })
r({ t = 10.41, hahmo = "Mummo", siirra = "Jaakaappi_Eteen" })
r({ t = 10.41, hahmo = "Mummo", poosi = KURKISTUS, kesto = 0, ilme = "normaali" })
r({ t = 10.8, hahmo = "Mummo", poosi = KUROTUS, kesto = 0.25 })
r({ t = 11.05, osa = "PizzaPala3", piilota = true })
r({ t = 11.05, hahmo = "Mummo", ota = "pizzapala" })
r({ t = 11.15, hahmo = "Mummo", poosi = SUULLE, kesto = 0.3 })
r({ t = 11.8, hahmo = "Mummo", katse = "kamera", kesto = 0.25, ilme = TUIJOTUS })
r({ t = 12.1, fov = 62, liuku = 1.6 })
r({ t = 12.9, hahmo = "Mummo", poosi = SYO_JA_KUROTUS, kesto = 0.35 })
r({ t = 13.3, osa = "PizzaPala4", piilota = true })
r({ t = 13.3, hahmo = "Mummo", ota = "pizzapala", kasi = "vasen" })
r({ t = 13.35, hahmo = "Mummo", poosi = SUULLE, kesto = 0.25 })
r({ t = 13.45, zoomi = 1.15, kesto = 0.06, palaa = 0.5 })

-- 7) 14.4 "So it's all of them, right?" sohvalla yöllä, puhelimen valo; 16.2 "Then I saw 4 AM."
r({ t = 14.4, valvonta = false })
r({ t = 14.4, filtteri = "valvonta", kesto = 0 })
r({ t = 14.4, hahmo = "Mummo", ota = false })
r({ t = 14.4, hahmo = "Mummo", katse = false })
r({ t = 14.4, hahmo = "Mummo", siirra = "Piilo_Mummo" })
r({ t = 14.4, kamera = "K_Sohva", fov = 66, kasivara = 0.2 })
r({ t = 14.4, hahmo = "Kettu", siirra = "Sohva_1" })
r({ t = 14.4, hahmo = "Kettu", poosi = "istuu_rento", pohja = true, kesto = 0 })
r({ t = 14.4, hahmo = "Kettu", poosi = PUHELIN, kesto = 0, ilme = "vihainen" })
r({ t = 14.4, hahmo = "Kettu", ota = "puhelin", kasi = "vasen", siirto = NAYTTO_KOHTI })
r({ t = 14.4, hahmo = "Kettu", kasvovalo = { kirkkaus = 2.2, vari = "#7FA8FF", reuna = false } })
r({ t = 14.4, ajo = 0.3, kesto = 1.8 })
r({ t = 16.2, hahmo = "Kettu", ilme = "shokki", kesto = 0.08 })
r({ t = 16.25, zoomi = 1.25, kesto = 0.06, palaa = 1.2 })

-- 8) 17.6 "It was me." 04:02: Kettu kumartuu kameran eteen silmät kiinni; 18.8 "Sleepwalking." huojuu, zzz
r({ t = 17.6, valvonta = "04:02 AM" })
r({ t = 17.6, filtteri = "valvonta", kesto = 0 })
r({ t = 17.6, kamera = JK, fov = 90, kasivara = 0, tarkennus = false })
r({ t = 17.6, hahmo = "Kettu", ota = false })
r({ t = 17.6, hahmo = "Kettu", kasvovalo = { kirkkaus = 0.35 } })
r({ t = 17.6, hahmo = "Kettu", poosi = false, kesto = 0 })
r({ t = 17.6, hahmo = "Kettu", siirra = "Jaakaappi_Eteen" })
r({ t = 17.61, hahmo = "Kettu", poosi = KURKISTUS_K, kesto = 0, ilme = UNI })
r({ t = 17.9, fov = 62, liuku = 0.5 })
r({ t = 18.8, fov = 90, liuku = 0.25 })
r({ t = 18.8, hahmo = "Kettu", poosi = huojunta(8), kesto = 0.4 })
r({ t = 19.3, hahmo = "Kettu", poosi = huojunta(-8), kesto = 0.5 })
r({ t = 18.9, efekti = "zzz", paikka = "Kettu", kesto = 1.1 })

-- 9) 20.0 "I ate the rest…" nopeasti pala toisensa jälkeen
for i, x in ipairs({ 20.0, 20.4, 20.8, 21.2 }) do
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

-- 10) 21.8 "…wrote the note…" lappu laatikkoon
r({ t = 21.8, hahmo = "Kettu", poosi = KUROTUS_K, kesto = 0.3, ilme = UNI })
r({ t = 22.2, osa = "Lappu", nayta = true })
r({ t = 22.4, hahmo = "Kettu", poosi = KURKISTUS_K, kesto = 0.3 })

-- 11) 23.0 "…and gave the camera a thumbs up." sitten sivuun ja ovi kiinni
r({ t = 23.0, hahmo = "Kettu", poosi = PEUKKU, napakka = true, kesto = 0.2, ilme = UNI_HYMY })
r({ t = 23.2, fov = 72, liuku = 1.5 })
r({ t = 24.5, hahmo = "Kettu", poosi = false, kesto = 0.15 })
r({ t = 24.55, hahmo = "Kettu", kavele = "Jaakaappi_Sivu", kesto = 0.35, kavelytyyli = "zombi", reitinhaku = false })
r({ t = 24.95, osa = "JaakaappiOvi", kaanna = 100, kesto = 0.22 })
r({ t = 25.15, valot = "Jaakaappivalo", sammuta = true })

-- 12) 25.2 "I've been thanking myself for three weeks." sohva: tyhjä tuijotus ja facepalm
r({ t = 25.2, valvonta = false })
r({ t = 25.2, filtteri = "valvonta", kesto = 0 })
r({ t = 25.2, kamera = "K_Sohva", fov = 66, kasivara = 0.2 })
r({ t = 25.2, hahmo = "Kettu", siirra = "Sohva_1" })
r({ t = 25.2, hahmo = "Kettu", poosi = "istuu_rento", pohja = true, kesto = 0 })
r({ t = 25.2, hahmo = "Kettu", poosi = PUHELIN, kesto = 0, ilme = "tylsistynyt" })
r({ t = 25.2, hahmo = "Kettu", ota = "puhelin", kasi = "vasen", siirto = NAYTTO_KOHTI })
r({ t = 25.2, hahmo = "Kettu", kasvovalo = { kirkkaus = 2.2, vari = "#7FA8FF", reuna = false } })
r({ t = 26.3, hahmo = "Kettu", ele = "facepalm" })

-- 13) 27.6 seuraava yö 03:00: mummo katsoo kameraan ja iskee silmää -> looppi ruutuun 0 (mummo tuijottaa)
r({ t = 27.6, valvonta = "03:00:12 AM" })
r({ t = 27.6, filtteri = "valvonta", kesto = 0 })
r({ t = 27.6, kamera = JK, fov = 78, kasivara = 0, tarkennus = false })
r({ t = 27.6, fov = 66, liuku = 1.2 })
r({ t = 27.6, osa = "JaakaappiOvi", kaanna = -100, kesto = 0 })
r({ t = 27.6, valot = "Jaakaappivalo", sytyta = true })
r({ t = 27.6, hahmo = "Kettu", ota = false })
r({ t = 27.6, hahmo = "Kettu", siirra = "Piilo_Kettu" })
r({ t = 27.6, osa = "Lappu", piilota = true })
pizza({ 4, 5, 6, 7, 8 }, 27.6)
r({ t = 27.61, hahmo = "Mummo", siirra = "Jaakaappi_Eteen" })
r({ t = 27.61, hahmo = "Mummo", poosi = KURKISTUS, kesto = 0, ilme = TUIJOTUS })
r({ t = 27.61, hahmo = "Mummo", katse = "kamera", kesto = 0 })
r({ t = 28.0, hahmo = "Mummo", ilme = "iske", kesto = 0.12 })

return {
	asetukset = { pystyruutu = true, automaattinen = 2, aloitaMustasta = false, kellonaika = 0, laatu = 2, kasvovalot = { kirkkaus = 0.35 }, kasivara = 0.2,
		turvaalue = true, idle = true },
	tapahtumat = t,
}
