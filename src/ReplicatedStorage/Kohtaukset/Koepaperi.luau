-- Koepaperi: "I got an F on my test. So I faked being sick." (ääni 22.5 s)
local V = Vector3.new
local function S(lisa)
	local p = { koko = true, maahan = true, vartalo = { 6, 0, 0 }, oLonkka = { 90, 0, 6 }, oPolvi = { -6, 0, 0 }, vLonkka = { 90, 0, -6 }, vPolvi = { -6, 0, 0 } }
	for k, v in lisa or {} do p[k] = v end
	return p
end
local MITTARI = S({ oKasi = { kohde = "rinta", siirto = V(1.75, 0.45, -0.15) }, paa = { 0, -38, 0 }, vOlka = { 12, 0, -6 }, vKyynar = { 30, 0, 0 } })
local SAIRAS = S({ vartalo = { 14, 0, 0 }, paa = { -6, 0, 8 }, oKasi = { kohde = "rinta", siirto = V(0.55, 0.05, -0.75) }, vKasi = { kohde = "rinta", siirto = V(-0.55, 0.05, -0.75) } })
local RISTI = S({ vartalo = { 12, 0, 0 }, oKasi = { kohde = "rinta", siirto = V(-0.7, -0.15, -0.65) }, vKasi = { kohde = "rinta", siirto = V(0.7, -0.05, -0.72) } })
local RISTI_V = S({ vartalo = { 12, 0, 0 }, paa = { 0, 16, 0 }, oKasi = { kohde = "rinta", siirto = V(-0.7, -0.15, -0.65) }, vKasi = { kohde = "rinta", siirto = V(0.7, -0.05, -0.72) } })
local RISTI_O = S({ vartalo = { 12, 0, 0 }, paa = { 0, -16, 0 }, oKasi = { kohde = "rinta", siirto = V(-0.7, -0.15, -0.65) }, vKasi = { kohde = "rinta", siirto = V(0.7, -0.05, -0.72) } })
local LUKEE = S({ oKasi = { kohde = "rinta", siirto = V(0.35, 0.3, -1.0) }, paa = { -12, 0, 0 }, vOlka = { 12, 0, -6 }, vKyynar = { 30, 0, 0 } })
local NAYTTAA = S({ vartalo = { 12, 0, 0 }, oKasi = { kohde = "rinta", siirto = V(1.1, 0.25, -0.95) }, paa = { 0, -30, 6 }, vOlka = { 10, 0, -6 }, vKyynar = { 20, 0, 0 } })
local YSKA = S({ vartalo = { -4, 0, 0 }, oKasi = { kohde = "rinta", siirto = V(-0.05, 0.95, -0.75) }, paa = { -8, 0, 0 }, vOlka = { 12, 0, -6 }, vKyynar = { 30, 0, 0 } })
local SHOKKI = S({ vartalo = { 16, 0, 0 }, paa = { 4, -35, 0 }, oOlka = { 20, 0, 30 }, oKyynar = { 70, 0, 0 }, vOlka = { 20, 0, -30 }, vKyynar = { 70, 0, 0 } })
local KIRJ_A = S({ vartalo = { -8, 0, 0 }, oKasi = { kohde = "rinta", siirto = V(0.35, -0.55, -1.1) }, vKasi = { kohde = "rinta", siirto = V(-0.3, -0.62, -1.05) }, paa = { -14, 0, 0 } })
local KIRJ_B = S({ vartalo = { -8, 0, 0 }, oKasi = { kohde = "rinta", siirto = V(0.15, -0.6, -1.05) }, vKasi = { kohde = "rinta", siirto = V(-0.3, -0.62, -1.05) }, paa = { -14, 0, 0 } })
local MITTARI_OTE = CFrame.fromMatrix(Vector3.zero, V(0.50, 0.53, -0.68):Cross(V(-0.57, 0.79, 0.21)).Unit, V(0.50, 0.53, -0.68).Unit, V(-0.57, 0.79, 0.21).Unit) * CFrame.new(0, 0, -0.6)
local KOE_OTE = CFrame.fromMatrix(Vector3.zero, V(-0.752, -0.657, 0.047), V(0.494, -0.610, -0.620), V(0.436, -0.443, 0.784)) * CFrame.new(-1.0, 0, 0.8)
local OPE_KOE = { oKasi = { kohde = "rinta", siirto = V(0.45, 0.55, -1.15) }, vOlka = { 0, 0, -6 } }

