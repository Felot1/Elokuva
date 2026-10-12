-- Elokuva.Tyokalut – Edit-apurit; testiajo ja tormaysvahti ajetaan Playn clientissä.
-- local T = require(game.ReplicatedStorage.Elokuva.Tyokalut)
--   T.hahmo(nimi, lahde, paikka, katso)   lahde: "Kettu" (ServerStorage.Hahmopohjat) | käyttäjä-id | HumanoidDescription | {ominaisuudet}
--   T.piste(nimi, paikka, katso) / T.kamera(nimi, paikka, kohde)
--   local L = T.rakentaja("Lavaste") ; L:osa(nimi, koko, cf, vari, materiaali, {ryhma=, muoto="kiila"|"pallo"|"sylinteri", tormays=false})
--     L:huone(nimi, keskiLattialla, Vector3(leveys, korkeus, syvyys), {ovi={seina="etu", leveys=4, korkeus=7}, katto=true, ...})
--     L:valo(osa, "piste"|"pinta"|"spotti", vari, kirkkaus, kantama) ; L:teksti(osa, teksti, pinta, vari, tausta)
--     L:kaluste(tyyppi, nimi, paikka, {kierto=, skaala=, vari=, vari2=}) ; T.valaistus("elokuva") ; T.aanilista(nimi)
--   T.pohja("pov_koulu"|"odotus_todellisuus"|"dialogi"|"sad_story"|"reaktio"|"haaste"|"tyypit"|"sarja"|"kysymys"|"anomalia"|"rikas_koyha", nimi, {hahmot={"A","B","C"}, tila="Luokka"})
--   T.uusiVideo(nimi, {lavaste="luokka", pohja="pov_koulu", hahmot={{"Max","Kettu"},{"Opettaja","Kettu"}}}) – kaikki kerralla
--     L:valmisHuone(teema, nimi, keski, {koko=, sisusta=true}) ; L:sisusta(huone, {siemen=}) ; L:valmisAlue("puisto"|"koulunpiha"|"katu", nimi, keski) ; L:talo(nimi, paikka, {...}) ; L:katu(nimi, a, b) ; L:portaat(nimi, paikka, {...})
--   T.siivoa(malli) poistaa skriptit, T.yhteenveto() listaa hahmot/pisteet/kamerat
--   T.kohtaus(nimi, lahde) ; T.valitse(nimi) ; T.tarkista(nimi)
--   T.arkistoi(nimi) / T.palautaArkistosta(nimi)  (ServerStorage.Video_<nimi>)
--   T.esikatselePoosit(hahmo, {nimet}, {sarakkeet=, vali=}) -> keskipiste ; T.poistaEsikatselu()
--   T.kansikuva(nimi) -> mitä kansikuva (thumbnail) näyttää: aika, hahmo, ilme, poosi, kamera
--   T.valmisLavaste(nimi, {paikka=, valaistus=}) -> valmis lavaste yhdellä kutsulla (Elokuva.Lavasteet) ; T.lavasteet()
--   T.valaistus("paiva"|"ilta"|"yo"|"kauhu") -> valmiiden lavasteiden valot (Kirjaston tunnelmat, esim. "elokuva", menevät ensin)
local T = {}
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local Tormaykset = require(RS.Elokuva.Tormaykset)

local function pintakansiot(kansiot)
	if kansiot == nil then
		kansiot = {}
		for _, o in ipairs(workspace:GetChildren()) do
			if o.Name:match("^Lavaste") or o.Name == "Rekvisiitta" or o.Name == "Anomaliat" then table.insert(kansiot, o) end
		end
	elseif typeof(kansiot) == "Instance" or type(kansiot) == "string" then kansiot = { kansiot } end
	local juuret = {}
	for _, o in ipairs(kansiot) do
		if type(o) == "string" then o = workspace:FindFirstChild(o) end
		assert(typeof(o) == "Instance", "tarkistaPinnat: anna kansio/malli tai Workspacen lapsen nimi")
		table.insert(juuret, o)
	end
	return juuret
end

function T.tarkistaPinnat(kansiot, opt)
	opt = opt or {}
	assert(not opt.korjaa or not game:GetService("RunService"):IsRunning(), "Pintojen korjaus tehdään Edit-tilassa")
	local osat = Tormaykset.osat(pintakansiot(kansiot))
	local havainnot = Tormaykset.pinnat(osat)
	local muutokset = opt.korjaa and Tormaykset.erotaPinnat(havainnot) or {}
	local viestit = {}
	local ryhmat={}
	for _, h in ipairs(havainnot) do
		local g=h.a:FindFirstAncestorOfClass("Model") or h.a.Parent
		local nimi=g and Tormaykset.nimi(g) or "Workspace"
		local r=ryhmat[nimi] or {n=0,esimerkki=h}
		r.n+=1 ryhmat[nimi]=r
	end
	local nimet={} for n in pairs(ryhmat) do table.insert(nimet,n) end table.sort(nimet)
	for i=1,math.min(10,#nimet) do
		local n=nimet[i] local r=ryhmat[n] local h=r.esimerkki
		table.insert(viestit,("VAROITUS: pinnat %s: %d kosketusta; esim. %s ↔ %s (%s-%s=%.4f)"):format(n,r.n,Tormaykset.nimi(h.a),Tormaykset.nimi(h.b),h.akseli,h.puoli,h.taso))
	end
	if #havainnot>0 then table.insert(viestit,("Pinnat: %d kosketusta, %d mallia; näytetty %d ryhmää. Täysi lista toisessa paluuarvossa."):format(#havainnot,#nimet,math.min(10,#nimet))) end
	for _, s in ipairs(muutokset) do
		table.insert(viestit, ("Siirretty %s: (%.2f, %.2f, %.2f)"):format(
			Tormaykset.nimi(s.osa), s.siirto.X, s.siirto.Y, s.siirto.Z))
	end
	local teksti = #viestit > 0 and table.concat(viestit, "\n") or "Pinnat: ei samantasoisia laatikkopintoja"
	if not opt.hiljaa then print(teksti) end
	return teksti, havainnot, muutokset
end

function T.ovenKaanto(osa, kulmat)
	if type(osa) == "string" then osa = T.elokuva().C.etsiOsa(osa) end
	assert(osa and osa:IsA("PVInstance"), "ovenKaanto: anna oven malli/osa tai polku")
	local havainnot = Tormaykset.ovenKaanto(osa, kulmat)
	local viestit = {}
	for _, h in ipairs(havainnot) do
		table.insert(viestit, ("VAROITUS: ovi %s ↔ %s kulmassa %.1f° (tavoite %.1f°)"):format(
			Tormaykset.nimi(h.osa), Tormaykset.nimi(h.este), h.kulma, h.tavoite))
	end
	local teksti = #viestit > 0 and table.concat(viestit, "\n") or "Ovi: ei osumia tutkituissa kulmissa (näyteväli enintään 3°)"
	print(teksti)
	return teksti, havainnot
end

local function kansio(nimi, parent)
	parent = parent or workspace
	local f = parent:FindFirstChild(nimi)
	if not f then
		f = Instance.new("Folder")
		f.Name = nimi
		f.Parent = parent
	end
	return f
end
T.kansio = kansio

-- tuore kopio Elokuvasta (ohittaa require-välimuistin muokkausten jälkeen)
function T.elokuva()
	local k = RS.Elokuva:Clone()
	local t = k:FindFirstChild("Tyokalut")
	if t then t:Destroy() end
	return require(k)
end

local function ohitettavat(lisa)
	local lista = {}
	for _, n in ipairs({ "Hahmot", "Kamerat", "Pisteet", "PoosiEsikatselu" }) do
		local f = workspace:FindFirstChild(n)
		if f then table.insert(lista, f) end
	end
	for _, x in ipairs(lisa or {}) do table.insert(lista, x) end
	return lista
end

function T.lattia(pos, ohita)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = ohitettavat(ohita)
	local r = workspace:Raycast(pos + Vector3.new(0, 3, 0), Vector3.new(0, -200, 0), p)
	return r and r.Position.Y or 0
end

local function v3(p)
	if typeof(p) == "Vector3" then return p end
	if typeof(p) == "CFrame" then return p.Position end
	if type(p) == "table" then return Vector3.new(p[1], p[2] or 0, p[3]) end
	if type(p) == "string" then
		local o = (workspace:FindFirstChild("Pisteet") and workspace.Pisteet:FindFirstChild(p))
			or (workspace:FindFirstChild("Hahmot") and workspace.Hahmot:FindFirstChild(p)) or workspace:FindFirstChild(p, true)
		if o then
			if o:IsA("Model") and o:FindFirstChild("HumanoidRootPart") then return o.HumanoidRootPart.Position end
			return o:IsA("BasePart") and o.Position or o:GetPivot().Position
		end
	end
	error("paikkaa '" .. tostring(p) .. "' ei löydy")
end
T.v3 = v3

-- Pisteiden alusta: näkyvä törmäävä lavaste, ei piilotettu/irtorekvisiitta.
function T.pistelattia(pos)
	local ohita = ohitettavat()
	for _, p in ipairs(workspace:GetDescendants()) do
		if p:IsA("BasePart") and not Tormaykset.nakyva(p,true) then table.insert(ohita,p) end
		if p.Name == "Sotku" or p.Name == "Rekvisiitta" then table.insert(ohita,p) end
	end
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances, params.RespectCanCollide = Enum.RaycastFilterType.Exclude,ohita,true
	local r = workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-200,0),params)
	return r and r.Position.Y or 0
end

-- katsekohde kameralle: hahmolle pää, pisteelle +2.5
local function kohdePiste(k)
	if typeof(k) == "Vector3" then return k end
	if type(k) == "string" then
		local m = workspace:FindFirstChild("Hahmot") and workspace.Hahmot:FindFirstChild(k)
		if m and m:FindFirstChild("Head") then return m.Head.Position end
		local pst = workspace:FindFirstChild("Pisteet") and workspace.Pisteet:FindFirstChild(k)
		if pst then return pst.Position + Vector3.new(0, 2.5, 0) end
	end
	return v3(k)
end

local function vari(v)
	if typeof(v) == "Color3" then return v end
	if typeof(v) == "BrickColor" then return v.Color end
	if type(v) == "table" then return Color3.fromRGB(v[1], v[2], v[3]) end
	if type(v) == "string" then
		if v:sub(1, 1) == "#" then return Color3.fromHex(v) end
		local ok, K = pcall(require, RS.Elokuva.Kirjasto)
		if ok and K.VARIT[v] then return K.VARIT[v] end
		local ok2, bc = pcall(BrickColor.new, v)
		if ok2 then return bc.Color end
	end
	return Color3.fromRGB(200, 200, 200)
end
T.vari = vari

local function materiaali(m)
	if typeof(m) == "EnumItem" then return m end
	local ok, x = pcall(function() return Enum.Material[m] end)
	return (m and ok and x) or Enum.Material.SmoothPlastic
end

---------------------------------------------------------------- apuosat
function T.piste(nimi, paikka, katso, lattiaY)
	local opt = type(lattiaY) == "table" and lattiaY or {}
	if type(lattiaY) == "table" then lattiaY = opt.lattiaY end
	local f = kansio("Pisteet")
	local p = f:FindFirstChild(nimi) or Instance.new("Part")
	p.Name = nimi
	p.Size = Vector3.new(1.5, 0.2, 1.5)
	p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false
	p.Color = Color3.fromRGB(255, 220, 0)
	p.Transparency = 0.3
	local q = v3(paikka)
	local y = opt.ilmassa and q.Y or (lattiaY or T.pistelattia(q)) + 0.1
	if opt.ilmassa ~= nil then p:SetAttribute("ElokuvaIlmassa", opt.ilmassa) end
	local pos = Vector3.new(q.X, y, q.Z)
	local k = katso and v3(katso)
	p.CFrame = (k and (Vector3.new(k.X, y, k.Z) - pos).Magnitude > 0.01) and CFrame.lookAt(pos, Vector3.new(k.X, y, k.Z)) or CFrame.new(pos)
	p.Parent = f
	if not p:GetAttribute("ElokuvaIlmassa") and lattiaY and lattiaY-T.pistelattia(q) > 0.5 then warn("Piste " .. nimi .. ": annettu korkeus on yli 0.5 nastaa alustan yläpuolella") end
	return p
end

function T.kameraKoe(nimi, paikka, kohde)
	local run = game:GetService("RunService")
	assert(run:IsRunning() and run:IsClient(), "kameraKoe: Playn client / LocalScript")
	local E = require(RS.Elokuva)
	local k = T.kamera(nimi, paikka, kohde)
	E.C.suoritaRivi({ kamera=nimi, drift=false, kasivara=0 })
	E.C.jaadyta()
	local p, q = k.Position, k.Position + k.CFrame.LookVector * 10
	local rivi = ("T.kamera(%q, Vector3.new(%.5f,%.5f,%.5f), Vector3.new(%.5f,%.5f,%.5f))"):format(nimi,p.X,p.Y,p.Z,q.X,q.Y,q.Z)
	print(rivi)
	return rivi
end

function T.kamera(nimi, paikka, kohde, opt)
	if opt and opt.kehys then
		local valinnat = table.clone(opt)
		valinnat.paikka = paikka
		return T.kameraKehys(nimi, type(opt.kehys) == "table" and opt.kehys or {kohde}, valinnat)
	end
	local f = kansio("Kamerat")
	local k = f:FindFirstChild(nimi) or Instance.new("Part")
	k.Name = nimi
	k.Size = Vector3.new(0.6, 0.6, 1.2)
	k.Anchored = true k.CanCollide = false k.CanQuery = false k.CanTouch = false k.CastShadow = false
	k.Transparency = 0.4
	k.Color = Color3.fromRGB(255, 40, 40)
	k.CFrame = CFrame.lookAt(v3(paikka), kohdePiste(kohde))
	k.Parent = f
	return k
end

function T.kameraKehys(nimi, kohteet, opt)
	opt = opt or {}
	local E = T.elokuva()
	local K = require(RS.Elokuva.Kehys)
	local pisteet = K.kohteet(E.C, kohteet)
	local keski = Vector3.zero
	for _, p in ipairs(pisteet) do keski += p end
	keski /= #pisteet
	local vanha = workspace:FindFirstChild("Kamerat") and workspace.Kamerat:FindFirstChild(nimi)
	local paikka = opt.paikka and v3(opt.paikka) or (vanha and vanha.Position) or keski+Vector3.new(0,0.5,12)
	assert((paikka-keski).Magnitude > 0.01, "kameraKehys: kamera ja kohde ovat samassa pisteessä")
	local cf, havainnot, d = K.laske(E.C, CFrame.lookAt(paikka,keski), kohteet,
		{fov=opt.fov or 70, suhde=9/16, marginaali=opt.marginaali, vaista=opt.vaista})
	if not cf then
		warn("kameraKehys: vapaata kamerapaikkaa ei löydy; kameraa ei muutettu")
		return nil, "VAROITUS: vapaata kamerapaikkaa ei löydy"
	end
	local k = T.kamera(nimi,cf.Position,cf.Position+cf.LookVector)
	k:SetAttribute("ElokuvaKehysFov", opt.fov or 70)
	local rivit = {("Kehys %s: 9:16, FOV %.1f°, etäisyys %.2f, kamera (%.2f, %.2f, %.2f)"):format(
		nimi, opt.fov or 70, d, cf.Position.X,cf.Position.Y,cf.Position.Z)}
	for _, h in ipairs(havainnot) do
		table.insert(rivit, ("VAROITUS: %s pää %speitossa: %s"):format(
			h.hahmo.Name, h.osittain and "osittain " or "", h.este:GetFullName()))
	end
	local raportti = table.concat(rivit,"\n")
	print(raportti)
	return k, raportti
end

function T.reitti(alku, loppu, opt)
	opt = opt or {}
	local C = T.elokuva().C
	local m = assert(C.hahmo(opt.hahmo or "Kettu"), "reitti: anna opt.hahmo tai lisää Kettu")
	local r = C.juuri(m)
	local _, jalat = C.hahmonMitat(m)
	local p = v3(alku)
	local lattia = C.lattia(p) or jalat
	local lahto = Vector3.new(p.X,lattia+r.Position.Y-jalat,p.Z)
	local viestit = {}
	local ev = {esteet=true,kaaret=opt.kaaret,lahelle=opt.lahelle}
	local polku = C.Keho.suunnitteleReitti(m,loppu,ev,1,1,{alku=lahto,jalat=lattia,
		virhe=function(osa) table.insert(viestit,"VAROITUS: polkua ei löytynyt ohi osan " .. osa:GetFullName()) end})
	for i,q in ipairs(polku) do table.insert(viestit,("P%d = Vector3.new(%.3f, %.3f, %.3f)"):format(i,q.X,q.Y,q.Z)) end
	local raportti = table.concat(viestit,"\n")
	print(raportti)
	return polku,raportti
end

-- hahmo lattialle; lahde: pohjan nimi (ServerStorage.Hahmopohjat tai Hahmot), käyttäjä-id, HumanoidDescription tai ominaisuustaulukko
function T.hahmo(nimi, lahde, paikka, katso)
	local f = kansio("Hahmot")
	local m
	if type(lahde) == "string" then
		local pohjat = SS:FindFirstChild("Hahmopohjat")
		local pohja = (pohjat and pohjat:FindFirstChild(lahde)) or f:FindFirstChild(lahde)
		if not pohja then error("hahmopohjaa '" .. lahde .. "' ei löydy (ServerStorage.Hahmopohjat tai Hahmot)") end
		local a = pohja.Archivable
		pohja.Archivable = true
		m = pohja:Clone()
		pohja.Archivable = a
	elseif typeof(lahde) == "Instance" and lahde:IsA("HumanoidDescription") then
		m = Players:CreateHumanoidModelFromDescription(lahde, Enum.HumanoidRigType.R15)
	elseif type(lahde) == "number" then
		m = Players:CreateHumanoidModelFromUserId(lahde)
	else
		local d = Instance.new("HumanoidDescription")
		for k, v in pairs(type(lahde) == "table" and lahde or {}) do d[k] = v end
		m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	end
	local vanha = f:FindFirstChild(nimi)
	if vanha and vanha ~= m then vanha:Destroy() end
	m.Name = nimi
	for _, x in ipairs(m:GetDescendants()) do
		if x:IsA("LuaSourceContainer") then x:Destroy() end
	end
	local r = m:FindFirstChild("HumanoidRootPart")
	local hum = m:FindFirstChildOfClass("Humanoid")
	r.Anchored = true
	m.PrimaryPart = r
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local q = v3(paikka or Vector3.zero)
	local y = T.lattia(q) + hum.HipHeight + r.Size.Y / 2
	local pos = Vector3.new(q.X, y, q.Z)
	local k = katso and kohdePiste(katso)
	local cf = (k and (Vector3.new(k.X, y, k.Z) - pos).Magnitude > 0.01) and CFrame.lookAt(pos, Vector3.new(k.X, y, k.Z)) or CFrame.new(pos)
	m:PivotTo(cf)
	m.Parent = f
	return m
end

---------------------------------------------------------------- lavasteen rakentaja
local Rak = {}
Rak.__index = Rak

local odottaaPintoja = setmetatable({}, { __mode = "k" })
local function tarkistaRakennettu(malli)
	if odottaaPintoja[malli] then return end
	odottaaPintoja[malli] = true
	-- Edit-työjonon loppu: saman kutsun L:osa/L:huone on ensin ehtinyt valmistua.
	task.defer(function()
		odottaaPintoja[malli] = nil
		if not malli.Parent then return end
		local ok, teksti, havainnot = pcall(T.tarkistaPinnat, { malli }, { hiljaa = true })
		if not ok then warn("Pintatarkistus epäonnistui: " .. tostring(teksti))
		elseif #havainnot > 0 then warn(teksti) end
	end)
end

function T.rakentaja(nimi, parent, opt)
	parent = parent or workspace
	local malli = parent:FindFirstChild(nimi)
	if not malli then
		malli = Instance.new("Model")
		malli.Name = nimi
		malli.Parent = parent
	end
	tarkistaRakennettu(malli)
	return setmetatable({ malli = malli, oletusMateriaali = Enum.Material.SmoothPlastic,
		erotaPinnat = opt and opt.erotaPinnat == true }, Rak)
end

function Rak:ryhma(nimi)
	local g = self.malli:FindFirstChild(nimi)
	if not g then
		g = Instance.new("Model")
		g.Name = nimi
		g.Parent = self.malli
	end
	return g
end

-- cf: CFrame tai Vector3 (keskipiste)
function Rak:osa(nimi, koko, cf, v, mat, opt)
	opt = opt or {}
	local ryhma = opt.ryhma and self:ryhma(opt.ryhma) or self.malli
	local luokka = opt.muoto == "kiila" and "WedgePart" or (opt.muoto == "kulmakiila" and "CornerWedgePart") or "Part"
	local p = ryhma:FindFirstChild(nimi)
	if not (p and p.ClassName == luokka) then
		if p then p:Destroy() end
		p = Instance.new(luokka)
		p.Name = nimi
	end
	if luokka == "Part" then
		if opt.muoto == "pallo" then p.Shape = Enum.PartType.Ball
		elseif opt.muoto == "sylinteri" then p.Shape = Enum.PartType.Cylinder
		else p.Shape = Enum.PartType.Block end
	end
	p.Anchored = true
	p.Size = koko
	p.CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf
	p.Color = vari(v)
	p.Material = materiaali(mat or self.oletusMateriaali)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Transparency = opt.lapinakyvyys or 0
	p.CanCollide = opt.tormays ~= false
	p.CastShadow = opt.varjo ~= false
	if opt.heijastus then p.Reflectance = opt.heijastus end
	p.Parent = ryhma
	if opt.tausta ~= nil then p:SetAttribute("Tausta",opt.tausta) end
	if opt.erotaPinnat == true or (opt.erotaPinnat == nil and self.erotaPinnat) then
		Tormaykset.erotaPinnat(Tormaykset.pinnat(Tormaykset.osat({ self.malli })), p)
	end
	tarkistaRakennettu(self.malli)
	return p
end

-- huone: lattia + neljä seinää (+ katto), keski = lattian yläpinnan keskipiste, koko = (leveys X, korkeus Y, syvyys Z)
-- opt: seinavari, lattiavari, kattovari, seinamateriaali, lattiamateriaali, paksuus, katto=true, ilmanSeinaa={"etu"},
--      ovi={seina="etu"|"taka"|"vasen"|"oikea", leveys=4, korkeus=7, siirto=0}
function Rak:huone(nimi, keski, koko, opt)
	opt = opt or {}
	local g = self:ryhma(nimi)
	local pk = opt.paksuus or 1
	local k = v3(keski)
	local L, H, S = koko.X, koko.Y, koko.Z
	local rot = opt.kierto and CFrame.Angles(0, math.rad(opt.kierto), 0) or CFrame.new()
	local base = CFrame.new(k) * rot
	local function lisaa(n, size, c, vv, m)
		return self:osa(n, size, base * c, vv, m, { ryhma = nimi })
	end
	lisaa("Lattia", Vector3.new(L + pk * 2, pk, S + pk * 2), CFrame.new(0, -pk / 2, 0), opt.lattiavari or { 190, 190, 190 }, opt.lattiamateriaali)
	if opt.katto then
		lisaa("Katto", Vector3.new(L + pk * 2, pk, S + pk * 2), CFrame.new(0, H + pk / 2, 0), opt.kattovari or { 235, 235, 235 }, opt.kattomateriaali)
	end
	local seinat = {
		etu = { Vector3.new(L + pk * 2, H, pk), CFrame.new(0, H / 2, -S / 2 - pk / 2), L },
		taka = { Vector3.new(L + pk * 2, H, pk), CFrame.new(0, H / 2, S / 2 + pk / 2), L },
		vasen = { Vector3.new(pk, H, S), CFrame.new(-L / 2 - pk / 2, H / 2, 0), S },
		oikea = { Vector3.new(pk, H, S), CFrame.new(L / 2 + pk / 2, H / 2, 0), S },
	}
	local ilman = {}
	for _, n in ipairs(opt.ilmanSeinaa or {}) do ilman[n] = true end
	local ovi = opt.ovi
	for n, s in pairs(seinat) do
		if not ilman[n] then
			local nimiS = "Seina_" .. n
			if ovi and ovi.seina == n then
				local ol, oh, os = ovi.leveys or (ovi.turvallinen and 5.2 or 4), math.min(ovi.korkeus or 7, H), ovi.siirto or 0
				local pituus = s[3] + ((n == "etu" or n == "taka") and pk * 2 or 0)
				local vas = pituus / 2 + os - ol / 2
				local oik = pituus / 2 - os - ol / 2
				local pitkin = (n == "etu" or n == "taka") and Vector3.xAxis or Vector3.zAxis
				local function pala(nimiP, pit, keskiKohta, korkeus, yk)
					if pit <= 0.05 or korkeus <= 0.05 then return end
					local size = (pitkin == Vector3.xAxis) and Vector3.new(pit, korkeus, pk) or Vector3.new(pk, korkeus, pit)
					local c = s[2] * CFrame.new(pitkin * keskiKohta) * CFrame.new(0, yk - H / 2, 0)
					lisaa(nimiP, size, c, opt.seinavari or { 245, 245, 245 }, opt.seinamateriaali)
				end
				pala(nimiS .. "_A", vas, -pituus / 2 + vas / 2, H, H / 2)
				pala(nimiS .. "_B", oik, pituus / 2 - oik / 2, H, H / 2)
				pala(nimiS .. "_Yla", ol, os, H - oh, oh + (H - oh) / 2)
				if ovi.turvallinen then
					local kulmat = { etu = 0, taka = 180, vasen = 90, oikea = -90 }
					local keskikohta = s[2].Position + pitkin * os - Vector3.yAxis * H / 2
					local aukko = base * CFrame.new(keskikohta) * CFrame.Angles(0, math.rad(kulmat[n]), 0)
					local ovivalinnat = table.clone(ovi)
					ovivalinnat.leveys, ovivalinnat.korkeus, ovivalinnat.seinapaksuus = ol, oh, pk
					ovivalinnat.ryhma = nimi
					self:ovi(ovi.nimi or "Ovi", aukko, ovivalinnat)
				end
			else
				lisaa(nimiS, s[1], s[2], opt.seinavari or { 245, 245, 245 }, opt.seinamateriaali)
			end
		end
	end
	return g
end

-- Aukko: lattian keskipiste, paikallinen +Z on huoneen puoli. Leveys on vapaa kulkuaukko.
function Rak:ovi(nimi, aukko, opt)
	opt = opt or {}
	local leveys, korkeus = opt.leveys or 5.2, opt.korkeus or 7
	local pk, paksuus, lista = opt.seinapaksuus or 1, opt.paksuus or 0.2, 0.18
	local b = typeof(aukko) == "Vector3" and CFrame.new(aukko) or aukko
	local vanhempi = opt.ryhma and self:ryhma(opt.ryhma) or self.malli
	local karmit = vanhempi:FindFirstChild(nimi .. "_Karmit") or Instance.new("Model")
	karmit.Name, karmit.Parent = nimi .. "_Karmit", vanhempi
	local ovi = vanhempi:FindFirstChild(nimi) or Instance.new("Model")
	assert(ovi:IsA("Model"), "ovi: samalla nimellä on muu kuin malli")
	ovi.Name, ovi.Parent = nimi, vanhempi
	local R = setmetatable({ malli = karmit }, Rak)
	for _, merkki in ipairs({ -1, 1 }) do
		local x = merkki * (leveys / 2 + lista / 2 + 0.02)
		R:osa("Sisa" .. merkki, Vector3.new(lista, korkeus - 0.04, pk + 0.04), b * CFrame.new(x, korkeus / 2, 0), opt.karmivari or { 235, 235, 230 })
		for _, puoli in ipairs({ -1, 1 }) do
			R:osa("Lista" .. merkki .. "_" .. puoli, Vector3.new(lista * 2, korkeus + lista, 0.12),
				b * CFrame.new(merkki * (leveys / 2 + lista), (korkeus + lista) / 2 + 0.02, puoli * (pk / 2 + 0.09)),
				opt.karmivari or { 235, 235, 230 })
		end
	end
	for _, puoli in ipairs({ -1, 1 }) do
		R:osa("Yla" .. puoli, Vector3.new(leveys, lista, 0.12),
			b * CFrame.new(0, korkeus + lista / 2 + 0.02, puoli * (pk / 2 + 0.09)), opt.karmivari or { 235, 235, 230 })
	end
	local O = setmetatable({ malli = ovi }, Rak)
	local z = pk / 2 + 0.03 + paksuus / 2
	O:osa("Levy", Vector3.new(leveys - 0.08, korkeus - 0.08, paksuus),
		b * CFrame.new(0, korkeus / 2, z), opt.vari or { 150, 105, 68 }, "Wood")
	local sarana = opt.sarana == "oikea" and 1 or -1
	ovi.PrimaryPart = nil
	ovi.WorldPivot = b * CFrame.new(sarana * (leveys / 2 - 0.04), 0.04, z + paksuus / 2)
	ovi:SetAttribute("ElokuvaOvi", true)
	ovi:SetAttribute("ElokuvaAukko", leveys)
	tarkistaRakennettu(self.malli)
	return ovi, karmit
end

function Rak:valo(osa, tyyppi, v, kirkkaus, kantama, pinta)
	local luokka = ({ piste = "PointLight", pinta = "SurfaceLight", spotti = "SpotLight" })[tyyppi or "piste"] or "PointLight"
	local l = osa:FindFirstChildOfClass(luokka) or Instance.new(luokka)
	l.Color = vari(v or { 255, 245, 225 })
	l.Brightness = kirkkaus or 1.5
	l.Range = kantama or 14
	l.Shadows = true
	if l:IsA("SurfaceLight") or l:IsA("SpotLight") then l.Face = Enum.NormalId[pinta or "Bottom"] end
	l.Parent = osa
	return l
end

function Rak:teksti(osa, teksti, pinta, v, tausta, fontti)
	local opt=type(pinta)=="table" and pinta or nil
	if opt then
		pinta,v,tausta,fontti=opt.pinta,opt.vari,opt.tausta,opt.fontti
		if v==nil then
			local c=osa.Color
			v=(c.R*0.2126+c.G*0.7152+c.B*0.0722)<0.5 and Color3.new(1,1,1) or Color3.fromRGB(20,20,20)
		end
	end
	local sg = osa:FindFirstChildOfClass("SurfaceGui") or Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId[pinta or "Front"]
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = opt and (opt.pikselit or 150) or 50
	sg.LightInfluence = opt and opt.hehku and 0 or 0.3
	local l = sg:FindFirstChildOfClass("TextLabel") or Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = tausta and 0 or 1
	if tausta then l.BackgroundColor3 = vari(tausta) end
	l.TextScaled = true
	l.RichText = true
	l.Font = (fontti and Enum.Font[fontti]) or Enum.Font.GothamBold
	l.TextColor3 = vari(v or { 20, 20, 20 })
	l.Text = teksti
	l.Parent = sg
	sg.Parent = osa
	return l
end

-- Taustojen näkyvyys on palautettavissa; ei poisteta arkistojen geometriaa.
local taustaAlut=setmetatable({}, {__mode="k"})
function T.taustat(nakyy,juuri)
	juuri=juuri or workspace
	local n=0
	for _,o in ipairs(juuri:GetDescendants()) do
		if o:GetAttribute("Tausta")==true then
			local osat=o:IsA("BasePart") and {o} or o:GetDescendants()
			for _,p in ipairs(osat) do
				if not p:IsA("BasePart") then continue end
				if not nakyy then
					if not taustaAlut[p] then taustaAlut[p]={p.Transparency,p.CanCollide,p.CanQuery} end
					p.Transparency,p.CanCollide,p.CanQuery=1,false,false
				elseif taustaAlut[p] then
					local a=taustaAlut[p] p.Transparency,p.CanCollide,p.CanQuery=a[1],a[2],a[3] taustaAlut[p]=nil
				end
				n+=1
			end
		end
	end
	print("Taustat: "..n.." osaa, näkyvyys="..tostring(nakyy))
	return n
