-- Kohtaus: Spot the Anomaly v2 (englanninkielinen, 9:16)
local PUNA = Color3.fromRGB(255, 60, 60)
local VIHREA = Color3.fromRGB(90, 255, 140)
local VALO_PUNA = Color3.fromRGB(255, 50, 45)
local TAVOITE = 4

local t = {}
local function lisaa(rivit) for _, r in ipairs(rivit) do table.insert(t, r) end end

-- siirtymä uuteen kierrokseen: musta välähdys -> kyltti uudella numerolla
local function siirtyma(T, n, oikein, palautus)
	lisaa({
		{ t = T, haivytys = "mustaan", kesto = 0.12 },
		{ t = T + 0.15, hahmo = "Max", siirra = "Alku" },
		{ t = T + 0.15, hahmo = "Max", ilme = "normaali" },
		{ t = T + 0.15, kamera = "K_Numero" },
		{ t = T + 0.15, fov = 70 },
		{ t = T + 0.15, kyltti = "Kyltti_Numero", teksti = "EXIT " .. n },
		{ t = T + 0.15, laskuri = "EXIT " .. n .. " / " .. TAVOITE, vari = oikein and VIHREA or PUNA },
		{ t = T + 0.16, haivytys = "auki", kesto = 0.15 },
		{ t = T + 0.2, teksti = oikein and "✅" or "❌", kesto = 0.6, paikka = "ala", koko = 3 },
	})
	for _, r in ipairs(palautus or {}) do
		local k = table.clone(r)
		k.t = T + 0.15
		table.insert(t, k)
	end
	return T + 0.85
end

---------------------------------------------------------------- HOOK + säännöt
lisaa({
	{ t = 0, kamera = "K_Hook" },
	{ t = 0, haivytys = "auki", kesto = 0.2 },
	{ t = 0, hahmo = "Max2", piilota = true },
	{ t = 0.05, teksti = "Spot the anomaly before he does 👀", kesto = 35, paikka = "yla", koko = 0.85 },
	{ t = 0.05, fov = 58, liuku = 1.0, tyyli = "Quad" },
	{ t = 0.8, teksti = '<font color="#FF5A5A">❌ Wrong? TURN BACK</font>\n<font color="#5AFF8C">✅ Normal? KEEP WALKING</font>\n\nReach <font color="#FFD23C"><b>EXIT 4</b></font> to escape!', kesto = 2.6, paikka = "ala", koko = 0.95 },
	{ t = 3.4, hahmo = "Max", ilme = "hymy" },
	{ t = 3.4, hahmo = "Max", puhu = "Easy.", kesto = 0.8 },
})

---------------------------------------------------------------- Kierros 1: normaali
lisaa({
	{ t = 4.2, fov = 70 },
	{ t = 4.2, laskuri = "EXIT 0 / " .. TAVOITE },
	{ t = 4.2, seuraa = "Max", etaisyys = Vector3.new(2, 2.3, 4.8) },
	{ t = 4.2, hahmo = "Max", kavele = "Ovi_Piste", nopeus = 13 },
	{ t = 5.7, kamera = "K_OviTaka" },
})
local T = siirtyma(7.1, 1, true)

---------------------------------------------------------------- Kierros 2: kello taaksepäin, Max EI huomaa
lisaa({
	{ t = T, osa = "Kello_Viisarit", kierra = -540 },
	{ t = T, kamera = "K_Kaytava" },
	{ t = T, hahmo = "Max", kavele = "Ovi_Piste", nopeus = 13 },
	{ t = T + 0.9, kamera = "K_Kello" },
	{ t = T + 1.9, kamera = "K_OviTaka" },
	{ t = T + 2.95, haivytys = "valahdys", vari = PUNA, kesto = 0.5 },
	{ t = T + 2.95, kamera = "K_Max_Ovi" },
	{ t = T + 2.95, heilunta = 1.6, kesto = 0.45 },
	{ t = T + 2.95, hahmo = "Max", ilme = "shokki" },
	{ t = T + 2.95, laskuri = "EXIT 0 / " .. TAVOITE, vari = PUNA },
	{ t = T + 3.0, teksti = '<font color="#FF4A4A">❌ WRONG!</font>', kesto = 1, paikka = "keski", koko = 1.8 },
	{ t = T + 3.1, hahmo = "Max", puhu = "WHAT?!", kesto = 1.0 },
	{ t = T + 4.0, efekti = "rewind", kesto = 1.8 },
	{ t = T + 4.0, kamera = "K_Kello_Lahi" },
	{ t = T + 4.05, korosta = "Kello", teksti = "The clock was running backwards", kesto = 1.75 },
})
T = siirtyma(T + 5.8, 0, false, { { osa = "Kello_Viisarit", palauta = true } })

---------------------------------------------------------------- Kierros 3: talonmies tuijottaa seinää
lisaa({
	{ t = T, hahmo = "Janitor", kaanny = "P_Seina", kesto = 0.01 },
	{ t = T, kamera = "K_Kaytava" },
	{ t = T, hahmo = "Max", kavele = "Kaanto_Piste", nopeus = 10 },
	{ t = T + 0.6, kamera = "K_Talonmies" },
	{ t = T + 1.1, korosta = "Janitor", teksti = "Janitor staring at the wall", kesto = 1.6 },
	{ t = T + 1.1, hahmo = "Max", ilme = "vihainen" },
	{ t = T + 1.1, hahmo = "Max", puhu = "Nope.", kesto = 0.9 },
	{ t = T + 1.9, hahmo = "Max", kaanny = 180, kesto = 0.25 },
})
T = siirtyma(T + 2.7, 1, true, { { hahmo = "Janitor", kaanny = "P_Keski", kesto = 0.01 } })