return {
	asetukset = { pystyruutu = true, aloitaMustasta = false, kellonaika = 14, fov = 70, automaattinen = 2, idle = true, kasivara = 0.15,
		kasvovalot = true, kameraElo = 0.25, alkukuva = true, ikTurva = true,
		otsikko = "I faked being <font color='#FF2B2B'>SICK</font>" },
	tapahtumat = {
		-- 0.12–1.55 "I got an F on my test." (ongelma heti kuvassa: F-paperi edessä, mittari lampun alla)
		{ t = 0, kamera = "K_Avaus", ajo = V(0, 0, 1.4), kesto = 1.5 },
		{ t = 0, hahmo = "Kettu", poosi = MITTARI, kesto = 0, ilme = "virne" },
		{ t = 0, hahmo = "Kettu", pitele = "Kuumemittari", kasi = "oikea", siirto = MITTARI_OTE },
		{ t = 0, hahmo = "Aiti", ilme = "epaily" },
		-- 1.55–3.13 "So I faked being sick."
		{ t = 1.55, kamera = "K_KettuLahi", kaariajo = 14, kohde = "Kettu", kesto = 1.6 },
		{ t = 1.57, hahmo = "Kettu", poosi = SAIRAS, kesto = 0.25, ilme = "vasynyt" },
		{ t = 2.3, hahmo = "Kettu", vapina = 0.35, kesto = 0.7 },
		-- 3.25–4.23 "Mom had to sign it today."
		{ t = 3.22, kamera = "K_Paperi", tarkennus = false, ajo = V(0, 0, 0.9), kesto = 1.0 },
		-- 4.37–5.76 "No school, no signature."
		{ t = 4.32, kamera = "K_KettuSivu", kaariajo = -16, kohde = "Kettu", kesto = 1.6 },
		{ t = 4.34, hahmo = "Kettu", poosi = RISTI, kesto = 0.2, ilme = "omahyvainen", katse = "kamera" },
		{ t = 4.95, hahmo = "Kettu", poosi = RISTI_V, kesto = 0.18 },
		{ t = 5.3, hahmo = "Kettu", poosi = RISTI_O, kesto = 0.18 },
		-- 6.06–6.35 "Easy."
		{ t = 5.98, kamera = "K_KettuLahi", zoomi = 1.35, kesto = 0.1, palaa = 0.5 },
		{ t = 6.0, hahmo = "Kettu", ilme = "virne", katse = "kamera" },
		-- 6.47–8.01 "I held the thermometer under the lamp."
		{ t = 6.42, kamera = "K_Lamppu", ajo = V(0, 0, 1), kesto = 1.5 },
		{ t = 6.3, hahmo = "Kettu", poosi = MITTARI, kesto = 0.2, ilme = "virne", katse = false },
		{ t = 6.5, valot = "LamppuPolttimo", valkkyy = 1.2 },
		{ t = 6.85, osa = "Ovi", kaanna = -95, kesto = 0.5 },
		{ t = 7.4, hahmo = "Aiti", kavele = { "P_OviSisa", "P_Aiti" }, kesto = 1.85 },
		-- 8.15–9.24 "One hundred and four."
		{ t = 8.1, kamera = "K_Mittari", fov = 70, drift = false, tarkennus = false },
		{ t = 8.12, fov = 56, liuku = 1.0 },
		{ t = 8.05, hahmo = "Kettu", poosi = LUKEE, kesto = 0.15, ilme = "omahyvainen" },
		{ t = 8.0, kyltti = "Kuumemittari", teksti = "104" },
		-- 9.37–10.25 "Mom looked at me."
		{ t = 9.32, kamera = "K_Aiti", fov = 70, drift = false },
		{ t = 9.34, fov = 58, liuku = 0.8 },
		{ t = 9.3, hahmo = "Aiti", kaanny = "Kettu", kesto = 0.1 },
		{ t = 9.34, hahmo = "Aiti", poosi = "kadet_lanteille", kesto = 0.15, ilme = "epaily", katse = "Kettu" },
		{ t = 9.34, hahmo = "Kettu", poosi = NAYTTAA, kesto = 0.15, ilme = "vasynyt", katse = "Aiti" },
		-- 10.25–11.40 "Then she looked at the test."
		{ t = 10.22, kamera = "K_Koe2", fov = 70, drift = false },
		{ t = 10.24, fov = 58, liuku = 1.0 },
		{ t = 10.3, hahmo = "Aiti", katse = "Koepaperi", ilme = "vihainen" },
		{ t = 10.75, hahmo = "Kettu", ilme = "nolo", katse = "Koepaperi" },
		-- 11.52–12.90 "She said, Stay in bed."
		{ t = 11.48, kamera = "K_Kaksi", fov = 62, drift = false },
		{ t = 11.5, fov = 70, liuku = 1.3 },
		{ t = 11.5, hahmo = "Aiti", poosi = "osoita", kesto = 0.18, napakka = true, katse = "Kettu", ilme = "vihainen" },
		{ t = 11.5, hahmo = "Kettu", poosi = SAIRAS, kesto = 0.2, ilme = "pelko", katse = "Aiti" },
		-- 13.05–13.85 "I'll call someone."
		{ t = 13.0, kamera = "K_Puhelin", fov = 70, drift = false },
		{ t = 13.02, fov = 60, liuku = 0.85 },
		{ t = 12.98, hahmo = "Aiti", kaanny = "P_OviSisa", kesto = 0.15 },
		{ t = 13.0, hahmo = "Aiti", poosi = "puhelin", kesto = 0.2, ilme = "epaily", katse = false },
		{ t = 13.6, hahmo = "Aiti", kavele = { "P_OviSisa", "P_Ulkona" }, nopeus = 9 },
		{ t = 13.0, hahmo = "Kettu", irrota = true, piilota = true },
		-- 13.95–14.81 "A doctor? Fine."
		{ t = 13.92, fov = 70, kamera = "K_KettuSivu", kaariajo = 12, kohde = "Kettu", kesto = 1.0 },
		{ t = 13.9, hahmo = "Kettu", poosi = RISTI, kesto = 0.2, ilme = "omahyvainen", katse = false },
		-- 15.03–15.82 "I can fake a cough."
		{ t = 14.98, kamera = "K_KettuLahi", ajo = V(0, 0, 0.7), kesto = 0.9 },
		{ t = 15.0, hahmo = "Kettu", poosi = YSKA, kesto = 0.15, ilme = "virne", katse = "kamera" },
		{ t = 15.3, hahmo = "Kettu", vapina = 0.5, kesto = 0.45 },
		{ t = 15.5, osa = "Ovi", palauta = true },
		{ t = 15.5, hahmo = "Aiti", siirra = "P_AitiPiilo" },
		{ t = 15.7, hahmo = "Opettaja", siirra = "P_OpeOvi" },
		-- 15.96–16.63 "The doorbell rang."
		{ t = 15.96, hahmo = "Kettu", poosi = SHOKKI, kesto = 0.12, napakka = true, ilme = "yllattynyt", katse = false },
		{ t = 16.12, whipPan = { alku = "Kettu", loppu = "Ovi" }, kesto = 0.3, drift = false },
		-- 16.79–17.82 "It wasn't a doctor."
		{ t = 16.75, kamera = "K_Ovi", ajo = V(0, 0, 1.6), kesto = 1.1 },
		{ t = 16.8, osa = "Ovi", kaanna = -95, kesto = 0.45, tyyli = "Back" },
		{ t = 16.75, hahmo = "Opettaja", poosi = "kadet_ristissa", kesto = 0, ilme = "virne" },
		-- 17.96–18.72 "It was my teacher."
		{ t = 17.9, kamera = "K_OpeLahi", ajo = V(0, 0, -1.5), kesto = 0.8 },
		{ t = 17.95, hahmo = "Opettaja", ilme = "omahyvainen", katse = "kamera" },
		-- 18.84–19.88 "With a new test."
		{ t = 18.78, kamera = "K_OpeKoe", ajo = V(0, 0, 0.8), kesto = 0.6 },
		{ t = 18.6, hahmo = "Opettaja", pitele = "UusiKoe", kasi = "oikea", siirto = KOE_OTE },
		{ t = 18.8, hahmo = "Opettaja", poosi = OPE_KOE, kesto = 0.2, napakka = true, ilme = "hymy" },
		{ t = 19.35, kamera = "K_KettuLahi", dollyZoom = 1.5, kohde = "Kettu", kesto = 0.6 },
		{ t = 19.3, hahmo = "Kettu", poosi = SHOKKI, kesto = 0, ilme = "shokki", katse = "kamera" },
		-- 20.01–21.3 "And that's why I got an F..." (opettaja ja äiti valvovat)
		{ t = 19.96, hahmo = "Opettaja", siirra = "P_OpeSanky", leikkauksessa = true },
		{ t = 19.96, hahmo = "Aiti", siirra = "P_AitiLoppu", leikkauksessa = true },
		{ t = 20.0, kamera = "K_Loppu", fov = 70, drift = false },
		{ t = 20.02, fov = 64, liuku = 1.2 },
		{ t = 20.0, hahmo = "Opettaja", irrota = true, piilota = true },
		{ t = 20.0, osa = "KoeSylissa", nayta = true },
		{ t = 20.02, hahmo = "Opettaja", poosi = "kadet_ristissa", kesto = 0, ilme = "omahyvainen", katse = "Kettu" },
		{ t = 20.02, hahmo = "Aiti", poosi = "neutraali", kesto = 0, ilme = "vihainen", katse = "Kettu" },
		{ t = 20.02, hahmo = "Kettu", poosi = KIRJ_A, kesto = 0, ilme = "itku", katse = false },
		{ t = 20.35, hahmo = "Kettu", poosi = KIRJ_B, kesto = 0.15 },
		{ t = 20.65, hahmo = "Kettu", poosi = KIRJ_A, kesto = 0.15 },
		{ t = 20.95, hahmo = "Kettu", poosi = KIRJ_B, kesto = 0.15 },
		-- 21.3–22.5 loop: takaisin avauskuvaan
		{ t = 21.26, hahmo = "Opettaja", siirra = "P_OpePiilo", leikkauksessa = true },
		{ t = 21.26, hahmo = "Aiti", siirra = "P_AitiPiilo", leikkauksessa = true },
		{ t = 21.3, fov = 70, kamera = "K_Avaus", siirtyma = "valahdys", ajo = V(0, 0, 1), kesto = 1.2 },
		{ t = 21.3, osa = "KoeSylissa", piilota = true },
		{ t = 21.3, osa = "Ovi", palauta = true },
		{ t = 21.3, kyltti = "Kuumemittari", teksti = "98" },
		{ t = 21.3, hahmo = "Kettu", pitele = "Kuumemittari", kasi = "oikea", siirto = MITTARI_OTE },
		{ t = 21.32, hahmo = "Kettu", poosi = MITTARI, kesto = 0, ilme = "virne" },
		{ t = 22.55, teksti = "", kesto = 0.01 },
	},
}