end
-- Sisätilan ympärille ohut ulkokuori ja katto; ei vanhan talo-apurin umpinaista runkoa.
function Rak:julkisivu(nimi,paikka,opt)
	opt=opt or {}
	local huone=self:huone(nimi,v3(paikka),opt.koko or Vector3.new(24,10,20),{
		katto=true,paksuus=opt.paksuus or 0.25,seinavari=opt.vari or {225,205,175},
		ovi={seina="etu",leveys=5.2,korkeus=7,turvallinen=true},kierto=opt.kierto,
	})
	return huone
end

local REKVISIITTA = {
	tietokone={Torni={ {"Runko",{1.1,2,1.8},{0,1,0}} },Monitori={ {"Naytto",{3,1.8,0.2},{2.5,1.8,0}}, {"Jalka",{0.3,0.9,0.3},{2.5,0.45,0}}, {"Pohja",{1.4,0.1,0.8},{2.5,0.05,0}} }},
	kuulokkeet={Kuulokkeet={ {"Kaari",{1.6,0.18,0.25},{0,1.4,0}}, {"Vasen",{0.35,0.8,0.6},{-0.8,0.95,0}}, {"Oikea",{0.35,0.8,0.6},{0.8,0.95,0}} }},
	laukku={Laukku={ {"Runko",{1.6,1.4,0.6},{0,0.7,0}}, {"Kahvaosa",{0.8,0.18,0.25},{0,1.6,0}} }},
	puhelin={Puhelin={ {"Runko",{0.55,1,0.1},{0,0.5,0}}, {"Naytto",{0.47,0.85,0.03},{0,0.5,-0.07},{90,150,180}} }},
	laatikko={Laatikko={ {"Runko",{2,1.5,1.5},{0,0.75,0},{155,110,65}} }},
	pelikonsoli={Konsoli={ {"Runko",{2,0.4,1.4},{0,0.2,0}} },Ohjain={ {"Runko",{1.2,0.25,0.65},{0,0.15,-1.4}} }},
}
function T.rekvisiitta(tyyppi,cf,opt)
	opt=opt or {}
	local malli=assert(REKVISIITTA[tyyppi],"Tuntematon rekvisiitta: "..tostring(tyyppi))
	local parent=kansio("Rekvisiitta")
	local nimi=opt.nimi or tyyppi
	assert(not parent:FindFirstChild(nimi),"Rekvisiitta on jo olemassa: "..nimi.."; anna eri opt.nimi")
	cf=typeof(cf)=="CFrame" and cf or CFrame.new(v3(cf))
	local ryhma=Instance.new("Folder") ryhma.Name=nimi ryhma.Parent=parent
	local tulos={}
	for n,osat in pairs(malli) do
		local L=T.rakentaja(n,ryhma)
		local ensimmainen
		for _,p in ipairs(osat) do
			local o=L:osa(p[1],Vector3.new(unpack(p[2])),cf*CFrame.new(unpack(p[3])),p[4] or {40,40,45},"SmoothPlastic",{tormays=false})
			ensimmainen=ensimmainen or o
		end
		local a=Instance.new("Attachment") a.Name="Kahva" a.Parent=ensimmainen
		L.malli.PrimaryPart=ensimmainen
		tulos[n]=L.malli
		print("Rekvisiitta: "..L.malli:GetFullName())
	end
	return tulos,ryhma
end
function T.jaaMalli(malli,nimet)
	if type(malli)=="string" then malli=T.elokuva().C.etsiOsa(malli) end
	assert(malli and malli:IsA("Model"),"jaaMalli: anna malli")
	local valitut,lista={},{}
	for _,n in ipairs(nimet) do
		local o=malli:FindFirstChild(n)
		assert(o and o:IsA("PVInstance"),"jaaMalli: suora osa/malli puuttuu: "..n)
		assert(not malli.Parent:FindFirstChild(n),"jaaMalli: kohdenimi on varattu: "..n)
		if not valitut[o] then valitut[o]=true table.insert(lista,o) end
	end
	local function ryhma(p)
		for o in pairs(valitut) do if p and (p==o or p:IsDescendantOf(o)) then return o end end
		return nil
	end
	for _,d in ipairs(malli:GetDescendants()) do
		local a,b
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then a,b=d.Part0,d.Part1
		elseif d:IsA("Constraint") then
			local ok=pcall(function() a=d.Attachment0 and d.Attachment0.Parent b=d.Attachment1 and d.Attachment1.Parent end)
			if not ok then a,b=nil,nil end
		end
		assert(not (a and b and ryhma(a)~=ryhma(b)),"jaaMalli: osien välinen liitos "..d.Name.." on irrotettava ensin")
	end
	local out={}
	for _,o in ipairs(lista) do
		if o:IsA("Model") then o.Parent=malli.Parent out[o.Name]=o
		else
			local uusi=Instance.new("Model") uusi.Name=o.Name uusi.Parent=malli.Parent
			o.Parent=uusi uusi.PrimaryPart=o
			if not o:FindFirstChild("Kahva") then local a=Instance.new("Attachment") a.Name="Kahva" a.Parent=o end
			out[uusi.Name]=uusi
		end
		print("Jaettu: "..o.Name)
	end
	return out
end

---------------------------------------------------------------- valmiit kalusteet ja ympäristö
-- L:kaluste(tyyppi, nimi, paikka, {kierto = astetta, skaala = 1, vari = paaväri, vari2 = toinen väri, ryhma = "Kalusteet", ...})
-- paikka = lattiakohta (Vector3/CFrame/pisteen nimi), kaluste katsoo -Z-suuntaan (kierto kääntää). Idempotentti.
-- osa: { nimi, {koko}, {paikka}, vari, materiaali, muoto, {lisät: valo = {tyyppi, vari, kirkkaus, kantama, pinta}, lapi, kierto = {x,y,z}, tormays} }
local PUU, TUMMA, VALK, METALLI = { 150, 105, 68 }, { 45, 45, 50 }, { 240, 240, 238 }, { 165, 170, 178 }
local KALUSTEET = {}
local function jalat(lista, lx, lz, korkeus, paksuus, v)
	for i, xz in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		table.insert(lista, { "Jalka" .. i, { paksuus, korkeus, paksuus }, { xz[1] * lx, korkeus / 2, xz[2] * lz }, v, "Wood" })
	end
	return lista
end
KALUSTEET.poyta = function(o)
	return jalat({ { "Kansi", { 6, 0.4, 3.5 }, { 0, 3.1, 0 }, o.vari or PUU, "Wood" } }, 2.7, 1.45, 2.9, 0.35, o.vari2 or o.vari or PUU)
end
KALUSTEET.pulpetti = function(o)
	return jalat({ { "Kansi", { 4, 0.3, 2.6 }, { 0, 2.6, 0 }, o.vari or { 205, 170, 120 }, "Wood" },
		{ "Lokero", { 3.6, 0.8, 2.2 }, { 0, 2.05, 0.1 }, o.vari2 or METALLI, "Metal" } }, 1.8, 1.1, 2.45, 0.2, o.vari2 or METALLI)
end
KALUSTEET.tuoli = function(o)
	local v = o.vari or PUU
	return jalat({ { "Istuin", { 2, 0.3, 2 }, { 0, 1.9, 0 }, v, "Wood" }, { "Selkanoja", { 2, 2.2, 0.25 }, { 0, 3.15, 0.88 }, v, "Wood" } }, 0.85, 0.85, 1.75, 0.22, o.vari2 or v)
end
KALUSTEET.sanky = function(o)
	return { { "Runko", { 5, 1.2, 8.5 }, { 0, 0.6, 0 }, o.vari2 or PUU, "Wood" }, { "Patja", { 4.8, 0.8, 8.2 }, { 0, 1.6, 0 }, VALK, "Fabric" },
		{ "Tyyny", { 3, 0.5, 1.4 }, { 0, 2.2, 3.2 }, VALK, "Fabric" }, { "Peitto", { 4.95, 0.3, 5.2 }, { 0, 2.1, -1.4 }, o.vari or { 70, 110, 190 }, "Fabric" },
		{ "Paatylauta", { 5.2, 3.6, 0.4 }, { 0, 1.8, 4.35 }, o.vari2 or PUU, "Wood" } }
end
KALUSTEET.sohva = function(o)
	local v = o.vari or { 120, 70, 60 }
	return { { "Pohja", { 7, 1.4, 3 }, { 0, 0.7, 0 }, v, "Fabric" }, { "Tyyny", { 5.8, 0.6, 2.3 }, { 0, 1.7, -0.25 }, v, "Fabric" },
		{ "Selka", { 7, 2.3, 0.9 }, { 0, 2.3, 1.05 }, v, "Fabric" }, { "KasinojaV", { 0.7, 2.2, 3 }, { -3.15, 1.1, 0 }, v, "Fabric" },
		{ "KasinojaO", { 0.7, 2.2, 3 }, { 3.15, 1.1, 0 }, v, "Fabric" } }
