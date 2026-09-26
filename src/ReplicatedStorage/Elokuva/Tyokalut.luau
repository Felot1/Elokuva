-- Elokuva.Tyokalut – Edit-tilan apurit (execute_luau / Command Bar). EI käytetä Play-tilassa.
-- local T = require(game.ReplicatedStorage.Elokuva.Tyokalut)
--   T.hahmo(nimi, lahde, paikka, katso)   lahde: "Kettu" (ServerStorage.Hahmopohjat) | käyttäjä-id | HumanoidDescription | {ominaisuudet}
--   T.piste(nimi, paikka, katso) / T.kamera(nimi, paikka, kohde)
--   local L = T.rakentaja("Lavaste") ; L:osa(nimi, koko, cf, vari, materiaali, {ryhma=, muoto="kiila"|"pallo"|"sylinteri", tormays=false})
--     L:huone(nimi, keskiLattialla, Vector3(leveys, korkeus, syvyys), {ovi={seina="etu", leveys=4, korkeus=7}, katto=true, ...})
--     L:valo(osa, "piste"|"pinta"|"spotti", vari, kirkkaus, kantama) ; L:teksti(osa, teksti, pinta, vari, tausta)
--     L:kaluste(tyyppi, nimi, paikka, {kierto=, skaala=, vari=, vari2=}) ; T.valaistus("elokuva") ; T.aanilista(nimi)
--   T.siivoa(malli) poistaa skriptit, T.yhteenveto() listaa hahmot/pisteet/kamerat
--   T.kohtaus(nimi, lahde) ; T.valitse(nimi) ; T.tarkista(nimi)
--   T.arkistoi(nimi) / T.palautaArkistosta(nimi)  (ServerStorage.Video_<nimi>)
--   T.esikatselePoosit(hahmo, {nimet}, {sarakkeet=, vali=}) -> keskipiste ; T.poistaEsikatselu()
local T = {}
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")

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
function T.piste(nimi, paikka, katso)
	local f = kansio("Pisteet")
	local p = f:FindFirstChild(nimi) or Instance.new("Part")
	p.Name = nimi
	p.Size = Vector3.new(1.5, 0.2, 1.5)
	p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false
	p.Color = Color3.fromRGB(255, 220, 0)
	p.Transparency = 0.3
	local q = v3(paikka)
	local y = T.lattia(q) + 0.1
	local pos = Vector3.new(q.X, y, q.Z)
	local k = katso and v3(katso)
	p.CFrame = (k and (Vector3.new(k.X, y, k.Z) - pos).Magnitude > 0.01) and CFrame.lookAt(pos, Vector3.new(k.X, y, k.Z)) or CFrame.new(pos)
	p.Parent = f
	return p
end

function T.kamera(nimi, paikka, kohde)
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

