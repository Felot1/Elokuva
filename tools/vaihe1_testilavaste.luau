-- Aja Studiossa Edit-tilan Command Barissa. Luo erillisen Vaihe1_Koe-kohtauksen.
-- Käyttää kahta kopiota olemassa olevasta R15-hahmosta; vanhoja kohtauksia ei muokata.
local RS = game:GetService("ReplicatedStorage")
local T = require(RS.Elokuva.Tyokalut:Clone())
local hahmot = assert(workspace:FindFirstChild("Hahmot"), "Hahmot-kansio puuttuu")
local pohja = hahmot:FindFirstChild("Kettu")
if not pohja then
	for _, m in ipairs(hahmot:GetChildren()) do
		if m:IsA("Model") and m:FindFirstChild("LowerTorso") and m:FindFirstChild("HumanoidRootPart") then pohja = m break end
	end
end
assert(pohja, "Tarvitaan yksi R15-hahmo (mielellään dynaaminen pää)")
-- Uudelleenajo päivittää tämän testilavasteen ja testikohtaukset (V1_*); tuotantokohtaukset säilyvät.
for i, nimi in ipairs({ "V1_A", "V1_B" }) do
	if hahmot:FindFirstChild(nimi) then continue end
	local archivable = pohja.Archivable
	pohja.Archivable = true
	local m = pohja:Clone()
	pohja.Archivable = archivable
	m.Name = nimi
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Script") or d:IsA("LocalScript") then d.Enabled = false end
	end
	local r = m.HumanoidRootPart
	r.Anchored = true
	m:PivotTo(CFrame.new(i == 1 and 0 or -2, 1003, 0) * r.CFrame:ToObjectSpace(m:GetPivot()))
	m.Parent = hahmot
end
local L = T.rakentaja("V1_Lavaste")
L:osa("V1_Lattia", Vector3.new(44, 1, 36), CFrame.new(0, 999.5, 0), "#bbbbbb")
L:osa("V1_Istuin", Vector3.new(3, 0.4, 3), CFrame.new(8, 1001.8, 0), "#4488cc")
L:osa("V1_Jalkatuki", Vector3.new(3, 0.3, 2), CFrame.new(8, 1001, -2.7), "#4488cc")
L:osa("V1_Seina", Vector3.new(5, 6, 2), CFrame.new(-4, 1003, -8), "#996655")
L:osa("V1_Testiseina", Vector3.new(4, 4, 1), CFrame.new(18, 1005, 0), "#555555")
L:osa("V1_Katto", Vector3.new(4, 0.4, 4), CFrame.new(18, 1009.5, 4), "#3388ff")
local lamppu = L:osa("V1_Lamppu", Vector3.new(0.3, 0.3, 1), CFrame.new(0, 1001, 4), "#333333")
L:valo(lamppu, "piste", { 255, 255, 220 }, 2, 12)
T.piste("V1_Takana", Vector3.new(0, 1005, 12), nil, 1004.9)
T.piste("V1_Tuolille", Vector3.new(8, 1000.1, 0), nil, 1000)
T.piste("V1_Siirto", Vector3.new(-6, 1000.1, 0), nil, 1000)
T.piste("V1_Reitti", Vector3.new(2, 1000.1, 4), nil, 1000)
T.kamera("V1_Leikkaus", Vector3.new(-6, 1005, -5), Vector3.new(-6, 1003, 0))
T.kamera("V1_Sisalla", Vector3.new(18, 1005, 0), Vector3.new(18, 1005, 4))
T.kamera("V1_Lahella", Vector3.new(18, 1005, -1), Vector3.new(18, 1005, 4))
T.kamera("V1_KatonYlla", Vector3.new(18, 1011, 4), Vector3.new(18, 1000, 0))
L:osa("V1_Lasi", Vector3.new(2, 4, 1), CFrame.new(14, 1005, 0), "#88ccff", nil, { lapinakyvyys = 0.7 })
T.kamera("V1_Lasissa", Vector3.new(14, 1005, 0), Vector3.new(14, 1005, 4))
T.kohtaus("Vaihe1_Kamerat", [==[
return { asetukset = { aloitaMustasta = false }, tapahtumat = {
	{ t = 0, kamera = "V1_Sisalla" }, { t = 1, kamera = "V1_Lahella" },
	{ t = 2, kamera = "V1_KatonYlla" }, { t = 3, kamera = "V1_Lasissa" },
} }
]==])
T.kohtaus("Vaihe1_Koe", [==[
return {
	asetukset = { automaattinen = 1, aloitaMustasta = false, idle = false, laatu = 2,
		kasivara = 0, elavakamera = false, reitinhaku = false, valvonta = false, kuuntelijat = false, rapytys = false },
	tapahtumat = {
		{ t = 0, kamera = { kohde = "V1_A", rajaus = "koko", kulma = "vino" } },
		{ t = 0, hahmo = "V1_A", lopeta = "kaikki" },
		{ t = 0, hahmo = "V1_A", katse = "V1_Takana" },
		{ t = 0, hahmo = "V1_A", vapina = 0.6 },
		{ t = 3, hahmo = "V1_A", ilme = "shokki", reaktio = "!", aani = "ding", kombo = "vineboom" },
		{ t = 5, hahmo = "V1_A", vapina = 0, katse = false },
		{ t = 5, hahmo = "V1_A", poosi = "istuu_nojaa", kesto = 0 },
		{ t = 6, hahmo = "V1_A", ele = "haukottelee" },
		{ t = 8, hahmo = "V1_A", poosi = false },
		{ t = 8.5, hahmo = "V1_A", pohja = false },
		{ t = 9, hahmo = "V1_A", siirra = "V1_Tuolille" },
		{ t = 9.1, hahmo = "V1_A", istu = "V1_Lavaste/V1_Istuin", asento = "lepotuoli", kesto = 0.4 },
		{ t = 9.1, kamera = { kohde = "V1_A", rajaus = "koko", kulma = "sivulta", seuraa = true } },
		{ t = 10, hahmo = "V1_A", ele = "haukottelee" },
		{ t = 11, hahmo = "V1_A", nouse = true },
		{ t = 12, hahmo = "V1_A", siirra = "V1_Siirto", leikkauksessa = true },
		{ t = 12.2, kamera = "V1_Leikkaus", siirtyma = "musta" },
		{ t = 13, hahmo = "V1_A", pitele = "V1_Lamppu" },
		{ t = 14, hahmo = "V1_A", irrota = true, piilota = true, valo = false },
		{ t = 16, kamera = { kohde = { "V1_A", "V1_B" }, pehmeys = 0 } },
		{ t = 16.1, hahmo = "V1_B", kavele = "V1_Reitti", kesto = 1, pehmea = false },
		{ t = 19, hahmo = "V1_A", poosi = { vartalo = { 0, 150, 0 } }, kesto = 0 },
		{ t = 20, hahmo = "V1_A", poosi = false },
		{ t = 21, hahmo = "V1_A", kaanny = "V1_B", katse = "V1_B", kesto = 0.7 },
	},
}
]==])
print("Vaihe1_Koe luotu. Valitse se T.valitse-komennolla, Play, testaa ajat docs/VAIHE1_TESTIT.md:n mukaan.")
return T.tarkista("Vaihe1_Koe")
