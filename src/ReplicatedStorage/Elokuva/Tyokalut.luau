-- Elokuva.Tyokalut – Edit-tilan apurit (execute_luau / Command Bar). EI käytetä Play-tilassa.
-- local T = require(game.ReplicatedStorage.Elokuva.Tyokalut)
--   T.hahmo(nimi, lahde, paikka, katso)   lahde: "Kettu" (ServerStorage.Hahmopohjat) | käyttäjä-id | HumanoidDescription | {ominaisuudet}
--   T.piste(nimi, paikka, katso) / T.kamera(nimi, paikka, kohde)
--   local L = T.rakentaja("Lavaste") ; L:osa(nimi, koko, cf, vari, materiaali, {ryhma=, muoto="kiila"|"pallo"|"sylinteri", tormays=false})
--     L:huone(nimi, keskiLattialla, Vector3(leveys, korkeus, syvyys), {ovi={seina="etu", leveys=4, korkeus=7}, katto=true, ...})
--     L:valo(osa, "piste"|"pinta"|"spotti", vari, kirkkaus, kantama) ; L:teksti(osa, teksti, pinta, vari, tausta)
--   T.siivoa(malli) poistaa skriptit, T.yhteenveto() listaa hahmot/pisteet/kamerat
--   T.kohtaus(nimi, lahde) ; T.valitse(nimi) ; T.tarkista(nimi)
--   T.arkistoi(nimi) / T.palautaArkistosta(nimi)  (ServerStorage.Video_<nimi>)
--   T.esikatselePoosit(hahmo, {nimet}, {sarakkeet=, vali=}) -> keskipiste ; T.poistaEsikatselu()
--   T.kansikuva(nimi) -> mitä kansikuva (thumbnail) näyttää: aika, hahmo, ilme, poosi, kamera
--   T.valmisLavaste(nimi, {paikka=, valaistus=}) -> valmis lavaste yhdellä kutsulla (Elokuva.Lavasteet) ; T.lavasteet()
--   T.valaistus("paiva"|"ilta"|"yo"|"kauhu"|"sisatila")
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

function T.tarkista(nimi)
	local E = T.elokuva()
	local ms = RS.Kohtaukset:FindFirstChild(nimi)
	if not ms then error("kohtausta '" .. tostring(nimi) .. "' ei löydy") end
	local ok, kohtaus = pcall(require, ms:Clone())
	if not ok then return 1, { "kohtaustiedosto ei käänny: " .. tostring(kohtaus) } end
	local n, viestit = E.tarkista(kohtaus, true)
	local pituus = 0
	local rivit = E.C.kaikkiRivit and E.C.kaikkiRivit(kohtaus) or E.C.laajenna(kohtaus.tapahtumat or {})
	for _, x in ipairs(rivit) do pituus = math.max(pituus, (x.ev.t or 0) + (tonumber(x.ev.kesto) or 0)) end
	return n, viestit, pituus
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
function T.valaistus(nimi) return lavasteet().valaistus(T, nimi) end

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
	local o = Kk.suunnitelma(Kk.normalisoi(spec) or {}, kohtaus.tapahtumat)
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
