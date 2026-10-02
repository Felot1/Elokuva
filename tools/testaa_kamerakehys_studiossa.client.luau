-- Erillinen testiplace, Kettu Workspace.Hahmot-kansiossa, Ohjaaja pois.
-- LocalScript StarterPlayerScriptsiin, Play Client. Koe käyttää aitoja pooseja/hyppyä.
local E = require(game.ReplicatedStorage.Elokuva)
local C, Q = E.C, E.C.Kuvatarkastus
local m = assert(workspace:WaitForChild("Hahmot"):FindFirstChild("Kettu"), "Kettu puuttuu")
local r, hum = m.HumanoidRootPart, m:FindFirstChildOfClass("Humanoid")
local lattia = Instance.new("Part")
lattia.Name, lattia.Size, lattia.CFrame = "KehyskoeLattia",Vector3.new(60,1,60),CFrame.new(0,999.5,0)
lattia.Anchored, lattia.Parent = true,workspace
m:PivotTo(m:GetPivot() + Vector3.new(-r.Position.X,1000+hum.HipHeight+r.Size.Y/2-r.Position.Y,-r.Position.Z))
local kohtaus = {asetukset={aloitaMustasta=false,kuvatarkastus=false,laatu=1},tapahtumat={
	{t=0,hahmo="Kettu",poosi="istuu",kesto=0,automaattiIstuin=false},
	{t=0,kamera={kohde="Kettu",rajaus="lahi",kehys=true}},
	{t=1,hahmo="Kettu",poosi="puhelin",kesto=0.4},
	{t=2,hahmo="Kettu",kaanny=180,kesto=0.3},
	{t=2.1,kamera={kohde="Kettu",rajaus="puoli",kulma="vino",kehys=true}},
	{t=3,hahmo="Kettu",poosi=false,kesto=0.3},
	{t=4,hahmo="Kettu",hyppaa=3,kohde=Vector3.new(8,1000,0),kesto=1.2},
	{t=4,kamera={kohde="Kettu",rajaus="puoli",tarkka=true,kehys=true}},
	{t=6,hahmo="Kettu",poosi=false},
}}
local osumat, naytteet = {}, 0
C.kun("kuvanJalkeen",function()
	local t = C.aika()
	if t < 0.3 or t > 5.8 then return end
	naytteet += 1
	if not Q.paaKuvassa(m.Head,C.cam.CFrame,C.cam.FieldOfView) then table.insert(osumat,t) end
end)
E.aja(kohtaus)
local id = C.ajoId
C.odota(2.5)
if id ~= C.ajoId then return end
local suunta = (C.cam.CFrame.Position-r.Position)*Vector3.new(1,0,1)
assert(suunta.Unit:Dot(r.CFrame.LookVector) > 0, "Kamera jäi käännöksen jälkeen hahmon taakse")
C.odota(3.3)
if id ~= C.ajoId then return end
assert(naytteet > 10 and #osumat == 0, "Pää rajautui: " .. table.concat(osumat,", "))
assert(math.abs(r.Position.X-8) < 0.1, "Hyppy ei saavuttanut kohdetta")
print("KAMERAKEHYS PLAY OK: istuu/puhelin 0.3–1.8, kaanny 2–2.5 ja hyppy 4–5.2; 0 pään rajautumista / " .. naytteet .. " kuvaa")
E.aja(kohtaus)
assert(C.ajoId ~= id, "R-uudelleenkäynnistys puuttui")
