-- Edit-Command Bar, oikeat R15-pohjat Workspace.Hahmot-kansiossa.
-- Muuta nimet vastaamaan testiplacen hahmoja. Molempia päätyyppejä tarvitaan.
assert(not game:GetService("RunService"):IsRunning(), "Aja Edit-tilassa")
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local G = require(game.ReplicatedStorage.Elokuva.Tormaykset:Clone())
local nimet = { "Isa", "Kettu" }
local poosit = { "antautuu", "antautuu_valja", "kadet_poskille", "kadet_poskien_viereen" }
local tyypit = {}
for i, nimi in ipairs(nimet) do
	assert(not workspace:FindFirstChild("PoosiEsikatselu_" .. nimi), "Poista ensin aiempi testiesikatselu: " .. nimi)
	local m = assert(workspace.Hahmot:FindFirstChild(nimi), "Puuttuu oikea R15-hahmo: " .. nimi)
	local head = assert(m:FindFirstChild("Head"), "Head puuttuu")
	local tyyppi = head:FindFirstChildOfClass("FaceControls") and "dynaaminen" or "klassinen"
	tyypit[tyyppi] = true
	local alku = m:GetPivot()
	local _, _, raportti = T.esikatselePoosit(nimi, poosit, { alku = Vector3.new(0, 500, i * 20) })
	assert(m:GetPivot() == alku, "Esikatselu ei saa siirtää alkuperäistä hahmoa")
	assert(raportti:find(nimi, 1, true) and raportti:find(tyyppi, 1, true), "Poosi × hahmotyyppi puuttuu")
	-- Säästä kummankin hahmotyypin kuvarivi saman esikatselukansion alle.
	if nimi ~= nimet[#nimet] then
		local f = workspace.PoosiEsikatselu
		f.Name = "PoosiEsikatselu_" .. nimi
	end
end
assert(tyypit.klassinen and tyypit.dynaaminen, "Tarvitaan yksi klassinen ja yksi dynaaminen R15-pää")
-- Deterministinen osumatesti; samannimiset rigiosat, oikea GetPartsInPart.
local f = Instance.new("Model")
f.Name, f.Parent = "PoosiTormayskoe", workspace
local function osa(n, x)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = n, Vector3.new(1, 1, 1), CFrame.new(x, 1100, 0)
	p.Anchored, p.CanCollide, p.CanQuery, p.Parent = true, false, false, f
	return p
end
local kasi = osa("RightHand", 0)
local kyynar = osa("RightLowerArm", 0)
local paa = osa("Head", 0)
local vartalo = osa("UpperTorso", 10)
local olka = osa("RightUpperArm", 10)
local h = G.poosi(f)
assert(#h == 2, "Hand/Head ja LowerArm/Head, mutta ei nivelnaapureita")
for _, p in ipairs(h) do
	assert(p.b == paa or p.a == paa, "Nivelnaapuri päätyi raporttiin")
end
f:Destroy()
print("POOSIKOE OK: keinotekoiset osumat ja naapurien ohitus. Tarkista oikeiden rigien kuvat ja raporttien osumamäärät.")
print("Väljien poosien hyväksyntä: ei käsi–pää/vartalo/toinen käsi -osumia kummallakaan pohjalla. Älä merkitse hyväksytyksi ennen kuvakoetta.")