function T.rakentaja(nimi, parent)
	parent = parent or workspace
	local malli = parent:FindFirstChild(nimi)
	if not malli then
		malli = Instance.new("Model")
		malli.Name = nimi
		malli.Parent = parent
	end
	return setmetatable({ malli = malli, oletusMateriaali = Enum.Material.SmoothPlastic }, Rak)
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
				local ol, oh, os = ovi.leveys or 4, math.min(ovi.korkeus or 7, H), ovi.siirto or 0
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
			else
				lisaa(nimiS, s[1], s[2], opt.seinavari or { 245, 245, 245 }, opt.seinamateriaali)
			end
		end
	end
	return g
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
	local sg = osa:FindFirstChildOfClass("SurfaceGui") or Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId[pinta or "Front"]
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 50
	sg.LightInfluence = 0.3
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
KALUSTEET.ikkuna = function(o)
	local lev, kor, y = o.leveys or 5, o.korkeus or 4, o.alareuna or 3
	local k = o.vari or VALK
	return { { "Lasi", { lev, kor, 0.1 }, { 0, y + kor / 2, 0.05 }, o.taivas or { 175, 215, 255 }, "Neon", nil,
			{ tormays = false, valo = { "pinta", o.valovari or { 255, 245, 225 }, o.kirkkaus or 1.5, o.kantama or 16, "Front" } } },
		{ "KarmiYla", { lev + 0.6, 0.3, 0.35 }, { 0, y + kor + 0.15, -0.1 }, k, "Wood" }, { "KarmiAla", { lev + 0.8, 0.3, 0.6 }, { 0, y - 0.15, -0.2 }, k, "Wood" },
		{ "KarmiV", { 0.3, kor, 0.35 }, { -lev / 2 - 0.15, y + kor / 2, -0.1 }, k, "Wood" }, { "KarmiO", { 0.3, kor, 0.35 }, { lev / 2 + 0.15, y + kor / 2, -0.1 }, k, "Wood" },
		{ "Puite", { 0.15, kor, 0.2 }, { 0, y + kor / 2, -0.05 }, k, "Wood" }, { "PuiteV", { lev, 0.15, 0.2 }, { 0, y + kor / 2, -0.05 }, k, "Wood" } }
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
	local base = (typeof(paikka) == "CFrame" and paikka or CFrame.new(v3(paikka))) * CFrame.Angles(0, math.rad(opt.kierto or 0), 0)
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
	end
	return malli
end
T.KALUSTEET = KALUSTEET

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

function T.valitse(nimi)
	local o = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("Ohjaaja")
	if not o then error("Ohjaaja puuttuu") end
	o.Source = o.Source:gsub('local KOHTAUS = "[^"]*"', 'local KOHTAUS = "' .. nimi .. '"', 1)
end

---------------------------------------------------------------- asettelun tarkistus (tekstit 9:16-kuvassa, reitit, kamerat)
local TextService = game:GetService("TextService")
local RUUTU = Vector2.new(1080, 1920)
local TEKSTIPAIKAT = { ylin = 0.075, yla = 0.165, keski = 0.5, ala = 0.78, alin = 0.88 }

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
	local lista = C.laajenna(kohtaus.tapahtumat or {})
	table.sort(lista, function(a, b) return (a.ev.t or 0) < (b.ev.t or 0) end)
	local as = kohtaus.asetukset or {}
	local function tarkistaTeksti(t, teksti, tyyliNimi, koko, paikka, mika)
		local ty = K.TEKSTITYYLIT[tyyliNimi or "tiktok"] or K.TEKSTITYYLIT.tiktok
		local ts = H * 0.036 * (koko or 1) * (ty.koko or 1)
		local sk = math.max(1, ts / 100)
		local tt = ty.isot and tostring(teksti):upper() or teksti
		local h = tekstiKorkeus(tt, math.min(ts, 100), ty.fontti or "GothamBold", W * 0.88 / sk) * sk
		local rivit = math.floor(h / (ts * 1.15) + 0.5)
		local y = (type(paikka) == "number" and paikka or TEKSTIPAIKAT[paikka or ty.paikka or "ala"] or 0.78) * H
		if y - h / 2 < H * 0.02 or y + h / 2 > H * 0.98 then
			vv(t, mika .. " menee ruudun yli (" .. rivit .. " riviä): lyhennä, pienennä kokoa tai siirrä")
		elseif rivit > 3 then
			vv(t, mika .. " on " .. rivit .. " riviä: shortseissa max 2–3 riviä kerrallaan")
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
	local kamerat = workspace:FindFirstChild("Kamerat")
	for _, x in ipairs(lista) do
		local ev, t = x.ev, x.ev.t or 0
		if type(ev.teksti) == "string" and ev.hahmo == nil and not (ev.korosta or ev.kyltti or ev.osa) then
			tarkistaTeksti(t, ev.teksti, ev.tyyli, ev.koko, ev.paikka, "teksti \"" .. ev.teksti:sub(1, 30) .. "\"")
		end
		if type(ev.otsikko) == "string" then tarkistaTeksti(t, ev.otsikko, ev.tyyli, ev.koko, ev.paikka or "yla", "otsikko") end
		if ev.puhu and not ev.tekstitys then
			local fs = H * 0.03 * (ev.huuto and 1.3 or 1) * (ev.koko or 1)
			local h = tekstiKorkeus(ev.puhu, fs, ev.huuto and "GothamBlack" or "GothamBold", W * 0.7) + fs * 0.98
			if h > H * 0.3 then vv(t, "puhekupla \"" .. tostring(ev.puhu):sub(1, 30) .. "\" on liian pitkä: jaa kahteen repliikkiin") end
		elseif ev.puhu and ev.tekstitys then
			tarkistaTeksti(t, ev.puhu, "tekstitys", nil, nil, "tekstitys")
		end
		if type(ev.kamera) == "string" and kamerat and kamerat:FindFirstChild(ev.kamera) then
			local k = kamerat[ev.kamera]
			if k:IsA("BasePart") then
				for _, p in ipairs(workspace:GetPartBoundsInRadius(k.Position, 0.3, op)) do
					if p.Transparency < 0.95 then vv(t, "kamera " .. ev.kamera .. " on osan " .. p:GetFullName() .. " sisällä") break end
				end
			end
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
						else
							local osa = E.C.Keho.este(prev, p, math.min(jalat, lattia), params)
							if osa then
								vv(t, ev.hahmo .. ":n reitti kohteeseen " .. tostring(k) .. " kulkee osan " .. osa:GetFullName()
									.. " läpi (ajossa haetaan kiertoreitti; lisää välipiste varmuuden vuoksi)")
							end
						end
						prev, jalat = p, lattia
					end
				end
				sij[ev.hahmo] = { prev, jalat }
			end
		end
	end
	return out
