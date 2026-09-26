-- Kohtaus: The Last Loop (Exit 8 -henkinen, englanninkielinen, 9:16)
local VIHREA = Color3.fromRGB(90, 255, 140)
local SEURAA = Vector3.new(-1.2, 1.9, 6.5)
local N = 6.5
local t = {}
local function lisaa(rivit) for _, r in ipairs(rivit) do table.insert(t, r) end end
local function vastaantulija(L, viive)
	lisaa({ { t = L + (viive or 4.6), hahmo = "Commuter", kavele = { "Vastaantulija_Kulma", "Vastaantulija_Loppu" }, nopeus = 6 } })
end

-- siirtymä: musta -> alkuun, Max kävelee jo ennen kuin kuva aukeaa
local function siirtyma(T, n, kohde, extra, viive)
	lisaa({
		{ t = T, haivytys = "mustaan", kesto = 0.45 },
		{ t = T + 0.55, hahmo = "Max", siirra = "Alku_Taka" },
		{ t = T + 0.55, hahmo = "Max", ilme = "normaali" },
		{ t = T + 0.55, hahmo = "Commuter", siirra = "Vastaantulija_Sivu" },
		{ t = T + 0.55, kamera = "E_Numero" },
		{ t = T + 0.55, fov = 70 },
		{ t = T + 0.55, kyltti = "Kyltti_Numero", teksti = "EXIT " .. n },
		{ t = T + 0.55, laskuri = "EXIT " .. n .. " / 3", vari = VIHREA },
		{ t = T + 0.6, hahmo = "Max", kavele = kohde, nopeus = N },
		{ t = T + 0.75, haivytys = "auki", kesto = 0.45 },
		{ t = T + 2.6, seuraa = "Max", etaisyys = SEURAA },
	})
	for _, r in ipairs(extra or {}) do
		local k = table.clone(r)
		k.t = T + 0.55
		table.insert(t, k)
	end
	vastaantulija(T + 0.6, viive)
	return T + 0.6
end

---------------------------------------------------------------- KIERROS 1 (alkaa liikkeestä): kaikki normaalia
lisaa({
	{ t = 0, hahmo = "Max2", piilota = true },
	{ t = 0, hahmo = "Max", siirra = "Alku_Taka" },
	{ t = 0, hahmo = "Max", ilme = "normaali" },
	{ t = 0, hahmo = "Commuter", siirra = "Vastaantulija_Sivu" },
	{ t = 0, hahmo = "Max", kavele = "Kulma", nopeus = N },
	{ t = 0, seuraa = "Max", etaisyys = SEURAA },
	{ t = 0, fov = 70 },
	{ t = 0, laskuri = "EXIT 0 / 3" },
	{ t = 0.15, haivytys = "auki", kesto = 0.4 },
	{ t = 0.3, teksti = "Most people miss the last anomaly 👀", kesto = 36.4, paikka = "yla", koko = 0.95 },
	{ t = 0.9, teksti = '<font color="#FF5A5A">❌ Anomaly? TURN BACK</font>\n<font color="#5AFF8C">✅ No anomaly? KEEP GOING</font>', kesto = 3.6, paikka = "ala", koko = 0.95 },
})
vastaantulija(0)

