-- Oikeat pintavertailut ja numeerinen tila; Vector3/CFrame/Instance ovat testituplia.
-- Geometriakyselyt ja PathfindingService testataan lisäksi Studiossa.
local V = {}
V.__index = V
local function v(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
function V.__add(a, b) return v(a.X+b.X, a.Y+b.Y, a.Z+b.Z) end
function V.__sub(a, b) return v(a.X-b.X, a.Y-b.Y, a.Z-b.Z) end
function V.__mul(a, b) return v(a.X*b, a.Y*b, a.Z*b) end
function V.__div(a, b) return a*(1/b) end
function V:Abs() return v(math.abs(self.X), math.abs(self.Y), math.abs(self.Z)) end
local Vector3 = { new = v, zero = v(), xAxis = v(1,0,0), yAxis = v(0,1,0), zAxis = v(0,0,1) }
local F = {}
F.__index = F
local function cf(p, kulma)
	return setmetatable({ Position = p, kulma = kulma or 0, RightVector = v(1,0,0), UpVector = v(0,1,0), LookVector = v(0,0,-1) }, F)
end
function F.__add(a, b) return cf(a.Position+b, a.kulma) end
function F.__mul(a, b) return cf(a.Position+b.Position, a.kulma+b.kulma) end
function F:Lerp(b, t) return cf(self.Position+(b.Position-self.Position)*t, self.kulma+(b.kulma-self.kulma)*t) end
local CFrame = { Angles = function(_, y) return cf(v(), y) end }
local Enum = { PartType = { Block = 1 } }
local osat = {}
local workspace = { GetDescendants = function() return osat end }
local function osa(nimi, koko, p)
	local o = { Name = nimi, Size = koko, CFrame = cf(p), Parent = workspace, Shape = 1,
		Transparency = 0, LocalTransparencyModifier = 0, CanQuery = true, CanCollide = true, attribuutit = {} }
	function o:IsA(n) return n == "Part" or n == "BasePart" or n == "PVInstance" end
	function o:GetFullName() return "Workspace." .. self.Name end
	function o:GetDescendants() return {} end
	function o:GetAttribute(n) return self.attribuutit[n] end
	function o:GetPivot() return self.CFrame end
	function o:PivotTo(c) self.CFrame = c end
	setmetatable(o, { __index = function(a, k) if k == "Position" then return a.CFrame.Position end end })
	table.insert(osat, o)
	return o
end
local Tormaykset = (function()
-- TORMAYKSET
end)()
local Tila = (function()
-- TARKISTUSTILA
end)()
local maara = 0
local function vaadi(ehto, nimi) assert(ehto, nimi); maara += 1 end
local function lahella(a, b) return math.abs(a-b) < 1e-6 end
local iso = osa("Iso", v(4,4,1), v(0,2,0))
local pieni = osa("Pieni", v(2,2,1), v(0,2,0))
local h = Tormaykset.pinnat({iso,pieni})
vaadi(#h == 2 and h[1].akseli == "Z" and h[2].akseli == "Z", "Samanpuoleiset Z-pinnat")
local peite = osa("Peite",v(5,5,5),v(0,2,0))
vaadi(#Tormaykset.pinnat({iso,pieni,peite})==0,"Kokonaan peittyneet pinnat ohitetaan")
peite.CFrame=cf(v(4,2,0))
vaadi(#Tormaykset.pinnat({iso,pieni,peite})>=2,"Osittainen peite ei hävitä näkyvää pintaa")
local siirrot = Tormaykset.erotaPinnat(h)
vaadi(#siirrot == 1 and siirrot[1].osa == pieni, "Vain pienempi siirtyy")
vaadi(lahella(pieni.Position.Z, 0.02) and iso.Position.Z == 0, "Max-puolen 0.02 ero")
vaadi(#Tormaykset.pinnat({iso,pieni}) == 0, "Korjattu pari")
for _, arvo in ipairs({0.004, 0.006}) do
	pieni.CFrame = cf(v(0,2,arvo))
	vaadi(#Tormaykset.pinnat({iso,pieni}) == (arvo < 0.005 and 2 or 0), "Toleranssin raja")
end
local lattia = osa("Lattia", v(10,1,10), v(0,-0.5,0))
local laatikko = osa("Laatikko", v(2,2,2), v(0,1,0))
vaadi(#Tormaykset.pinnat({lattia,laatikko}) == 0, "Vastakkaiset pinnat eivät välky")
pieni.CFrame = cf(v(3,2,0))
vaadi(#Tormaykset.pinnat({iso,pieni}) == 0, "Reunojen kosketus")
pieni.CFrame = cf(v(0,2,0))
pieni.LocalTransparencyModifier = 1
vaadi(#Tormaykset.pinnat({iso,pieni}) == 0, "Piilossa ajossa")
pieni.LocalTransparencyModifier = 0
pieni.attribuutit.Piilossa = true
vaadi(#Tormaykset.pinnat({iso,pieni}) == 0, "Piilossa Editissä")
pieni.attribuutit.Piilossa = nil
local a = osa("A", v(1,1,1), v(20,0,0))
local b = osa("B", v(1,1,1), v(20,0,0))
local tasat = Tormaykset.erotaPinnat(Tormaykset.pinnat({a,b}))
vaadi(#tasat == 1 and tasat[1].osa == b, "Tasakokoisten vakaa valinta")

-- Alkuperäiseen oveen ei kirjoiteta edes hetkellisesti; arviot ovat arvoja.
local ovi = osa("Ovi", v(5.12,6.92,0.2), v(0,3.5,0))
local arvot = table.clone(ovi)
table.clear(ovi)
setmetatable(ovi, {__index=function(_,k) if k=="Position" then return arvot.CFrame.Position end return arvot[k] end,
	__newindex=function(_,k) error("Tarkistus kirjoitti alkuperäistä osaa: "..k) end})
local alku = ovi.CFrame
local C = { ajoId = 1, etsiOsa = function(n) return n == "Ovi" and ovi end }
local viestit = {}
local function varoita(s) table.insert(viestit, s) end
local function r(t, muut)
	muut.t = t
	return {ev = muut}
end
local rivit = {
	r(0, {osa="Ovi", piilota=true}),
	r(1, {osa="Ovi", nayta=true}),
	r(2, {osa="Ovi", liiku=v(4,0,0), kesto=1, tyyli="Linear"}),
	r(2.5, {kavele="Piste"}),
	r(3, {kavele="Piste"}),
	r(4, {osa="Ovi", palauta=true}),
}
Tila.aja(C, rivit, function(x,tila)
	local t = x.ev.t
	vaadi(ovi.CFrame == alku and ovi.LocalTransparencyModifier == 0 and ovi.CanCollide and ovi.CanQuery, "Alkuperäinen muuttumaton jokaisella rivillä")
	if t == 0 then vaadi(tila.osat[ovi].nakyvyys == 1 and tila.muuttunut, "Numeerinen piilotus") end
	if t == 1 then vaadi(tila.osat[ovi].nakyvyys == 0 and not tila.muuttunut, "Numeerinen näyttö") end
	if t == 2.5 then vaadi(lahella(tila.kohteet[ovi].nyt.Position.X, 2), "Liikkeen välitila") end
	if t == 3 then vaadi(lahella(tila.kohteet[ovi].nyt.Position.X, 4), "Liikkeen loppu") end
	if t == 4 then vaadi(tila.kohteet[ovi].nyt == alku and not tila.muuttunut, "Numeerinen palauta-rivi") end
end, varoita)
vaadi(#viestit == 1 and viestit[1]:find("lavasteaikajana",1,true) ~= nil, "Muuttuneen geometrian rajoitus kerrotaan kerran")
vaadi(ovi.CFrame == alku and ovi.LocalTransparencyModifier == 0 and ovi.CanCollide and ovi.CanQuery, "Lopullinen palautus")
local ok = pcall(Tila.aja, C, rivit, function(x)
	if x.ev.t == 2.5 then error("tarkoituksellinen virhe") end
end, varoita)
vaadi(not ok and ovi.CFrame == alku and ovi.CanCollide and ovi.CanQuery and ovi.LocalTransparencyModifier == 0, "Virhe palauttaa geometrian")
Tila.aja(C, {}, function() error("tyhjä lista") end, varoita)
C.kaynnissa = true
Tila.aja(C, rivit, function() error("ei saa ajaa") end, varoita)
vaadi(ovi.CFrame == alku and viestit[#viestit]:find("ohitettiin",1,true) ~= nil, "Käynnissä olevan ajon suoja")
print("Pinnat ja numeerinen tarkistustila OK (" .. maara .. " tarkistusta; Roblox-kyselyt erikseen Studiossa)")
