-- Siivoa vain tässä ajossa luodut testiosat, myös assert-virheen jälkeen.
local ennen={} for _,o in ipairs(workspace:GetDescendants()) do ennen[o]=true end
local onnistui,virhe=xpcall(function()
-- Aja Edit-Command Barissa erillisessä testiplacessa, Elokuva-moduulit asennettuina.
assert(not game:GetService("RunService"):IsRunning(), "Aja Edit-tilassa")
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local G = require(game.ReplicatedStorage.Elokuva.Tormaykset:Clone())
local moduulit = game.ReplicatedStorage.Elokuva:Clone()
local S = require(moduulit.Tarkistustila)
assert(not workspace:FindFirstChild("Lavaste_Ovikoe"), "Poista aiempi Lavaste_Ovikoe ennen uusintaa")
local L = T.rakentaja("Lavaste_Ovikoe")
local B, V = CFrame.new, Vector3.new
local perus = V(0, 1000, 0)
local vanha = L:huone("Vanha", perus + V(40, 0, 0), V(16, 10, 16), { ovi = { seina = "etu" } })
local a, b = vanha.Seina_etu_A, vanha.Seina_etu_B
assert(math.abs((b.Position.X - b.Size.X/2) - (a.Position.X + a.Size.X/2) - 4) < 1e-4, "Vanha 4 nastan aukko muuttui")
local huone = L:huone("Uusi", perus, V(16, 10, 16), { ovi = { seina = "etu", turvallinen = true, nimi = "KoeOvi" } })
local ovi, karmit = huone.KoeOvi, huone.KoeOvi_Karmit
assert(ovi:GetAttribute("ElokuvaAukko") == 5.2 and #karmit:GetChildren() == 8, "5.2 aukko / automaattiset karmit puuttuvat")
local pivot, levyCF = ovi:GetPivot(), ovi.Levy.CFrame
local kulma = ovi.Levy.CFrame:PointToObjectSpace(pivot.Position)
assert(math.abs(kulma.X + ovi.Levy.Size.X/2) < 1e-4 and math.abs(kulma.Z - ovi.Levy.Size.Z/2) < 1e-4, "Pivot ei ole saranakulmassa")
local _, vapaa = T.ovenKaanto(ovi, { -110 })
assert(#vapaa == 0, "Uuden oven pitäisi kääntyä -110° huoneeseen ilman seinä/karmiosumaa")
local _, vaarapuoli = T.ovenKaanto(ovi, { 110 })
assert(#vaarapuoli > 0, "Ulospäin väärään saranaan kääntyvän oven osuma jäi löytymättä")
local _, pinnat = T.tarkistaPinnat(huone, { hiljaa = true })
assert(#pinnat == 0, "Uuden huoneen karmit eivät saa olla seinäpintojen tasossa")
assert(ovi:GetPivot() == pivot and ovi.Levy.CFrame == levyCF and not workspace:FindFirstChild("ElokuvaOvikysely"), "Oven mittaus muutti lavastetta tai jätti apuosia")
local suljettu = ovi.Levy.CFrame
L:huone("Uusi", perus, V(16, 10, 16), { ovi = { seina = "etu", turvallinen = true, nimi = "KoeOvi" } })
assert(ovi.Levy.CFrame == suljettu and ovi:GetPivot() == pivot, "Uudelleenrakennus muutti ovea")

local E = T.elokuva()
local C = E.C
local hahmot = T.kansio("Hahmot")
assert(not hahmot:FindFirstChild("OvikoeHahmo"), "Testihahmo on jo olemassa")
local m = Instance.new("Model")
m.Name, m.Parent = "OvikoeHahmo", hahmot
local function kehonosa(n, koko, cf)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored, p.CanCollide, p.Parent = n, koko, cf, true, false, m
	return p
end
local r = kehonosa("HumanoidRootPart", V(2, 2, 1), B(perus + V(0, 3, -12)))
r.Transparency = 1
kehonosa("UpperTorso", V(2, 2, 1), r.CFrame)
kehonosa("RightUpperArm", V(0.8, 2, 0.8), r.CFrame + V(1.4, 0, 0))
kehonosa("Head", V(1, 1, 1), r.CFrame + V(0, 2, 0))
kehonosa("LeftFoot", V(1, 1, 1), B(perus + V(-0.5, 0.5, -12)))
local hum = Instance.new("Humanoid")
hum.HipHeight, hum.Parent = 2, m
m.PrimaryPart = r
L:osa("Ulkolattia", V(20, 1, 10), B(perus + V(0, -0.5, -13)))
local function tarkista(rivit)
	local out = {}
	C.asetukset = { reitinhaku = false, kaaret = false }
	local lista = {}
	for _, ev in ipairs(rivit) do table.insert(lista, { ev = ev }) end
	C.Keho.tarkistaReitit(lista, function(s) table.insert(out, s) end)
	assert(ovi:GetPivot() == pivot and ovi.Levy.CFrame == levyCF, "Reittitarkistus muutti ovea")
	return table.concat(out, "\n")
end
local kavely = { t = 1, hahmo = m.Name, kavele = perus + V(0, 0, -4), kaaret = false }
local suljettuRap = tarkista({ kavely })
assert(suljettuRap:find("KoeOvi", 1, true), "Suljetun oven läpikulku ei varoita")
local avoinRap = tarkista({ { t = 0, osa = ovi, kaanna = -110, kesto = 0.3 }, kavely })
assert(avoinRap:find("lavasteaikajana",1,true), "Muuttuneen oven reittitarkistuksen rajoitus puuttuu")
assert(not avoinRap:find("suora reitti", 1, true), "Avattu ovi aiheutti reittivaroituksen: " .. avoinRap)
local piiloRap = tarkista({ { t = 0, osa = ovi, piilota = true }, kavely })
assert(piiloRap:find("lavasteaikajana",1,true), "Piilotetun oven reittitarkistuksen rajoitus puuttuu")
assert(not piiloRap:find("suora reitti", 1, true), "Piilotettu ovi aiheutti reittivaroituksen")
local naytaRap = tarkista({ { t = 0, osa = ovi, piilota = true }, { t = 0.5, osa = ovi, nayta = true }, kavely })
assert(naytaRap:find("KoeOvi", 1, true), "Uudelleen näytetty ovi jäi tarkistamatta")
local hyppyRap = tarkista({ { t = 0, hahmo = m.Name, hyppaa = 3, kohde = perus + V(0, 0, -5), kesto = 0.6 },
	{ t = 1, hahmo = m.Name, kavele = perus + V(0, 0, -3) } })
assert(not hyppyRap:find("KoeOvi", 1, true), "Hyppykohdetta ei käytetty seuraavan reitin lähtönä")

local ennen = { ovi.Levy.CFrame, ovi.Levy.CanCollide, ovi.Levy.CanQuery, ovi.Levy.LocalTransparencyModifier }
local ok = pcall(S.aja, C, { { ev = { t = 0, osa = ovi, piilota = true } },
	{ ev = { t = 1, osa = ovi, kaanna = -110, kesto = 0 } } }, function(x)
	if x.ev.t == 1 then error("tarkoituksellinen testivirhe") end
end, function() end)
assert(not ok, "Testivirheen pitää välittyä kutsujalle")
assert(ovi.Levy.CFrame == ennen[1] and ovi.Levy.CanCollide == ennen[2] and ovi.Levy.CanQuery == ennen[3]
	and ovi.Levy.LocalTransparencyModifier == ennen[4], "Virhepolku muutti alkuperäisiä ominaisuuksia")
assert(not workspace:FindFirstChild("ElokuvaOvikysely"), "Kyselyosa jäi workspaceen")

-- Oikea PathfindingService: esteellinen suora reitti, kierto pihalla.
local este = L:osa("PFS_Este", V(2, 5, 2), B(perus + V(-30, 2.5, -5)))
L:osa("PFS_Lattia", V(26, 1, 26), B(perus + V(-30, -0.5, -5)))
local suunta = { t = 1, hahmo = m.Name, kavele = perus + V(-30, 0, -10), kaaret = false }
local polku = C.Keho.suunnitteleReitti(m, suunta.kavele, suunta, 1, 1, { alku = perus + V(-30, 3, 0), jalat = 1000 })
assert(#polku >= 1, "Pathfinding ei palauttanut reittiä")
local params = RaycastParams.new()
params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { este }
local ed = perus + V(-30, 3, 0)
C.asetukset.reitinhaku = true
polku = C.Keho.suunnitteleReitti(m, suunta.kavele, suunta, 1, 1, { alku = ed, jalat = 1000 })
for _, p in ipairs(polku) do
	assert(not C.Keho.este(ed, p, 1000, params, 1.8), "PFS-polku leikkaa esteen hahmon leveydellä")
	ed = p
end
m:Destroy()
moduulit:Destroy()
print("OVI/REITTIKOE OK: vanha 4, uusi 5.2, sarana, pyyhkäisy, avaus/piilotuksen ilmoitettu rajoitus, näyttäminen, hyppykohde, virhepolun muuttumattomuus ja oikea PFS")

end,debug.traceback)
for _,o in ipairs(workspace:GetDescendants()) do if not ennen[o] and o.Parent then o:Destroy() end end
if not onnistui then error(virhe,0) end
