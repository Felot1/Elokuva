-- Siivoa vain tässä ajossa luodut testiosat, myös assert-virheen jälkeen.
local ennen={} for _,o in ipairs(workspace:GetDescendants()) do ennen[o]=true end
local onnistui,virhe=xpcall(function()
-- Edit-Command Bar, oikeat R15-pohjat Workspace.Hahmot-kansiossa.
-- Muuta nimet vastaamaan testiplacen hahmoja. Puuttuva päätyyppi ohitetaan.
assert(not game:GetService("RunService"):IsRunning(), "Aja Edit-tilassa")
assert(not workspace:FindFirstChild("PoosiEsikatselu"), "Poista oma esikatselu ennen koetta")
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local G = require(game.ReplicatedStorage.Elokuva.Tormaykset:Clone())
local nimet = { "Isa", "Kettu" }
local poosit = { "antautuu", "antautuu_valja", "kadet_poskille", "kadet_poskien_viereen" }
local tyypit = {}
for i, nimi in ipairs(nimet) do
	assert(not workspace:FindFirstChild("PoosiEsikatselu_" .. nimi), "Poista ensin aiempi testiesikatselu: " .. nimi)
	local m = workspace.Hahmot:FindFirstChild(nimi)
	if not m then warn("OHITETTU: testihahmo puuttuu: "..nimi) continue end
	local head = assert(m:FindFirstChild("Head"), "Head puuttuu")
	local tyyppi = head:FindFirstChildOfClass("FaceControls") and "dynaaminen" or "klassinen"
	tyypit[tyyppi] = true
	local alku = m:GetPivot()
	local _, _, raportti = T.esikatselePoosit(nimi, poosit, { alku = Vector3.new(0, 500, i * 20) })
	assert(m:GetPivot() == alku, "Esikatselu ei saa siirtää alkuperäistä hahmoa")
	assert(raportti:find(nimi, 1, true) and raportti:find(tyyppi, 1, true), "Poosi × hahmotyyppi puuttuu")
	local koe = workspace.PoosiEsikatselu:FindFirstChild("P_kadet_poskien_viereen")
	assert(koe and #G.poosi(koe)==0, nimi..": kadet_poskien_viereen vaatii 0 osumaa")
	-- Säästä kummankin hahmotyypin kuvarivi saman esikatselukansion alle.
	if nimi ~= nimet[#nimet] then
		local f = workspace.PoosiEsikatselu
		f.Name = "PoosiEsikatselu_" .. nimi
	end
end
if not tyypit.klassinen then warn("OHITETTU: klassisen pään koe, pohja puuttuu") end
if not tyypit.dynaaminen then warn("OHITETTU: dynaamisen pään koe, pohja puuttuu") end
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

end,debug.traceback)
for _,o in ipairs(workspace:GetDescendants()) do if not ennen[o] and o.Parent then o:Destroy() end end
if not onnistui then error(virhe,0) end