---------------------------------------------------------------- KIERROS 2: kissan silmät seuraavat
local L2 = siirtyma(8.0, 1, "Juliste_Ohi", {
	{ osa = "Kissa_Pupillit", liiku = Vector3.new(0, 0, -0.15) },
}, 8.0)
lisaa({
	{ t = L2 + 3.3, osa = "Kissa_Pupillit", liiku = Vector3.new(0, 0, 0.3), kesto = 2.0 },
	{ t = L2 + 5.15, hahmo = "Max", kaanny = "Juliste_Katse", kesto = 0.9 },
	{ t = L2 + 5.4, kamera = "E_Juliste_Lahi" },
	{ t = L2 + 5.4, fov = 70 },
	{ t = L2 + 5.5, fov = 52, liuku = 2.4, tyyli = "Sine" },
	{ t = L2 + 7.0, osa = "Kissa_Pupillit", liiku = Vector3.new(0, 0.02, 0.04), kesto = 0.25 },
	{ t = L2 + 8.0, kamera = "E_MaxKasvot" },
	{ t = L2 + 8.0, fov = 70 },
	{ t = L2 + 8.0, hahmo = "Max", ilme = "pelko" },
	{ t = L2 + 8.2, hahmo = "Max", puhu = "...Nope.", kesto = 1.4 },
	{ t = L2 + 9.6, hahmo = "Max", kaanny = "Alku_Taka", kesto = 0.6 },
	{ t = L2 + 10.1, seuraa = "Max", etaisyys = SEURAA },
	{ t = L2 + 10.1, hahmo = "Max", kavele = "Alku_Taka", nopeus = 7 },
})

---------------------------------------------------------------- KIERROS 3: viimeinen – kurkistus kulman takaa
local L3 = siirtyma(L2 + 11.6, 2, { "Kulma", "Portaat_Ala" }, {
	{ osa = "Kissa_Pupillit", liiku = Vector3.new(0, -0.02, -0.19) },
})
lisaa({
	{ t = L3 + 3.3, osa = "Kurkistaja", nayta = true },
	{ t = L3 + 3.4, osa = "Kurkistaja", liiku = Vector3.new(-0.8, 0, 0), kesto = 0.45 },
	{ t = L3 + 4.6, osa = "Kurkistaja", liiku = Vector3.new(0.8, 0, 0), kesto = 0.35 },
	{ t = L3 + 5.1, osa = "Kurkistaja", piilota = true },
	{ t = L3 + 7.6, hahmo = "Max", puhu = "...All clear.", kesto = 1.4 },
	{ t = L3 + 8.9, kamera = "E_Portaat" },
	{ t = L3 + 9.8, kamera = "E_PortaatEdesta" },
	{ t = L3 + 10.2, hahmo = "Max", ilme = "hymy" },
	{ t = L3 + 10.3, hahmo = "Max", puhu = "Finally.", kesto = 1.2 },
})

---------------------------------------------------------------- LOPPU: se oli siellä koko ajan
local F = L3 + 11.7
lisaa({
	{ t = F, valot = "Loisteputket", valkkyy = 0.35 },
	{ t = F + 0.1, hahmo = "Max2", siirra = "Max2_Takana" },
	{ t = F + 0.1, hahmo = "Max2", nayta = true },
	{ t = F + 0.1, hahmo = "Max2", ilme = "karmiva", kesto = 0.5 },
	{ t = F + 1.7, hahmo = "Max", ilme = "normaali" },
	{ t = F + 1.9, hahmo = "Max", kaanny = "Max2", kesto = 1.3 },
	{ t = F + 2.9, hahmo = "Max", ilme = "pelko" },
	{ t = F + 3.3, kamera = "E_Max2_Lahi" },
	{ t = F + 3.3, fov = 70 },
	{ t = F + 3.3, osa = "Max2_Silmat", nayta = true },
	{ t = F + 4.2, hahmo = "Max2", anim = "osoitus", kesto = 0.6 },
	{ t = F + 4.25, hahmo = "Max2", juokse = "Syoksy", nopeus = 24 },
	{ t = F + 4.25, fov = 60, liuku = 0.1 },
	{ t = F + 4.25, heilunta = 2.2, kesto = 0.35 },
	{ t = F + 4.35, haivytys = "mustaan", kesto = 0.04 },
	{ t = F + 5.1, teksti = '<font color="#FF3B3B"><b>EXIT 0</b></font>', kesto = 1.6, paikka = "keski", koko = 2.2, ylin = true },
	{ t = F + 7.0, teksti = "He was there the whole time.\nDid you see him? 👇", kesto = 4, paikka = "keski", koko = 1.1, ylin = true },
})

return {
	asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = true, fov = 70, automaattinen = 2 },
	tapahtumat = t,
}
