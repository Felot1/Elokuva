-- Kohtaus: EXIT 3 (Exit 8 -henkinen, rauhallinen tempo, englanninkielinen, 9:16)
local PUNA = Color3.fromRGB(255, 60, 60)
local VIHREA = Color3.fromRGB(90, 255, 140)
local SEURAA = Vector3.new(-1.2, 1.9, 6.5)
local NOPEUS = 6.5
local t = {}
local function lisaa(rivit) for _, r in ipairs(rivit) do table.insert(t, r) end end

local function siirtyma(T, n, extra)
	lisaa({
		{ t = T, haivytys = "mustaan", kesto = 0.5 },
		{ t = T + 0.6, hahmo = "Max", siirra = "Alku" },
		{ t = T + 0.6, hahmo = "Max", ilme = "normaali" },
		{ t = T + 0.6, hahmo = "Commuter", siirra = "Vastaantulija_Alku" },
		{ t = T + 0.6, kamera = "E_Numero" },
		{ t = T + 0.6, fov = 70 },
		{ t = T + 0.6, kyltti = "Kyltti_Numero", teksti = "EXIT " .. n },
		{ t = T + 0.6, laskuri = "EXIT " .. n .. " / 3", vari = VIHREA },
		{ t = T + 0.7, haivytys = "auki", kesto = 0.5 },
	})
	for _, r in ipairs(extra or {}) do
		local k = table.clone(r)
		k.t = T + 0.6
		table.insert(t, k)
	end
	return T + 2.4
end

---------------------------------------------------------------- INTRO: säännöt
lisaa({
	{ t = 0, kamera = "E_Saanto" },
	{ t = 0, hahmo = "Max", kaanny = "Saanto_Katse", kesto = 0.01 },
	{ t = 0, hahmo = "Max2", piilota = true },
	{ t = 0, haivytys = "auki", kesto = 0.8 },
	{ t = 0.2, teksti = "Spot the anomaly 👀", kesto = 49, paikka = "yla", koko = 1.0 },
	{ t = 0.2, laskuri = "EXIT 0 / 3" },
	{ t = 0.8, fov = 60, liuku = 3.5, tyyli = "Sine" },
	{ t = 1.0, teksti = '<font color="#FF5A5A">❌ Anomaly? TURN BACK</font>\n<font color="#5AFF8C">✅ No anomaly? KEEP GOING</font>', kesto = 3.6, paikka = "ala", koko = 0.95 },
	{ t = 4.7, hahmo = "Max", puhu = "Easy. Just pay attention.", kesto = 1.6 },
	{ t = 5.4, hahmo = "Max", kaanny = "Kulma", kesto = 0.5 },
})

---------------------------------------------------------------- KIERROS 1: kaikki normaalia
local T = 6.0
lisaa({
	{ t = T, fov = 70 },
	{ t = T, seuraa = "Max", etaisyys = SEURAA },
	{ t = T, hahmo = "Max", kavele = "Kulma", nopeus = NOPEUS },
	{ t = T, hahmo = "Commuter", kavele = "Vastaantulija_Loppu", nopeus = 7 },
	{ t = T + 3.4, hahmo = "Max", puhu = "Cat poster. Lights. Some guy.", kesto = 2.4 },
	{ t = T + 6.0, hahmo = "Max", puhu = "All normal.", kesto = 1.3 },
})
T = siirtyma(T + 7.4, 1)