end
T.asettelu = asettelu

---------------------------------------------------------------- äänilista editointiin (CapCut): aikaleimat + hakusanat
local AANIVIHJEET = {
	kombo = {
		vineboom = "vine boom, bass boom meme", isku = "punch impact, bonk", jumpscare = "jumpscare scream, horror sting",
		dramaattinen = "dramatic zoom sound, dun dun dun", pysaytyskuva = "record scratch freeze frame", meemiloppu = "record scratch, awkward silence meme",
		oof = "roblox oof", paljastus = "reveal sparkle, anime wow", voitto = "victory fanfare, crowd cheer", muutos = "magic poof, transformation sound",
		nolo = "awkward cricket, bruh sound effect", vauhti = "whoosh, cartoon zoom", kauhu_paljastus = "horror sting, creepy reveal",
		kaatuminen = "cartoon fall, bonk, oof", tajuaa = "anime wow, realization ding", hammennys = "huh sound, confused sound effect",
		raivostuu = "angry growl meme, rage sound", rakastuu = "romantic harp, heartbeat, anime love", sus = "sus sound effect, suspicious pizzicato",
		kauhistuu = "shock scream, dramatic sting", helpotus = "relief sigh, phew", juoni = "evil laugh, villain music sting",
	},
	reaktio = {
		["!"] = "anime wow, alert ding", ["!!"] = "shock sting, vine boom", ["?"] = "huh sound, question sound", ["?!"] = "surprised huh, record scratch",
		["..."] = "awkward cricket", vihainen = "angry grunt", hiki = "nervous gulp, awkward sound", sydan = "love sound, heartbeat",
		zzz = "snoring sound", idea = "idea ding, lightbulb", kallo = "bruh sound effect", tuli = "fire whoosh", raha = "cash register ka-ching",
		silmat = "sus sound effect", kauhu = "scream sound effect", nuotti = "happy humming",
	},
	ilme = { shokki = "shock sound, vine boom", kauhu = "scream, horror sting", itku = "sad violin meme", suru = "sad piano, sad trombone",
		raivo = "angry growl", naurava = "laugh track, kids laughing", irvistys = "awkward cringe sound", bruh = "bruh sound effect" },
	ele = { lyo = "punch sound", lyo_sarja = "punch combo, fight sounds", potkaisee = "kick impact", taputtaa = "clapping", nauraa = "laughing sound",
		itkee = "crying sound", kaatuu_taakse = "cartoon fall, thud", hyppii_ilosta = "boing, yay", paniikki = "panic scream, alarm", facepalm = "facepalm slap" },
	efekti = { rajahdys = "explosion", salama = "thunder crack", savu = "poof", konfetti = "party popper", shokkiaalto = "shockwave boom",
		valahdys = "camera flash", rewind = "rewind sound, vhs rewind", kyyneleet = "sad violin" },
}

