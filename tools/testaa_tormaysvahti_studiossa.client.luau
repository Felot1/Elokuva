-- Erillinen testiplace: Workspace.Hahmot.Kettu (oikea R15), Ohjaaja pois käytöstä.
-- Kopioi LocalScriptiksi StarterPlayerScriptsiin. Play, Client Output.
-- Valinnainen ovikävely: aja ensin tools/testaa_ovet_reitit_studiossa.luau Editissä.
local E = require(game.ReplicatedStorage.Elokuva)
local C = E.C
local m = assert(workspace:WaitForChild("Hahmot"):FindFirstChild("Kettu"), "Tarvitaan oikea Kettu-pohja")
assert(m:FindFirstChildOfClass("Humanoid") and m:FindFirstChild("Head"), "R15-rigi puuttuu")
-- Vector3-siirto säilyttää ajossa korkeuden: aseta testirigi ensin testilattialle.
local juuri, hum = m.HumanoidRootPart, m:FindFirstChildOfClass("Humanoid")
m:PivotTo(m:GetPivot() + (Vector3.new(100, 1000 + hum.HipHeight + juuri.Size.Y/2, 0) - juuri.Position))
assert(not workspace:FindFirstChild("Lavaste_Vahtikoe"), "Testikansio on jo olemassa")
local f = Instance.new("Folder")
f.Name, f.Parent = "Lavaste_Vahtikoe", workspace
local lattia = Instance.new("Part")
lattia.Name, lattia.Size, lattia.CFrame = "Lattia", Vector3.new(25, 1, 25), CFrame.new(100, 999.5, 0)
lattia.Anchored, lattia.Parent = true, f
local levy = Instance.new("Part")
levy.Name, levy.Size, levy.CFrame = "Levy", m.Head.Size + Vector3.new(0.2, 0.2, 0.2), CFrame.new(100, 1020, 0)
levy.Anchored, levy.CanCollide, levy.CanQuery, levy.Parent = true, false, true, f
local kohtaus = {
	asetukset = { tormaysvahti = true, valvonta = false, reitinhaku = false, kuvatarkastus = false },
	tapahtumat = {
		{ t = 0, hahmo = "Kettu", siirra = Vector3.new(100, 1000, 0) },
		{ t = 0, kamera = { kohde = "Kettu", rajaus = "puoli" } },
		{ t = 10, hahmo = "Kettu", poosi = false },
	},
}
local function raportti()
	return workspace:GetAttribute("ElokuvaTormaysraportti") or ""
end
local function maara()
	local n = 0
	for rivi in raportti():gmatch("[^\n]+") do
		if rivi:find("Kettu.Head", 1, true) and rivi:find("Lavaste_Vahtikoe.Levy", 1, true) then n += 1 end
	end
	return n
end
E.aja(kohtaus)
local id = C.ajoId
local function odota(s)
	C.odota(s)
	assert(id == C.ajoId, "Testi keskeytettiin uudella ajolla")
end
odota(0.5)
levy.CFrame = m.Head.CFrame
local alku = C.aika()
odota(0.3)
assert(maara() == 1, "Pään todellinen osuma puuttuu tai toistuu joka näytteellä")
local havainto = tonumber(raportti():match("t=([%d.]+) Kettu%.Head"))
assert(havainto and havainto >= alku - 0.02 and havainto <= alku + 0.2, "Näytteen aikaleima/väli on väärä")
odota(0.3)
assert(maara() == 1, "Jatkuva osuma täyttää lokin")
levy.LocalTransparencyModifier = 1
odota(0.3)
levy.CFrame = m.Head.CFrame
odota(0.3)
assert(maara() == 1, "Piilotettu osa raportoitui")
levy.LocalTransparencyModifier = 0
odota(0.3)
assert(maara() == 2, "Uusi kontakti ei raportoitunut näyttämisen jälkeen")
C.jaadyta()
local pysaytys = C.aika()
C.odota(0.3, true)
assert(C.aika() == pysaytys and maara() == 2, "Pysäytys ei säilyttänyt aikaa/raporttia")
C.sulata()
levy.CFrame += Vector3.new(0, 10, 0)
odota(0.3)
C.asetukset.tormaysvahti = false
workspace:SetAttribute("ElokuvaTormaysvahti", false)
levy.CFrame = m.Head.CFrame
odota(0.3)
assert(maara() == 2, "Vahti ei sammunut")
workspace:SetAttribute("ElokuvaTormaysvahti", true)
odota(0.3)
assert(maara() == 3, "Attribuutti ei käynnistänyt vahtia")
levy.CFrame += Vector3.new(0, 10, 0)
kohtaus.asetukset.tormaysvahti = true
E.aja(kohtaus) -- sama palauta-ketju kuin R-uudelleenkäynnistyksessä
id = C.ajoId
assert(raportti() == "", "Uudelleenkäynnistys ei tyhjentänyt raporttia")
odota(0.3)
print("TÖRMÄYSVAHTI OK: osan nimi, 0.1 s näytteet, kontaktin alku, piilotus, tauko, valinta ja R-palautus")

local ovikoe = workspace:FindFirstChild("Lavaste_Ovikoe")
if ovikoe then
	local ovi = ovikoe.Uusi.KoeOvi
	E.aja({
		asetukset = { tormaysvahti = true, valvonta = false, reitinhaku = false, kuvatarkastus = false },
		tapahtumat = {
			{ t = 0, hahmo = "Kettu", siirra = Vector3.new(0, 1000, -12) },
			{ t = 0, osa = ovi, kaanna = -110, kesto = 0.3 },
			{ t = 0, kamera = { kohde = "Kettu", rajaus = "laaja" } },
			{ t = 0.8, hahmo = "Kettu", kavele = Vector3.new(0, 1000, -4), kesto = 4, kaaret = false },
			{ t = 6, hahmo = "Kettu", poosi = false },
		},
	})
	id = C.ajoId
	odota(5.2)
	assert(not raportti():find("KoeOvi", 1, true), "Kettu osui oveen/karmeihin: " .. raportti())
	assert(math.abs(m.HumanoidRootPart.Position.Z + 4) < 0.1, "Hahmo ei kulkenut aukon läpi")
	print("OVIKÄVELY OK t=0.8–4.8: Kettu kulki 5.2 nastan aukosta ilman ovi-/karmiosumia")
else
	warn("Oviliike jäi testaamatta: aja ensin Editin ovi/reittikoe")
end