---------------------------------------------------------------- KIERROS 2: juliste tuijottaa -> käänny takaisin
lisaa({
	{ t = T - 1.8, kyltti = "Juliste_Kuva", teksti = "😼" },
	{ t = T - 1.8, kyltti = "Juliste_Teksti", teksti = '<font color="#D01010"><b>I SEE YOU</b></font>' },
	{ t = T, seuraa = "Max", etaisyys = SEURAA },
	{ t = T, hahmo = "Max", kavele = "Juliste_Eteen", nopeus = NOPEUS },
	{ t = T, hahmo = "Commuter", kavele = "Vastaantulija_Loppu", nopeus = 5 },
	{ t = T + 3.2, hahmo = "Max", kaanny = "Juliste_Katse", kesto = 0.6 },
	{ t = T + 3.3, kamera = "E_Juliste" },
	{ t = T + 3.4, fov = 50, liuku = 2.2, tyyli = "Sine" },
	{ t = T + 5.7, kamera = "E_MaxKasvot" },
	{ t = T + 5.7, fov = 70 },
	{ t = T + 5.7, hahmo = "Max", ilme = "pelko" },
	{ t = T + 6.0, hahmo = "Max", puhu = "...Nope.", kesto = 1.4 },
	{ t = T + 7.4, hahmo = "Max", kaanny = "Alku", kesto = 0.5 },
	{ t = T + 7.9, seuraa = "Max", etaisyys = SEURAA },
	{ t = T + 7.9, hahmo = "Max", kavele = "Alku", nopeus = NOPEUS },
})
T = siirtyma(T + 9.6, 2, {
	{ kyltti = "Juliste_Kuva", teksti = "😺" },
	{ kyltti = "Juliste_Teksti", teksti = "<b>PURR COLA</b>\nSmile every day!" },
	{ hahmo = "Commuter", piilota = true },
	{ hahmo = "Max2", siirra = "Vastaantulija_Alku" },
	{ hahmo = "Max2", nayta = true },
})

---------------------------------------------------------------- KIERROS 3: ohikulkija onkin Max2
lisaa({
	{ t = T, seuraa = "Max", etaisyys = SEURAA },
	{ t = T, hahmo = "Max", kavele = "Kulma", nopeus = 6 },
	{ t = T, hahmo = "Max2", kavele = "Max2_Pysahdys", nopeus = 7 },
	{ t = T + 1.2, hahmo = "Max", puhu = "Poster... normal.", kesto = 1.6 },
	{ t = T + 3.2, hahmo = "Max", puhu = "Evening.", kesto = 1.0 },
	{ t = T + 4.4, hahmo = "Max2", kaanny = "Max", kesto = 0.8 },
	{ t = T + 4.6, hahmo = "Max2", ilme = "karmiva", kesto = 0.6 },
	{ t = T + 5.5, kamera = "E_Max2_Katse" },
	{ t = T + 5.5, fov = 70 },
	{ t = T + 5.6, fov = 52, liuku = 2.0, tyyli = "Sine" },
	{ t = T + 7.6, fov = 70 },
	{ t = T + 7.6, seuraa = "Max", etaisyys = SEURAA },
	{ t = T + 7.9, hahmo = "Max", puhu = "Everything's normal... I think.", kesto = 2.0 },
})

---------------------------------------------------------------- LOPPU: portaat... EXIT 0
local F = T + 10.0
lisaa({
	{ t = F, hahmo = "Max", kaanny = "Portaat_Ala", kesto = 0.5 },
	{ t = F, kamera = "E_Portaat" },
	{ t = F + 0.5, hahmo = "Max", kavele = "Portaat_Ala", nopeus = 6 },
	{ t = F + 0.8, hahmo = "Max", ilme = "hymy" },
	{ t = F + 0.8, hahmo = "Max", puhu = "Finally! EXIT 3!", kesto = 1.5 },
	{ t = F + 2.4, valot = "Kyltti_Portaat", valkkyy = 1.0 },
	{ t = F + 2.4, valot = "Loisteputket", valkkyy = 1.0 },
	{ t = F + 3.2, kyltti = "Kyltti_Portaat", teksti = "EXIT 0" },
	{ t = F + 3.5, valot = "Kyltti_Portaat", vari = Color3.fromRGB(220, 30, 30) },
	{ t = F + 3.2, laskuri = "EXIT 0 / 3", vari = PUNA },
	{ t = F + 3.3, fov = 55, liuku = 1.2, tyyli = "Sine" },
	{ t = F + 4.6, fov = 70 },
	{ t = F + 4.6, kamera = "E_MaxPortaat" },
	{ t = F + 4.6, hahmo = "Max", ilme = "pelko" },
	{ t = F + 4.6, heilunta = 0.6, kesto = 0.3 },
	{ t = F + 4.8, hahmo = "Max", puhu = "...No.", kesto = 1.6 },
	{ t = F + 6.6, haivytys = "mustaan", kesto = 1.2 },
	{ t = F + 7.9, teksti = "What did he miss? 👇", kesto = 3, paikka = "keski", koko = 1.3, ylin = true },
})

return {
	asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = true, fov = 70, automaattinen = 2 },
	tapahtumat = t,
}