---------------------------------------------------------------- Kierros 4: kaapit auki
lisaa({
	{ t = T, osa = "Kaappien_Ovet", piilota = true },
	{ t = T, osa = "Kaapit_Auki", nayta = true },
	{ t = T, kamera = "K_Kaytava" },
	{ t = T, hahmo = "Max", kavele = "Kaanto_Piste", nopeus = 10 },
	{ t = T + 0.6, kamera = "K_Kaapit" },
	{ t = T + 0.7, korosta = "Auki_Esimerkki", teksti = "Every locker is open", kesto = 1.4 },
	{ t = T + 1.6, kamera = "K_Max_Kaanto" },
	{ t = T + 1.6, hahmo = "Max", ilme = "pelko" },
	{ t = T + 1.6, hahmo = "Max", puhu = "Nope!", kesto = 0.8 },
	{ t = T + 2.0, hahmo = "Max", kaanny = 180, kesto = 0.25 },
})
T = siirtyma(T + 2.6, 2, true, { { osa = "Kaappien_Ovet", nayta = true }, { osa = "Kaapit_Auki", piilota = true } })

---------------------------------------------------------------- Kierros 5: punaiset valot
lisaa({
	{ t = T, valot = "Loisteputket", vari = VALO_PUNA },
	{ t = T, kamera = "K_Kaytava" },
	{ t = T, hahmo = "Max", kavele = "Kaanto_Piste", nopeus = 10 },
	{ t = T + 0.4, teksti = '<font color="#FF4A4A">🔴 Red lights</font>', kesto = 1.4, paikka = "ala", koko = 1 },
	{ t = T + 1.0, kamera = "K_Max_Kaanto" },
	{ t = T + 1.0, hahmo = "Max", ilme = "pelko" },
	{ t = T + 1.0, hahmo = "Max", puhu = "Yeah... no.", kesto = 0.9 },
	{ t = T + 1.5, hahmo = "Max", kaanny = 180, kesto = 0.25 },
})
T = siirtyma(T + 2.1, 3, true, { { valot = "Loisteputket", palauta = true } })

---------------------------------------------------------------- Viimeinen kierros: "kaikki normaalia" (Max2 seisoo käytävällä)
lisaa({
	{ t = T, hahmo = "Max2", siirra = "Max2_Kaytava" },
	{ t = T, hahmo = "Max2", nayta = true },
	{ t = T, kamera = "K_Kaytava" },
	{ t = T, hahmo = "Max", kavele = "Ovi_Piste", nopeus = 8.5 },
	{ t = T + 0.1, teksti = "Last one. Find it 👀", kesto = 1.8, paikka = "ala", koko = 1.05 },
	{ t = T + 1.3, kamera = "K_Kello" },
	{ t = T + 1.35, hahmo = "Max", puhu = "Clock... normal.", kesto = 0.9 },
	{ t = T + 2.2, kamera = "K_Talonmies" },
	{ t = T + 2.25, hahmo = "Max", puhu = "Janitor... normal.", kesto = 0.8 },
	{ t = T + 3.0, kamera = "K_OviTaka" },
	{ t = T + 3.9, hahmo = "Max", ilme = "hymy" },
	{ t = T + 3.9, hahmo = "Max", puhu = "EASY!", kesto = 0.6 },
})
local V = T + 4.5
lisaa({
	{ t = V, haivytys = "valahdys", vari = PUNA, kesto = 0.6 },
	{ t = V, kamera = "K_Max_Ovi" },
	{ t = V, heilunta = 2, kesto = 0.5 },
	{ t = V, hahmo = "Max", ilme = "shokki" },
	{ t = V, laskuri = "EXIT 0 / " .. TAVOITE, vari = PUNA },
	{ t = V + 0.05, teksti = '<font color="#FF4A4A">❌ WRONG!</font>', kesto = 1, paikka = "keski", koko = 1.8 },
	{ t = V + 0.15, hahmo = "Max", puhu = "WHAT?! I checked EVERYTHING!", kesto = 1.7 },
	{ t = V + 1.9, efekti = "rewind", kesto = 1.7 },
	{ t = V + 1.9, hahmo = "Max", siirra = "Alku" },
	{ t = V + 1.9, kamera = "K_Kaytava" },
	{ t = V + 1.95, korosta = "Max2", teksti = "Did you see HIM?", kesto = 1.65 },
	{ t = V + 3.6, hahmo = "Max", siirra = "Ovi_Piste" },
	{ t = V + 3.6, hahmo = "Max2", siirra = "Max2_Piste" },
	{ t = V + 3.6, kamera = "K_Paljastus" },
	{ t = V + 3.6, hahmo = "Max", ilme = "pelko" },
	{ t = V + 3.65, hahmo = "Max", kaanny = "Max2", kesto = 0.6 },
	{ t = V + 4.3, kamera = "K_Max2_Lahi" },
	{ t = V + 4.3, fov = 70 },
	{ t = V + 4.35, fov = 55, liuku = 0.3, tyyli = "Quad" },
	{ t = V + 4.35, heilunta = 1.2, kesto = 0.35 },
	{ t = V + 4.35, hahmo = "Max2", ilme = "karmiva", kesto = 0.4 },
	{ t = V + 4.4, valot = "Loisteputket", valkkyy = 1.6 },
	{ t = V + 4.7, teksti = "The anomaly was... HIM 👀", kesto = 1.6, paikka = "ala", koko = 1.2 },
	{ t = V + 6.3, haivytys = "mustaan", kesto = 0.05 },
})

return {
	asetukset = { pystyruutu = true, kellonaika = 14, aloitaMustasta = true, fov = 70, automaattinen = 2 },
	tapahtumat = t,
}