end
KALUSTEET.hylly = function(o)
	local v = o.vari or PUU
	local l = { { "SivuV", { 0.3, 7, 1.6 }, { -2, 3.5, 0 }, v, "Wood" }, { "SivuO", { 0.3, 7, 1.6 }, { 2, 3.5, 0 }, v, "Wood" }, { "Tausta", { 4.3, 7, 0.15 }, { 0, 3.5, 0.75 }, v, "Wood" } }
	local r = Random.new(o.siemen or 7)
	local kirjavarit = { { 190, 50, 50 }, { 50, 90, 170 }, { 60, 140, 80 }, { 220, 180, 60 }, { 110, 60, 130 }, { 230, 230, 220 } }
	for i, y in ipairs({ 0.15, 1.85, 3.55, 5.25, 6.9 }) do
		table.insert(l, { "Taso" .. i, { 3.7, 0.2, 1.5 }, { 0, y, 0 }, v, "Wood" })
		if i < 5 then
			local x = -1.7
			local k = 0
			while x < 1.5 do
				k += 1
				local lev, kor = r:NextNumber(0.2, 0.4), r:NextNumber(0.9, 1.4)
				if r:NextNumber() > 0.15 then
					table.insert(l, { "Kirja" .. i .. "_" .. k, { lev, kor, 1.1 }, { x + lev / 2, y + 0.1 + kor / 2, -0.05 }, kirjavarit[r:NextInteger(1, #kirjavarit)], "SmoothPlastic", nil, { tormays = false } })
				end
				x += lev + 0.03
			end
		end
	end
	return l
end
KALUSTEET.kaappi = function(o)
	local v = o.vari or VALK
	return { { "Runko", { 4, 7, 2 }, { 0, 3.5, 0 }, v, "Wood" }, { "Rako", { 0.05, 6.6, 0.05 }, { 0, 3.5, -1.01 }, TUMMA, "SmoothPlastic" },
		{ "KahvaV", { 0.12, 0.8, 0.15 }, { -0.25, 3.6, -1.05 }, METALLI, "Metal" }, { "KahvaO", { 0.12, 0.8, 0.15 }, { 0.25, 3.6, -1.05 }, METALLI, "Metal" } }
end
KALUSTEET.lipasto = function(o)
	local v = o.vari or PUU
	local l = { { "Runko", { 4, 3.2, 1.8 }, { 0, 1.6, 0 }, v, "Wood" } }
	for i = 1, 3 do
		table.insert(l, { "Laatikko" .. i, { 3.7, 0.85, 0.08 }, { 0, 0.55 + (i - 1) * 1, -0.93 }, o.vari2 or v, "Wood" })
		table.insert(l, { "Nuppi" .. i, { 0.5, 0.12, 0.12 }, { 0, 0.55 + (i - 1) * 1, -1.0 }, METALLI, "Metal" })
	end
	return l
end
KALUSTEET.lamppu = function(o)
	return { { "Jalka", { 0.2, 1.4, 1.4 }, { 0, 0.1, 0 }, TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Varsi", { 0.18, 5, 0.18 }, { 0, 2.6, 0 }, TUMMA, "Metal" },
		{ "Varjostin", { 1.3, 1.6, 1.6 }, { 0, 5.4, 0 }, o.vari or { 255, 235, 200 }, "SmoothPlastic", "sylinteri",
			{ kierto = { 0, 0, 90 }, lapi = 0.15, valo = { "piste", o.valovari or { 255, 214, 160 }, o.kirkkaus or 1.2, o.kantama or 14 } } } }
end
KALUSTEET.kattovalo = function(o)
	local k = o.korkeus or 10
	return { { "Valaisin", { 0.25, 2.4, 2.4 }, { 0, k - 0.15, 0 }, o.vari or VALK, "Neon", "sylinteri",
		{ kierto = { 0, 0, 90 }, tormays = false, valo = { "piste", o.valovari or { 255, 240, 220 }, o.kirkkaus or 1.3, o.kantama or 20 } } } }
end
-- ikkuna seinän pintaan: kirkas "taivas"-lasi + karmit, valo sisään (tee ikkuna seinän sisäpinnalle, kierto niin että -Z osoittaa huoneeseen)
-- nakyma = "kaupunki" | "kaupunki_yo" | "puut": maalattu tausta lasiin (kuten elokuvien translight), siemen vaihtelee
local function ikkunanakyma(l, o, lev, kor, y)
	local r = Random.new(o.siemen or 5)
	local n = 0
	-- kerros 1 = taimmainen (taivaan lähellä), 3 = etummainen; eri syvyys estää päällekkäisten osien välkkymisen
	local function osa(w, h, x, yy, v, kerros, mat, levy)
		n += 1
		local z = -(0.006 + ((kerros or 2) - 1) * 0.01)
		if levy then
			table.insert(l, { "Nakyma" .. n, { 0.008, w, w }, { x, yy, z }, v, mat or "SmoothPlastic", "sylinteri", { tormays = false, kierto = { 0, 90, 0 } } })
		else
			table.insert(l, { "Nakyma" .. n, { w, h, 0.008 }, { x, yy, z }, v, mat or "SmoothPlastic", nil, { tormays = false } })
		end
	end
	local reuna = 0.06
	if o.nakyma == "kaupunki" or o.nakyma == "kaupunki_yo" then
		local yo = o.nakyma == "kaupunki_yo"
		if yo then
			local d = math.min(0.55, kor * 0.18)
			osa(d, d, lev / 2 - reuna - 0.45, y + kor - reuna - 0.45, { 245, 242, 220 }, 1, "Neon", true)
		end
		local varit = yo and { { 26, 28, 42 }, { 34, 36, 52 }, { 22, 24, 36 } } or { { 122, 142, 168 }, { 140, 156, 182 }, { 106, 122, 148 } }
		local x = -lev / 2 + reuna
		while x < lev / 2 - reuna - 0.3 do
			local w = math.min(r:NextNumber(0.45, 1.2), lev / 2 - reuna - x)
			local h = r:NextNumber(0.25, 0.72) * kor
			osa(w, h, x + w / 2, y + h / 2, varit[r:NextInteger(1, #varit)], 2)
			if yo then
				-- valaistut ikkunat
				for rivi = 1, math.floor((h - 0.25) / 0.3) do
					for sarake = 1, math.floor((w - 0.1) / 0.22) do
						if r:NextNumber() < 0.35 then osa(0.1, 0.13, x + 0.11 + (sarake - 1) * 0.22, y + 0.2 + (rivi - 1) * 0.3, { 255, 215, 140 }, 3, "Neon") end
					end
				end
			end
			x += w + r:NextNumber(0.02, 0.15)
		end
	elseif o.nakyma == "puut" then
		local maa = kor * 0.18
		osa(lev - 2 * reuna, maa, 0, y + maa / 2, { 100, 165, 85 }, 1)
		-- pilvi taivaalle
		local pd = math.min(0.5, kor * 0.14)
		local cx, cy = r:NextNumber(-lev / 4, lev / 4), y + kor - reuna - pd * 0.7
		for _, dx in ipairs({ -0.35, 0, 0.35 }) do osa(pd * (dx == 0 and 1.25 or 1), 0, cx + dx * pd * 1.6, cy, { 250, 250, 252 }, 1, nil, true) end
		local vihreat = { { 70, 140, 70 }, { 60, 125, 65 }, { 90, 155, 75 } }
		local m = r:NextInteger(3, 5)
		for i = 1, m do
			-- jokaisella puulla oma lohko: latvat eivät mene päällekkäin
			local lohko = (lev - 2 * reuna) / m
			local d = math.min(r:NextNumber(0.3, 0.5) * kor, lohko)
			local x = -lev / 2 + reuna + (i - 0.5) * lohko
			local runko = d * 0.5
			osa(0.12, runko, x, y + maa + runko / 2 - 0.02, { 100, 75, 50 }, 2)
			osa(d, 0, x, math.min(y + maa + runko + d / 2 - 0.1, y + kor - reuna - d / 2), vihreat[r:NextInteger(1, #vihreat)], 3, nil, true)
		end
	end
end

KALUSTEET.ikkuna = function(o)
	local lev, kor, y = o.leveys or 5, o.korkeus or 4, o.alareuna or 3
	local k = o.vari or VALK
	local yo = o.nakyma == "kaupunki_yo"
	local l = { { "Lasi", { lev, kor, 0.1 }, { 0, y + kor / 2, 0.05 }, o.taivas or (yo and { 22, 30, 64 } or { 175, 215, 255 }), "Neon", nil,
			{ tormays = false, valo = { "pinta", o.valovari or (yo and { 120, 140, 200 } or { 255, 245, 225 }), o.kirkkaus or (yo and 0.5 or 1.5), o.kantama or 16, "Front" } } },
		{ "KarmiYla", { lev + 0.6, 0.3, 0.35 }, { 0, y + kor + 0.15, -0.1 }, k, "Wood" }, { "KarmiAla", { lev + 0.8, 0.3, 0.6 }, { 0, y - 0.15, -0.2 }, k, "Wood" },
		{ "KarmiV", { 0.3, kor, 0.35 }, { -lev / 2 - 0.15, y + kor / 2, -0.1 }, k, "Wood" }, { "KarmiO", { 0.3, kor, 0.35 }, { lev / 2 + 0.15, y + kor / 2, -0.1 }, k, "Wood" },
		{ "Puite", { 0.15, kor, 0.2 }, { 0, y + kor / 2, -0.05 }, k, "Wood" }, { "PuiteV", { lev, 0.15, 0.2 }, { 0, y + kor / 2, -0.05 }, k, "Wood" } }
	if o.nakyma then ikkunanakyma(l, o, lev, kor, y) end
	return l
end
KALUSTEET.ovi = function(o)
	return { { "Ovi", { 3.6, 7, 0.3 }, { 0, 3.5, 0 }, o.vari or PUU, "Wood" }, { "Kahva", { 0.5, 0.15, 0.25 }, { 1.3, 3.4, -0.25 }, METALLI, "Metal" },
		{ "Karmi", { 4.2, 0.3, 0.45 }, { 0, 7.15, 0 }, o.vari2 or VALK, "Wood" } }
end
KALUSTEET.matto = function(o)
	return { { "Matto", { o.leveys or 7, 0.06, o.syvyys or 5 }, { 0, 0.03, 0 }, o.vari or { 150, 60, 60 }, "Fabric", nil, { tormays = false } },
		{ "Reuna", { (o.leveys or 7) - 0.8, 0.07, (o.syvyys or 5) - 0.8 }, { 0, 0.035, 0 }, o.vari2 or { 220, 190, 130 }, "Fabric", nil, { tormays = false } },
		{ "Sisus", { (o.leveys or 7) - 1.2, 0.08, (o.syvyys or 5) - 1.2 }, { 0, 0.04, 0 }, o.vari or { 150, 60, 60 }, "Fabric", nil, { tormays = false } } }
end
KALUSTEET.taulu = function(o)
	local lev, kor, y = o.leveys or 3, o.korkeus or 2.2, o.alareuna or 4.5
	return { { "Kehys", { lev + 0.3, kor + 0.3, 0.15 }, { 0, y + kor / 2, 0.05 }, o.vari2 or { 60, 40, 25 }, "Wood" },
		{ "Kuva", { lev, kor, 0.05 }, { 0, y + kor / 2, -0.05 }, o.vari or { 90, 140, 180 }, "SmoothPlastic" } }
end
KALUSTEET.liitutaulu = function(o)
	local lev = o.leveys or 12
	return { { "Taulu", { lev, 4.5, 0.15 }, { 0, 5.25, 0 }, o.vari or { 40, 70, 55 }, "Slate" }, { "Kehys", { lev + 0.4, 4.9, 0.1 }, { 0, 5.25, 0.08 }, o.vari2 or PUU, "Wood" },
		{ "Kouru", { lev, 0.15, 0.5 }, { 0, 3.05, -0.25 }, o.vari2 or PUU, "Wood" } }
end
KALUSTEET.tietokone = function(o)
	return { { "Naytto", { 2.6, 1.6, 0.15 }, { 0, 1.35, 0 }, TUMMA, "SmoothPlastic" },
		{ "Ruutu", { 2.4, 1.4, 0.05 }, { 0, 1.35, -0.09 }, o.vari or { 90, 160, 255 }, "Neon", nil, { valo = { "pinta", { 150, 190, 255 }, 0.8, 6, "Front" } } },
		{ "Jalka", { 0.2, 0.6, 0.2 }, { 0, 0.3, 0.1 }, TUMMA, "Metal" }, { "Nappis", { 2, 0.08, 0.7 }, { 0, 0.04, -0.8 }, TUMMA, "SmoothPlastic" } }
end
KALUSTEET.tv = function(o)
	return { { "Runko", { 5.4, 3.2, 0.25 }, { 0, (o.alareuna or 3) + 1.6, 0 }, { 20, 20, 22 }, "SmoothPlastic" },
		{ "Ruutu", { 5.1, 2.9, 0.05 }, { 0, (o.alareuna or 3) + 1.6, -0.14 }, o.vari or { 40, 60, 90 }, "Neon", nil, { valo = { "pinta", { 170, 200, 255 }, 0.8, 10, "Front" } } } }
end
KALUSTEET.jaakaappi = function(o)
	local v = o.vari or VALK
	return { { "Runko", { 3, 6.5, 2.6 }, { 0, 3.25, 0 }, v, "SmoothPlastic" }, { "Rako", { 3, 0.06, 0.05 }, { 0, 4.3, -1.31 }, METALLI, "Metal" },
		{ "Kahva1", { 0.15, 1.2, 0.2 }, { 1.2, 5.2, -1.38 }, METALLI, "Metal" }, { "Kahva2", { 0.15, 1.6, 0.2 }, { 1.2, 3.2, -1.38 }, METALLI, "Metal" } }
end
KALUSTEET.liesi = function(o)
	local l = { { "Runko", { 3, 3, 2.6 }, { 0, 1.5, 0 }, o.vari or VALK, "SmoothPlastic" }, { "Luukku", { 2.5, 1.6, 0.05 }, { 0, 1.2, -1.31 }, TUMMA, "Glass" } }
	for i, xz in ipairs({ { -0.7, -0.5 }, { 0.7, -0.5 }, { -0.7, 0.6 }, { 0.7, 0.6 } }) do
		table.insert(l, { "Levy" .. i, { 0.06, 0.9, 0.9 }, { xz[1], 3.03, xz[2] }, TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } })
	end
	return l
end
KALUSTEET.wc = function(o)
	return { { "Jalka", { 1.4, 1.3, 1.8 }, { 0, 0.65, -0.2 }, VALK, "Marble" }, { "Istuin", { 0.3, 2, 2.4 }, { 0, 1.45, -0.3 }, VALK, "Marble", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Sailio", { 2, 2, 0.8 }, { 0, 2.3, 0.95 }, VALK, "Marble" }, { "Kansi", { 2.1, 2.2, 0.15 }, { 0, 2.6, 0.65 }, VALK, "Marble", nil, { kierto = { -8, 0, 0 } } } }
end
KALUSTEET.lavuaari = function(o)
	return { { "Jalka", { 0.8, 2.6, 0.8 }, { 0, 1.3, 0.3 }, VALK, "Marble" }, { "Allas", { 2.6, 0.6, 1.8 }, { 0, 2.9, 0 }, VALK, "Marble" },
		{ "Hana", { 0.2, 0.6, 0.2 }, { 0, 3.4, 0.6 }, METALLI, "Metal" }, { "Peili", { 2.4, 3, 0.1 }, { 0, 5.4, 0.9 }, { 200, 220, 230 }, "Glass", nil, { heijastus = 0.6 } } }
end
KALUSTEET.kasvi = function(o)
	return { { "Ruukku", { 1.2, 1.2, 1.2 }, { 0, 0.6, 0 }, o.vari2 or { 180, 95, 60 }, "Slate", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Lehdet1", { 1.9, 1.9, 1.9 }, { 0, 1.9, 0 }, o.vari or { 60, 140, 60 }, "Grass", "pallo" }, { "Lehdet2", { 1.4, 1.4, 1.4 }, { 0.4, 2.6, 0.2 }, o.vari or { 75, 160, 70 }, "Grass", "pallo" } }
end
KALUSTEET.puu = function(o)
	local k = o.korkeus or 12
	local v = o.vari or { 75, 150, 70 }
	return { { "Runko", { k * 0.6, 1.2, 1.2 }, { 0, k * 0.3, 0 }, { 105, 75, 50 }, "Wood", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Latva1", { k * 0.55, k * 0.55, k * 0.55 }, { 0, k * 0.7, 0 }, v, "Grass", "pallo" },
		{ "Latva2", { k * 0.4, k * 0.4, k * 0.4 }, { k * 0.2, k * 0.6, k * 0.1 }, v, "Grass", "pallo" },
		{ "Latva3", { k * 0.38, k * 0.38, k * 0.38 }, { -k * 0.18, k * 0.62, -k * 0.12 }, v, "Grass", "pallo" } }
end
KALUSTEET.pensas = function(o)
	local v = o.vari or { 70, 135, 60 }
	return { { "Pallo1", { 3, 2.6, 3 }, { 0, 1.1, 0 }, v, "Grass", "pallo" }, { "Pallo2", { 2.4, 2.2, 2.4 }, { 1.3, 0.9, 0.4 }, v, "Grass", "pallo" },
		{ "Pallo3", { 2.2, 2, 2.2 }, { -1.2, 0.85, -0.3 }, v, "Grass", "pallo" } }
end
KALUSTEET.katulamppu = function(o)
	local k = o.korkeus or 12
	return { { "Tolppa", { k, 0.45, 0.45 }, { 0, k / 2, 0 }, o.vari or TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Varsi", { 0.3, 0.3, 2.2 }, { 0, k, -1 }, o.vari or TUMMA, "Metal" },
		{ "Lamppu", { 1.2, 0.3, 1.2 }, { 0, k - 0.25, -2 }, { 255, 230, 180 }, "Neon", nil,
			{ tormays = false, valo = { "spotti", o.valovari or { 255, 215, 160 }, o.kirkkaus or 3, o.kantama or 26, "Bottom" } } } }
end
KALUSTEET.penkki = function(o)
	local v = o.vari or PUU
	return jalat({ { "Istuin", { 6, 0.3, 1.8 }, { 0, 1.9, 0 }, v, "Wood" }, { "Selka", { 6, 1.4, 0.25 }, { 0, 3, 0.85 }, v, "Wood", nil, { kierto = { -10, 0, 0 } } } },
		2.6, 0.7, 1.75, 0.25, o.vari2 or TUMMA)
end
KALUSTEET.roskis = function(o)
	return { { "Astia", { 3, 2, 2 }, { 0, 1.5, 0 }, o.vari or { 60, 110, 70 }, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Kansi", { 0.2, 2.2, 2.2 }, { 0, 3.1, 0 }, o.vari2 or TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } } }
end
KALUSTEET.aita = function(o)
	local pit = o.pituus or 12
	local l = { { "Johde1", { pit, 0.3, 0.2 }, { 0, 1.2, 0 }, o.vari or VALK, "Wood" }, { "Johde2", { pit, 0.3, 0.2 }, { 0, 2.6, 0 }, o.vari or VALK, "Wood" } }
	local n = math.floor(pit / 1.2)
	for i = 0, n do
		table.insert(l, { "Rima" .. i, { 0.5, 3.4, 0.15 }, { -pit / 2 + i * pit / n, 1.7, -0.18 }, o.vari or VALK, "Wood" })
	end
	return l
end
KALUSTEET.auto = function(o)
	local v = o.vari or { 200, 40, 40 }
	local l = { { "Kori", { 6, 1.6, 12 }, { 0, 1.9, 0 }, v, "SmoothPlastic", nil, { heijastus = 0.1 } },
		{ "Ohjaamo", { 5.4, 1.8, 6 }, { 0, 3.6, 0.8 }, v, "SmoothPlastic", nil, { heijastus = 0.1 } },
		{ "Tuulilasi", { 5.2, 1.6, 0.1 }, { 0, 3.6, -2.25 }, { 60, 80, 100 }, "Glass", nil, { lapi = 0.35, kierto = { -20, 0, 0 } } },
		{ "Takalasi", { 5.2, 1.5, 0.1 }, { 0, 3.6, 3.85 }, { 60, 80, 100 }, "Glass", nil, { lapi = 0.35 } },
		{ "Ikkunat", { 5.5, 1.3, 5 }, { 0, 3.65, 0.8 }, { 60, 80, 100 }, "Glass", nil, { lapi = 0.4 } },
		{ "ValoV", { 1.2, 0.5, 0.1 }, { -2, 2.2, -6.02 }, { 255, 250, 220 }, "Neon" }, { "ValoO", { 1.2, 0.5, 0.1 }, { 2, 2.2, -6.02 }, { 255, 250, 220 }, "Neon" },
		{ "TakavaloV", { 1.2, 0.4, 0.1 }, { -2, 2.2, 6.02 }, { 220, 30, 30 }, "Neon" }, { "TakavaloO", { 1.2, 0.4, 0.1 }, { 2, 2.2, 6.02 }, { 220, 30, 30 }, "Neon" } }
	for i, xz in ipairs({ { -2.9, -3.8 }, { 2.9, -3.8 }, { -2.9, 3.8 }, { 2.9, 3.8 } }) do
		table.insert(l, { "Rengas" .. i, { 0.9, 2.2, 2.2 }, { xz[1], 1.1, xz[2] }, { 25, 25, 25 }, "SmoothPlastic", "sylinteri" })
	end
	return l
end

-- v4.2: lisää kalusteita ja ulkoesineitä
KALUSTEET.sohvapoyta = function(o)
	return jalat({ { "Kansi", { 4.5, 0.3, 2.5 }, { 0, 1.6, 0 }, o.vari or PUU, "Wood" }, { "Hylly", { 4.1, 0.15, 2.1 }, { 0, 0.5, 0 }, o.vari or PUU, "Wood" } },
		2, 1, 1.45, 0.25, o.vari2 or o.vari or PUU)
end
KALUSTEET.pyoreapoyta = function(o)
	return { { "Kansi", { 0.3, 5, 5 }, { 0, 3.1, 0 }, o.vari or PUU, "Wood", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Jalka", { 2.9, 0.5, 0.5 }, { 0, 1.5, 0 }, o.vari2 or TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Pohja", { 0.2, 2.2, 2.2 }, { 0, 0.1, 0 }, o.vari2 or TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } } }
end
KALUSTEET.toimistotuoli = function(o)
	local v = o.vari or { 40, 40, 45 }
	return { { "Istuin", { 2.2, 0.5, 2.2 }, { 0, 2, 0 }, v, "Fabric" }, { "Selka", { 2, 2.4, 0.4 }, { 0, 3.5, 0.95 }, v, "Fabric", nil, { kierto = { -8, 0, 0 } } },
		{ "Varsi", { 1.6, 0.25, 0.25 }, { 0, 1, 0 }, METALLI, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Jalusta", { 0.2, 2.4, 2.4 }, { 0, 0.2, 0 }, TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } } }
end
KALUSTEET.keittiotaso = function(o)
	local lev = o.leveys or 8
	local l = { { "Runko", { lev, 3, 2.4 }, { 0, 1.5, 0 }, o.vari or VALK, "Wood" }, { "Taso", { lev + 0.1, 0.25, 2.6 }, { 0, 3.12, -0.05 }, o.vari2 or { 70, 70, 75 }, "Granite" } }
	local n = math.max(1, math.floor(lev / 2))
	for i = 1, n do
		local x = -lev / 2 + (i - 0.5) * lev / n
		table.insert(l, { "Ovi" .. i, { lev / n - 0.15, 2.5, 0.05 }, { x, 1.45, -1.22 }, o.vari or VALK, "Wood" })
		table.insert(l, { "Veto" .. i, { 0.6, 0.1, 0.1 }, { x, 2.5, -1.28 }, METALLI, "Metal" })
	end
	if o.allas ~= false then
		table.insert(l, { "Allas", { 2.2, 0.05, 1.6 }, { lev / 4, 3.26, 0 }, METALLI, "Metal" })
		table.insert(l, { "Hana", { 0.15, 0.9, 0.15 }, { lev / 4, 3.7, 0.8 }, METALLI, "Metal" })
	end
	return l
end
KALUSTEET.mikro = function(o)
	return { { "Runko", { 2, 1.2, 1.4 }, { 0, 0.6, 0 }, o.vari or TUMMA, "SmoothPlastic" }, { "Luukku", { 1.3, 0.9, 0.05 }, { -0.25, 0.6, -0.72 }, { 20, 20, 25 }, "Glass" },
		{ "Nappi", { 0.3, 0.8, 0.05 }, { 0.75, 0.6, -0.72 }, METALLI, "SmoothPlastic" } }
end
KALUSTEET.suihku = function(o)
	return { { "Pohja", { 4, 0.3, 4 }, { 0, 0.15, 0 }, VALK, "Marble" }, { "Lasi", { 4, 7, 0.1 }, { 0, 3.8, -2 }, { 200, 230, 240 }, "Glass", nil, { lapi = 0.6 } },
		{ "LasiS", { 0.1, 7, 4 }, { -2, 3.8, 0 }, { 200, 230, 240 }, "Glass", nil, { lapi = 0.6 } },
		{ "Putki", { 0.15, 1.8, 0.15 }, { 0, 6.6, 1.8 }, METALLI, "Metal" }, { "Suutin", { 0.2, 0.7, 0.7 }, { 0, 7.4, 1.5 }, METALLI, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } } }
end
KALUSTEET.kylpyamme = function(o)
	return { { "Pohja", { 4, 0.4, 7.5 }, { 0, 0.2, 0 }, VALK, "Marble" }, { "SivuV", { 0.4, 2.2, 7.5 }, { -1.8, 1.1, 0 }, VALK, "Marble" },
		{ "SivuO", { 0.4, 2.2, 7.5 }, { 1.8, 1.1, 0 }, VALK, "Marble" }, { "Paaty1", { 3.2, 2.2, 0.4 }, { 0, 1.1, -3.55 }, VALK, "Marble" },
		{ "Paaty2", { 3.2, 2.2, 0.4 }, { 0, 1.1, 3.55 }, VALK, "Marble" }, { "Vesi", { 3.2, 0.1, 6.7 }, { 0, 1.6, 0 }, { 120, 190, 230 }, "Glass", nil, { lapi = 0.4, tormays = false } } }
end
KALUSTEET.pesukone = function(o)
	return { { "Runko", { 2.8, 3.2, 2.6 }, { 0, 1.6, 0 }, VALK, "SmoothPlastic" }, { "Luukku", { 0.1, 1.8, 1.8 }, { 0, 1.5, -1.32 }, { 60, 70, 80 }, "Glass", "sylinteri", { kierto = { 0, 90, 0 } } },
		{ "Paneeli", { 2.6, 0.5, 0.05 }, { 0, 2.8, -1.32 }, METALLI, "SmoothPlastic" } }
end
KALUSTEET.kerrossanky = function(o)
	local l = {}
	for i, y in ipairs({ 1.2, 5.2 }) do
		table.insert(l, { "Patja" .. i, { 4.4, 0.7, 8 }, { 0, y + 0.45, 0 }, VALK, "Fabric" })
		table.insert(l, { "Peitto" .. i, { 4.5, 0.25, 5 }, { 0, y + 0.9, -1.4 }, o.vari or (i == 1 and { 70, 110, 190 } or { 190, 70, 70 }), "Fabric" })
		table.insert(l, { "Pohja" .. i, { 4.6, 0.3, 8.2 }, { 0, y, 0 }, o.vari2 or PUU, "Wood" })
	end
	for i, xz in ipairs({ { -2.3, -4.1 }, { 2.3, -4.1 }, { -2.3, 4.1 }, { 2.3, 4.1 } }) do
		table.insert(l, { "Tolppa" .. i, { 0.35, 8, 0.35 }, { xz[1], 4, xz[2] }, o.vari2 or PUU, "Wood" })
	end
	for i = 1, 4 do table.insert(l, { "Tikas" .. i, { 0.2, 0.2, 1.4 }, { 2.4, 1.5 + i * 1.1, -2.8 }, o.vari2 or PUU, "Wood" }) end
	return l
end
KALUSTEET.lokerikko = function(o)
	local n = o.maara or 5
	local l = {}
	for i = 1, n do
		local x = (i - (n + 1) / 2) * 1.9
		table.insert(l, { "Kaappi" .. i, { 1.8, 6.5, 1.8 }, { x, 3.25, 0 }, o.vari or { 60, 110, 180 }, "Metal" })
		table.insert(l, { "Rako" .. i, { 1.5, 0.1, 0.05 }, { x, 5.6, -0.92 }, TUMMA, "Metal" })
		table.insert(l, { "Kahva" .. i, { 0.12, 0.6, 0.1 }, { x + 0.6, 3.3, -0.95 }, METALLI, "Metal" })
	end
	return l
end
KALUSTEET.koripallokori = function(o)
	return { { "Tolppa", { 0.5, 11, 0.5 }, { 0, 5.5, 1.2 }, TUMMA, "Metal" }, { "Taulu", { 6, 3.6, 0.2 }, { 0, 11.5, 0.9 }, VALK, "SmoothPlastic" },
		{ "Rengas", { 0.15, 1.8, 1.8 }, { 0, 10.3, -0.2 }, { 240, 90, 30 }, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } } }
end
KALUSTEET.tiski = function(o)
	local lev = o.leveys or 8
	return { { "Runko", { lev, 3.4, 2.2 }, { 0, 1.7, 0 }, o.vari or PUU, "Wood" }, { "Taso", { lev + 0.2, 0.2, 2.6 }, { 0, 3.5, 0 }, o.vari2 or { 230, 230, 230 }, "Marble" },
		{ "Kassa", { 1.6, 0.9, 1.2 }, { lev / 2 - 1.3, 4.05, 0.3 }, TUMMA, "SmoothPlastic" }, { "Naytto", { 1.4, 0.8, 0.1 }, { lev / 2 - 1.3, 4.9, 0.7 }, { 90, 200, 120 }, "Neon" } }
end
KALUSTEET.kauppahylly = function(o)
	local lev = o.leveys or 8
	local l = { { "Tausta", { lev, 6, 0.2 }, { 0, 3, 0.9 }, o.vari or VALK, "SmoothPlastic" } }
	local r = Random.new(o.siemen or 3)
	local varit = { { 220, 60, 50 }, { 250, 200, 60 }, { 60, 150, 220 }, { 90, 180, 90 }, { 240, 140, 40 }, { 200, 90, 190 } }
	for i, y in ipairs({ 0.3, 1.8, 3.3, 4.8 }) do
		table.insert(l, { "Taso" .. i, { lev, 0.2, 2 }, { 0, y, 0 }, o.vari or VALK, "SmoothPlastic" })
		local x = -lev / 2 + 0.4
		local k = 0
		while x < lev / 2 - 0.5 do
			k += 1
			local lv, kv = r:NextNumber(0.5, 0.9), r:NextNumber(0.6, 1.2)
			table.insert(l, { "Tuote" .. i .. "_" .. k, { lv, kv, 0.8 }, { x + lv / 2, y + 0.1 + kv / 2, -0.2 }, varit[r:NextInteger(1, #varit)], "SmoothPlastic", nil, { tormays = false } })
			x += lv + 0.12
		end
	end
	return l
end
KALUSTEET.seinakello = function(o)
	local y = o.korkeus or 7.5
	return { { "Kehys", { 0.2, 1.8, 1.8 }, { 0, y, 0.05 }, TUMMA, "SmoothPlastic", "sylinteri", { kierto = { 0, 90, 0 } } },
		{ "Taulu", { 0.1, 1.5, 1.5 }, { 0, y, -0.02 }, VALK, "SmoothPlastic", "sylinteri", { kierto = { 0, 90, 0 } } },
		{ "Viisari1", { 0.08, 0.6, 0.05 }, { 0, y + 0.3, -0.1 }, TUMMA, "SmoothPlastic" }, { "Viisari2", { 0.45, 0.08, 0.05 }, { 0.22, y, -0.1 }, TUMMA, "SmoothPlastic" } }
end
KALUSTEET.liikennevalo = function(o)
	local vari = o.vaihe or "punainen"
	local function v(n, c) return vari == n and c or { 40, 40, 40 } end
	return { { "Tolppa", { 10, 0.4, 0.4 }, { 0, 5, 0 }, TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Kotelo", { 1.2, 3.4, 1 }, { 0, 11.5, -0.4 }, { 30, 30, 30 }, "Metal" },
		{ "Punainen", { 0.2, 0.8, 0.8 }, { 0, 12.5, -0.95 }, v("punainen", { 255, 40, 30 }), vari == "punainen" and "Neon" or "SmoothPlastic", "sylinteri", { kierto = { 0, 90, 0 } } },
		{ "Keltainen", { 0.2, 0.8, 0.8 }, { 0, 11.5, -0.95 }, v("keltainen", { 255, 200, 30 }), vari == "keltainen" and "Neon" or "SmoothPlastic", "sylinteri", { kierto = { 0, 90, 0 } } },
		{ "Vihrea", { 0.2, 0.8, 0.8 }, { 0, 10.5, -0.95 }, v("vihrea", { 40, 230, 90 }), vari == "vihrea" and "Neon" or "SmoothPlastic", "sylinteri", { kierto = { 0, 90, 0 } } } }
end
KALUSTEET.bussipysakki = function(o)
	return { { "Katos", { 10, 0.3, 4 }, { 0, 8, 0 }, { 60, 60, 65 }, "Metal" }, { "Takalasi", { 10, 6.5, 0.15 }, { 0, 4.4, 1.8 }, { 180, 210, 230 }, "Glass", nil, { lapi = 0.5 } },
		{ "TolppaV", { 0.3, 8, 0.3 }, { -4.8, 4, 1.8 }, TUMMA, "Metal" }, { "TolppaO", { 0.3, 8, 0.3 }, { 4.8, 4, 1.8 }, TUMMA, "Metal" },
		{ "Penkki", { 6, 0.3, 1.4 }, { 0, 1.9, 1 }, PUU, "Wood" }, { "Kyltti", { 1.8, 1.8, 0.15 }, { -4.8, 8.6, 1.8 }, { 30, 90, 200 }, "SmoothPlastic" } }
end
KALUSTEET.postilaatikko = function(o)
	return { { "Tolppa", { 0.3, 3.2, 0.3 }, { 0, 1.6, 0 }, PUU, "Wood" }, { "Laatikko", { 1.1, 1.1, 2 }, { 0, 3.7, 0 }, o.vari or { 40, 60, 160 }, "Metal" } }
end
KALUSTEET.paloposti = function(o)
	local v = o.vari or { 210, 30, 30 }
	return { { "Runko", { 2.4, 1, 1 }, { 0, 1.2, 0 }, v, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } }, { "Kupu", { 1, 1, 1 }, { 0, 2.4, 0 }, v, "Metal", "pallo" },
		{ "Sivu", { 0.7, 0.5, 0.5 }, { 0.6, 1.6, 0 }, v, "Metal", "sylinteri" } }
end
KALUSTEET.kivi = function(o)
	local k = o.koko or 3
	return { { "Kivi", { k * 1.3, k * 0.8, k }, { 0, k * 0.3, 0 }, o.vari or { 130, 130, 125 }, "Slate", "pallo" }, { "Kivi2", { k * 0.7, k * 0.5, k * 0.6 }, { k * 0.6, k * 0.2, k * 0.3 }, o.vari or { 120, 120, 118 }, "Slate", "pallo" } }
end
KALUSTEET.kukkapenkki = function(o)
	local l = { { "Laatikko", { 6, 1.2, 2 }, { 0, 0.6, 0 }, o.vari2 or { 120, 80, 50 }, "Wood" }, { "Multa", { 5.6, 0.2, 1.6 }, { 0, 1.2, 0 }, { 80, 55, 35 }, "Ground" } }
	local varit = { { 240, 80, 120 }, { 250, 220, 60 }, { 180, 90, 230 }, { 250, 250, 250 } }
	for i = 1, 6 do
		table.insert(l, { "Kukka" .. i, { 0.6, 0.6, 0.6 }, { -2.5 + i * 0.72, 1.7, (i % 2 == 0) and 0.3 or -0.3 }, varit[i % #varit + 1], "SmoothPlastic", "pallo", { tormays = false } })
		table.insert(l, { "Varsi" .. i, { 0.1, 0.5, 0.1 }, { -2.5 + i * 0.72, 1.4, (i % 2 == 0) and 0.3 or -0.3 }, { 70, 150, 60 }, "SmoothPlastic", nil, { tormays = false } })
	end
	return l
end
KALUSTEET.aurinkovarjo = function(o)
	return { { "Varsi", { 7, 0.25, 0.25 }, { 0, 3.5, 0 }, VALK, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Varjo", { 0.8, 9, 9 }, { 0, 7.1, 0 }, o.vari or { 230, 70, 60 }, "Fabric", "sylinteri", { kierto = { 0, 0, 90 } } } }
end
KALUSTEET.grilli = function(o)
	return { { "Kuori", { 2.4, 1.4, 2.4 }, { 0, 2.8, 0 }, TUMMA, "Metal", "pallo" }, { "Ritila", { 2.2, 0.08, 2.2 }, { 0, 3.3, 0 }, METALLI, "Metal" },
		{ "Jalka", { 2.2, 0.2, 0.2 }, { 0, 1.1, 0 }, TUMMA, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } } }
end

-- v4.5: kalusteet uusiin tiloihin (käytävä, ruokala, kahvila, kauppa, sairaala, kuntosali)
KALUSTEET.verho = function(o)
	local lev, kor = o.leveys or 6, o.korkeus or 8
	local v = o.vari or { 170, 60, 70 }
	local l = { { "Tanko", { lev + 0.6, 0.15, 0.15 }, { 0, kor + 0.3, 0 }, METALLI, "Metal", "sylinteri" } }
	local n = math.max(3, math.floor(lev / 0.7))
	for i = 1, n do
		local x = -lev / 2 + (i - 0.5) * lev / n
		table.insert(l, { "Laskos" .. i, { lev / n + 0.08, kor, 0.12 }, { x, kor / 2 + 0.2, (i % 2 == 0) and 0.08 or -0.08 }, v, "Fabric", nil, { tormays = false } })
	end
	return l
end
KALUSTEET.tippateline = function(o)
	return { { "Jalka", { 0.2, 1.6, 1.6 }, { 0, 0.1, 0 }, METALLI, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Tanko", { 6.4, 0.15, 0.15 }, { 0, 3.3, 0 }, METALLI, "Metal", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Koukku", { 1, 0.1, 0.1 }, { 0, 6.45, 0 }, METALLI, "Metal" },
		{ "Pussi", { 0.6, 0.9, 0.25 }, { 0.4, 5.9, 0 }, { 220, 235, 245 }, "Glass", nil, { lapi = 0.3, tormays = false } },
		{ "Letku", { 0.05, 3.6, 0.05 }, { 0.4, 3.7, 0 }, { 230, 230, 230 }, "SmoothPlastic", nil, { tormays = false } } }
end
KALUSTEET.sairaalasanky = function(o)
	local l = { { "Runko", { 4, 0.5, 8 }, { 0, 1.8, 0 }, METALLI, "Metal" }, { "Patja", { 3.7, 0.6, 5 }, { 0, 2.35, -1.2 }, VALK, "Fabric" },
		{ "Selkaosa", { 3.7, 0.6, 2.9 }, { 0, 3, 2.6 }, VALK, "Fabric", nil, { kierto = { -30, 0, 0 } } },
		{ "Peitto", { 3.8, 0.25, 4.4 }, { 0, 2.75, -1.5 }, o.vari or { 150, 190, 220 }, "Fabric" },
		{ "Tyyny", { 2.6, 0.5, 1.2 }, { 0, 3.75, 3.2 }, VALK, "Fabric", nil, { kierto = { -30, 0, 0 } } },
		{ "KaideV", { 0.15, 0.8, 3.6 }, { -1.95, 3.1, 0.6 }, METALLI, "Metal" }, { "KaideO", { 0.15, 0.8, 3.6 }, { 1.95, 3.1, 0.6 }, METALLI, "Metal" },
		{ "Paaty", { 4, 3, 0.3 }, { 0, 2.6, 4.1 }, { 200, 205, 210 }, "SmoothPlastic" } }
	for i, xz in ipairs({ { -1.7, -3.6 }, { 1.7, -3.6 }, { -1.7, 3.6 }, { 1.7, 3.6 } }) do
		table.insert(l, { "Jalka" .. i, { 0.2, 1.5, 0.2 }, { xz[1], 0.8, xz[2] }, METALLI, "Metal" })
	end
	return l
end
KALUSTEET.palkintokaappi = function(o)
	local v = o.vari or PUU
	local l = { { "Tausta", { 6, 7, 0.3 }, { 0, 3.5, 0.9 }, v, "Wood" }, { "Pohja", { 6, 1, 2 }, { 0, 0.5, 0 }, v, "Wood" },
		{ "Katto", { 6, 0.3, 2 }, { 0, 7.1, 0 }, v, "Wood" }, { "Lasi", { 5.8, 5.8, 0.08 }, { 0, 4, -0.95 }, { 200, 230, 240 }, "Glass", nil, { lapi = 0.7 } },
		{ "Hylly", { 5.8, 0.15, 1.8 }, { 0, 4.1, 0 }, { 230, 230, 230 }, "Glass", nil, { lapi = 0.4 } } }
	local kulta = { 240, 190, 60 }
	for i, x in ipairs({ -1.8, 0, 1.8 }) do
		for j, y in ipairs({ 1, 4.2 }) do
			table.insert(l, { "Pokaali" .. i .. j, { 0.9, 0.6, 0.6 }, { x, y + 0.55, 0 }, kulta, "Foil", "sylinteri", { kierto = { 0, 0, 90 } } })
			table.insert(l, { "PokaaliJalka" .. i .. j, { 0.3, 0.3, 0.3 }, { x, y + 0.15, 0 }, kulta, "Foil" })
		end
	end
	return l
end
KALUSTEET.puntit = function(o)
	local l = { { "Taso1", { 5, 0.3, 1.4 }, { 0, 1.6, 0 }, TUMMA, "Metal" }, { "Taso2", { 5, 0.3, 1.4 }, { 0, 2.8, 0.3 }, TUMMA, "Metal" },
		{ "JalkaV", { 0.3, 3, 1.6 }, { -2.3, 1.5, 0.15 }, TUMMA, "Metal" }, { "JalkaO", { 0.3, 3, 1.6 }, { 2.3, 1.5, 0.15 }, TUMMA, "Metal" } }
	for i = 1, 4 do
		local x = -1.8 + (i - 1) * 1.2
		for j, y in ipairs({ 1.95, 3.15 }) do
			local z0 = j == 2 and 0.3 or 0
			table.insert(l, { "Kahva" .. i .. j, { 0.15, 0.15, 1 }, { x, y, z0 }, METALLI, "Metal" })
			for k, z in ipairs({ -0.45, 0.45 }) do
				table.insert(l, { "Paino" .. i .. j .. k, { 0.3, 0.55, 0.55 }, { x, y, z0 + z }, { 30, 30, 32 }, "Rubber", "sylinteri", { kierto = { 0, 90, 0 } } })
			end
		end
	end
	return l
end
KALUSTEET.penkkipunnerrus = function(o)
	local l = { { "Penkki", { 1.4, 0.5, 5 }, { 0, 1.8, 0 }, o.vari or { 30, 30, 35 }, "Leather" }, { "Runko", { 0.4, 1.6, 4 }, { 0, 0.8, 0 }, METALLI, "Metal" },
		{ "TolppaV", { 0.25, 4.2, 0.25 }, { -1.6, 2.1, 1.9 }, METALLI, "Metal" }, { "TolppaO", { 0.25, 4.2, 0.25 }, { 1.6, 2.1, 1.9 }, METALLI, "Metal" },
		{ "Tanko", { 6.5, 0.2, 0.2 }, { 0, 3.9, 1.9 }, METALLI, "Metal", "sylinteri" } }
	for i, x in ipairs({ -2.6, 2.6 }) do table.insert(l, { "Levy" .. i, { 0.35, 1.8, 1.8 }, { x, 3.9, 1.9 }, { 30, 30, 32 }, "Rubber", "sylinteri" }) end
	return l
end
KALUSTEET.automaatti = function(o)
	local l = { { "Runko", { 3.4, 6.5, 2.6 }, { 0, 3.25, 0 }, o.vari or { 200, 30, 40 }, "SmoothPlastic" },
		{ "Ikkuna", { 2.3, 4.2, 0.08 }, { -0.4, 3.9, -1.31 }, { 190, 220, 240 }, "Glass", nil, { lapi = 0.4, valo = { "pinta", { 200, 230, 255 }, 0.9, 8, "Front" } } },
		{ "Paneeli", { 0.6, 2, 0.08 }, { 1.2, 4.4, -1.32 }, TUMMA, "SmoothPlastic" }, { "Luukku", { 2.4, 0.8, 0.08 }, { -0.3, 0.9, -1.32 }, TUMMA, "SmoothPlastic" } }
	local varit = { { 230, 60, 60 }, { 60, 150, 230 }, { 250, 200, 50 }, { 80, 190, 90 } }
	for r = 1, 4 do
		for c = 1, 4 do
			table.insert(l, { "Tuote" .. r .. c, { 0.35, 0.7, 0.35 }, { -1.3 + c * 0.45, 2.1 + r * 0.95, -1 }, varit[(r + c) % 4 + 1], "SmoothPlastic", nil, { tormays = false } })
		end
	end
	return l
end
KALUSTEET.ruokalinja = function(o)
	local lev = o.leveys or 12
	local l = { { "Runko", { lev, 3, 2.6 }, { 0, 1.5, 0 }, METALLI, "Metal" }, { "Taso", { lev, 0.2, 2.8 }, { 0, 3.1, 0 }, { 200, 200, 205 }, "Metal" },
		{ "Suoja", { lev, 1.4, 0.1 }, { 0, 4.3, -0.4 }, { 210, 230, 240 }, "Glass", nil, { lapi = 0.6, kierto = { -20, 0, 0 } } },
		{ "Liukuri", { lev, 0.15, 1 }, { 0, 2.9, -1.8 }, METALLI, "Metal" } }
	local ruoat = { { 230, 180, 60 }, { 120, 170, 70 }, { 200, 90, 50 }, { 240, 230, 200 } }
	local n = math.max(2, math.floor(lev / 2.4))
	for i = 1, n do
		local x = -lev / 2 + (i - 0.5) * lev / n
		table.insert(l, { "Astia" .. i, { 1.9, 0.35, 1.3 }, { x, 3.3, 0.2 }, METALLI, "Metal" })
		table.insert(l, { "Ruoka" .. i, { 1.7, 0.15, 1.1 }, { x, 3.45, 0.2 }, ruoat[i % #ruoat + 1], "SmoothPlastic", nil, { tormays = false } })
	end
	return l
end
KALUSTEET.tarjotin = function(o)
	return { { "Tarjotin", { 1.8, 0.1, 1.3 }, { 0, 0.05, 0 }, o.vari or { 90, 140, 200 }, "SmoothPlastic", nil, { tormays = false } },
		{ "Lautanen", { 0.08, 0.9, 0.9 }, { -0.35, 0.14, 0 }, VALK, "SmoothPlastic", "sylinteri", { kierto = { 0, 0, 90 }, tormays = false } },
		{ "Ruoka", { 0.5, 0.2, 0.5 }, { -0.35, 0.25, 0 }, o.vari2 or { 220, 170, 70 }, "SmoothPlastic", "pallo", { tormays = false } },
		{ "Maito", { 0.35, 0.55, 0.3 }, { 0.5, 0.37, -0.2 }, VALK, "SmoothPlastic", nil, { tormays = false } } }
end
KALUSTEET.ilmoitustaulu = function(o)
	local lev, kor, y = o.leveys or 5, o.korkeus or 3.2, o.alareuna or 4
	local l = { { "Kehys", { lev + 0.3, kor + 0.3, 0.15 }, { 0, y + kor / 2, 0.05 }, PUU, "Wood" },
		{ "Korkki", { lev, kor, 0.05 }, { 0, y + kor / 2, -0.05 }, { 190, 150, 100 }, "Cardboard" } }
	local r = Random.new(o.siemen or 11)
	local varit = { { 255, 250, 240 }, { 255, 230, 120 }, { 150, 210, 255 }, { 255, 170, 190 }, { 180, 240, 170 } }
	for i = 1, o.maara or 7 do
		local w, h = r:NextNumber(0.6, 1.1), r:NextNumber(0.7, 1.2)
		local x = r:NextNumber(-lev / 2 + w / 2 + 0.1, lev / 2 - w / 2 - 0.1)
		local yy = y + r:NextNumber(h / 2 + 0.1, kor - h / 2 - 0.1)
		table.insert(l, { "Lappu" .. i, { w, h, 0.02 }, { x, yy, -0.09 - i * 0.003 }, varit[r:NextInteger(1, #varit)], "SmoothPlastic", nil,
			{ tormays = false, kierto = { 0, 0, r:NextNumber(-8, 8) } } })
	end
	return l
end

-- v4.6: kalusteet bussiin, hissiin, backroomsiin ja metsään
KALUSTEET.bussipenkki = function(o)
	local v = o.vari or { 40, 110, 80 }
	local lev = o.leveys or 3.6
	return { { "Istuin", { lev, 0.5, 1.9 }, { 0, 1.75, 0 }, v, "Fabric" }, { "Selka", { lev, 2.6, 0.45 }, { 0, 3.1, 0.85 }, v, "Fabric", nil, { kierto = { -8, 0, 0 } } },
		{ "Runko", { lev - 0.2, 1.5, 0.2 }, { 0, 0.75, 0.6 }, METALLI, "Metal" }, { "Jalka", { 0.2, 1.5, 1.6 }, { -lev / 2 + 0.3, 0.75, 0 }, METALLI, "Metal" },
		{ "Kahva", { lev - 0.4, 0.15, 0.15 }, { 0, 4.45, 1.05 }, METALLI, "Metal", "sylinteri" } }
end
KALUSTEET.ratti = function(o)
	return { { "Kojelauta", { o.leveys or 5, 2.8, 1.6 }, { 0, 1.4, -0.4 }, TUMMA, "SmoothPlastic" },
		{ "Pylvas", { 0.25, 1.4, 0.25 }, { 0, 3.1, 0.55 }, TUMMA, "Metal", nil, { kierto = { -35, 0, 0 } } },
		{ "Ratti", { 0.15, 1.6, 1.6 }, { 0, 3.75, 0.95 }, { 30, 30, 32 }, "SmoothPlastic", "sylinteri", { kierto = { -30, 90, 0 } } },
		{ "Mittaristo", { 1.4, 0.5, 0.05 }, { 0, 2.95, 0.42 }, { 120, 220, 255 }, "Neon" } }
end
KALUSTEET.hissipaneeli = function(o)
	local l = { { "Paneeli", { 1.1, 3, 0.1 }, { 0, 4.2, -0.05 }, { 200, 203, 208 }, "Metal" },
		{ "Naytto", { 0.8, 0.45, 0.05 }, { 0, 5.4, -0.12 }, { 255, 70, 50 }, "Neon" } }
	for i = 1, 8 do
		local x, y = (i % 2 == 0) and 0.22 or -0.22, 3.1 + math.floor((i - 1) / 2) * 0.45
		table.insert(l, { "Nappi" .. i, { 0.06, 0.26, 0.26 }, { x, y, -0.13 }, { 255, 230, 160 }, "Neon", "sylinteri", { kierto = { 0, 90, 0 }, tormays = false } })
	end
	return l
end
KALUSTEET.kaide = function(o)
	local pit, k = o.pituus or 6, o.korkeus or 3.2
	return { { "Kaide", { pit, 0.18, 0.18 }, { 0, k, -0.35 }, METALLI, "Metal", "sylinteri" },
		{ "Kiinnike1", { 0.12, 0.12, 0.35 }, { -pit / 2 + 0.3, k, -0.17 }, METALLI, "Metal" },
		{ "Kiinnike2", { 0.12, 0.12, 0.35 }, { pit / 2 - 0.3, k, -0.17 }, METALLI, "Metal" } }
end
KALUSTEET.loisteputki = function(o)
	local k = o.korkeus or 9
	return { { "Kehys", { 3.8, 0.12, 1.4 }, { 0, k - 0.06, 0 }, { 225, 222, 205 }, "SmoothPlastic", nil, { tormays = false } },
		{ "Valo", { 3.4, 0.06, 1 }, { 0, k - 0.15, 0 }, o.vari or { 255, 248, 215 }, "Neon", nil,
			{ tormays = false, valo = { "pinta", o.valovari or { 255, 245, 205 }, o.kirkkaus or 0.9, o.kantama or 14, "Bottom" } } } }
end
-- nuotio: kivirengas, halot, hiillos ja oikea Fire-liekki + lämmin valo
KALUSTEET.nuotio = function(o)
	local l = {}
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2
		table.insert(l, { "Kivi" .. i, { 0.7, 0.7, 0.7 }, { math.cos(a) * 1.9, 0.25, math.sin(a) * 1.9 }, { 120, 118, 112 }, "Slate", "pallo" })
	end
	table.insert(l, { "Halko1", { 2.6, 0.4, 0.4 }, { 0, 0.35, 0 }, { 110, 75, 45 }, "Wood", "sylinteri", { kierto = { 0, 35, 0 } } })
	table.insert(l, { "Halko2", { 2.6, 0.4, 0.4 }, { 0, 0.72, 0 }, { 95, 65, 40 }, "Wood", "sylinteri", { kierto = { 0, -55, 0 } } })
	table.insert(l, { "Hiillos", { 0.15, 1.4, 1.4 }, { 0, 0.08, 0 }, { 255, 110, 30 }, "Neon", "sylinteri", { kierto = { 0, 0, 90 }, tormays = false } })
	table.insert(l, { "Liekki", { 0.6, 0.6, 0.6 }, { 0, 1.1, 0 }, { 255, 150, 40 }, "Neon", nil,
		{ lapi = 1, tormays = false, valo = { "piste", { 255, 160, 80 }, o.kirkkaus or 2.2, o.kantama or 26 }, tuli = { koko = o.koko or 5, lampo = 9 } } })
	return l
end
-- teltta: harjakatto -Z-suuntaan, ovi edessä
KALUSTEET.teltta = function(o)
	local v = o.vari or { 220, 120, 50 }
	local pit, kor, lev = o.pituus or 6, o.korkeus or 3.6, o.leveys or 5
	return { { "Sivu1", { pit, kor, lev / 2 }, { -lev / 4, kor / 2, 0 }, v, "Fabric", "kiila", { kierto = { 0, 90, 0 } } },
		{ "Sivu2", { pit, kor, lev / 2 }, { lev / 4, kor / 2, 0 }, v, "Fabric", "kiila", { kierto = { 0, -90, 0 } } },
		{ "Ovi", { lev * 0.3, kor * 0.6, 0.05 }, { 0, kor * 0.3, -pit / 2 - 0.03 }, { 60, 40, 30 }, "Fabric", nil, { tormays = false } } }
end
KALUSTEET.tukki = function(o)
	return { { "Tukki", { o.pituus or 5, 1.8, 1.8 }, { 0, 0.9, 0 }, o.vari or { 115, 80, 50 }, "Wood", "sylinteri" } }
end
KALUSTEET.kanto = function(o)
	return { { "Kanto", { 1.4, 1.6, 1.6 }, { 0, 0.7, 0 }, o.vari or { 110, 78, 50 }, "Wood", "sylinteri", { kierto = { 0, 0, 90 } } },
		{ "Pinta", { 0.05, 1.45, 1.45 }, { 0, 1.42, 0 }, { 200, 160, 110 }, "Wood", "sylinteri", { kierto = { 0, 0, 90 } } } }
end

function Rak:kaluste(tyyppi, nimi, paikka, opt)
	opt = opt or {}
	local tee = KALUSTEET[tyyppi]
	if not tee then error("tuntematon kaluste: " .. tostring(tyyppi)) end
	local ryhma = self:ryhma(opt.ryhma or "Kalusteet")
	local malli = ryhma:FindFirstChild(nimi)
	if malli then malli:ClearAllChildren() else
		malli = Instance.new("Model")
		malli.Name = nimi
		malli.Parent = ryhma
	end
	local sisa = setmetatable({ malli = malli, oletusMateriaali = self.oletusMateriaali }, Rak)
	local sk = opt.skaala or 1
	local base = (typeof(paikka) == "CFrame" and paikka or CFrame.new(v3(paikka))) * CFrame.Angles(0, math.rad(opt.kierto or 0), 0) * CFrame.new(0, opt.korotus or 0, 0)
	for _, x in ipairs(tee(opt)) do
		local lisa = x[7] or {}
		local k = lisa.kierto or { 0, 0, 0 }
		local cf = base * CFrame.new(Vector3.new(x[3][1], x[3][2], x[3][3]) * sk) * CFrame.Angles(math.rad(k[1]), math.rad(k[2]), math.rad(k[3]))
		local p = sisa:osa(x[1], Vector3.new(x[2][1], x[2][2], x[2][3]) * sk, cf, x[4], x[5], { muoto = x[6], lapinakyvyys = lisa.lapi, tormays = lisa.tormays, heijastus = lisa.heijastus })
		if lisa.valo then
			local vl = lisa.valo
			self:valo(p, vl[1], vl[2], vl[3], vl[4] and vl[4] * sk, vl[5])
			p.CastShadow = false
		end
		if lisa.tuli then
			-- oikea liekki (Fire), liikkuu itsestään myös Edit-tilassa
			local f = p:FindFirstChildOfClass("Fire") or Instance.new("Fire")
			f.Size = lisa.tuli.koko * sk
			f.Heat = lisa.tuli.lampo
			f.Color = Color3.fromRGB(255, 140, 40)
			f.SecondaryColor = Color3.fromRGB(255, 60, 20)
			f.Parent = p
		end
	end
	return malli
end
T.KALUSTEET = KALUSTEET

-- paikallinen kanta: paikka (lattiakohta) + kierto asteina
local function kanta(paikka, kierto)
	return (typeof(paikka) == "CFrame" and paikka or CFrame.new(v3(paikka))) * CFrame.Angles(0, math.rad(kierto or 0), 0)
end

-- talon ulkokuori: L:talo(nimi, paikka, { leveys = 24, syvyys = 20, kerrokset = 2, kerros = 10, katto = "harja"|"tasa",
--   vari, kattovari, ikkunat = true, valot = false (ikkunat hehkuvat illalla), ovi = true, kierto })  julkisivu = -Z
function Rak:talo(nimi, paikka, opt)
	opt = opt or {}
	local g = self:ryhma(opt.ryhma or "Talot")
	local malli = g:FindFirstChild(nimi)
	if malli then malli:ClearAllChildren() else malli = Instance.new("Model") malli.Name = nimi malli.Parent = g end
	local R = setmetatable({ malli = malli, oletusMateriaali = Enum.Material.SmoothPlastic,
		erotaPinnat = opt.erotaPinnat == true }, Rak)
	local W, D, n, kk = opt.leveys or 24, opt.syvyys or 20, opt.kerrokset or 2, opt.kerros or 10
	local H = n * kk
	local b = kanta(paikka, opt.kierto)
	local sv, mat = opt.vari or { 225, 205, 175 }, opt.materiaali or "SmoothPlastic"
	R:osa("Runko", Vector3.new(W, H, D), b * CFrame.new(0, H / 2, 0), sv, mat)
	R:osa("Sokkeli", Vector3.new(W + 0.4, 1.2, D + 0.4), b * CFrame.new(0, 0.6, 0), { 120, 115, 110 }, "Concrete")
	for i = 1, n - 1 do R:osa("Lista" .. i, Vector3.new(W + 0.3, 0.4, D + 0.3), b * CFrame.new(0, i * kk, 0), opt.listavari or VALK, "SmoothPlastic") end
	-- ikkunat julkisivuun (-Z) ja sivuille
	if opt.ikkunat ~= false then
		local lasi = opt.valot and { 255, 215, 150 } or { 95, 130, 165 }
		local lmat = opt.valot and "Neon" or "Glass"
		local function ikkunarivi(tunnus, leveys, sijoita)
			local m = math.max(1, math.floor(leveys / 7))
			for k = 1, n do
				for j = 1, m do
					local x = -leveys / 2 + (j - 0.5) * leveys / m
					local y = (k - 1) * kk + kk * 0.55
					if not (k == 1 and tunnus == "E" and opt.ovi ~= false and math.abs(x) < 3.5) then
						R:osa(tunnus .. "Karmi" .. k .. "_" .. j, Vector3.new(3.6, 4.6, 0.3), sijoita(x, y, 0.1), VALK, "Wood")
						R:osa(tunnus .. "Lasi" .. k .. "_" .. j, Vector3.new(3, 4, 0.2), sijoita(x, y, 0.2), lasi, lmat, { heijastus = opt.valot and nil or 0.25 })
					end
				end
			end
		end
		ikkunarivi("E", W, function(x, y, z) return b * CFrame.new(x, y, -D / 2 - z) end)
		ikkunarivi("T", W, function(x, y, z) return b * CFrame.new(x, y, D / 2 + z) end)
		ikkunarivi("V", D, function(x, y, z) return b * CFrame.new(-W / 2 - z, y, x) * CFrame.Angles(0, math.rad(90), 0) end)
		ikkunarivi("O", D, function(x, y, z) return b * CFrame.new(W / 2 + z, y, x) * CFrame.Angles(0, math.rad(90), 0) end)
	end
	if opt.ovi ~= false then
		R:osa("Ovi", Vector3.new(4, 7, 0.3), b * CFrame.new(0, 3.5 + 1.2, -D / 2 - 0.15), opt.ovivari or { 110, 70, 45 }, "Wood")
		R:osa("Kahva", Vector3.new(0.4, 0.15, 0.3), b * CFrame.new(1.4, 4.6, -D / 2 - 0.4), METALLI, "Metal")
		R:osa("Porras", Vector3.new(6, 1.2, 2.5), b * CFrame.new(0, 0.6, -D / 2 - 1.25), { 150, 150, 150 }, "Concrete")
		R:osa("Lippa", Vector3.new(6, 0.3, 2.4), b * CFrame.new(0, 9.2, -D / 2 - 1.2), opt.kattovari or { 90, 60, 50 }, "SmoothPlastic")
		local lamppu = R:osa("Lamppu", Vector3.new(0.6, 0.8, 0.6), b * CFrame.new(-2.8, 7.8, -D / 2 - 0.4), { 255, 230, 180 }, "Neon", { tormays = false })
		R:valo(lamppu, "piste", { 255, 210, 150 }, 1.2, 14)
	end
	local kv = opt.kattovari or { 150, 70, 55 }
	if opt.katto == "tasa" then
		R:osa("Katto", Vector3.new(W + 0.6, 0.6, D + 0.6), b * CFrame.new(0, H + 0.3, 0), kv, "Concrete")
		R:osa("Reunus", Vector3.new(W + 0.6, 1.2, 0.6), b * CFrame.new(0, H + 1.2, -D / 2), kv, "Concrete")
	else
		local kh = opt.kattokorkeus or D * 0.35
		R:osa("KattoE", Vector3.new(W + 1.6, kh, D / 2 + 0.8), b * CFrame.new(0, H + kh / 2, -D / 4 - 0.4), kv, "Slate", { muoto = "kiila" })
		R:osa("KattoT", Vector3.new(W + 1.6, kh, D / 2 + 0.8), b * CFrame.new(0, H + kh / 2, D / 4 + 0.4) * CFrame.Angles(0, math.pi, 0), kv, "Slate", { muoto = "kiila" })
		R:osa("Harja", Vector3.new(W + 1.8, 0.4, 0.8), b * CFrame.new(0, H + kh, 0), kv, "Slate")
	end
	return malli
end

-- katu pisteestä a pisteeseen b: asfaltti, keskiviivat, jalkakäytävät. L:katu(nimi, a, b, { leveys = 18, jalkakaytava = 7 })
function Rak:katu(nimi, a, b, opt)
	opt = opt or {}
	local g = self:ryhma(opt.ryhma or "Kadut")
	local malli = g:FindFirstChild(nimi)
	if malli then malli:ClearAllChildren() else malli = Instance.new("Model") malli.Name = nimi malli.Parent = g end
	local R = setmetatable({ malli = malli, oletusMateriaali = Enum.Material.SmoothPlastic }, Rak)
	local pa, pb = v3(a), v3(b)
	pb = Vector3.new(pb.X, pa.Y, pb.Z)
	local pit = (pb - pa).Magnitude
	local cf = CFrame.lookAt((pa + pb) / 2, pb)
	local lev, jk = opt.leveys or 18, opt.jalkakaytava or 7
	R:osa("Asfaltti", Vector3.new(lev, 0.2, pit), cf * CFrame.new(0, 0.1, 0), { 55, 55, 60 }, "Asphalt")
	local n = math.floor(pit / 8)
	for i = 0, n - 1 do
		R:osa("Viiva" .. i, Vector3.new(0.4, 0.05, 4), cf * CFrame.new(0, 0.22, -pit / 2 + 4 + i * 8), { 240, 240, 230 }, "SmoothPlastic", { tormays = false })
	end
	if jk > 0 then
		for _, puoli in ipairs({ -1, 1 }) do
			local x = puoli * (lev / 2 + jk / 2)
			R:osa("Jalkakaytava" .. (puoli < 0 and "V" or "O"), Vector3.new(jk, 0.6, pit), cf * CFrame.new(x, 0.3, 0), { 175, 175, 172 }, "Concrete")
			R:osa("Reunakivi" .. (puoli < 0 and "V" or "O"), Vector3.new(0.4, 0.7, pit), cf * CFrame.new(puoli * (lev / 2 + 0.2), 0.35, 0), { 140, 140, 138 }, "Concrete")
		end
	end
	return malli
end

-- portaat: L:portaat(nimi, paikka, { askelmat = 10, nousu = 1, syvyys = 1.6, leveys = 6, kaide = true, kierto })  nousee -Z-suuntaan
function Rak:portaat(nimi, paikka, opt)
	opt = opt or {}
	local g = self:ryhma(opt.ryhma or "Portaat")
	local malli = g:FindFirstChild(nimi)
	if malli then malli:ClearAllChildren() else malli = Instance.new("Model") malli.Name = nimi malli.Parent = g end
	local R = setmetatable({ malli = malli, oletusMateriaali = Enum.Material.SmoothPlastic }, Rak)
	local b = kanta(paikka, opt.kierto)
	local n, nousu, syv, lev = opt.askelmat or 10, opt.nousu or 1, opt.syvyys or 1.6, opt.leveys or 6
	for i = 1, n do
		local k = i * nousu
		R:osa("Askelma" .. i, Vector3.new(lev, k, syv), b * CFrame.new(0, k / 2, -(i - 0.5) * syv), opt.vari or { 170, 165, 160 }, opt.materiaali or "Concrete")
	end
	if opt.kaide ~= false then
		local pit = math.sqrt((n * syv) ^ 2 + (n * nousu) ^ 2)
		local kulma = math.atan2(n * nousu, n * syv)
		for _, x in ipairs({ -lev / 2 + 0.2, lev / 2 - 0.2 }) do
			R:osa("Kaide" .. (x < 0 and "V" or "O"), Vector3.new(0.25, 0.25, pit), b * CFrame.new(x, n * nousu / 2 + 3.2, -n * syv / 2) * CFrame.Angles(kulma, 0, 0), METALLI, "Metal")
		end
	end
	return malli
end

-- valmis teemahuone kalusteineen: L:valmisHuone(teema, nimi, keski, { koko = Vector3, kierto, ...huone-valinnat })
-- teemat: luokka makuuhuone olohuone keittio vessa toimisto kaytava ruokala kahvila kauppa sairaala kuntosali bussi hissi kirjasto backrooms.
-- ikkunanakyma = "kaupunki"|"kaupunki_yo"|"puut": maalattu näkymä kaikkiin ikkunoihin.
-- Palauttaa huoneen ryhmän. Kalusteet ryhmään "<nimi>_Kalusteet". opt.sisusta = true ajaa perään L:sisusta.
-- seinät rappauspinnalla (Plaster), märkätiloissa laatat (CeramicTiles); puuttuva materiaali korvautuu SmoothPlasticilla
local TEEMAT = {
	luokka = { koko = Vector3.new(32, 12, 36), seinavari = { 235, 225, 200 }, seinamateriaali = "Plaster", lattiamateriaali = "WoodPlanks", lattiavari = { 170, 125, 80 } },
	makuuhuone = { koko = Vector3.new(20, 10, 22), ovi = { seina = "etu", leveys = 4, korkeus = 7, siirto = 5 }, seinavari = { 190, 210, 230 }, seinamateriaali = "Plaster", lattiamateriaali = "WoodPlanks", lattiavari = { 160, 115, 75 } },
	olohuone = { koko = Vector3.new(26, 10, 24), seinavari = { 235, 220, 195 }, seinamateriaali = "Plaster", lattiamateriaali = "WoodPlanks", lattiavari = { 150, 105, 70 } },
	keittio = { koko = Vector3.new(22, 10, 20), seinavari = { 240, 240, 235 }, seinamateriaali = "Plaster", lattiamateriaali = "CeramicTiles", lattiavari = { 210, 210, 205 } },
	vessa = { koko = Vector3.new(14, 10, 16), ovi = { seina = "etu", leveys = 4, korkeus = 7, siirto = 3.5 }, seinavari = { 215, 235, 240 }, seinamateriaali = "CeramicTiles", lattiamateriaali = "CeramicTiles", lattiavari = { 235, 235, 235 } },
	toimisto = { koko = Vector3.new(26, 10, 24), seinavari = { 225, 228, 232 }, seinamateriaali = "Plaster", lattiamateriaali = "Carpet", lattiavari = { 90, 95, 110 } },
	-- v4.5: koulun käytävä, ruokala, kahvila, kauppa, sairaalahuone, kuntosali
	kaytava = { koko = Vector3.new(14, 11, 48), ovi = { seina = "etu", leveys = 6, korkeus = 8, siirto = 0 }, seinavari = { 222, 228, 218 }, seinamateriaali = "Plaster", lattiamateriaali = "CeramicTiles", lattiavari = { 200, 200, 192 } },
	ruokala = { koko = Vector3.new(34, 11, 30), ovi = { seina = "etu", leveys = 5, korkeus = 8, siirto = -8 }, seinavari = { 240, 225, 190 }, seinamateriaali = "Plaster", lattiamateriaali = "CeramicTiles", lattiavari = { 215, 212, 200 } },
	kahvila = { koko = Vector3.new(24, 10, 20), ovi = { seina = "etu", leveys = 4, korkeus = 7, siirto = -6 }, seinavari = { 200, 160, 120 }, seinamateriaali = "Brick", lattiamateriaali = "WoodPlanks", lattiavari = { 120, 85, 60 } },
	kauppa = { koko = Vector3.new(30, 11, 28), ovi = { seina = "etu", leveys = 6, korkeus = 8, siirto = -8 }, seinavari = { 238, 238, 238 }, seinamateriaali = "Plaster", lattiamateriaali = "CeramicTiles", lattiavari = { 225, 225, 222 } },
	sairaala = { koko = Vector3.new(22, 10, 20), ovi = { seina = "etu", leveys = 5, korkeus = 8, siirto = 6 }, seinavari = { 220, 236, 236 }, seinamateriaali = "Plaster", lattiamateriaali = "CeramicTiles", lattiavari = { 210, 216, 216 } },
	kuntosali = { koko = Vector3.new(30, 12, 26), seinavari = { 70, 75, 88 }, seinamateriaali = "Plaster", lattiamateriaali = "Rubber", lattiavari = { 42, 42, 46 } },
	-- v4.6 (omatValot = ei yleisiä kattovaloja, sisustus = false = L:sisusta ohitetaan)
	bussi = { koko = Vector3.new(10, 8, 38), ovi = { seina = "oikea", leveys = 3.2, korkeus = 6.5, siirto = -16 }, seinavari = { 228, 228, 222 },
		seinamateriaali = "SmoothPlastic", lattiamateriaali = "Rubber", lattiavari = { 70, 72, 78 }, omatValot = true, sisustus = false },
	hissi = { koko = Vector3.new(9, 10, 8), ovi = { seina = "etu", leveys = 4.2, korkeus = 7.5, siirto = -1 }, seinavari = { 188, 190, 196 },
		seinamateriaali = "Metal", lattiamateriaali = "DiamondPlate", lattiavari = { 95, 95, 100 }, omatValot = true, sisustus = false },
	kirjasto = { koko = Vector3.new(32, 12, 30), ovi = { seina = "etu", leveys = 5, korkeus = 8, siirto = -8 }, seinavari = { 225, 210, 185 },
		seinamateriaali = "Plaster", lattiamateriaali = "Carpet", lattiavari = { 120, 60, 55 } },
	backrooms = { koko = Vector3.new(44, 9, 44), ovi = { seina = "etu", leveys = 4, korkeus = 7, siirto = -15 }, seinavari = { 214, 196, 118 },
		seinamateriaali = "Fabric", lattiamateriaali = "Carpet", lattiavari = { 176, 158, 96 }, kattovari = { 222, 214, 180 }, omatValot = true, sisustus = false },
}
T.TEEMAT = TEEMAT
function Rak:valmisHuone(teema, nimi, keski, opt)
	opt = opt or {}
	local T0 = TEEMAT[teema]
	if not T0 then error("tuntematon teema: " .. tostring(teema)) end
	local koko = opt.koko or T0.koko
	local L, H, S = koko.X, koko.Y, koko.Z
	local hopt = { katto = opt.katto ~= false, seinavari = opt.seinavari or T0.seinavari, seinamateriaali = opt.seinamateriaali or T0.seinamateriaali,
		lattiamateriaali = opt.lattiamateriaali or T0.lattiamateriaali,
		lattiavari = opt.lattiavari or T0.lattiavari, kattovari = opt.kattovari or T0.kattovari, kierto = opt.kierto, ilmanSeinaa = opt.ilmanSeinaa,
		ovi = opt.ovi == nil and (T0.ovi or { seina = "vasen", leveys = 4, korkeus = 7, siirto = -S / 4 }) or opt.ovi }
	local huone = self:huone(nimi, keski, koko, hopt)
	local b = kanta(keski, opt.kierto)
	local ryhma = nimi .. "_Kalusteet"
	local function k(tyyppi, n, x, z, kierto, lisa)
		local o = { ryhma = ryhma, kierto = (opt.kierto or 0) + (kierto or 0) }
		for a, v in pairs(lisa or {}) do o[a] = v end
		return self:kaluste(tyyppi, n, (b * CFrame.new(x, 0, z)).Position, o)
	end
	-- seinäikkuna: seinän sisäpintaan (vasen = -X, oikea = +X, taka = +Z, etu = -Z)
	local function ikkuna(n, seina, siirto, lisa)
		if opt.ikkunanakyma and not (lisa and lisa.nakyma ~= nil) then
			lisa = table.clone(lisa or {})
			lisa.nakyma = opt.ikkunanakyma
			lisa.siemen = lisa.siemen or (#n * 13 + string.byte(n, -1))
		end
		if seina == "oikea" then return k("ikkuna", n, L / 2 - 0.05, siirto, 90, lisa)
		elseif seina == "vasen" then return k("ikkuna", n, -L / 2 + 0.05, siirto, -90, lisa)
		elseif seina == "taka" then return k("ikkuna", n, siirto, S / 2 - 0.05, 0, lisa)
		else return k("ikkuna", n, siirto, -S / 2 + 0.05, 180, lisa) end
	end
	-- nimetyt pisteet: <nimi>_Keski, _Ovi, teemakohtaiset (Paikka1.., Sohva, Sanky...)
	local function piste(n, x, z, kx, kz)
		local p = (b * CFrame.new(x, 0, z)).Position
		local kp = kx and (b * CFrame.new(kx, 0, kz)).Position or nil
		T.piste(nimi .. "_" .. n, p, kp, b.Position.Y)
	end
	piste("Keski", 0, 0, 0, -S / 2)
	local ovi = hopt.ovi
	if ovi then
		local os = ovi.siirto or 0
		if ovi.seina == "vasen" then piste("Ovi", -L / 2 + 2.5, os, 0, os)
		elseif ovi.seina == "oikea" then piste("Ovi", L / 2 - 2.5, os, 0, os)
		elseif ovi.seina == "taka" then piste("Ovi", os, S / 2 - 2.5, os, 0)
		else piste("Ovi", os, -S / 2 + 2.5, os, 0) end
	end
	if not T0.omatValot then
		for i, x in ipairs({ -L / 4, L / 4 }) do
			for j, z in ipairs({ -S / 4, S / 4 }) do k("kattovalo", "Kattovalo" .. i .. j, x, z, 0, { korkeus = H, kantama = math.max(L, S) * 0.7 }) end
		end
	end
	if teema == "luokka" then
		k("liitutaulu", "Liitutaulu", 0, -S / 2 + 0.2, 180, { leveys = math.min(16, L - 8) })
		piste("Taulu", 3, -S / 2 + 3, 3, 0)
		piste("Opettaja", -L / 4, -S / 2 + 3.4, -L / 4, 0)
		piste("Keski", 0, -S / 2 + 9, 0, S / 2) -- luokan edessä (keskellä on pulpetti)
		k("poyta", "OpettajanPoyta", -L / 4, -S / 2 + 6, 180)
		k("tuoli", "OpettajanTuoli", -L / 4, -S / 2 + 3.4, 180)
		local r = 0
		for _, z in ipairs({ -S / 2 + 12, -S / 2 + 18, -S / 2 + 24 }) do
			for _, x in ipairs({ -L / 4, 0, L / 4 }) do
				r += 1
				k("pulpetti", "Pulpetti" .. r, x, z)
				k("tuoli", "Tuoli" .. r, x, z + 2.3, 0, { vari = { 60, 110, 180 } })
				piste("Paikka" .. r, x, z + 2.3, x, -S / 2)
			end
		end
		for i, z in ipairs({ -S / 4, 0, S / 4 }) do ikkuna("Ikkuna" .. i, "oikea", z, { leveys = 6 }) end
		k("lokerikko", "Lokerot", 0, S / 2 - 1, 0, { maara = 6 })
		k("seinakello", "Kello", L / 4, -S / 2 + 0.2, 180, { korkeus = 9.5 })
		k("kasvi", "Kasvi", L / 2 - 2, -S / 2 + 2)
		k("roskis", "Roskis", -L / 2 + 2, -S / 2 + 2, 0, { skaala = 0.7 })
		k("taulu", "Juliste1", -L / 2 + 0.1, 0, -90, { vari = { 230, 180, 60 }, leveys = 3.5, korkeus = 4.5 })
		k("taulu", "Juliste2", -L / 2 + 0.1, S / 4, -90, { vari = { 90, 170, 220 }, leveys = 3.5, korkeus = 4.5 })
	elseif teema == "makuuhuone" then
		k("sanky", "Sanky", -L / 4 + 1, S / 2 - 4.5)
		piste("Sanky", -L / 4 + 1, S / 2 - 4.5, -L / 4 + 1, -S / 2)
		piste("Poyta", -L / 2 + 4.6, -S / 4, -L / 2, -S / 4)
		k("lipasto", "Yopoyta", -L / 4 + 4.4, S / 2 - 1.2, 0, { skaala = 0.6 })
		k("lamppu", "Lamppu", L / 2 - 1.5, S / 2 - 1.5, 0, { skaala = 0.8 })
		k("kaappi", "Vaatekaappi", L / 2 - 1.1, -S / 4, 90)
		k("matto", "Matto", 0, 0, 0, { leveys = 8, syvyys = 6, vari = { 90, 130, 170 } })
		k("poyta", "Kirjoituspoyta", -L / 2 + 2, -S / 4, -90, { skaala = 0.8 })
		k("toimistotuoli", "Tuoli", -L / 2 + 4.6, -S / 4, 90)
		k("tietokone", "Tietokone", -L / 2 + 1.8, -S / 4, -90, { korotus = 2.65 })
		ikkuna("Ikkuna", "taka", L / 4, { leveys = 5 })
		k("taulu", "Taulu", -L / 4 + 1, S / 2 - 0.1, 0, { alareuna = 5.5 })
		k("kasvi", "Kasvi", L / 2 - 1.5, -S / 2 + 1.5)
	elseif teema == "olohuone" then
		k("sohva", "Sohva", 0, S / 2 - 2.2)
		piste("Sohva", 0, S / 2 - 2.4, 0, -S / 2)
		piste("TV", 0, -S / 2 + 4, 0, 0)
		k("sohvapoyta", "Sohvapoyta", 0, S / 2 - 7)
		k("lipasto", "TVTaso", 0, -S / 2 + 1.1, 180, { vari = { 60, 50, 45 } })
		k("tv", "TV", 0, -S / 2 + 0.4, 180, { alareuna = 3.4 })
		k("matto", "Matto", 0, S / 2 - 7, 0, { leveys = 10, syvyys = 7 })
		k("hylly", "Kirjahylly", -L / 2 + 1, 0, -90)
		k("lamppu", "Lamppu", L / 2 - 1.5, S / 2 - 1.5)
		k("kasvi", "Kasvi", -L / 2 + 1.5, S / 2 - 1.5)
		ikkuna("Ikkuna1", "oikea", -S / 5, { leveys = 6 })
		ikkuna("Ikkuna2", "oikea", S / 5, { leveys = 6 })
		k("taulu", "Taulu", 0, S / 2 - 0.1, 0, { leveys = 5, korkeus = 3, alareuna = 5.5 })
	elseif teema == "keittio" then
		k("jaakaappi", "Jaakaappi", -L / 2 + 2, S / 2 - 1.4)
		k("keittiotaso", "Taso", -L / 2 + 8, S / 2 - 1.3, 0, { leveys = 8 })
		k("liesi", "Liesi", -L / 2 + 13.5, S / 2 - 1.4)
		piste("Liesi", -L / 2 + 13.5, S / 2 - 4, -L / 2 + 13.5, S / 2)
		piste("Jaakaappi", -L / 2 + 2, S / 2 - 4.5, -L / 2 + 2, S / 2)
		k("mikro", "Mikro", -L / 2 + 6, S / 2 - 1.2, 0, { korotus = 3.25 })
		k("pyoreapoyta", "Poyta", L / 6, -S / 8)
		for i, a in ipairs({ 0, 90, 180, 270 }) do
			local r = math.rad(a)
			k("tuoli", "Tuoli" .. i, L / 6 + math.sin(r) * 3.6, -S / 8 + math.cos(r) * 3.6, a)
			piste("Tuoli" .. i, L / 6 + math.sin(r) * 3.6, -S / 8 + math.cos(r) * 3.6, L / 6, -S / 8)
		end
		ikkuna("Ikkuna", "oikea", 0, { leveys = 6 })
		k("seinakello", "Kello", 0, -S / 2 + 0.2, 180)
		k("kasvi", "Kasvi", L / 2 - 1.5, S / 2 - 1.5)
	elseif teema == "vessa" then
		k("wc", "WC", -L / 4, S / 2 - 1.5)
		piste("WC", -L / 4, S / 2 - 3.5, -L / 4, -S / 2)
		piste("Peili", L / 2 - 3.2, 0, L / 2, 0)
		k("lavuaari", "Lavuaari", L / 2 - 1.3, 0, 90)
		k("suihku", "Suihku", -L / 2 + 2.2, -S / 2 + 2.2, 180)
		k("matto", "Matto", L / 6, 0, 0, { leveys = 3, syvyys = 2, vari = { 90, 150, 200 } })
		k("roskis", "Roskis", L / 4, S / 2 - 1.2, 0, { skaala = 0.4 })
	elseif teema == "toimisto" then
		local r = 0
		for _, x in ipairs({ -L / 4, L / 4 }) do
			for _, z in ipairs({ -S / 6, S / 4 }) do
				r += 1
				k("poyta", "Poyta" .. r, x, z)
				k("tietokone", "Tietokone" .. r, x, z - 0.4, 180, { korotus = 3.3 })
				k("toimistotuoli", "Tuoli" .. r, x, z + 2.8)
				piste("Tuoli" .. r, x, z + 2.8, x, z)
			end
		end
		k("hylly", "Hylly", -L / 2 + 1, 0, -90)
		k("kasvi", "Kasvi1", L / 2 - 1.5, -S / 2 + 1.5)
		k("kasvi", "Kasvi2", -L / 2 + 1.5, S / 2 - 1.5)
		k("seinakello", "Kello", 0, -S / 2 + 0.2, 180)
		ikkuna("Ikkuna1", "oikea", -S / 5, { leveys = 6 })
		ikkuna("Ikkuna2", "oikea", S / 5, { leveys = 6 })
	elseif teema == "kaytava" then
		-- kaapit molemmilla seinillä, luokkien ovet, ilmoitustaulu, palkintokaappi ja automaatti päädyssä
		for i, z in ipairs({ -S / 4, S / 4 }) do
			k("lokerikko", "KaapitV" .. i, -L / 2 + 0.95, z, -90, { maara = 5, vari = { 60, 110, 180 } })
			k("lokerikko", "KaapitO" .. i, L / 2 - 0.95, z, 90, { maara = 5, vari = { 190, 70, 60 } })
			piste("Kaappi" .. i, -L / 2 + 3.2, z, -L / 2, z)
		end
		k("ovi", "LuokanOviV", -L / 2 + 0.2, 0, -90)
		k("ovi", "LuokanOviO", L / 2 - 0.2, 0, 90)
		k("ilmoitustaulu", "Ilmoitustaulu", L / 2 - 0.1, -S / 2 + 4, 90, { leveys = 5 })
		k("taulu", "Juliste", -L / 2 + 0.1, S / 2 - 4, -90, { leveys = 3, korkeus = 4, vari = { 90, 170, 220 } })
		k("palkintokaappi", "Palkinnot", -L / 5, S / 2 - 1.1, 0)
		k("automaatti", "Automaatti", L / 3, S / 2 - 1.5, 0)
		k("roskis", "Roskis", L / 2 - 1.5, -S / 2 + 2, 0, { skaala = 0.6 })
		k("kattovalo", "KattovaloKeski", 0, 0, 0, { korkeus = H, kantama = 20 })
		piste("Alku", 0, -S / 2 + 3, 0, S / 2)
		piste("Loppu", 0, S / 2 - 4, 0, -S / 2)
	elseif teema == "ruokala" then
		-- ruokalinja taustaseinällä, kaksi pitkää pöytäriviä penkkeineen, tarjottimia
		k("ruokalinja", "Ruokalinja", 0, S / 2 - 4, 0, { leveys = 14 })
		piste("Jono", -4, S / 2 - 7.6, -4, S / 2)
		piste("Tiski", 0, S / 2 - 1.4, 0, 0)
		local r = 0
		for i, x in ipairs({ -L / 4, L / 4 }) do
			for j, z in ipairs({ -S / 5, S / 12 }) do
				k("poyta", "Poyta" .. i .. j .. "A", x - 3, z) k("poyta", "Poyta" .. i .. j .. "B", x + 3, z)
				for n, dx in ipairs({ -3, 3 }) do
					k("penkki", "Penkki" .. i .. j .. "E" .. n, x + dx, z + 3.1, 0)
					k("penkki", "Penkki" .. i .. j .. "T" .. n, x + dx, z - 3.1, 180)
				end
				for _, sivu in ipairs({ -1, 1 }) do
					r += 1
					piste("Paikka" .. r, x - 2.5, z + sivu * 3.1, x - 2.5, z)
				end
				k("tarjotin", "Tarjotin" .. i .. j, x - 2.5, z + 0.8, 0, { korotus = 3.3 })
			end
		end
		k("automaatti", "Automaatti", -L / 2 + 1.5, S / 2 - 2, -90)
		k("roskis", "Roskis", L / 2 - 1.5, S / 2 - 1.5, 0, { skaala = 0.7 })
		ikkuna("Ikkuna1", "oikea", -S / 5, { leveys = 7 })
		ikkuna("Ikkuna2", "oikea", S / 5, { leveys = 7 })
		k("ilmoitustaulu", "Ilmoitustaulu", 0, -S / 2 + 0.1, 180, { leveys = 6 })
	elseif teema == "kahvila" then
		-- tiski ja liitutaulumenu taustaseinällä, pyöreät pöydät tuoleineen, valaisimet ja kasvit
		k("tiski", "Tiski", 0, S / 2 - 3.6, 0, { leveys = 10, vari = { 90, 60, 45 } })
		k("liitutaulu", "Menu", 0, S / 2 - 0.2, 0, { leveys = 7, vari = { 30, 32, 34 } })
		piste("Tiski", 0, S / 2 - 6.2, 0, S / 2)
		piste("Barista", 0, S / 2 - 1.5, 0, 0) -- tiskin ja menutaulun välissä
		local r = 0
		for i, xz in ipairs({ { -L / 4, -S / 6 }, { L / 4, -S / 6 }, { -L / 4 + 1, S / 6 } }) do
			k("pyoreapoyta", "Poyta" .. i, xz[1], xz[2], 0, { skaala = 0.75 })
			for _, a in ipairs({ 90, 270 }) do
				r += 1
				local rr = math.rad(a)
				k("tuoli", "Tuoli" .. r, xz[1] + math.sin(rr) * 2.8, xz[2] + math.cos(rr) * 2.8, a)
				piste("Tuoli" .. r, xz[1] + math.sin(rr) * 2.8, xz[2] + math.cos(rr) * 2.8, xz[1], xz[2])
			end
		end
		k("lamppu", "Lamppu1", -L / 2 + 1.3, S / 2 - 1.3, 0, { skaala = 0.8 })
		k("kasvi", "Kasvi1", L / 2 - 1.5, -S / 2 + 1.5) k("kasvi", "Kasvi2", -L / 2 + 1.5, -S / 2 + 1.5)
		k("taulu", "Taulu1", -L / 2 + 0.1, 0, -90, { vari = { 220, 150, 80 } })
		k("taulu", "Taulu2", L / 2 - 0.1, 0, 90, { vari = { 90, 140, 90 } })
		ikkuna("Ikkuna", "etu", L / 5, { leveys = 7, alareuna = 2 })
	elseif teema == "kauppa" then
		-- hyllyrivit käytävineen, kassa ovella, kylmäkaapit taustaseinällä
		for i, x in ipairs({ -L / 5, L / 5 }) do
			k("kauppahylly", "Hylly" .. i .. "A", x, 0, 0, { leveys = 8, siemen = i })
			k("kauppahylly", "Hylly" .. i .. "B", x, 2.2, 180, { leveys = 8, siemen = i + 10 })
			piste("Hylly" .. i, x, -3.2, x, 0)
		end
		for i, x in ipairs({ -L / 3, -L / 6, 0, L / 6 }) do k("jaakaappi", "Kylmakaappi" .. i, x, S / 2 - 1.4, 0, { vari = { 225, 235, 245 } }) end
		k("tiski", "Kassa", L / 3, -S / 2 + 6, 90, { leveys = 6 })
		piste("Kassa", L / 3 - 3, -S / 2 + 6, L / 3, -S / 2 + 6)
		piste("Myyja", L / 3 + 2.3, -S / 2 + 6, L / 3, -S / 2 + 6)
		k("automaatti", "Automaatti", -L / 2 + 1.5, -S / 2 + 3, -90, { vari = { 40, 90, 190 } })
		k("kasvi", "Kasvi", L / 2 - 1.5, S / 2 - 1.5)
	elseif teema == "sairaala" then
		-- sairaalasänky tippatelineineen, verho, vierailijan tuoli, monitori
		k("sairaalasanky", "Sanky", -L / 6, S / 2 - 4.6)
		piste("Sanky", -L / 6, S / 2 - 4.6, -L / 6, -S / 2)
		k("tippateline", "Tippateline", -L / 6 - 3, S / 2 - 3)
		k("lipasto", "Yopoyta", -L / 6 + 3.3, S / 2 - 1.2, 0, { skaala = 0.6, vari = VALK })
		k("tietokone", "Monitori", -L / 6 - 3.2, S / 2 - 0.9, 0, { korotus = 4.5, vari = { 60, 220, 120 } })
		k("tuoli", "Tuoli", -L / 6 + 3.5, S / 2 - 6.5, 90)
		piste("Tuoli", -L / 6 + 3.5, S / 2 - 6.5, -L / 6, S / 2 - 6.5)
		k("verho", "Verho", L / 6, S / 6, 90, { leveys = 8, korkeus = 8, vari = { 150, 200, 210 } })
		ikkuna("Ikkuna", "oikea", S / 5, { leveys = 6 })
		k("kasvi", "Kasvi", L / 2 - 1.5, -S / 2 + 1.5)
		k("taulu", "Taulu", -L / 2 + 0.1, 0, -90, { vari = { 130, 190, 230 } })
	elseif teema == "kuntosali" then
		-- peiliseinä, käsipainot, penkkipunnerrukset, matot, automaatti
		self:osa("Peili", Vector3.new(L - 4, 7, 0.2), b * CFrame.new(0, 4.5, S / 2 - 0.15), { 190, 205, 215 }, "Glass", { ryhma = nimi, heijastus = 0.5 })
		k("puntit", "Puntit", 0, S / 2 - 2)
		piste("Peili", 0, S / 2 - 5, 0, S / 2)
		for i, x in ipairs({ -L / 4, L / 4 }) do
			k("penkkipunnerrus", "Penkki" .. i, x, -S / 6)
			piste("Penkki" .. i, x, -S / 6 - 1, x, -S / 6 + 2)
		end
		k("matto", "Matto1", -L / 4, S / 5, 0, { leveys = 6, syvyys = 4, vari = { 40, 90, 170 }, vari2 = { 30, 30, 35 } })
		k("matto", "Matto2", L / 4, S / 5, 0, { leveys = 6, syvyys = 4, vari = { 40, 90, 170 }, vari2 = { 30, 30, 35 } })
		k("automaatti", "Automaatti", -L / 2 + 1.5, -S / 2 + 3, -90, { vari = { 30, 160, 80 } })
		k("seinakello", "Kello", 0, -S / 2 + 0.2, 180, { korkeus = 9 })
		k("kasvi", "Kasvi", L / 2 - 1.5, -S / 2 + 1.5)
	elseif teema == "bussi" then
		-- koulubussi: kuljettaja vasemmalla edessä, penkkirivit käytävän molemmin puolin, ikkunat sivuilla, tuulilasi, ovi oikealla edessä
		k("ratti", "Kojelauta", -L / 2 + 1.9, -S / 2 + 1.9, 0, { leveys = 3.4 })
		k("bussipenkki", "Kuljettajanpenkki", -L / 2 + 1.9, -S / 2 + 4.3, 0, { leveys = 1.9, vari = { 45, 45, 50 } })
		piste("Kuljettaja", -L / 2 + 1.9, -S / 2 + 4.3, -L / 2 + 1.9, -S / 2)
		ikkuna("Tuulilasi", "etu", 0, { leveys = L - 1.6, korkeus = 3, alareuna = 3.2 })
		local rivi = 0
		local z = -S / 2 + 8
		while z < S / 2 - 2 do
			rivi += 1
			for puoli, x in ipairs({ -L / 2 + 2.1, L / 2 - 2.1 }) do
				k("bussipenkki", "Penkki" .. rivi .. (puoli == 1 and "V" or "O"), x, z, 0)
				local kx = x + (puoli == 1 and 0.8 or -0.8)
				piste("Paikka" .. (rivi * 2 - 2 + puoli), kx, z, kx, -S / 2)
				ikkuna("Ikkuna" .. rivi .. (puoli == 1 and "V" or "O"), puoli == 1 and "vasen" or "oikea", z - 0.3, { leveys = 2.6, korkeus = 2.3, alareuna = 3.7 })
			end
			z += 3.2
		end
		for i, zz in ipairs({ -S / 4, 0, S / 4 }) do k("loisteputki", "Valo" .. i, 0, zz, 90, { korkeus = H, kirkkaus = 0.8 }) end
		piste("Kaytava", 0, -S / 2 + 6.2, 0, S / 2)
		piste("Taka", 0, S / 2 - 2.5, 0, -S / 2)
	elseif teema == "hissi" then
		-- hissi: paneeli oven vieressä, liukuovet (osa-rivillä auki: liiku), peili ja kaiteet, loisteputket
		k("hissipaneeli", "Paneeli", L / 2 - 1.3, -S / 2 + 0.05, 180)
		local oviX = hopt.ovi and hopt.ovi.siirto or 0
		for i, dx in ipairs({ -1.05, 1.05 }) do
			self:osa(nimi .. (i == 1 and "_OviV" or "_OviO"), Vector3.new(2.1, 7.5, 0.2), b * CFrame.new(oviX + dx, 3.75, -S / 2 - 0.3),
				{ 175, 178, 184 }, "Metal", { ryhma = ryhma, tormays = false })
		end
		self:osa("Peili", Vector3.new(L - 2.4, 5, 0.1), b * CFrame.new(0, 5, S / 2 - 0.08), { 200, 210, 220 }, "Glass", { ryhma = ryhma, heijastus = 0.35, tormays = false })
		k("kaide", "KaideTaka", 0, S / 2 - 0.05, 0, { pituus = L - 1.5 })
		k("kaide", "KaideV", -L / 2 + 0.05, 0.5, -90, { pituus = S - 2.5 })
		k("kaide", "KaideO", L / 2 - 0.05, 0.5, 90, { pituus = S - 2.5 })
		for i, zz in ipairs({ -1.3, 1.3 }) do k("loisteputki", "Valo" .. i, 0, zz, 0, { korkeus = H, kirkkaus = 0.7, kantama = 12 }) end
		piste("Vasen", -L / 4, S / 6, -L / 4, -S / 2)
		piste("Oikea", L / 4, S / 6, L / 4, -S / 2)
		piste("Taka", 0, S / 2 - 1.8, 0, -S / 2)
	elseif teema == "kirjasto" then
		-- kirjasto: hyllyrivit takaosassa, lukupöydät tuoleineen, lainaustiski oven vastapäisellä puolella, ikkunat oikealla
		for i = 1, 6 do k("hylly", "SeinaHylly" .. i, -L / 2 + 2.8 + (i - 1) * 4.5, S / 2 - 1.2, 0, { siemen = i * 3 }) end
		for i, x in ipairs({ -9, -4.5, 0 }) do
			k("hylly", "HyllyE" .. i, x, 3, 0, { siemen = 20 + i })
			k("hylly", "HyllyT" .. i, x, 4.65, 180, { siemen = 30 + i })
		end
		piste("Hylly1", -4.5, 1, -4.5, 3)
		piste("Hylly2", -4.5, 9, -4.5, S / 2)
		local t = 0
		for i, x in ipairs({ -8, 0 }) do
			k("poyta", "Lukupoyta" .. i, x, -5, 0)
			k("matto", "Matto" .. i, x, -5, 0, { leveys = 7.5, syvyys = 8, vari = { 70, 90, 120 }, vari2 = { 200, 180, 120 } })
			for _, sivu in ipairs({ -1, 1 }) do
				t += 1
				k("tuoli", "Tuoli" .. t, x, -5 + sivu * 2.6, sivu == 1 and 0 or 180)
				piste("Tuoli" .. t, x, -5 + sivu * 2.6, x, -5)
			end
		end
		k("tiski", "Lainaustiski", L / 4, -S / 2 + 7, 180, { leveys = 8, vari = { 110, 75, 50 } })
		piste("Kirjastonhoitaja", L / 4, -S / 2 + 4.8, L / 4, 0)
		piste("Tiski", L / 4, -S / 2 + 9.4, L / 4, -S / 2)
		k("lamppu", "Lukulamppu", -12, -9, 0)
		k("kasvi", "Kasvi1", L / 2 - 1.5, S / 2 - 3)
		k("kasvi", "Kasvi2", -L / 2 + 1.5, -S / 2 + 1.5)
		k("seinakello", "Kello", 0, -S / 2 + 0.2, 180, { korkeus = 9.5 })
		ikkuna("Ikkuna1", "oikea", -S / 5, { leveys = 6 })
		ikkuna("Ikkuna2", "oikea", S / 5, { leveys = 6 })
	elseif teema == "backrooms" then
		-- liminaalitila: keltaiset tapetit, kostea matto, matala katto täynnä loisteputkia, väliseiniä ja pilareita (käytäviä ja kulmia)
		local SEINAT = { { -8, -10, 0.8, 24 }, { -2, 8, 24, 0.8 }, { 10, -7, 0.8, 14 }, { 18, -10, 8, 0.8 }, { -12, 17, 0.8, 10 },
			{ -15, -12, 1.6, 1.6 }, { 16, 12, 1.6, 1.6 }, { 2, -4, 1.6, 1.6 } }
		for i, w in ipairs(SEINAT) do
			self:osa("Valiseina" .. i, Vector3.new(w[3], H, w[4]), b * CFrame.new(w[1], H / 2, w[2]), T0.seinavari, "Fabric", { ryhma = ryhma })
		end
		for i, x in ipairs({ -16, -5.5, 5, 15.5 }) do
			for j, zz in ipairs({ -16, -5.5, 5, 15.5 }) do k("loisteputki", "Valo" .. i .. j, x, zz, 0, { korkeus = H, kirkkaus = 0.75 }) end
		end
		piste("Alku", -15, -18, -15, 0)
		piste("Kaytava1", 0, -16, 0, 0)
		piste("Kaytava2", 16, 2, 16, -S / 2)
		piste("Kulma", -19, 16, 0, 16)
	end
	if opt.sisusta and T0.sisustus ~= false then self:sisusta(nimi, type(opt.sisusta) == "table" and opt.sisusta or nil) end
	return huone
end

---------------------------------------------------------------- automaattinen sisustus: huone näyttää asutulta (tyhjä huone näyttää halvalta)
-- L:sisusta(huoneenNimi, { siemen = 1, tiheys = 1, listat = true, taulut = true, kasvit = true, poydat = true, pistorasiat = true, sotku = 0 })
-- sotku = 0..1: lattialle paperitolloja, tölkkejä, vaatteita ja reppuja (teinin huone, bileiden jälkeen); 0 = siisti
-- Jalkalistat seinien alareunaan, taulut ja julisteet vapaille seinäkohdille, kasvit vapaisiin nurkkiin, pikkuesineet pöydille
-- (kirjat, paperit, muki, kynä, omena) ja pistorasiat. Ei laita mitään ikkunan, oven tai kalusteen päälle. Sama siemen = sama tulos.
local SISUSTUSVARIT = { { 220, 90, 70 }, { 70, 130, 200 }, { 240, 190, 60 }, { 90, 170, 110 }, { 170, 100, 190 }, { 240, 140, 60 }, { 60, 60, 70 } }
function Rak:sisusta(nimi, opt)
	opt = opt or {}
	local huone = self.malli:FindFirstChild(nimi)
	local lattia = huone and huone:FindFirstChild("Lattia")
	if not lattia then error("sisusta: huonetta '" .. tostring(nimi) .. "' ei löydy (tee ensin L:huone tai L:valmisHuone)") end
	local ryhma = nimi .. "_Sisustus"
	local g = self:ryhma(ryhma)
	g:ClearAllChildren()
	local r = Random.new(opt.siemen or 1)
	local tiheys = opt.tiheys or 1
	local pk = lattia.Size.Y
	local L, S = lattia.Size.X - 2 * pk, lattia.Size.Z - 2 * pk
	local b = CFrame.new(lattia.Position.X, lattia.Position.Y + pk / 2, lattia.Position.Z) * lattia.CFrame.Rotation
	local H = 0
	for _, p in ipairs(huone:GetChildren()) do
		if p:IsA("BasePart") and p.Name:find("^Seina_") and not p.Name:find("_Yla$") then H = math.max(H, p.Size.Y) end
	end
	if H == 0 then H = 10 end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = ohitettavat({ huone }) -- omat osat mukana: ei päällekkäisiä julisteita tai pöytäesineitä
	local function vapaa(cf, koko)
		for _, p in ipairs(workspace:GetPartBoundsInBox(cf, koko, op)) do
			if p.Transparency < 0.95 then return false end
		end
		return true
	end
	-- seinä takana koko alalla (ei oviaukon kohdalle): säteet kohteen keskeltä ja kulmista seinää kohti
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { huone }
	local function seinaTakana(cf, lev, kor)
		for _, xy in ipairs({ { 0, 0 }, { -0.5, -0.5 }, { 0.5, -0.5 }, { -0.5, 0.5 }, { 0.5, 0.5 } }) do
			local alku = cf * CFrame.new(xy[1] * lev, xy[2] * kor, -0.2)
			local osuma = workspace:Raycast(alku.Position, -cf.LookVector * 0.7, rp)
			if not (osuma and osuma.Instance.Name:find("^Seina_")) then return false end
		end
		return true
	end
	local n = 0
	local function osa(nm, koko, cf, v, mat, lisa)
		n += 1
		local o = { ryhma = ryhma, tormays = false }
		for a, x in pairs(lisa or {}) do o[a] = x end
		return self:osa(nm .. n, koko, cf, v, mat, o)
	end
	-- seinät: kanta seinän sisäpinnan keskellä lattian tasolla, -Z osoittaa huoneeseen, X kulkee seinän suuntaisesti
	local SEINAT = {
		{ "etu", CFrame.new(0, 0, -S / 2) * CFrame.Angles(0, math.pi, 0), L },
		{ "taka", CFrame.new(0, 0, S / 2), L },
		{ "vasen", CFrame.new(-L / 2, 0, 0) * CFrame.Angles(0, math.rad(-90), 0), S },
		{ "oikea", CFrame.new(L / 2, 0, 0) * CFrame.Angles(0, math.rad(90), 0), S },
	}
	-- jalkalistat seinäpaloittain (ovien kohdalle ei tule listaa)
	if opt.listat ~= false then
		for _, p in ipairs(huone:GetChildren()) do
			if p:IsA("BasePart") and p.Name:find("^Seina_") and not p.Name:find("_Yla$") then
				local lp = b:PointToObjectSpace(p.Position)
				local vari0 = p.Color:Lerp(Color3.new(0, 0, 0), 0.35)
				if p.Name:find("^Seina_etu") or p.Name:find("^Seina_taka") then
					local z = lp.Z - math.sign(lp.Z) * (p.Size.Z / 2 + 0.06)
					osa("Jalkalista", Vector3.new(p.Size.X, 0.45, 0.12), b * CFrame.new(lp.X, 0.225, z), vari0, "Wood")
				else
					local x = lp.X - math.sign(lp.X) * (p.Size.X / 2 + 0.06)
					osa("Jalkalista", Vector3.new(0.12, 0.45, p.Size.Z), b * CFrame.new(x, 0.225, lp.Z), vari0, "Wood")
				end
			end
		end
	end
	for _, w in ipairs(SEINAT) do
		local on = huone:FindFirstChild("Seina_" .. w[1]) or huone:FindFirstChild("Seina_" .. w[1] .. "_A")
		local kanta = b * w[2]
		local pit = w[3]
		if on and opt.taulut ~= false and pit >= 6 then
			-- taulut ja julisteet vapaille kohdille
			local maara = math.clamp(math.floor(pit / 9 * tiheys + r:NextNumber()), 0, 3)
			for _ = 1, maara do
				for _ = 1, 5 do
					local juliste = r:NextNumber() < 0.45
					local lev = juliste and r:NextNumber(2, 2.8) or r:NextNumber(2.2, 3.6)
					local kor = juliste and r:NextNumber(3, 3.8) or r:NextNumber(1.8, 2.8)
					local a = r:NextNumber(-pit / 2 + lev / 2 + 1, pit / 2 - lev / 2 - 1)
					local y = math.min(H - kor / 2 - 1, r:NextNumber(4.6, 5.6))
					local kallistus = juliste and math.rad(r:NextNumber(-2, 2)) or 0
					local cf = kanta * CFrame.new(a, y, 0) * CFrame.Angles(0, 0, kallistus)
					if seinaTakana(cf, lev, kor) and vapaa(cf * CFrame.new(0, 0, -0.35), Vector3.new(lev + 0.5, kor + 0.5, 0.6)) then
						local v1 = SISUSTUSVARIT[r:NextInteger(1, #SISUSTUSVARIT)]
						local v2 = SISUSTUSVARIT[r:NextInteger(1, #SISUSTUSVARIT)]
						if juliste then
							osa("Juliste", Vector3.new(lev, kor, 0.05), cf * CFrame.new(0, 0, -0.03), v1, "SmoothPlastic")
							osa("JulisteKuvio", Vector3.new(lev * 0.8, kor * 0.35, 0.05), cf * CFrame.new(0, kor * 0.12, -0.06), v2, "SmoothPlastic")
							osa("JulisteTeksti", Vector3.new(lev * 0.6, kor * 0.08, 0.05), cf * CFrame.new(0, -kor * 0.3, -0.06), { 250, 250, 245 }, "SmoothPlastic")
						else
							osa("Kehys", Vector3.new(lev + 0.3, kor + 0.3, 0.12), cf * CFrame.new(0, 0, -0.06), r:NextNumber() < 0.5 and { 60, 40, 25 } or { 30, 30, 32 }, "Wood")
							osa("Kuva", Vector3.new(lev, kor, 0.05), cf * CFrame.new(0, 0, -0.1), v1, "SmoothPlastic")
							osa("KuvaVuori", Vector3.new(lev, kor * 0.4, 0.05), cf * CFrame.new(0, -kor * 0.3, -0.12), v2, "SmoothPlastic")
						end
						break
					end
				end
			end
		end
		if on and opt.pistorasiat ~= false and r:NextNumber() < 0.7 then
			for _ = 1, 4 do
				local cf = kanta * CFrame.new(r:NextNumber(-pit / 2 + 1.5, pit / 2 - 1.5), 1.1, 0)
				if seinaTakana(cf, 0.35, 0.55) and vapaa(cf * CFrame.new(0, 0, -0.2), Vector3.new(0.6, 0.8, 0.4)) then
					osa("Pistorasia", Vector3.new(0.35, 0.55, 0.06), cf * CFrame.new(0, 0, -0.03), { 245, 245, 240 }, "SmoothPlastic")
					break
				end
			end
		end
	end
	-- kasvit vapaisiin nurkkiin
	if opt.kasvit ~= false then
		for i, xz in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			local paikka = b * CFrame.new(xz[1] * (L / 2 - 1.4), 0, xz[2] * (S / 2 - 1.4))
			if r:NextNumber() < 0.6 * tiheys and vapaa(paikka * CFrame.new(0, 2.2, 0), Vector3.new(2.4, 4, 2.4)) then
				self:kaluste("kasvi", "Kasvi" .. i, paikka.Position, { ryhma = ryhma, kierto = r:NextInteger(0, 359), skaala = r:NextNumber(0.85, 1.15),
					vari = ({ { 60, 140, 60 }, { 80, 160, 70 }, { 50, 120, 70 } })[r:NextInteger(1, 3)] })
			end
		end
	end
	-- pikkuesineet pöytien kansille (vain tämän huoneen alueelta)
	if opt.poydat ~= false then
		local k = 0
		for _, p in ipairs(self.malli:GetDescendants()) do
			if p:IsA("BasePart") and p.Name == "Kansi" and not p:IsDescendantOf(g) then
				local lp = b:PointToObjectSpace(p.Position)
				if math.abs(lp.X) < L / 2 and math.abs(lp.Z) < S / 2 and lp.Y > 0 and lp.Y < H and r:NextNumber() < 0.75 * tiheys then
					local R, U, Lv = p.CFrame.RightVector, p.CFrame.UpVector, p.CFrame.LookVector
					local sx, sy, sz = p.Size.X / 2, p.Size.Y / 2, p.Size.Z / 2
					local hx = math.abs(R.X) * sx + math.abs(U.X) * sy + math.abs(Lv.X) * sz
					local hy = math.abs(R.Y) * sx + math.abs(U.Y) * sy + math.abs(Lv.Y) * sz
					local hz = math.abs(R.Z) * sx + math.abs(U.Z) * sy + math.abs(Lv.Z) * sz
					local yla = p.Position.Y + hy
					for _ = 1, r:NextInteger(1, 3) do
						local x = p.Position.X + r:NextNumber(-hx, hx) * 0.55
						local z = p.Position.Z + r:NextNumber(-hz, hz) * 0.55
						local pohja = CFrame.new(x, yla, z) * CFrame.Angles(0, math.rad(r:NextNumber(0, 360)), 0)
						if vapaa(pohja * CFrame.new(0, 0.33, 0), Vector3.new(0.9, 0.64, 0.9)) then
							k += 1
							local tyyppi = r:NextInteger(1, 5)
							if tyyppi == 1 then
								for j = 1, r:NextInteger(2, 3) do
									osa("Kirja", Vector3.new(1, 0.18, 0.75), pohja * CFrame.new(0, 0.09 + (j - 1) * 0.18, 0) * CFrame.Angles(0, math.rad(r:NextNumber(-15, 15)), 0),
										SISUSTUSVARIT[r:NextInteger(1, #SISUSTUSVARIT)], "SmoothPlastic")
								end
							elseif tyyppi == 2 then
								osa("Paperi", Vector3.new(0.85, 0.02, 1.1), pohja * CFrame.new(0, 0.01, 0), { 250, 250, 245 }, "SmoothPlastic")
							elseif tyyppi == 3 then
								osa("Muki", Vector3.new(0.45, 0.35, 0.35), pohja * CFrame.new(0, 0.225, 0) * CFrame.Angles(0, 0, math.rad(90)),
									SISUSTUSVARIT[r:NextInteger(1, #SISUSTUSVARIT)], "SmoothPlastic", { muoto = "sylinteri" })
							elseif tyyppi == 4 then
								osa("Kyna", Vector3.new(0.07, 0.07, 0.7), pohja * CFrame.new(0, 0.035, 0), { 250, 200, 40 }, "SmoothPlastic")
							else
								osa("Omena", Vector3.new(0.38, 0.38, 0.38), pohja * CFrame.new(0, 0.19, 0), { 200, 30, 35 }, "SmoothPlastic", { muoto = "pallo" })
							end
						end
					end
				end
			end
		end
	end
	-- sotku lattialle vapaisiin kohtiin (ei kalusteiden alle eikä päälle)
	local sotku = math.clamp(tonumber(opt.sotku) or 0, 0, 1)
	if sotku > 0 then
		local maara = math.floor(L * S / 45 * sotku + 0.5)
		local varit = { { 200, 60, 60 }, { 60, 110, 190 }, { 240, 200, 70 }, { 80, 160, 90 }, { 40, 40, 45 }, { 230, 230, 230 } }
		for _ = 1, maara do
			for _ = 1, 6 do
				local x, z = r:NextNumber(-L / 2 + 1.5, L / 2 - 1.5), r:NextNumber(-S / 2 + 1.5, S / 2 - 1.5)
				local pohja = b * CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(r:NextNumber(0, 360)), 0)
				local tyyppi = r:NextInteger(1, 5)
				local koko = ({ Vector3.new(1.1, 0.6, 1.1), Vector3.new(0.9, 0.6, 0.9), Vector3.new(1.8, 0.6, 1.4), Vector3.new(1.3, 0.6, 0.9), Vector3.new(1.9, 2.2, 1.2) })[tyyppi]
				if vapaa(pohja * CFrame.new(0, koko.Y / 2 + 0.02, 0), koko) then
					local v = varit[r:NextInteger(1, #varit)]
					if tyyppi == 1 then
						osa("Roska", Vector3.new(0.4, 0.4, 0.4), pohja * CFrame.new(0, 0.2, 0), { 245, 245, 240 }, "SmoothPlastic", { muoto = "pallo" })
					elseif tyyppi == 2 then
						osa("Roska", Vector3.new(0.3, 0.5, 0.5), pohja * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), v, "Metal", { muoto = "sylinteri" })
					elseif tyyppi == 3 then
						osa("Roska", Vector3.new(1.5, 0.08, 1.1), pohja * CFrame.new(0, 0.04, 0), v, "Fabric")
					elseif tyyppi == 4 then
						osa("Roska", Vector3.new(0.9, 0.06, 0.35), pohja * CFrame.new(0, 0.03, 0), v, "Fabric")
					else
						osa("Roska", Vector3.new(1.6, 1.9, 0.9), pohja * CFrame.new(0, 0.95, 0), v, "Fabric")
						osa("RoskaTasku", Vector3.new(1.1, 0.8, 0.2), pohja * CFrame.new(0, 0.7, -0.5), v, "Fabric")
					end
					break
				end
			end
		end
	end
	return ("sisusta %s: %d osaa"):format(nimi, n)
end

-- valmis ulkoalue: L:valmisAlue("puisto"|"koulunpiha"|"katu"|"metsa", nimi, keski, { kierto, pilvet = 0.55 | false, siemen }) + nimetyt pisteet <nimi>_*
function Rak:valmisAlue(teema, nimi, keski, opt)
	opt = opt or {}
	local b = kanta(keski, opt.kierto)
	local ryhma = nimi .. "_Alue"
	local kk = opt.kierto or 0
	local function paikka(x, z) return (b * CFrame.new(x, 0, z)).Position end
	local function k(tyyppi, n, x, z, kierto, lisa)
		local o = { ryhma = ryhma, kierto = kk + (kierto or 0) }
		for a, v in pairs(lisa or {}) do o[a] = v end
		return self:kaluste(tyyppi, n, paikka(x, z), o)
	end
	local function piste(n, x, z, kx, kz) T.piste(nimi .. "_" .. n, paikka(x, z), kx and paikka(kx, kz) or nil, b.Position.Y) end
	local function maa(n, koko, x, z, vari, mat)
		return self:osa(n, Vector3.new(koko.X, 1, koko.Y), b * CFrame.new(x, -0.45, z), vari, mat, { ryhma = ryhma })
	end
	if teema == "puisto" then
		maa("Nurmi", Vector2.new(70, 70), 0, 0, { 90, 150, 70 }, "Grass")
		self:osa("PolkuX", Vector3.new(70, 0.2, 7), b * CFrame.new(0, 0.1, 0), { 190, 180, 160 }, "Pavement", { ryhma = ryhma })
		self:osa("PolkuZ", Vector3.new(7, 0.2, 70), b * CFrame.new(0, 0.11, 0), { 190, 180, 160 }, "Pavement", { ryhma = ryhma })
		self:osa("Allas", Vector3.new(2, 12, 12), b * CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.rad(90)), { 170, 170, 175 }, "Concrete", { ryhma = ryhma, muoto = "sylinteri" })
		self:osa("Vesi", Vector3.new(0.3, 10.6, 10.6), b * CFrame.new(0, 1.9, 0) * CFrame.Angles(0, 0, math.rad(90)), { 90, 170, 220 }, "Glass", { ryhma = ryhma, muoto = "sylinteri", lapinakyvyys = 0.3 })
		self:osa("Pylvas", Vector3.new(4, 1.2, 1.2), b * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, math.rad(90)), { 170, 170, 175 }, "Concrete", { ryhma = ryhma, muoto = "sylinteri" })
		local r = 0
		for _, xz in ipairs({ { -22, -22 }, { 22, -22 }, { -22, 22 }, { 22, 22 }, { -30, 5 }, { 30, -8 } }) do
			r += 1
			k("puu", "Puu" .. r, xz[1], xz[2], r * 40, { korkeus = 11 + (r % 3) * 2 })
		end
		-- penkit polun varrella kasvot suihkulähteeseen päin
		for i, v in ipairs({ { -12, -6, 180 }, { 12, -6, 180 }, { -12, 6, 0 }, { 12, 6, 0 } }) do
			k("penkki", "Penkki" .. i, v[1], v[2], v[3])
			piste("Penkki" .. i, v[1], v[2], v[1], 0)
		end
		for i, v in ipairs({ { -5, -12 }, { 5, 12 }, { -5, 25 }, { 5, -25 } }) do k("katulamppu", "Lamppu" .. i, v[1], v[2], i * 90) end
		k("kukkapenkki", "Kukat1", -12, -12) k("kukkapenkki", "Kukat2", 12, 12)
		k("roskis", "Roskis1", -6, -9, 0, { skaala = 0.6 }) k("roskis", "Roskis2", 6, 9, 0, { skaala = 0.6 })
		for i, v in ipairs({ { -28, -12 }, { 28, 14 }, { -14, 28 }, { 16, -30 } }) do k("pensas", "Pensas" .. i, v[1], v[2]) end
		piste("Keski", 0, -9, 0, 0)
		piste("Alku", 0, -32, 0, 0)
	elseif teema == "koulunpiha" then
		maa("Asfaltti", Vector2.new(80, 70), 0, 0, { 70, 70, 75 }, "Asphalt")
		self:talo("Koulu", paikka(0, 22), { leveys = 56, syvyys = 18, kerrokset = 2, katto = "tasa", vari = { 225, 190, 120 }, kierto = kk, ryhma = ryhma })
		k("koripallokori", "Kori1", -25, -20, 0) k("koripallokori", "Kori2", 25, -20, 0)
		for i, x in ipairs({ -12, 12 }) do k("penkki", "Penkki" .. i, x, 8, 0) end
		k("aita", "AitaV", -40, -5, 90, { pituus = 60 }) k("aita", "AitaO", 40, -5, 90, { pituus = 60 })
		k("aita", "AitaE1", -26, -35, 0, { pituus = 28 }) k("aita", "AitaE2", 26, -35, 0, { pituus = 28 })
		for i, x in ipairs({ -34, 34 }) do k("puu", "Puu" .. i, x, 10, i * 70) end
		k("roskis", "Roskis", 0, 9, 0, { skaala = 0.6 })
		piste("Ovi", 0, 10, 0, 22)
		piste("Keski", 0, -5, 0, 22)
		piste("Portti", 0, -33, 0, 0)
		piste("Kori", -25, -12, -25, -20)
	elseif teema == "katu" then
		self:katu(nimi .. "_Katu", paikka(-70, 0), paikka(70, 0), { ryhma = ryhma })
		local varit = { { 225, 205, 175 }, { 190, 210, 230 }, { 230, 190, 170 }, { 200, 220, 190 }, { 235, 225, 200 }, { 210, 190, 220 } }
		for i, x in ipairs({ -45, 0, 45 }) do
			self:talo("TaloT" .. i, paikka(x, 32), { leveys = 30, syvyys = 20, kerrokset = 2 + i % 2, vari = varit[i], kierto = kk, ryhma = ryhma, valot = opt.valot })
			self:talo("TaloE" .. i, paikka(x, -32), { leveys = 30, syvyys = 20, kerrokset = 1 + i % 3, vari = varit[i + 3], kierto = kk + 180, ryhma = ryhma, valot = opt.valot, katto = (i % 2 == 0) and "tasa" or "harja" })
		end
		for i, x in ipairs({ -50, -20, 10, 40 }) do
			k("katulamppu", "LamppuT" .. i, x, 13, 0) k("katulamppu", "LamppuE" .. i, x + 15, -13, 180)
		end
		k("bussipysakki", "Pysakki", 20, 14, 0)
		k("liikennevalo", "Valo", -12.5, 12.5, 90, { vaihe = opt.vaihe or "punainen" })
		k("paloposti", "Paloposti", -30, -12, 0) k("postilaatikko", "Posti", 30, -12.5, 0)
		k("auto", "Auto1", -35, -4.5, 90) k("auto", "Auto2", 38, 4.5, -90, { vari = { 40, 90, 200 } })
		piste("Alku", -60, 14, 60, 14)
		piste("Loppu", 60, 14, -60, 14)
		piste("Pysakki", 20, 13.5, 20, 0)
		piste("Keski", 0, 14, 0, 0)
	elseif teema == "metsa" then
		-- metsäaukio (99 Nights -tyyli): nuotio keskellä, tukit istumiseen, teltta, kannot, tiheä metsä ympärillä, polku kameran suunnasta
		maa("Metsapohja", Vector2.new(100, 100), 0, 0, { 62, 105, 55 }, "Grass")
		self:osa("Aukio", Vector3.new(0.3, 22, 22), b * CFrame.new(0, -0.07, 0) * CFrame.Angles(0, 0, math.rad(90)), { 110, 95, 70 }, "Ground",
			{ ryhma = ryhma, muoto = "sylinteri" })
		self:osa("Polku", Vector3.new(4, 0.3, 39), b * CFrame.new(0, -0.08, -30.5), { 115, 98, 72 }, "Ground", { ryhma = ryhma })
		k("nuotio", "Nuotio", 0, 0)
		piste("Nuotio", 0, 0)
		for i, a in ipairs({ 45, 135, 225, 315 }) do
			local x, z = math.cos(math.rad(a)) * 4.8, math.sin(math.rad(a)) * 4.8
			k("tukki", "Tukki" .. i, x, z, 90 - a)
			piste("Paikka" .. i, x, z, 0, 0)
		end
		local teltta = Vector3.new(10, 0, 7)
		local ta = math.deg(math.atan2(teltta.Z, teltta.X))
		k("teltta", "Teltta", teltta.X, teltta.Z, 90 - ta)
		local tk = teltta.Unit * (teltta.Magnitude - 4.6)
		piste("Teltta", tk.X, tk.Z, 0, 0)
		piste("Keski", 0, -7, 0, 0)
		piste("Polku", 0, -14, 0, 0)
		piste("Metsa", -20, 14, 0, 0)
		local r = Random.new(opt.siemen or 4)
		local puut = {}
		local function vapaa(x, z, raja)
			if math.abs(x) < 5 and z < -9 then return false end -- polku
			if (Vector3.new(x, 0, z) - teltta).Magnitude < 7 or (Vector3.new(x, 0, z) - Vector3.new(-20, 0, 14)).Magnitude < 4 then return false end
			for _, p in ipairs(puut) do
				if (p - Vector3.new(x, 0, z)).Magnitude < raja then return false end
			end
			return true
		end
		for i = 1, 90 do
			if #puut >= 38 then break end
			local a, rr = r:NextNumber(0, math.pi * 2), r:NextNumber(14, 47)
			local x, z = math.cos(a) * rr, math.sin(a) * rr
			if vapaa(x, z, 6) then
				table.insert(puut, Vector3.new(x, 0, z))
				k("puu", "Puu" .. #puut, x, z, r:NextInteger(0, 359), { korkeus = r:NextNumber(12, 19),
					vari = ({ { 50, 110, 55 }, { 60, 125, 60 }, { 45, 95, 50 } })[r:NextInteger(1, 3)] })
			end
		end
		for i = 1, 3 do
			local a = math.rad(200 + i * 40)
			k("kanto", "Kanto" .. i, math.cos(a) * 8.5, math.sin(a) * 8.5, i * 50)
		end
		local muut = 0
		for i = 1, 40 do
			if muut >= 12 then break end
			local a, rr = r:NextNumber(0, math.pi * 2), r:NextNumber(11, 40)
			local x, z = math.cos(a) * rr, math.sin(a) * rr
			if vapaa(x, z, 4) then
				muut += 1
				table.insert(puut, Vector3.new(x, 0, z))
				if muut % 3 == 0 then k("kivi", "Kivi" .. muut, x, z, r:NextInteger(0, 359), { koko = r:NextNumber(1.5, 3) })
				else k("pensas", "Pensas" .. muut, x, z, r:NextInteger(0, 359)) end
			end
		end
	else
		error("tuntematon alue: " .. tostring(teema) .. " (puisto, koulunpiha, katu, metsa)")
	end
	-- pilvet taivaalle (Terrain.Clouds), ulkokuvat näyttävät eläviltä
	if opt.pilvet ~= false then
		local maasto = workspace:FindFirstChildOfClass("Terrain")
		if maasto then
			local c = maasto:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
			pcall(function()
				c.Cover = type(opt.pilvet) == "number" and opt.pilvet or 0.55
				c.Density = 0.7
				c.Color = Color3.new(1, 1, 1)
			end)
			c.Parent = maasto
		end
	end
	return self:ryhma(ryhma)
end

-- valaistus Edit-tilassa pysyvästi (Future-valaistus + tunnelma Kirjasto.VALAISTUKSET), näkyy myös rakentaessa
function T.valaistus(nimi)
	pcall(function() game:GetService("Lighting").Technology = Enum.Technology.Future end)
	local E = T.elokuva()
	E.C.Efektit.asetaValaistus(nimi, 0, true)
	return "valaistus '" .. tostring(nimi) .. "' asetettu"
end

---------------------------------------------------------------- mallit ja siivous
function T.siivoa(malli)
	local n = 0
	for _, x in ipairs(malli:GetDescendants()) do
		if x:IsA("LuaSourceContainer") then
			x:Destroy()
			n += 1
		end
	end
	for _, x in ipairs(malli:GetDescendants()) do
		if x:IsA("BasePart") then x.Anchored = true end
	end
	return n
end

-- lataa mallin Creator Storesta (ilmainen), siivoaa skriptit ja sijoittaa (Edit-tila)
function T.lataaMalli(id, nimi, cf, parent)
	local ok, pkg = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
	if not ok then error("mallin " .. tostring(id) .. " lataus epäonnistui: " .. tostring(pkg)) end
	local m = pkg:GetChildren()[1]
	if not m then error("mallissa ei ollut sisältöä") end
	if not m:IsA("Model") then
		local kaare = Instance.new("Model")
		for _, x in ipairs(pkg:GetChildren()) do x.Parent = kaare end
		m = kaare
	end
	m.Name = nimi or m.Name
	local poistettu = T.siivoa(m)
	if cf then m:PivotTo(typeof(cf) == "Vector3" and CFrame.new(cf) or cf) end
	m.Parent = parent or kansio("Lavaste")
	pkg:Destroy()
	return m, poistettu
end

---------------------------------------------------------------- yhteenveto
local function fmt(v) return ("(%.1f, %.1f, %.1f)"):format(v.X, v.Y, v.Z) end

function T.yhteenveto()
	local out = {}
	for _, n in ipairs({ "Hahmot", "Pisteet", "Kamerat" }) do
		local f = workspace:FindFirstChild(n)
		local rivit = {}
		for _, o in ipairs(f and f:GetChildren() or {}) do
			local cf = o:IsA("Model") and (o:FindFirstChild("HumanoidRootPart") and o.HumanoidRootPart.CFrame or o:GetPivot()) or (o:IsA("BasePart") and o.CFrame)
			if cf then
				local lv = cf.LookVector
				table.insert(rivit, ("  %s %s katse %s"):format(o.Name, fmt(cf.Position), fmt(lv)))
			end
		end
		table.insert(out, n .. " (" .. #rivit .. "):")
		for _, r in ipairs(rivit) do table.insert(out, r) end
	end
	for _, n in ipairs({ "Lavaste", "Anomaliat", "Rekvisiitta" }) do
		local f = workspace:FindFirstChild(n)
		if f then
			local nimet = {}
			for _, c in ipairs(f:GetChildren()) do table.insert(nimet, c.Name) end
			table.insert(out, n .. ": " .. table.concat(nimet, ", "))
		end
	end
	return table.concat(out, "\n")
end

---------------------------------------------------------------- kohtaukset
function T.tuoMerkit(teksti) return T.elokuva().C.Ajoitus.tuoMerkit(teksti) end
function T.runko(merkit, opt, valinnat)
	if type(merkit)=="string" then
		local nimi, ajat = merkit, opt
		local lahde = T.runko(ajat,valinnat)
		T.kohtaus(nimi,lahde)
		return lahde
	end
	local C = T.elokuva().C
	return C.Ajoitus.runko(merkit, opt, C.K.AJOITUSSANAT)
end

function T.kohtaus(nimi, lahde)
	local f = kansio("Kohtaukset", RS)
	local ms = f:FindFirstChild(nimi)
	if not ms then
		ms = Instance.new("ModuleScript")
		ms.Name = nimi
		ms.Parent = f
	end
	ms.Source = lahde
	return ms
end

-- Väliaikaisen moduulin require tarkistaa syntaksin JA suorittaa kohtausmoduulin.
-- Käytä vain omia datakohtauksia (sama vaatimus kuin T.tarkista:ssa).
local function kohtausModuuli(nimi)
	local m=typeof(nimi)=="Instance" and nimi or RS.Kohtaukset:FindFirstChild(nimi)
	assert(m and m:IsA("ModuleScript"),"Kohtausmoduuli puuttuu: "..tostring(nimi))
	return m
end
local function lataaKopio(ms, lahde)
	local k=ms:Clone()
	local ok,tulos=pcall(function()
		if lahde then k.Source=lahde end
		k.Parent=ms.Parent
		return require(k)
	end)
	k:Destroy()
	assert(ok,"Kohtaus ei lataudu; alkuperäinen säilyi: "..tostring(tulos))
	assert(type(tulos)=="table" and type(tulos.tapahtumat)=="table","Kohtaus tarvitsee tapahtumat-taulukon")
	return tulos
end
local function tallennaMuutos(ms, lahde, maara)
	if maara==0 then return "0 muutosta; lähde säilyi",0 end
	lataaKopio(ms,lahde)
	ms.Source=lahde
	local viesti=("%s: %d muutosta, lataustesti OK"):format(ms.Name,maara)
	print(viesti)
	return viesti,maara
end
function T.korvaa(nimi,vanha,uusi)
	local ms=kohtausModuuli(nimi)
	local s,n=require(RS.Elokuva.KohtausMuokkaus).korvaa(ms.Source,vanha,uusi)
	return tallennaMuutos(ms,s,n)
end
function T.poistaRivit(nimi,ehto)
	assert(type(ehto)=="function","poistaRivit: ehto(rivi,numero) palauttaa true")
	local ms=kohtausModuuli(nimi)
	local M=require(RS.Elokuva.KohtausMuokkaus)
	local data=lataaKopio(ms)
	assert(#M.rivit(ms.Source)==#data.tapahtumat,"Muokkaus vaatii suorat tapahtumarivit")
	local valitut,n={},0
	for i,ev in ipairs(data.tapahtumat) do if ehto(ev,i) then valitut[i]=true n+=1 end end
	return tallennaMuutos(ms,M.poista(ms.Source,valitut),n)
end
function T.lisaaRivit(nimi,ennen,rivit)
	local ms=kohtausModuuli(nimi)
	local M=require(RS.Elokuva.KohtausMuokkaus)
	local out={}
	for _,ev in ipairs(rivit) do
		assert(type(ev)=="table" and ev.t~=nil,"lisaaRivit: anna lista tapahtumista, joilla on t")
		table.insert(out,M.arvo(ev)..",\n\t\t")
	end
	return tallennaMuutos(ms,M.lisaa(ms.Source,ennen,table.concat(out)),#out)
end

function T.pisteet()
	local out,huomiot={},{}
	local f=workspace:FindFirstChild("Pisteet")
	for _,p in ipairs(f and f:GetDescendants() or {}) do
		if not p:IsA("BasePart") then continue end
		local pohja=T.pistelattia(p.Position)
		local ero=p.Position.Y-p.Size.Y/2-pohja
		local r=("%s: Y=%.3f lattia=%.3f ero=%.3f"):format(p.Name,p.Position.Y,pohja,ero)
		table.insert(out,r)
		if math.abs(ero)>0.5 and not p:GetAttribute("ElokuvaIlmassa") then table.insert(huomiot,"VAROITUS: piste "..r) end
	end
	table.sort(out)
	return table.concat(out,"\n"),huomiot
end
function T.nimet(nimi)
	local data=type(nimi)=="table" and nimi or lataaKopio(kohtausModuuli(nimi))
	local C=T.elokuva().C
	local out,nahty={},{}
	for _,x in ipairs(C.kaikkiRivit(data)) do
		for _,key in ipairs({"osa","kyltti","katse"}) do
			local n=x.ev[key]
			if type(n)~="string" or nahty[n] then continue end
			nahty[n]=true
			local osumat=C.nimiosumat(n)
			if #osumat>1 then
				local polut={} for _,o in ipairs(osumat) do table.insert(polut,o:GetFullName()) end
				table.sort(polut)
				table.insert(out,"VAROITUS: "..n..": "..table.concat(polut,", "))
			end
		end
	end
	return #out>0 and table.concat(out,"\n") or "Nimet: ei epäselviä viitteitä",out
end

local function testiKonteksti(nimi)
	local run=game:GetService("RunService")
	assert(run:IsRunning() and run:IsClient(),"Testiajo ajetaan Playn clientissä (LocalScript/Client Command Bar)")
	local E=require(RS.Elokuva) -- Sama moottori kuin Ohjaajassa, ei T.elokuva-kloonia.
	local data=type(nimi)=="table" and nimi or lataaKopio(kohtausModuuli(nimi))
	local kopio=table.clone(data)
	kopio.asetukset=table.clone(data.asetukset or {})
	kopio.asetukset.kuvasarja=false
	assert(workspace:GetAttribute("ElokuvaKuvasarja")~=true,"Poista kuvasarjatila ennen testiajoa")
	return E,kopio
end
local function odotaTestia(E,id,t)
	local C,raja=E.C,os.clock()+60
	local kierrokset=0
	while not C.kaynnissa or C.esikelaus or C.aika()<t do
		kierrokset+=1
		assert(kierrokset<=3000,"Testiajon esikelaus ylitti 3000 päivitystä")
		assert(not C.esikelausVirhe,C.esikelausVirhe)
		assert(C.ajoId==id,"Testiajo keskeytettiin uudella ajolla")
		assert(os.clock()<raja,"Testiajon 60 s odotusraja: poista muut pysäytykset")
		C.odota(0.02,true)
	end
	C.odota(0.05,true)
	assert(C.ajoId==id,"Testiajo keskeytettiin")
end
local function testikuva(E)
	local C,out=E.C,{}
	local function xyz(p) return ("(%.3f, %.3f, %.3f)"):format(p.X,p.Y,p.Z) end
	table.insert(out,("t=%.3f kamera=%s FOV=%.1f"):format(C.aika(),xyz(C.cam.CFrame.Position),C.cam.FieldOfView))
	local ohita=ohitettavat() table.insert(ohita,C.cam)
	local f=workspace:FindFirstChild("Hahmot")
	for _,m in ipairs(f and f:GetChildren() or {}) do
		local r,h=m:FindFirstChild("HumanoidRootPart"),m:FindFirstChild("Head")
		if not r or not h then continue end
		local kuvassa=C.Kuvatarkastus.paaKuvassa(h,C.cam.CFrame,C.cam.FieldOfView)
		local este=C.Kamera.nakyvaOsuma(C.cam.CFrame.Position,h.Position-C.cam.CFrame.Position,{m})
		table.insert(out,("  %s paikka=%s korkeus=%.3f paa9:16=%s nakyvyys=%s"):format(m.Name,xyz(r.Position),r.Position.Y-C.lattia(r.Position),tostring(kuvassa),este and este.Instance:GetFullName() or "vapaa"))
		local d=C.data(m)
		for _,osuma in ipairs(Tormaykset.hahmoLavaste(m,ohita,d.istuin and d.istuin.osa or d.valvontaIstuin)) do
			table.insert(out,"  OSUMA "..m.Name.."."..osuma.a.Name.." ↔ "..osuma.b:GetFullName())
		end
	end
	return table.concat(out,"\n")
end
function T.testiajo(nimi,ajat)
	local E,data=testiKonteksti(nimi)
	local out={}
	for _,t in ipairs(ajat) do
		assert(type(t)=="number" and t>=0 and t<math.huge,"testiajo: ajat ovat äärellisiä sekunteja")
		local tavoite=math.max(0.01,t)
		data.asetukset.pysahdy=tavoite
		E.aja(data,{alku=tavoite})
		odotaTestia(E,E.C.ajoId,tavoite)
		table.insert(out,testikuva(E))
	end
	local teksti=table.concat(out,"\n") print(teksti) return teksti
end
function T.tarkistaOsumat(nimi, opt)
	opt = opt or {}
	local run = game:GetService("RunService")
	assert(run:IsRunning() and run:IsClient(), "tarkistaOsumat: Playn client / LocalScript")
	local E = require(RS.Elokuva)
	local C, vanha = E.C, E.C.kohtaus
	local kello, asetukset = C.kelloTila(), C.asetukset
	local kuvat = C.Kuvatarkastus.tallennaTila()
	local nimet = {"ElokuvaPysahdy", "ElokuvaJatka", "ElokuvaHyppaa", "ElokuvaKuvasarja", "ElokuvaKuvasarjaSeuraava",
		"ElokuvaKuvasarjaValmis", "ElokuvaKuvaraportti", "ElokuvaKuvaNumero", "ElokuvaKuvaAika"}
	local attribuutit = {}
	for _, n in ipairs(nimet) do attribuutit[n] = workspace:GetAttribute(n) end
	local data = type(nimi) == "table" and nimi or lataaKopio(kohtausModuuli(nimi))
	data = table.clone(data)
	data.asetukset = table.clone(data.asetukset or {})
	local alku, loppu = opt.alku or 0, opt.loppu
	if not loppu then
		loppu = 0
		for _, x in ipairs(C.kaikkiRivit(data)) do loppu = math.max(loppu, (x.ev.t or 0) + (tonumber(x.ev.kesto) or 1)) end
	end
	assert(type(alku)=="number" and type(loppu)=="number" and alku>=0 and loppu>=alku and loppu<math.huge, "tarkistaOsumat: 0 <= alku <= loppu")
	data.asetukset.alku, data.asetukset.pysahdy, data.asetukset.kuvasarja = nil, nil, false
	data.asetukset.hahmoOsumat, data.asetukset.tormaysvahti = false, false
	local id, yhteys, viime = nil, nil, -math.huge
	local parit, raportti = {}, {}
	local function kirjaa(h, laji, nyt, nahty)
		-- Nimet luetaan itse osista mittaushetkellä, eivät hahmosilmukan indeksistä.
		local a, b = h.a:GetFullName(), h.b:GetFullName()
		if b < a then a, b = b, a end
		local avain = laji .. " " .. a .. " ↔ " .. b
		if nahty[avain] then return end
		nahty[avain] = true
		local r = parit[avain]
		if not r then r = {pari=avain, alku=nyt, n=0} parit[avain]=r table.insert(raportti,r) end
		r.loppu, r.n = nyt, r.n + 1
	end
	local ok, virhe = xpcall(function()
		for _, n in ipairs(nimet) do workspace:SetAttribute(n,nil) end
		E.aja(data, {alku=0})
		id = C.ajoId
		yhteys = run.PostSimulation:Connect(function()
			local nyt = C.aika()
			if C.ajoId~=id or C.esikelaus or nyt<alku or nyt>loppu or nyt-viime<0.1 then return end
			viime = nyt
			local f, ohita, nahty = workspace:FindFirstChild("Hahmot"), ohitettavat(), {}
			if C.cam then table.insert(ohita,C.cam) end
			for _, m in ipairs(f and f:GetChildren() or {}) do
				if not m:IsA("Model") or not C.juuri(m) then continue end
				for _, h in ipairs(Tormaykset.hahmoHahmo(m,f)) do kirjaa(h,"HAHMOT",nyt,nahty) end
				for _, h in ipairs(Tormaykset.poosi(m)) do kirjaa(h,"OMA",nyt,nahty) end
				for _, h in ipairs(Tormaykset.hahmoLavaste(m,ohita,nil,true)) do
					if h.a.Name:find("Hand") or h.a.Name:find("Arm") then kirjaa(h,"LAVASTE",nyt,nahty) end
				end
			end
		end)
		local raja = os.clock() + math.max(60,loppu*10+60)
		while C.aika()<loppu do
			assert(C.ajoId==id,"Osumamittaus keskeytettiin uudella ajolla")
			assert(os.clock()<raja,"Osumamittauksen odotusraja: kohtaus pysähtyi")
			C.odota(0.02,true)
		end
	end, debug.traceback)
	if yhteys then yhteys:Disconnect() end
	-- Uudemman R-ajon tilaa ei koskaan palauteta vanhaksi.
	local palautui, palautusvirhe = true, nil
	local palautusId = C.ajoId
	if not id or C.ajoId==id then
		palautui, palautusvirhe = pcall(function()
			if vanha and kello.kaynnissa then
				local kopio = table.clone(vanha)
				kopio.asetukset = table.clone(asetukset)
				kopio.asetukset.kuvasarja, kopio.asetukset.pysahdy = false, math.max(0.01,kello.aika)
				E.aja(kopio,{alku=math.max(0.01,kello.aika)})
				palautusId = C.ajoId
				odotaTestia(E,palautusId,math.max(0.01,kello.aika))
			else E.seis() palautusId = C.ajoId end
			C.kohtaus, C.asetukset = vanha, asetukset
			C.palautaKello(kello)
			C.Kuvatarkastus.palautaTila(kuvat)
		end)
		if C.ajoId == palautusId then
			for _, n in ipairs(nimet) do workspace:SetAttribute(n,attribuutit[n]) end
		end
	end
	if not palautui then error("Osumamittauksen tilanpalautus epäonnistui: "..tostring(palautusvirhe),0) end
	if not ok then error(virhe,0) end
	table.sort(raportti,function(a,b) return a.alku==b.alku and a.pari<b.pari or a.alku<b.alku end)
	local out = {}
	for _, r in ipairs(raportti) do table.insert(out,("t=%.3f loppu=%.3f näytteitä=%d %s"):format(r.alku,r.loppu,r.n,r.pari)) end
	local teksti = #out>0 and table.concat(out,"\n") or "Osumamittaus: ei osumia mittausvälillä"
	workspace:SetAttribute("ElokuvaHahmoOsumat",teksti)
	print(teksti)
	return teksti, raportti
end

function T.tormaysvahti(nimi,alku,loppu,vainHahmot)
	assert(type(alku)=="number" and type(loppu)=="number" and alku>=0 and loppu>=alku and loppu<math.huge,"tormaysvahti: 0 <= alku <= loppu")
	local E,data=testiKonteksti(nimi)
	data.asetukset.tormaysvahti=not vainHahmot
	data.asetukset.hahmoOsumat=vainHahmot == true
	data.asetukset.tormaysAlku=alku
	data.asetukset.pysahdy=math.max(0.01,loppu)
	E.aja(data,{alku=alku})
	local id=E.C.ajoId
	-- Esikelaus vain alkuun; varsinainen mittausväli etenee normaalilla kohtauskellolla.
	local raja=os.clock()+math.max(60,(loppu-alku)*10+60)
	while E.C.aika()<data.asetukset.pysahdy do
		assert(id==E.C.ajoId,"Törmäysvahti keskeytettiin")
		assert(os.clock()<raja,"Törmäysvahdin odotusraja ylittyi")
		E.C.odota(0.05,true)
	end
	E.C.odota(0.05,true)
	assert(id==E.C.ajoId,"Törmäysvahti keskeytettiin")
	local out={}
	for r in (workspace:GetAttribute(vainHahmot and "ElokuvaHahmoOsumat" or "ElokuvaTormaysraportti") or ""):gmatch("[^\n]+") do
		local t=tonumber(r:match("^t=([%d.]+)"))
		if t and t>=alku and t<=loppu then table.insert(out,r) end
	end
	local teksti=#out>0 and table.concat(out,"\n") or "Törmäysvahti: ei osumia mittausvälillä"
	print(teksti) return teksti
end

---------------------------------------------------------------- kohtauspohjat (käsikirjoitusrakenne valmiina, vaihda repliikit)
-- T.pohja(tyyppi, nimi, { hahmot = {"A","B","C"}, otsikko = "...", tts = true|"aani" }) -> kirjoittaa Kohtaukset.<nimi> ja palauttaa lähteen
-- tts = true: oikea puhe (Robloxin TTS, siansaksa jää varalle, jos lataus ei onnistu)
-- tyypit: pov_koulu, odotus_todellisuus, dialogi, sad_story, reaktio (lopputulos ensin + takauma), haaste (3 yritystä),
-- tyypit ("Types of..."), sarja (osa + cliffhanger), kysymys (valinta katsojalle). {A}/{B}/{C} korvataan hahmojen nimillä.
local ASETUKSET = 'pystyruutu = true, aloitaMustasta = true, valaistus = "%s", kasvovalot = true, kasivara = 0.25, turvaalue = true,\n\t\tsiansaksa = true, kuuntelijat = true, automaattikamera = true, elavakamera = true, puhe_eleet = true, otsikko = "%s"%s'
local POHJAT = {
	pov_koulu = { valaistus = "sisatila", otsikko = "POV: you didn't do the homework 💀", rivit = [==[
		-- KOUKKU 0–2 s: lähikuva + tekstitys
		{ t = 0, kamera = { kohde = "{A}", rajaus = "lahi", kulma = "vino" } },
		{ t = 0, hahmo = "{A}", ilme = "tylsistynyt" },
		{ t = 0.1, haivytys = "auki", kesto = 0.3 },
		{ t = 0.3, teksti = "Me pretending to listen", sanoittain = 3 },
		-- TILANNE 2–7 s
		{ t = 2, kamera = { kohde = "{B}", rajaus = "amerikkalainen", kulma = "vino" }, siirtyma = "pyyhkaisy_oikea" },
		{ t = 2.2, hahmo = "{B}", puhu = "Today we check the homework." },
		{ t = 2.2, hahmo = "{B}", ele = "selittaa" },
		{ t = 4.6, hahmo = "{A}", ele = "hermostuu" },
		{ t = 4.6, kamera = { kohde = "{A}", rajaus = "puoli", kulma = "vino_vasen" } },
		-- KÄÄNNE ~7 s
		{ t = 6.4, hahmo = "{B}", puhu = "{A}... where is yours?", kesto = 1.8 },
		{ t = 8.3, kombo = "kauhistuu", hahmo = "{A}" },
		-- ESKALAATIO 9–15 s
		{ t = 9.6, hahmo = "{C}", puhu = "Just say the dog ate it!", ajatus = false },
		{ t = 11.3, hahmo = "{A}", puhu = "My DOG ate it!", huuto = true },
		{ t = 12.8, kombo = "sus", hahmo = "{B}", kesto = 0.8 },
		{ t = 13.2, hahmo = "{B}", puhu = "You don't have a dog.", kesto = 1.8 },
		-- PUNCHLINE ~15 s: pito ennen reaktiota
		{ t = 15.4, kamera = { kohde = "{A}", rajaus = "erlahi", kulma = "edesta" } },
		{ t = 15.9, hahmo = "{A}", ilme = "irvistys", reaktio = "hiki" },
		-- LOPPU
		{ t = 16.6, kombo = "meemiloppu", emoji = "💀", kesto = 2 },]==] },
	odotus_todellisuus = { valaistus = "aurinkoinen", otsikko = "Expectation vs reality", rivit = [==[
		-- KOUKKU: itsevarma esittely
		{ t = 0, kamera = { kohde = "{A}", rajaus = "koko", kulma = "ala" } },
		{ t = 0.1, haivytys = "auki", kesto = 0.3 },
		{ t = 0.2, hahmo = "{A}", poosi = "ylpea", ennakko = true, napakka = true },
		{ t = 0.2, hahmo = "{A}", katse = "kamera", ilme = "omahyvainen" },
		{ t = 0.6, hahmo = "{A}", esittely = true, teksti = "thinks he's a pro", kesto = 1.4 },
		-- ODOTUS 2–6 s
		{ t = 2.2, valikortti = "EXPECTATION", kesto = 0.8 },
		{ t = 3.0, kamera = { kohde = "{A}", rajaus = "koko", kulma = "sivulta", seuraa = true } },
		{ t = 3.0, hahmo = "{A}", juokse = "PISTE1" },
		{ t = 4.2, hahmo = "{A}", hyppaa = 4, kesto = 0.7, ennakko = true },
		{ t = 5.2, hahmo = "{A}", poosi = "voitto", napakka = true, pida = 0.8 },
		{ t = 5.2, kombo = "voitto", hahmo = "{A}" },
		-- TODELLISUUS 7–12 s
		{ t = 7.0, valikortti = "REALITY", kesto = 0.8, vari = "punainen" },
		{ t = 7.8, hahmo = "{A}", siirra = "PISTE0" },
		{ t = 7.8, kamera = { kohde = "{A}", rajaus = "koko", kulma = "sivulta", seuraa = true } },
		{ t = 7.9, hahmo = "{A}", juokse = "PISTE1" },
		{ t = 8.8, kombo = "kaatuminen", hahmo = "{A}", isku = "{B}" },
		{ t = 8.9, hidastus = 0.3, kesto = 1 },
		{ t = 10.2, kombo = "pysaytyskuva", kesto = 1.4 },
		{ t = 10.2, teksti = "Me:", tyyli = "meemi", paikka = "yla", kesto = 1.4 },
		-- REAKTIO JA LOPPU
		{ t = 11.8, kamera = { kohde = "{B}", rajaus = "lahi", kulma = "vino" } },
		{ t = 11.8, hahmo = "{B}", ele = "nauraa" },
		{ t = 13.4, haivytys = "mustaan", kesto = 0.6 },]==] },
	dialogi = { valaistus = "elokuva", otsikko = "When your friend says...", rivit = [==[
		-- automaattikamera leikkaa puhujaan; lisää reaktiot väleihin
		-- jalkeen = alkaa, kun edellinen repliikki on loppunut; t = "+0.8" = edellisestä rivistä (ajat mukautuvat repliikkien pituuteen)
		{ t = 0, kamera = { kohde = "{A}", rajaus = "puoli", kulma = "vino" } },
		{ t = 0.1, haivytys = "auki", kesto = 0.3 },
		{ t = 0.3, hahmo = "{A}", puhu = "Line 1 (hook question?)" },
		{ t = "+0", hahmo = "{A}", ele = "selittaa" },
		{ jalkeen = 0.4, hahmo = "{B}", puhu = "Line 2" },
		{ jalkeen = 0.4, hahmo = "{A}", puhu = "Line 3 (twist!)" },
		{ jalkeen = 0.2, kombo = "tajuaa", hahmo = "{B}" },
		{ t = "+0.8", hahmo = "{B}", puhu = "Line 4..." },
		{ jalkeen = 0.2, kombo = "hammennys", hahmo = "{A}" },
		{ t = "+1", hahmo = "{A}", puhu = "PUNCHLINE!", huuto = true },
		{ jalkeen = 0.4, kamera = { kohde = "{B}", rajaus = "erlahi", kulma = "edesta" } },
		{ t = "+0.4", hahmo = "{B}", ilme = "bruh", katse = "kamera" },
		{ t = "+1.2", kombo = "meemiloppu", emoji = "😐", kesto = 2 },]==] },
	reaktio = { valaistus = "sisatila", otsikko = "When you see your test score 💀", rivit = [==[
		-- KOUKKU: reaktio ensin (lopputulos heti), sitten syy
		{ t = 0, kamera = { kohde = "{A}", rajaus = "erlahi", kulma = "edesta" } },
		{ t = 0, hahmo = "{A}", ilme = "jahmettynyt" },
		{ t = 0.1, haivytys = "auki", kesto = 0.2 },
		{ t = 0.2, kombo = "vineboom" },
		{ t = 0.9, valikortti = "5 MINUTES EARLIER", kesto = 0.9 },
		-- ODOTUS: itsevarmuus
		{ t = 1.8, kamera = { kohde = "{A}", rajaus = "puoli", kulma = "vino" } },
		{ t = 1.8, hahmo = "{A}", ilme = "omahyvainen", katse = "kamera" },
		{ t = 2.0, hahmo = "{A}", puhu = "Easy. I studied for 5 minutes." },
		{ t = 2.0, hahmo = "{A}", ele = "selittaa" },
		{ t = 4.4, hahmo = "{B}", puhu = "Tests are back!" },
		{ t = 5.8, hahmo = "{A}", ota = "paperi" },
		-- PALJASTUS hitaasti (tauko ennen punchlinea)
		{ t = 6.2, kamera = { kohde = "{A}", rajaus = "lahi", kulma = "vino_vasen" }, ajo = 1.5, kesto = 1.5 },
		{ t = 6.4, hahmo = "{A}", poosi = "paa_alas", kesto = 0.6 },
		{ t = 7.9, kombo = "kauhistuu", hahmo = "{A}" },
		{ t = 8.0, efekti = "iskuruutu" },
		{ t = 8.8, teksti = "F-", tyyli = "iso", vari = "punainen", kesto = 1.2 },
		-- JÄLKIREAKTIO JA LOOPPI (sama kuva kuin alussa)
		{ t = 10.2, kamera = { kohde = "{A}", rajaus = "erlahi", kulma = "edesta" } },
		{ t = 10.2, hahmo = "{A}", ilme = "jahmettynyt" },
		{ t = 11.5, haivytys = "mustaan", kesto = 0.3 },]==] },
	haaste = { valaistus = "aurinkoinen", otsikko = "Only 1% can do this...", rivit = [==[
		-- KOUKKU: haaste ja panokset
		{ t = 0, kamera = { kohde = "{A}", rajaus = "puoli", kulma = "ala" } },
		{ t = 0.1, haivytys = "auki", kesto = 0.3 },
		{ t = 0.3, hahmo = "{B}", puhu = "Bet you can't jump over it." },
		{ t = 0.3, hahmo = "{B}", ele = "kutsuu" },
		{ t = 2.2, kombo = "juoni", hahmo = "{A}" },
		{ t = 3.0, laskuri = "TRY 1 / 3" },
		-- YRITYS 1: epäonnistuu
		{ t = 3.4, hahmo = "{A}", juokse = "PISTE1" },
		{ t = 3.4, kamera = { kohde = "{A}", rajaus = "koko", kulma = "sivulta", seuraa = true } },
		{ t = 4.4, kombo = "kaatuminen", hahmo = "{A}", isku = "PISTE1" },
		{ t = 5.4, kombo = "hammennys", hahmo = "{B}" },
		-- YRITYS 2: melkein
		{ t = 6.4, laskuri = "TRY 2 / 3" },
		{ t = 6.5, hahmo = "{A}", ragdoll = false },
		{ t = 6.6, hahmo = "{A}", siirra = "PISTE0" },
		{ t = 6.8, hahmo = "{A}", juokse = "PISTE1", kavelytyyli = "kiire" },
		{ t = 7.8, hahmo = "{A}", hyppaa = 3, kesto = 0.6, ennakko = true },
		{ t = 8.6, kombo = "oof" },
		-- YRITYS 3: onnistuu (hidastus + voitto)
		{ t = 9.6, laskuri = "TRY 3 / 3", vari = "punainen" },
		{ t = 9.8, hahmo = "{A}", juokse = "PISTE1" },
		{ t = 10.8, hahmo = "{A}", hyppaa = 6, kesto = 0.9, ennakko = true },
		{ t = 11.0, hidastus = 0.3, kesto = 1 },
		{ t = 11.0, vauhtiviivat = true, kesto = 1.2 },
		{ t = 12.4, kombo = "voitto", hahmo = "{A}" },
		{ t = 12.4, hahmo = "{A}", poosi = "voitto", napakka = true, pida = 1 },
		{ t = 13.2, kamera = { kohde = "{B}", rajaus = "erlahi", kulma = "edesta" } },
		{ t = 13.2, hahmo = "{B}", ilme = "jahmettynyt" },
		{ t = 14.4, kombo = "meemiloppu", emoji = "😳", kesto = 2 },]==] },
	sad_story = { valaistus = "pilvinen", otsikko = "He waited every day...", rivit = [==[
		-- SETUP: kuka ja mitä hän haluaa (hidas työntö, lämmin muisto)
		{ t = 0, kamera = { kohde = "{A}", rajaus = "koko", kulma = "vino" } },
		{ t = 0, haivytys = "auki", kesto = 1 },
		{ t = 0.2, ajo = 2, kesto = 4 },
		{ t = 0.5, teksti = "Every day he waited for his friend", sanoittain = 3, tahti = 0.4 },
		{ t = 2.5, filtteri = "muisto", kesto = 0.5 },
		{ t = 2.5, hahmo = "{B}", nayta = true },
		{ t = 2.6, hahmo = "{A}", ele = "tanssii" },
		{ t = 2.6, hahmo = "{B}", ele = "nauraa" },
		-- MENETYS
		{ t = 5.5, filtteri = false, kesto = 0.6 },
		{ t = 5.5, hahmo = "{B}", piilota = true, kesto = 0.8 },
		{ t = 6.2, valaistus = "yo", kesto = 2 },
		{ t = 6.2, saa = "sade" },
		{ t = 6.4, hahmo = "{A}", poosi = "istuu_surullinen", kesto = 0.6 },
		{ t = 6.8, kamera = { kohde = "{A}", rajaus = "lahi", kulma = "ylhaalta" }, siirtyma = "musta" },
		{ t = 7.2, teksti = "But one day he stopped coming", sanoittain = 3, tahti = 0.45 },
		-- KÄÄNNE
		{ t = 10.5, hahmo = "{B}", nayta = true, kesto = 0.5 },
		{ t = 10.8, kamera = { kohde = "{B}", rajaus = "koko", kulma = "takaa" } },
		{ t = 11.6, kombo = "tajuaa", hahmo = "{A}" },
		{ t = 12.4, hahmo = "{A}", juokse = "{B}" },
		{ t = 13.2, hahmo = "{A}", poosi = "halaus", kesto = 0.3 },
		{ t = 13.2, hahmo = "{B}", poosi = "halaus", kesto = 0.3 },
		{ t = 13.2, saa = false },
		{ t = 13.2, valaistus = "ilta", kesto = 2 },
		{ t = 13.6, efekti = "sydamet", paikka = "{A}" },
		{ t = 14.0, teksti = "He came back.", tyyli = "iso", kesto = 2.5 },
		{ t = 16.5, haivytys = "mustaan", kesto = 1.2 },]==] },
	-- v4.5 (tutkimus): tyyppiesittely, sarjan osa cliffhangerilla, kysymys katsojalle. Ajat suhteellisia: repliikkejä voi muuttaa vapaasti.
	tyypit = { valaistus = "sisatila", otsikko = "Types of students in class 💀", rivit = [==[
		-- KOUKKU: ensimmäinen tyyppi heti. Jokainen tyyppi: esittely (pysäytyskuva + nimikortti) + yksi gag + reaktio.
		{ t = 0, kamera = { kohde = "{A}", rajaus = "puoli", kulma = "vino" } },
		{ t = 0.1, haivytys = "auki", kesto = 0.2 },
		{ t = 0.3, hahmo = "{A}", esittely = "THE SLEEPER", teksti = "sleeps through everything", kesto = 1.4 },
		{ t = "+0.2", hahmo = "{A}", poosi = "paa_alas", kesto = 0.4 },
		{ t = "+0", hahmo = "{A}", ilme = "silmat_kiinni", reaktio = "zzz" },
		{ t = "+1.2", hahmo = "{B}", puhu = "{A}! Wake up!", huuto = true },
		{ jalkeen = 0.2, kombo = "tuplakatse", hahmo = "{A}", kohde = "{B}" },
		-- TYYPPI 2
		{ t = "+2", kamera = { kohde = "{B}", rajaus = "puoli", kulma = "vino_vasen" }, siirtyma = "pyyhkaisy_vasen" },
		{ t = "+0.2", hahmo = "{B}", esittely = "THE KNOW-IT-ALL", teksti = "answers before the question", kesto = 1.4 },
		{ t = "+0.2", hahmo = "{B}", poosi = "kasi_ylos", napakka = true },
		{ t = "+0", hahmo = "{B}", puhu = "Me! Me! I know it!" },
		{ jalkeen = 0.2, kombo = "kameraan", hahmo = "{A}" },
		-- TYYPPI 3
		{ t = "+2.2", kamera = { kohde = "{C}", rajaus = "puoli", kulma = "vino" }, siirtyma = "pyyhkaisy_oikea" },
		{ t = "+0.2", hahmo = "{C}", esittely = "THE SNACK DEALER", teksti = "has a whole store in the backpack", kesto = 1.4 },
		{ t = "+0.2", hahmo = "{C}", ota = "pizza" },
		{ t = "+0.3", hahmo = "{C}", ilme = "omahyvainen", katse = "kamera" },
		{ t = "+0.2", kombo = "sigma", hahmo = "{C}", kesto = 2 },
		-- LOPPU: kysymys katsojalle (kommentit painavat algoritmissa enemmän kuin tykkäykset)
		{ t = "+1.3", kamera = { kohde = { "{A}", "{B}", "{C}" }, rajaus = "amerikkalainen" } },
		{ t = "+0.2", teksti = "Which one are YOU? 👇", tyyli = "meemi", paikka = "keski", kesto = 2.2, pop = true },
		{ t = "+2.4", haivytys = "mustaan", kesto = 0.5 },]==] },
	sarja = { valaistus = "ilta", otsikko = "He found a door that wasn't there... (Part 1)", rivit = [==[
		-- SARJAN OSA: koukku (lopun hetki ensin), tilanne, käänne, eskalaatio, cliffhanger (vastaus + uusi kysymys) ja "PART 2?"
		{ t = 0, hahmo = "{B}", piilota = true },
		{ t = 0, kamera = { kohde = "{A}", rajaus = "lahi", kulma = "ala" } },
		{ t = 0, hahmo = "{A}", ilme = "kauhu" },
		{ t = 0.1, haivytys = "auki", kesto = 0.2 },
		{ t = 0.2, kombo = "vineboom" },
		{ t = 1.0, valikortti = "10 MINUTES EARLIER", kesto = 0.9 },
		{ t = "+1", kamera = { kohde = "{A}", rajaus = "koko", kulma = "vino" }, liike = "tyonto", kesto = 3 },
		{ t = "+0", hahmo = "{A}", ilme = "normaali" },
		{ t = "+0.2", kertoja = "It was a normal day. Until {A} saw it." },
		{ t = "+0", hahmo = "{A}", kavele = "PISTE1" },
		-- KÄÄNNE: tuplakatse ja vertigo
		{ jalkeen = 0.3, kombo = "tuplakatse", hahmo = "{A}", kohde = "PISTE0" },
		{ t = "+1.1", kamera = { kohde = "{A}", rajaus = "lahi", kulma = "edesta" }, vertigo = 1.8, kesto = 1.4 },
		{ t = "+0.2", hahmo = "{A}", puhu = "Wait... that wasn't there yesterday.", ajatus = true },
		-- ESKALAATIO
		{ jalkeen = 0.3, efekti = "glitch", kesto = 0.4 },
		{ t = "+0", hahmo = "{B}", nayta = true },
		{ t = "+0.5", kamera = { yli = "{A}", kohde = "{B}", rajaus = "puoli" } },
		{ t = "+0.2", hahmo = "{B}", puhu = "You shouldn't be here." },
		{ jalkeen = 0.2, kombo = "kauhistuu", hahmo = "{A}" },
		-- CLIFFHANGER: pysäytys, "PART 2?" ja arvauskysymys kommentteihin
		{ t = "+1.2", hahmo = "{B}", puhu = "Because I'm... YOU." },
		{ jalkeen = 0.2, kombo = "pysaytyskuva", kesto = 1.8 },
		{ t = "+0", teksti = "PART 2? 👀", tyyli = "meemi", paikka = "keski", kesto = 1.8, pop = true },
		{ t = "+0", teksti = "Who is he? Guess in the comments", paikka = "ala", kesto = 1.8 },]==] },
	kysymys = { valaistus = "pilvinen", otsikko = "Would you help him? 🥺", rivit = [==[
		-- KYSYMYS KATSOJALLE: pulma ja kaksi vaihtoehtoa, loppu jää auki (kommentit). Kysymys näkyy jo otsikossa.
		{ t = 0, kamera = { kohde = "{A}", rajaus = "puoli", kulma = "vino" } },
		{ t = 0, hahmo = "{A}", istu = true, asento = "istuu_surullinen" },
		{ t = 0.1, haivytys = "auki", kesto = 0.4 },
		{ t = 0.3, kertoja = "{A} lost the lunch money again." },
		{ t = "+0", liike = "tyonto", kesto = 3 },
		{ jalkeen = 0.3, kamera = { kohde = { "{A}", "{B}" }, rajaus = "koko" } },
		{ t = "+0", hahmo = "{B}", kavele = "{A}", lahelle = 3.5 },
		{ t = "+2", hahmo = "{B}", kaanny = "{A}", kesto = 0.3 },
		{ t = "+0.4", hahmo = "{B}", puhu = "Hey... are you okay?" },
		{ jalkeen = 0.2, hahmo = "{A}", katse = "{B}" },
		{ t = "+0.2", hahmo = "{A}", puhu = "I'm fine.", ilme = "suru" },
		{ jalkeen = 0.3, kamera = { kohde = "{B}", rajaus = "lahi", kulma = "vino" } },
		{ t = "+0", hahmo = "{B}", ele = "raapii_paata" },
		{ t = "+0.4", hahmo = "{B}", puhu = "Share my pizza, or keep it?", ajatus = true },
		-- VALINTA JÄÄ KATSOJALLE
		{ jalkeen = 0.3, kombo = "pysaytyskuva", kesto = 2.4 },
		{ t = "+0", teksti = "A: share 🍕   B: keep it 😈", tyyli = "meemi", paikka = "keski", kesto = 2.4, pop = true },
		{ t = "+0", teksti = "Comment A or B 👇", paikka = "ala", kesto = 2.4 },]==] },
	anomalia = { valaistus = "liminaali", otsikko = "Only 1% spot the anomaly 👀", rivit = [==[
		-- ANOMALIA: sama kuva kahdesti, toisella kerralla jokin on muuttunut (lisää muutos kohtaan MUUTOS). Loppu ei kerro
		-- vastausta: katsoja katsoo uudelleen ja kirjoittaa kommentin. Tila = huoneen/alueen nimi ({TILA}).
		{ t = 0, kamera = { tila = "{TILA}", nurkka = "taka_vasen" } },
		{ t = 0, hahmo = "{A}", siirra = "PISTE0" },
		{ t = 0.1, haivytys = "auki", kesto = 0.3 },
		{ t = 0.2, teksti = "Spot the anomaly 👀", tyyli = "meemi", paikka = "yla", kesto = 2.2, pop = true },
		{ t = "+0", liike = "tyonto", kesto = 4, maara = 0.15 },
		{ t = 2.6, laskuri = "LOOP 1 / 2" },
		{ t = "+0", hahmo = "{A}", kavele = "PISTE1", kavelytyyli = "hiipii" },
		{ t = "+0.6", kertoja = "Same hallway. Every night." },
		-- SAMA KUVA UUDELLEEN
		{ jalkeen = 0.4, haivytys = "mustaan", kesto = 0.25 },
		{ t = "+0.3", hahmo = "{A}", siirra = "PISTE0" },
		-- MUUTOS: esim. { t = "+0", osa = "Juliste1", vari = "punainen" } tai { t = "+0", osa = "Kello", piilota = true }
		{ t = "+0", kamera = { tila = "{TILA}", nurkka = "taka_vasen" } },
		{ t = "+0", laskuri = "LOOP 2 / 2" },
		{ t = "+0", haivytys = "auki", kesto = 0.25 },
		{ t = "+0", liike = "tyonto", kesto = 4, maara = 0.15 },
		{ t = "+0.2", hahmo = "{A}", kavele = "PISTE1", kavelytyyli = "hiipii" },
		{ t = "+1.8", kombo = "tajuaa_hitaasti", hahmo = "{A}", kesto = 1.4 },
		{ t = "+1.6", efekti = "glitch", kesto = 0.4 },
		-- LOPPU: kysymys kommentteihin, ei vastausta
		{ t = "+0.6", kombo = "pysaytyskuva", kesto = 2.2 },
		{ t = "+0", teksti = "Did you spot it? 🔍", tyyli = "meemi", paikka = "keski", kesto = 2.2, pop = true },
		{ t = "+0", teksti = "Comment what changed 👇", paikka = "ala", kesto = 2.2 },]==] },
	rikas_koyha = { valaistus = "aurinkoinen", otsikko = "RICH kid vs POOR kid 💰🥲", rivit = [==[
		-- RIKAS VS KÖYHÄ (Brookhaven-klassikko): kolme vertailua (kolmen sääntö), rikas {A} ensin ja köyhä {B} perään,
		-- loppukäänne tunteeseen ja kysymys kommentteihin
		{ t = 0, kamera = { kohde = { "{A}", "{B}" }, rajaus = "koko" } },
		{ t = 0.1, haivytys = "auki", kesto = 0.3 },
		{ t = 0.2, teksti = "RICH vs POOR 💰", tyyli = "meemi", paikka = "yla", kesto = 1.6, pop = true },
		-- 1: LOUNAS
		{ t = 1.8, kamera = { kohde = "{A}", rajaus = "puoli", kulma = "vino" }, siirtyma = "pyyhkaisy_oikea" },
		{ t = "+0", teksti = "RICH 💰", paikka = "ala", kesto = 1.4, vari = "kulta" },
		{ t = "+0", hahmo = "{A}", ota = "pizza" },
		{ t = "+0.2", hahmo = "{A}", ilme = "omahyvainen" },
		{ t = "+1.3", kamera = { kohde = "{B}", rajaus = "puoli", kulma = "vino_vasen" }, siirtyma = "pyyhkaisy_vasen" },
		{ t = "+0", teksti = "POOR 🥲", paikka = "ala", kesto = 1.4 },
		{ t = "+0.2", hahmo = "{B}", ilme = "pettynyt", reaktio = "..." },
		-- 2: PUHELIN
		{ t = "+1.3", kamera = { kohde = "{A}", rajaus = "lahi", kulma = "vino" }, siirtyma = "pyyhkaisy_oikea" },
		{ t = "+0", hahmo = "{A}", ota = "puhelin" },
		{ t = "+0", hahmo = "{A}", poosi = "selfie", napakka = true },
		{ t = "+1.2", kamera = { kohde = "{B}", rajaus = "lahi", kulma = "vino_vasen" }, siirtyma = "pyyhkaisy_vasen" },
		{ t = "+0", hahmo = "{B}", ota = "kirja" },
		{ t = "+0.2", hahmo = "{B}", ele = "kirjoittaa" },
		-- 3: SYNTYMÄPÄIVÄ
		{ t = "+1.4", kamera = { kohde = "{A}", rajaus = "koko", kulma = "vino" }, siirtyma = "zoomi" },
		{ t = "+0", efekti = "konfetti", paikka = "{A}" },
		{ t = "+0", hahmo = "{A}", ota = "lahja" },
		{ t = "+0.2", hahmo = "{A}", poosi = "voitto", napakka = true, pida = 1 },
		{ t = "+1.4", kamera = { kohde = "{B}", rajaus = "puoli", kulma = "yla" } },
		{ t = "+0", hahmo = "{B}", istu = true, asento = "istuu_surullinen" },
		{ t = "+0.3", kertoja = "Nobody came to {B}'s birthday." },
		-- KÄÄNNE: rikas huomaa ja jakaa
		{ jalkeen = 0.3, kamera = { kohde = { "{A}", "{B}" }, rajaus = "koko" }, liike = "kaari", kesto = 4 },
		{ t = "+0", hahmo = "{A}", kavele = "{B}", lahelle = 3 },
		{ t = "+2", hahmo = "{A}", puhu = "Happy birthday, bro." },
		{ t = "+0", hahmo = "{A}", ota = false },
		{ t = "+0", hahmo = "{B}", ota = "lahja" },
		{ jalkeen = 0.2, kombo = "tajuaa_hitaasti", hahmo = "{B}", kohde = "{A}", kesto = 0.8 },
		{ t = "+1", hahmo = "{B}", nouse = true },
		{ t = "+0.5", kombo = "halaa", hahmo = "{A}", toinen = "{B}", kesto = 1.5 },
		{ t = "+0", teksti = "Real rich = kind ❤️", tyyli = "meemi", paikka = "keski", kesto = 2, pop = true },
		{ t = "+2.2", teksti = "Would you share? 👇", paikka = "ala", kesto = 2 },]==] },
}

function T.pohja(tyyppi, nimi, opt)
	opt = opt or {}
	local P = POHJAT[tyyppi]
	if not P then error("tuntematon pohja: " .. tostring(tyyppi) .. " (pov_koulu, odotus_todellisuus, dialogi, sad_story, reaktio, haaste, tyypit, sarja, kysymys, anomalia, rikas_koyha)") end
	local h = opt.hahmot or {}
	local rivit = P.rivit:gsub("{A}", h[1] or "A"):gsub("{B}", h[2] or h[1] or "B"):gsub("{C}", h[3] or h[2] or "C"):gsub("{TILA}", opt.tila or "TILA")
	if opt.alkurivit then rivit = opt.alkurivit .. "\n" .. rivit end
	local lahde = "-- Pohja: " .. tyyppi .. ". Vaihda repliikit, pisteet (PISTE0/PISTE1) ja ajat. Rakenne: koukku, tilanne, käänne, eskalaatio, punchline.\n"
		.. "return {\n\tasetukset = { " .. ASETUKSET:format(opt.valaistus or P.valaistus, opt.otsikko or P.otsikko,
			opt.tts and (", tts = " .. (type(opt.tts) == "string" and ('"' .. opt.tts .. '"') or "true")) or "") .. " },\n"
		.. "\ttapahtumat = {\n" .. rivit .. "\n\t},\n}\n"
	T.kohtaus(nimi, lahde)
	return lahde
end

---------------------------------------------------------------- uusi video yhdellä kutsulla
-- T.uusiVideo(nimi, { lavaste = "luokka"|"makuuhuone"|"olohuone"|"keittio"|"vessa"|"toimisto"|"kaytava"|"ruokala"|"kahvila"|"kauppa"|"sairaala"|"kuntosali"
--   |"bussi"|"hissi"|"kirjasto"|"backrooms"|"puisto"|"koulunpiha"|"katu"|"metsa", sisusta = true (oletus), ikkunanakyma = "kaupunki" (oletus) | "puut" | "kaupunki_yo" | false,
--   pohja = "pov_koulu"|"odotus_todellisuus"|"dialogi"|"sad_story", hahmot = { {"Max", "Kettu"}, {"Opettaja", 123456} },
--   paikat = {"Paikka5", "Taulu"} (valinnainen), valaistus = "sisatila", arkistoi = "VanhaVideo", otsikko, tts = true })
-- -> arkistoi vanhan, rakentaa lavasteen, valaisee, sijoittaa hahmot pisteisiin (istuvat tuoleille), kirjoittaa kohtauksen rungon.
local OLETUSPAIKAT = {
	luokka = { "Paikka5", "Taulu", "Paikka4", "Paikka6", "Paikka2" }, makuuhuone = { "Keski", "Ovi", "Sanky" }, olohuone = { "Sohva", "TV", "Keski" },
	keittio = { "Tuoli1", "Tuoli3", "Tuoli2", "Tuoli4" }, vessa = { "Peili", "Ovi" }, toimisto = { "Tuoli1", "Tuoli2", "Tuoli3", "Tuoli4" },
	puisto = { "Penkki1", "Keski", "Penkki2" }, koulunpiha = { "Keski", "Ovi", "Kori" }, katu = { "Pysakki", "Keski", "Alku" },
	kaytava = { "Alku", "Kaappi1", "Loppu", "Kaappi2" }, ruokala = { "Paikka1", "Paikka2", "Jono", "Tiski", "Paikka3" },
	kahvila = { "Tuoli1", "Tuoli2", "Tiski", "Barista" }, kauppa = { "Kassa", "Myyja", "Hylly1", "Hylly2" },
	sairaala = { "Tuoli", "Ovi", "Keski" }, kuntosali = { "Penkki1", "Peili", "Penkki2", "Keski" },
	bussi = { "Paikka5", "Paikka6", "Paikka3", "Kaytava", "Kuljettaja" }, hissi = { "Vasen", "Oikea", "Taka", "Ovi" },
	kirjasto = { "Tuoli1", "Tuoli2", "Tiski", "Kirjastonhoitaja", "Hylly1" }, backrooms = { "Alku", "Kaytava1", "Kaytava2", "Kulma" },
	metsa = { "Paikka1", "Paikka2", "Polku", "Teltta" },
}
T.OLETUSPAIKAT = OLETUSPAIKAT
local ISTUMAPAIKKA = { Paikka = true, Tuoli = true, Sohva = true, Penkki = true, Opettaja = true, Kuljettaja = true }
function T.uusiVideo(nimi, opt)
	opt = opt or {}
	local lav = opt.lavaste or "luokka"
	if opt.arkistoi then T.arkistoi(opt.arkistoi) end
	local L = T.rakentaja("Lavaste")
	local alue = lav:sub(1, 1):upper() .. lav:sub(2)
	if TEEMAT[lav] then
		local ho = table.clone(opt.huone or {})
		if ho.sisusta == nil then ho.sisusta = opt.sisusta ~= false end
		if ho.ikkunanakyma == nil then ho.ikkunanakyma = opt.ikkunanakyma == nil and "kaupunki" or opt.ikkunanakyma end
		L:valmisHuone(lav, alue, Vector3.new(0, 0, 0), ho)
	else L:valmisAlue(lav, alue, Vector3.new(0, 0, 0), opt.alue) end
	T.valaistus(opt.valaistus or (TEEMAT[lav] and "sisatila" or "aurinkoinen"))
	local pisteet = workspace:FindFirstChild("Pisteet")
	local paikat = opt.paikat or OLETUSPAIKAT[lav] or {}
	local nimet, alku = {}, {}
	for i, h in ipairs(opt.hahmot or {}) do
		local hn, lahde = h[1], h[2] or "Kettu"
		table.insert(nimet, hn)
		local pn = paikat[i] and (alue .. "_" .. paikat[i])
		local pst = pn and pisteet and pisteet:FindFirstChild(pn)
		local paikka = pst and pst.Position or Vector3.new((i - 1) * 4, 0, 0)
		local katso = pst and (pst.Position + pst.CFrame.LookVector * 10) or nil
		local m = T.hahmo(hn, lahde, paikka, katso)
		if pst then
			-- jalat pisteen lattialle (ei tuolin istuimelle)
			local r, hum = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
			local y = pst.Position.Y - 0.1 + hum.HipHeight + r.Size.Y / 2
			m:PivotTo(m:GetPivot() - Vector3.new(0, r.Position.Y - y, 0))
			local perus = paikat[i]:gsub("%d+$", "")
			if ISTUMAPAIKKA[perus] and perus ~= "Opettaja" then
				table.insert(alku, ('\t\t{ t = 0, hahmo = "%s", poosi = "istuu_rento", pohja = true, kesto = 0 },'):format(hn))
			end
		end
	end
	T.pohja(opt.pohja or "dialogi", nimi, { hahmot = nimet, otsikko = opt.otsikko, tts = opt.tts, tila = alue, alkurivit = #alku > 0 and table.concat(alku, "\n") or nil })
	T.valitse(nimi)
	local n, viestit = T.tarkista(nimi)
	return T.yhteenveto() .. ("\nKohtaus %s: %d virhettä\n"):format(nimi, n) .. table.concat(viestit, "\n")
end

function T.valitse(nimi)
	local o = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("Ohjaaja")
	if not o then error("Ohjaaja puuttuu") end
	o.Source = o.Source:gsub('local KOHTAUS = "[^"]*"', 'local KOHTAUS = "' .. nimi .. '"', 1)
end

---------------------------------------------------------------- asettelun tarkistus (tekstit 9:16-kuvassa, reitit, kamerat)
local TextService = game:GetService("TextService")
local RUUTU = Vector2.new(1080, 1920)
local TEKSTIPAIKAT = { ylin = 0.075, yla = 0.165, keski = 0.5, ala = 0.78, alin = 0.88 }
local TEKSTIPAIKAT_TURVA = { ylin = 0.1, yla = 0.175, keski = 0.5, ala = 0.7, alin = 0.76 }

local function tekstiKorkeus(teksti, koko, fontti, leveys)
	local puhdas = tostring(teksti):gsub("<[^>]*>", "")
	local ok, f = pcall(function() return Enum.Font[fontti] end)
	local ok2, v = pcall(TextService.GetTextSize, TextService, puhdas, math.floor(koko), ok and f or Enum.Font.GothamBold, Vector2.new(leveys, 1e4))
	return ok2 and v.Y or 0
end

local function asettelu(E, kohtaus)
	local C, K = E.C, E.C.K
	local out = {}
	local function vv(t, s) table.insert(out, ("VAROITUS t=%.1f: %s"):format(t or 0, s)) end
	local W, H = RUUTU.X, RUUTU.Y
	local lista = {}
	for _, x in ipairs(C.laajenna(kohtaus.tapahtumat or {}, (kohtaus.asetukset or {}).merkit or {})) do
		if x.ev.t == nil or type(x.ev.t) == "number" then table.insert(lista, x) end
	end
	table.sort(lista, function(a, b) return (a.ev.t or 0) < (b.ev.t or 0) end)
	local as = kohtaus.asetukset or {}
	C.asetukset = as
	local turva = as.turvaalue
	local function tarkistaTeksti(t, teksti, tyyliNimi, koko, paikka, mika)
		local ty = K.TEKSTITYYLIT[tyyliNimi or "tiktok"] or K.TEKSTITYYLIT.tiktok
		local ts = H * 0.036 * (koko or 1) * (ty.koko or 1)
		local sk = math.max(1, ts / 100)
		local tt = ty.isot and tostring(teksti):upper() or teksti
		local h = tekstiKorkeus(tt, math.min(ts, 100), ty.fontti or "GothamBold", W * (turva and 0.74 or 0.88) / sk) * sk
		local rivit = math.floor(h / (ts * 1.15) + 0.5)
		local nimi = paikka or ty.paikka or "ala"
		local y = (type(nimi) == "number" and nimi or (turva and TEKSTIPAIKAT_TURVA[nimi]) or TEKSTIPAIKAT[nimi] or 0.78) * H
		if y - h / 2 < H * 0.02 or y + h / 2 > H * 0.98 then
			vv(t, mika .. " menee ruudun yli (" .. rivit .. " riviä): lyhennä, pienennä kokoa tai siirrä")
		elseif rivit > 3 then
			vv(t, mika .. " on " .. rivit .. " riviä: shortseissa max 2–3 riviä kerrallaan")
		elseif y + h / 2 > H * (turva and 0.8 or 0.84) then
			vv(t, mika .. " jää YouTube Shortsin alareunan tekstien alle: siirrä ylemmäs" .. (turva and "" or " tai laita asetukset.turvaalue = true"))
		end
	end
	if as.otsikko then tarkistaTeksti(0, as.otsikko, as.otsikkotyyli, 1, "yla", "otsikko") end
	-- hahmojen sijainnit aikajanalla
	local sij = {}
	local function hahmoPos(n)
		if sij[n] then return sij[n] end
		local m = C.hahmo(n)
		local r = m and C.juuri(m)
		if not r then return nil end
		local _, jalat = C.hahmonMitat(m)
		sij[n] = { r.Position, jalat }
		return sij[n]
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ohitettavat()
	pcall(function() params.RespectCanCollide = true end)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = ohitettavat()
	pcall(function() op.RespectCanCollide = true end)
	local function sisalla(cf, koko)
		for _, p in ipairs(workspace:GetPartBoundsInBox(cf, koko, op)) do
			if p.Transparency < 0.95 and p.CanCollide then return p end
		end
		return nil
	end
	for _, x in ipairs(lista) do
		local ev, t = x.ev, x.ev.t or 0
		if type(ev.teksti) == "string" and ev.hahmo == nil and not (ev.korosta or ev.kyltti or ev.osa) then
			tarkistaTeksti(t, ev.teksti, ev.tyyli, ev.koko, ev.paikka, "teksti \"" .. ev.teksti:sub(1, 30) .. "\"")
		end
		if type(ev.otsikko) == "string" then tarkistaTeksti(t, ev.otsikko, ev.tyyli, ev.koko, ev.paikka or "yla", "otsikko") end
		local tekstitys = ev.tekstitys
		if tekstitys == nil then tekstitys = as.tekstitys end
		if ev.puhu and tekstitys == "sanoittain" then
			-- sanoittainen tekstitys: näkyvissä max 3 sanaa, ei tarkistettavaa
		elseif ev.puhu and not tekstitys then
			local fs = H * 0.03 * (ev.huuto and 1.3 or 1) * (ev.koko or 1)
			local h = tekstiKorkeus(ev.puhu, fs, ev.huuto and "GothamBlack" or "GothamBold", W * 0.7) + fs * 0.98
			if h > H * 0.3 then vv(t, "puhekupla \"" .. tostring(ev.puhu):sub(1, 30) .. "\" on liian pitkä: jaa kahteen repliikkiin") end
		elseif ev.puhu and tekstitys then
			tarkistaTeksti(t, ev.puhu, "tekstitys", nil, nil, "tekstitys")
		end
		if type(ev.hahmo) == "string" and ev.hahmo:sub(-1) ~= "*" then
			local hp = hahmoPos(ev.hahmo)
			local kohde = ev.siirra or ev.kavele or ev.juokse
			if hp and kohde ~= nil then
				local pisteet = type(kohde) == "table" and kohde or { kohde }
				local prev, jalat = hp[1], hp[2]
				for _, k in ipairs(pisteet) do
					local p = C.paikka(k)
					if p then
						local lattia = T.lattia(p)
						if ev.siirra then
							local osa = sisalla(CFrame.new(p.X, lattia + 2.8, p.Z), Vector3.new(1.2, 3.8, 1.2))
							if osa then vv(t, ev.hahmo .. " siirretään osan " .. osa:GetFullName() .. " sisään (" .. tostring(k) .. ")") end
						end
						prev, jalat = p, lattia
					end
				end
				sij[ev.hahmo] = { prev, jalat }
			end
		end
	end
	-- oikea puhe (TTS): päällekkäiset repliikit, liian pitkät tekstit ja hahmojen äänet
	local A = C.Aani
	if A and A.ttsKaytossa then
		local puheet = {}
		for _, x in ipairs(lista) do
			local ev = x.ev
			local teksti = (ev.puhu ~= nil and ev.hahmo ~= nil) and ev.puhu or ev.kertoja
			if teksti ~= nil and A.ttsKaytossa(ev) then
				local lt = A.lausuttava(ev, teksti)
				if lt then
					local okk, d = pcall(C.puheKesto, ev)
					local kuka = ev.puhu == nil and "kertoja" or (type(ev.hahmo) == "table" and table.concat(ev.hahmo, "+") or tostring(ev.hahmo))
					table.insert(puheet, { t = ev.t or 0, loppu = (ev.t or 0) + (okk and d or 2), kuka = kuka })
					local pituus = utf8.len(type(ev.lausu) == "string" and ev.lausu or tostring(teksti)) or 0
					if pituus > 300 then vv(ev.t, "repliikki on yli 300 merkkiä: TTS lukee vain alun (jaa kahteen)") end
				end
			end
		end
		for i = 2, #puheet do
			local a, b = puheet[i - 1], puheet[i]
			if b.t < a.loppu - 0.15 then
				vv(b.t, ("repliikit menevät päällekkäin: %s (t=%.1f, n. %.1f s) ja %s – käytä jalkeen = 0.3"):format(a.kuka, a.t, a.loppu - a.t, b.kuka))
			end
		end
		if #puheet > 0 then
			local nahty, aanet = {}, {}
			for _, x in ipairs(lista) do
				local ev = x.ev
				if (ev.puhu ~= nil or ev.kertoja ~= nil) and A.ttsKaytossa(ev) then
					local nimet = ev.puhu == nil and { "kertoja" } or (type(ev.hahmo) == "table" and ev.hahmo or { ev.hahmo })
					for _, n in ipairs(nimet) do
						n = tostring(n)
						if not nahty[n] and n:sub(-1) ~= "*" then
							nahty[n] = true
							local ok, s = pcall(A.ttsAani, n, {})
							if ok then
								local nimi = s.id
								for k, v in pairs(K.TTS_AANET) do
									if v.id == s.id and (v.savel or 0) == s.savel and (v.nopeus or 1) == s.nopeus then nimi = k break end
								end
								table.insert(aanet, n .. " = " .. nimi)
							else
								table.insert(out, "VAROITUS: asetukset.tts: " .. tostring(s))
							end
						end
					end
				end
			end
			table.insert(out, "INFO: puheäänet (TTS): " .. table.concat(aanet, ", ") .. ". Vaihda: asetukset.tts = { Nimi = \"us_nainen\" }")
		end
	end
	return out
end
T.asettelu = asettelu

---------------------------------------------------------------- äänilista VEGAS Pro -editointiin
function T.aanilista(nimi, opt)
	local ms = RS.Kohtaukset:FindFirstChild(nimi)
	if not ms then error("kohtausta '" .. tostring(nimi) .. "' ei löydy") end
	local csv = T.elokuva().C.Aanilista.luo(require(ms:Clone()), opt)
	print(csv)
	return csv
end

-- palauttaa virheiden määrän, viestit (virheet + asetteluvaroitukset) ja kohtauksen pituuden
function T.tarkista(nimi)
	local E = T.elokuva()
	local ms = RS.Kohtaukset:FindFirstChild(nimi)
	if not ms then error("kohtausta '" .. tostring(nimi) .. "' ei löydy") end
	local ok, kohtaus = pcall(require, ms:Clone())
	if not ok then return 1, { "kohtaustiedosto ei käänny: " .. tostring(kohtaus) } end
	local n, viestit, varoitusMaara = E.tarkista(kohtaus, true)
	local okP, pintaTeksti, pinnat = pcall(T.tarkistaPinnat, nil, { hiljaa = true })
	if not okP then
		table.insert(viestit, "VAROITUS: pintatarkistus epäonnistui: " .. tostring(pintaTeksti))
		varoitusMaara += 1
	elseif #pinnat > 0 then
		for _, viesti in ipairs(string.split(pintaTeksti, "\n")) do table.insert(viestit, viesti) end
		varoitusMaara += #string.split(pintaTeksti, "\n")
	end
	local okPisteet, _, pisteVaroitukset = pcall(T.pisteet)
	for _, viesti in ipairs(okPisteet and pisteVaroitukset or {"VAROITUS: pisteiden tarkistus epäonnistui"}) do
		table.insert(viestit,viesti) varoitusMaara+=1
	end
	-- Kaksoisnimien kevyt tarkistus on jo E.tarkista:ssa; T.nimet antaa täydet polut.
	local okOhjaus, ohjaus = pcall(function()
		return require(RS.Elokuva.Ohjaustarkistus).tarkista(E.C,E.C.kaikkiRivit(kohtaus))
	end)
		for _,viesti in ipairs(okOhjaus and ohjaus or {"VAROITUS: ohjaustarkistus epäonnistui: "..tostring(ohjaus)}) do
			table.insert(viestit,viesti) varoitusMaara+=1
		end
		-- Kuvarytmi omana lukevana raporttinaan. INFO ja KUVARYTMI eivat ole varoituksia.
		local okRytmi, rytmi = pcall(function()
			local rivit = E.C.kaikkiRivit(kohtaus)
			local loppu = 0
			for _, x in ipairs(rivit) do
				local ev = x.ev
				if type(ev.t) == "number" then
					local d = tonumber(ev.kesto) or 0
					if ev.puhu ~= nil or ev.kertoja ~= nil then
						local okKesto, puhe = pcall(E.C.puheKesto, ev)
						if okKesto then d = math.max(d, puhe) end
					end
					loppu = math.max(loppu, ev.t + d)
				end
			end
			local pohja = (kohtaus.asetukset or {}).tyylipohja or "foxblox"
			return require(RS.Elokuva.Ohjaustarkistus).kuvarytmi(E.C,rivit,loppu,pohja)
		end)
		for _, viesti in ipairs(okRytmi and rytmi or {"VAROITUS: kuvarytmin tarkistus epäonnistui: "..tostring(rytmi)}) do
			table.insert(viestit,viesti)
			if viesti:sub(1,7) == "VAROITUS" then varoitusMaara+=1 end
		end
		local ok2, varoitukset = pcall(asettelu, E, kohtaus)
	for _, v in ipairs(ok2 and varoitukset or { "VAROITUS: asettelun tarkistus epäonnistui: " .. tostring(varoitukset) }) do
		table.insert(viestit, v)
		varoitusMaara += 1
	end
	local pituus = 0
	local rivit = E.C.kaikkiRivit and E.C.kaikkiRivit(kohtaus) or E.C.laajenna(kohtaus.tapahtumat or {})
	for _, x in ipairs(rivit) do
		local ev = x.ev
		if type(ev.t) == "number" then
			local d = tonumber(ev.kesto) or 0
			if ev.puhu ~= nil or ev.kertoja ~= nil then
				local okk, pk = pcall(E.C.puheKesto, ev)
				if okk then d = math.max(d, pk) end
			end
			pituus = math.max(pituus, ev.t + d)
		end
	end
	local function prio(s)
		if s:find("VIRHE",1,true) then return 1 end
		if s:find("pinnat",1,true) or s:find("kaanna:",1,true) then return 3 end
		return 2
	end
	table.sort(viestit,function(a,b) return prio(a)==prio(b) and a<b or prio(a)<prio(b) end)
	return n, viestit, pituus, varoitusMaara
end

-- sama tarkistus yhtenä tekstinä: execute_luau palauttaa vain ensimmäisen arvon, joten varoitukset katoavat helposti.
-- Käyttö: return T.tarkistaTeksti("Kohtaus")
function T.tarkistaTeksti(nimi)
	local n, viestit, pituus, varoitukset = T.tarkista(nimi)
	local out = { ("%d virhettä, %d varoitusta, pituus %.1f s"):format(n or 0, varoitukset or 0, pituus or 0) }
	for _, s in ipairs(viestit or {}) do table.insert(out, s) end
	return table.concat(out, "\n")
end

---------------------------------------------------------------- valmiit lavasteet (Elokuva.Lavasteet)
local function lavasteet()
	local ms = RS.Elokuva:FindFirstChild("Lavasteet")
	if not ms then error("moduuli Elokuva.Lavasteet puuttuu") end
	return require(ms:Clone())
end
-- rakentaa huoneen, kalusteet, esineet, valot, pisteet ja kamerat; palauttaa nimet (ei tarvita T.yhteenveto)
function T.valmisLavaste(nimi, opt) return lavasteet().rakenna(T, nimi, opt) end
function T.lavasteet() return lavasteet().luettelo() end
function T.lavastepaketti(nimi,opt)
	return require(RS.Elokuva.Lavastepaketti:Clone()).rakenna(T,nimi,opt)
end

-- Roolipohjat valmistellaan kerran ServerStorageen; vaatteet ja lisenssit pysyvät omissa pohjissa.
function T.hahmoLavasteeseen(nimi,rooli,opt)
	if type(rooli) == "table" then opt,rooli=rooli,nil end
	opt=opt or {}
	local C=T.elokuva().C
	rooli=rooli or (nimi=="Kettu" and "paahenkilo" or nimi:lower())
	if nimi=="Kettu" then rooli="paahenkilo" end
	if rooli=="äiti" then rooli="aiti" end
	local spec=assert(C.K.ROOLIT[rooli],"tuntematon rooli: " .. tostring(rooli))
	local paa=spec.pohja=="Kettu"
	local kohdenimi=paa and "Kettu" or nimi
	local hahmot=workspace:FindFirstChild("Hahmot")
	local vanha=hahmot and hahmot:FindFirstChild(kohdenimi)
	if vanha and opt.korvaa ~= true then
		local ohje='hahmo '..kohdenimi..' on jo olemassa; korvaus vaatii T.hahmoLavasteeseen("'..nimi..'","'..rooli..'",{korvaa=true})'
		print("Ei muutoksia: "..ohje)
		error(ohje)
	end
		local pohjat=assert(SS:FindFirstChild("Hahmopohjat"),"ServerStorage.Hahmopohjat puuttuu; luo kansio ja tallenna sinne roolipohja "..spec.pohja)
		local pohja=assert(pohjat:FindFirstChild(spec.pohja),"ServerStorage.Hahmopohjat."..spec.pohja.." puuttuu; lisää valmis, puettu R15-hahmopohja tähän sijaintiin")
	local head=assert(pohja:FindFirstChild("Head"),"roolipohjalta puuttuu Head")
	local fc=head:FindFirstChildOfClass("FaceControls")
	assert(fc or spec.klassinen and pohja:FindFirstChild("ElokuvaIlmeet"),
		"Roolipohja "..spec.pohja.." tarvitsee dynaamisen pään (Head.FaceControls); klassinen rooli tarvitsee ElokuvaIlmeet-kartan")
	assert(pohja:FindFirstChild("LowerTorso") and pohja:FindFirstChild("HumanoidRootPart"),"Roolipohjan on oltava R15")
	local paketti=assert(workspace:GetAttribute("ElokuvaLavastepaketti"),"Aja ensin T.lavastepaketti")
	local paikka=assert(kansio("Pisteet"):FindFirstChild(paketti..(paa and "_A" or "_B")),"paketin piste puuttuu")
	local katso=assert(kansio("Pisteet"):FindFirstChild(paketti..(paa and "_B" or "_A")),"paketin katsepiste puuttuu")
	local m=T.hahmo(kohdenimi,spec.pohja,paikka.Position,katso.Position)
	m:SetAttribute("ElokuvaRooli",rooli)
	print((vanha and "Korvattu: " or "Luotu: ").."Hahmot/"..kohdenimi.."; pohja: Hahmopohjat/"
		..spec.pohja.."; rooli: "..rooli.."; piste: "..paikka.Name)
	return m
end

function T.ilmetuki(nimi)
	local C=T.elokuva().C
	local m=assert(C.hahmo(nimi),"ilmetuki: hahmo puuttuu")
	local head=m:FindFirstChild("Head")
	local dynaaminen=head and head:FindFirstChildOfClass("FaceControls")
	local kartta=m:FindFirstChild("ElokuvaIlmeet")
	local out={}
	for ilme in pairs(C.K.ILMEET) do
		local tila=dynaaminen and "FaceControls; varmista näkyvä tulos Studiossa" or (kartta and kartta:FindFirstChild(ilme)) and "decal-kartta" or "EI TUKEA: lisää kasvot/decal-kartta"
		table.insert(out,ilme..": "..tila)
	end
	table.sort(out)
	return m.Name.."\n"..table.concat(out,"\n")
end

function T.ilmekartta(malli,kartta)
	local m=typeof(malli)=="Instance" and malli or kansio("Hahmot"):FindFirstChild(malli)
	assert(m,"ilmekartta: hahmo puuttuu")
	local f=m:FindFirstChild("ElokuvaIlmeet") or Instance.new("Folder")
	f.Name="ElokuvaIlmeet"
	for nimi,uri in pairs(kartta) do
		assert(T.elokuva().C.K.ILMEET[nimi],"tuntematon ilme: "..nimi)
		local arvo=tostring(uri)
		if arvo:match("^%d+$") then arvo="rbxassetid://"..arvo end
		assert(arvo:match("^rbxassetid://%d+$") or arvo:match("^rbxasset://"),"Anna decal-kuvan Roblox-sisältötunniste")
		local s=f:FindFirstChild(nimi) or Instance.new("StringValue")
		s.Name,s.Value,s.Parent=nimi,arvo,f
	end
	f.Parent=m
	return f
end
-- valaistus: Kirjasto.VALAISTUKSET-tunnelmat (T.valaistus alempana) ensin, muuten valmiiden lavasteiden valot (paiva, ilta, yo, kauhu)
local tunnelma = T.valaistus
function T.valaistus(nimi)
	local K = T.elokuva().C.K
	if type(nimi) == "table" or (K.VALAISTUKSET and K.VALAISTUKSET[nimi]) then return tunnelma(nimi) end
	return lavasteet().valaistus(T, nimi)
end

---------------------------------------------------------------- kansikuva (thumbnail)
-- mitä kansikuva näyttää: aika, hahmo, ilme, poosi, kamera, teksti (automaattinen paras hetki näkyy ennen testiä)
function T.kansikuva(nimi)
	local E = T.elokuva()
	local Kk = E.C.Kansikuva
	if not Kk then error("moduuli Elokuva.Kansikuva puuttuu") end
	local ms = RS.Kohtaukset:FindFirstChild(nimi)
	if not ms then error("kohtausta '" .. tostring(nimi) .. "' ei löydy") end
	local kohtaus = require(ms:Clone())
	local t = Kk.aika(kohtaus)
	if not t then return "Ei kansikuvaa: lisää asetuksiin kansikuva = { teksti = \"2-4 SANAA\" } tai rivi { t = .., kansikuva = {..} }" end
	local spec
	for _, x in ipairs(E.C.kaikkiRivit(kohtaus)) do
		if x.ev.kansikuva ~= nil and x.ev.kansikuva ~= false and (x.ev.t or 0) == t then
			spec = x.ev.kansikuva
			break
		end
	end
	local o = Kk.suunnitelma(Kk.normalisoi(spec) or {}, kohtaus.tapahtumat, (kohtaus.asetukset or {}).merkit or {})
	local kam = {}
	for a, v in pairs(o.kamera or {}) do table.insert(kam, a .. "=" .. tostring(v)) end
	table.sort(kam)
	return ("Kansikuva t=%.2f s: hahmo %s, ilme %s, poosi %s, merkki %s, kamera {%s}, teksti %s, tyyli %s, tausta %s"):format(t,
		tostring(o.hahmo), tostring(o.ilme), tostring(o.poosi), tostring(o.merkki), table.concat(kam, ", "),
		tostring(o.teksti), tostring(spec and type(spec) == "table" and spec.tyyli or "meemi"), tostring(o.tausta))
end

---------------------------------------------------------------- arkisto
local ARKISTOITAVAT = { "Lavaste", "Anomaliat", "Rekvisiitta", "Pisteet", "Kamerat", "Hahmot" }

function T.arkistoi(nimi)
	local kohde = SS:FindFirstChild("Video_" .. nimi)
	if kohde then error("ServerStorage.Video_" .. nimi .. " on jo olemassa") end
	kohde = Instance.new("Folder")
	kohde.Name = "Video_" .. nimi
	kohde.Parent = SS
	for _, o in ipairs(workspace:GetChildren()) do
		if o.Name:match("^Lavaste") or table.find(ARKISTOITAVAT,o.Name) then o.Parent = kohde end
	end
	for _, n in ipairs({ "Pisteet", "Kamerat", "Hahmot" }) do kansio(n) end
	return kohde
end

function T.palautaArkistosta(nimi, opt)
	local lahde = SS:FindFirstChild("Video_" .. nimi)
	if not lahde then error("ServerStorage.Video_" .. nimi .. " puuttuu") end
	local siirrot, korvattavat = {}, {}
	local function lisaa(o, kohde, ryhma)
		local nyk = kohde and kohde:FindFirstChild(o.Name)
		if nyk then
			if not ryhma and nyk:IsA("Folder") and #nyk:GetChildren() == 0 then
				table.insert(korvattavat,nyk)
			else error("palautus: " .. nyk:GetFullName() .. " on jo olemassa; mitään ei siirretty") end
		end
		table.insert(siirrot,{osa=o,kohde=kohde,ryhma=ryhma})
	end
	if opt then
		for avain in pairs(opt) do
			assert(({lavasteet=true,hahmot=true,pisteet=true,kamerat=true,rekvisiitta=true})[avain], "palautus: tuntematon valinta " .. tostring(avain))
		end
		local mukana = {}
		for _, nimiL in ipairs(opt.lavasteet or {}) do
			local o = lahde:FindFirstChild(nimiL)
			assert(o and o.Name:match("^Lavaste"), "palautus: lavaste puuttuu arkistosta: " .. nimiL)
			if not mukana[o] then lisaa(o,workspace) mukana[o]=true end
		end
		for _, pari in ipairs({{"hahmot","Hahmot"},{"pisteet","Pisteet"},{"kamerat","Kamerat"},{"rekvisiitta","Rekvisiitta"}}) do
			local f = lahde:FindFirstChild(pari[2])
			local kohde = workspace:FindFirstChild(pari[2])
			for _, n in ipairs(opt[pari[1]] or {}) do
				local o = f and f:FindFirstChild(n)
				assert(o, "palautus: " .. pari[2] .. "/" .. n .. " puuttuu arkistosta")
				if not mukana[o] then lisaa(o,kohde,pari[2]) mukana[o]=true end
			end
		end
	else
		-- Myös arkistoon käsin siirretyt tuntemattomat lapset säilyvät.
		for _, o in ipairs(lahde:GetChildren()) do lisaa(o,workspace) end
	end
	for _, o in ipairs(korvattavat) do o:Destroy() end
	for _, s in ipairs(siirrot) do
		s.osa.Parent = s.kohde or kansio(s.ryhma)
		print("Palautettu " .. s.osa:GetFullName())
	end
	if #lahde:GetChildren() == 0 then lahde:Destroy() end
	return #siirrot
end

---------------------------------------------------------------- poosien esikatselu (Edit-tila)
function T.poistaEsikatselu()
	local f = workspace:FindFirstChild("PoosiEsikatselu")
	if f then f:Destroy() end
end

-- rakentaa rivistön kloonihahmoja poseerattuna; palauttaa kameran paikan ja katsepisteen screen_capturea varten
function T.esikatselePoosit(hahmoNimi, lista, opt)
	opt = opt or {}
	local E = T.elokuva()
	local Il, K = E.C.Ilmaisu, E.C.K
	local raportti = {}
	local m = workspace.Hahmot:FindFirstChild(hahmoNimi)
	if not m then error("hahmoa '" .. tostring(hahmoNimi) .. "' ei löydy") end
	T.poistaEsikatselu()
	local f = Instance.new("Folder")
	f.Name = "PoosiEsikatselu"
	f.Parent = workspace
	if not lista then
		lista = {}
		for n in pairs(K.POOSIT) do
			if n:sub(-2) ~= "_v" then table.insert(lista, n) end
		end
		table.sort(lista)
	end
	local sarakkeet = opt.sarakkeet or 6
	local vali = opt.vali or 4.5
	local rivivali = opt.rivivali or 7
	local alku = opt.alku or Vector3.new(0, 500, 0)
	local r0 = m.HumanoidRootPart
	local hrpKorkeus = r0.Position.Y - T.lattia(r0.Position, { m })
	local pohja = Instance.new("Part")
	pohja.Anchored = true
	local rivit = math.ceil(#lista / sarakkeet)
	pohja.Size = Vector3.new(sarakkeet * vali + 6, 1, rivit * rivivali + 6)
	pohja.CFrame = CFrame.new(alku + Vector3.new(-(sarakkeet - 1) * vali / 2, -0.5, -(rivit - 1) * rivivali / 2))
	pohja.Color = Color3.fromRGB(90, 150, 90)
	pohja.Parent = f
	local vanha = m.Archivable
	m.Archivable = true
	for i, nimi in ipairs(lista) do
		local k = m:Clone()
		k.Name = "P_" .. nimi
		for _, x in ipairs(k:GetDescendants()) do
			if x:IsA("LuaSourceContainer") then x:Destroy() end
		end
		local c, ri = (i - 1) % sarakkeet, math.floor((i - 1) / sarakkeet)
		local pos = alku + Vector3.new(-c * vali, hrpKorkeus, -ri * rivivali)
		local hrpCF = CFrame.new(pos) * CFrame.Angles(0, math.rad(opt.kierto or 0), 0)
		local ok, P = pcall(Il.laske, k, nimi)
		local cfs = ok and Il.fk(Il.rigi(k), P.T) or {}
		local kulma = {}
		for _, x in ipairs(k:GetDescendants()) do
			if x:IsA("JointInstance") or x:IsA("Constraint") then x:Destroy() end
		end
		for key, cf in pairs(cfs) do
			local part = key == "HRP" and k.HumanoidRootPart or k:FindFirstChild(Il.OSAT[key])
			if part then
				part.CFrame = hrpCF * cf
				kulma[part] = true
			end
		end
		for _, acc in ipairs(k:GetChildren()) do
			if acc:IsA("Accessory") then
				local h = acc:FindFirstChild("Handle")
				local ha = h and h:FindFirstChildOfClass("Attachment")
				if ha then
					for _, part in ipairs(k:GetChildren()) do
						local pa = part:IsA("BasePart") and part:FindFirstChild(ha.Name)
						if pa then
							h.CFrame = part.CFrame * pa.CFrame * ha.CFrame:Inverse()
							break
						end
					end
				end
			end
		end
		for _, x in ipairs(k:GetDescendants()) do
			if x:IsA("BasePart") then x.Anchored = true end
		end
		if ok and P.ilme and K.ILMEET[P.ilme] then
			local fc = k:FindFirstChild("Head") and k.Head:FindFirstChildOfClass("FaceControls")
			if fc then for p, v in pairs(K.ILMEET[P.ilme]) do pcall(function() fc[p] = v end) end end
		end
		local kyltti = Instance.new("Part")
		kyltti.Anchored = true
		kyltti.Size = Vector3.new(4.2, 0.7, 0.1)
		kyltti.CFrame = CFrame.new(pos + Vector3.new(0, -hrpKorkeus + 0.35, -1.6))
		kyltti.Color = Color3.new(0, 0, 0)
		kyltti.Parent = f
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.PixelsPerStud = 60
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.LightInfluence = 0
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.TextScaled = true
		l.Font = Enum.Font.GothamBold
		l.TextColor3 = ok and Color3.new(1, 1, 1) or Color3.new(1, 0.2, 0.2)
		l.Text = ok and nimi or (nimi .. " VIRHE")
		l.Parent = sg
		sg.Parent = kyltti
		k.Parent = f
		local tyyppi = k:FindFirstChild("Head") and k.Head:FindFirstChildOfClass("FaceControls") and "dynaaminen pää" or "klassinen pää"
		if ok then
			local osumat = Tormaykset.poosi(k)
			table.insert(raportti, ("%s × %s (%s): %d osumaa"):format(nimi, hahmoNimi, tyyppi, #osumat))
			for _, osuma in ipairs(osumat) do
				table.insert(raportti, ("VAROITUS: %s × %s: %s ↔ %s"):format(nimi, tyyppi, osuma.a.Name, osuma.b.Name))
			end
		else
			table.insert(raportti, ("VIRHE: %s × %s: %s"):format(nimi, tyyppi, tostring(P)))
		end
	end
	m.Archivable = vanha
	local keski = alku + Vector3.new(-(math.min(sarakkeet, #lista) - 1) * vali / 2, 2.5, 0)
	local teksti = table.concat(raportti, "\n")
	f:SetAttribute("ElokuvaPoosiraportti", teksti)
	print(teksti)
	return keski, lista, teksti
end

return T