local function mmss(t) return ("%d:%04.1f"):format(math.floor(t / 60), t % 60) end

-- palauttaa markdown-taulukon: Kohta videossa | Aika | Hakusanat
function T.aanilista(nimi)
	local ms = RS.Kohtaukset:FindFirstChild(nimi)
	if not ms then error("kohtausta '" .. tostring(nimi) .. "' ei löydy") end
	local kohtaus = require(ms:Clone())
	local as = kohtaus.asetukset or {}
	local rivit, nahty = {}, {}
	local function lisaa(t, kohta, sanat)
		local avain = ("%.1f|%s"):format(t, sanat)
		if nahty[avain] then return end
		nahty[avain] = true
		table.insert(rivit, { t = t, kohta = kohta, sanat = sanat })
	end
	local tausta = { "room tone / ambience paikan mukaan (esim. classroom ambience, city ambience, office ambience)" }
	if as.saa == "sade" then table.insert(tausta, "rain ambience") end
	if as.valaistus == "yo" then table.insert(tausta, "night crickets ambience") end
	if as.valaistus == "kauhu" or as.filtteri == "kauhu" then table.insert(tausta, "horror drone ambience, creepy background music") end
	table.insert(tausta, "musiikki: funny background music no copyright / sneaky music / tension music tunnelman mukaan")
	local hahmo = function(ev) return type(ev.hahmo) == "string" and ev.hahmo or "hahmot" end
	local puhujat = {}
	for _, ev in ipairs(kohtaus.tapahtumat or {}) do
		local t = ev.t or 0
		local V = AANIVIHJEET
		if ev.kombo and V.kombo[ev.kombo] then lisaa(t, (ev.hahmo and (ev.hahmo .. ": ") or "") .. ev.kombo, V.kombo[ev.kombo]) end
		if ev.reaktio ~= nil and V.reaktio[ev.reaktio] then lisaa(t, hahmo(ev) .. " reagoi " .. tostring(ev.reaktio), V.reaktio[ev.reaktio])
		elseif type(ev.ilme) == "string" and V.ilme[ev.ilme] then lisaa(t, hahmo(ev) .. ": " .. ev.ilme, V.ilme[ev.ilme]) end
		if type(ev.ele) == "string" and V.ele[ev.ele] then lisaa(t, hahmo(ev) .. ": " .. ev.ele, V.ele[ev.ele]) end
		if type(ev.efekti) == "string" and V.efekti[ev.efekti] then lisaa(t, "efekti " .. ev.efekti, V.efekti[ev.efekti]) end
		if ev.rajahdys then lisaa(t, "räjähdys", "explosion") end
		if ev.ragdoll == true then lisaa(t, hahmo(ev) .. " kaatuu", "bonk, cartoon fall, oof") end
		if ev.hyppaa then lisaa(t, hahmo(ev) .. " hyppää", "cartoon jump, boing") end
		if ev.juokse then lisaa(t, hahmo(ev) .. " juoksee", "cartoon running, whoosh") end
		if ev.siirtyma or ev.pyyhkaisy then lisaa(t, "kuvasiirtymä", "whoosh transition") end
		if ev.valikortti then lisaa(t, "välikortti: " .. tostring(ev.valikortti), "time skip transition sound") end
		if ev.teksti and ev.pop then lisaa(t, "teksti", "pop sound") end
		if ev.puhu and not ev.ajatus and not as.siansaksa then
			local h = hahmo(ev)
			if not puhujat[h] then
				puhujat[h] = true
				lisaa(t, h .. " puhuu (ensimmäinen repliikki)", "gibberish talking sound, animal crossing voice (tai oma voiceover)")
			end
		end
		if ev.puhu and ev.huuto then lisaa(t, hahmo(ev) .. " huutaa: " .. tostring(ev.puhu):sub(1, 25), "angry yell, shout sound") end
	end
	table.sort(rivit, function(a, b) return a.t < b.t end)
	local out = { "| Kohta videossa | Aika | Hakusanat |", "|---|---|---|", "| Taustalla koko ajan | 0:00– | " .. table.concat(tausta, "; ") .. " |" }
	for _, r in ipairs(rivit) do table.insert(out, ("| %s | %s | %s |"):format(r.kohta, mmss(r.t), r.sanat)) end
	return table.concat(out, "\n")
end

-- palauttaa virheiden määrän, viestit (virheet + asetteluvaroitukset) ja kohtauksen pituuden
function T.tarkista(nimi)
	local E = T.elokuva()
	local ms = RS.Kohtaukset:FindFirstChild(nimi)
	if not ms then error("kohtausta '" .. tostring(nimi) .. "' ei löydy") end
	local ok, kohtaus = pcall(require, ms:Clone())
	if not ok then return 1, { "kohtaustiedosto ei käänny: " .. tostring(kohtaus) } end
	local n, viestit = E.tarkista(kohtaus, true)
	local ok2, varoitukset = pcall(asettelu, E, kohtaus)
	for _, v in ipairs(ok2 and varoitukset or { "VAROITUS: asettelun tarkistus epäonnistui: " .. tostring(varoitukset) }) do table.insert(viestit, v) end
	local pituus = 0
	for _, x in ipairs(E.C.laajenna(kohtaus.tapahtumat or {})) do pituus = math.max(pituus, (x.ev.t or 0) + (x.ev.kesto or 0)) end
	return n, viestit, pituus
end

---------------------------------------------------------------- arkisto
local ARKISTOITAVAT = { "Lavaste", "Anomaliat", "Rekvisiitta", "Pisteet", "Kamerat", "Hahmot" }

function T.arkistoi(nimi)
	local kohde = SS:FindFirstChild("Video_" .. nimi)
	if kohde then error("ServerStorage.Video_" .. nimi .. " on jo olemassa") end
	kohde = Instance.new("Folder")
	kohde.Name = "Video_" .. nimi
	kohde.Parent = SS
	for _, n in ipairs(ARKISTOITAVAT) do
		local o = workspace:FindFirstChild(n)
		if o then o.Parent = kohde end
	end
	for _, n in ipairs({ "Pisteet", "Kamerat", "Hahmot" }) do kansio(n) end
	return kohde
end

function T.palautaArkistosta(nimi)
	local lahde = SS:FindFirstChild("Video_" .. nimi)
	if not lahde then error("ServerStorage.Video_" .. nimi .. " puuttuu") end
	for _, n in ipairs(ARKISTOITAVAT) do
		local nyk = workspace:FindFirstChild(n)
		if nyk and #nyk:GetChildren() > 0 and lahde:FindFirstChild(n) then
			error("workspace." .. n .. " ei ole tyhjä – arkistoi nykyinen ensin")
		end
	end
	for _, n in ipairs(ARKISTOITAVAT) do
		local o = lahde:FindFirstChild(n)
		if o then
			local nyk = workspace:FindFirstChild(n)
			if nyk then nyk:Destroy() end
			o.Parent = workspace
		end
	end
	lahde:Destroy()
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
	end
	m.Archivable = vanha
	local keski = alku + Vector3.new(-(math.min(sarakkeet, #lista) - 1) * vali / 2, 2.5, 0)
	return keski, lista
end

return T
