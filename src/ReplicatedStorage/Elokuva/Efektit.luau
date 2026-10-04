-- Elokuva.Efektit – partikkeliefektit (Kirjasto.PARTIKKELIT), kelluvat emojit (Kirjasto.KELLUJAT), shokkiaalto,
-- räjähdys, salama, kyyneleet, iskuruutu, filtterit (Kirjasto.FILTTERIT), sää (sade/lumi), sumu ja vanha rajahdys-avain.
local M = {}
local C, K
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local emitterit = {}
local seurattavat = {}
local luodut = {}
local kelluvat = {}
local filtteri = {}
local saa, sumu

local function kansio()
	local f = workspace:FindFirstChild("ElokuvaTilapaiset")
	if not f then
		f = Instance.new("Folder")
		f.Name = "ElokuvaTilapaiset"
		f.Parent = workspace
	end
	return f
end

local function ns(v, kerroin)
	kerroin = kerroin or 1
	if type(v) == "number" then return NumberSequence.new(v * kerroin) end
	if type(v[1]) == "table" then
		local kp = {}
		for _, x in ipairs(v) do table.insert(kp, NumberSequenceKeypoint.new(x[1], x[2] * kerroin)) end
		return NumberSequence.new(kp)
	end
	return NumberSequence.new(v[1] * kerroin, (v[2] or v[1]) * kerroin)
end

local function nr(v, kerroin)
	kerroin = kerroin or 1
	if type(v) == "number" then return NumberRange.new(v * kerroin) end
	return NumberRange.new(v[1] * kerroin, (v[2] or v[1]) * kerroin)
end

local function cs(v)
	if typeof(v) == "Color3" then return ColorSequence.new(v) end
	if type(v) == "table" then
		local lista = {}
		for _, x in ipairs(v) do table.insert(lista, C.vari(x, Color3.new(1, 1, 1))) end
		if #lista == 1 then return ColorSequence.new(lista[1]) end
		local kp = {}
		for i, c in ipairs(lista) do table.insert(kp, ColorSequenceKeypoint.new((i - 1) / (#lista - 1), c)) end
		return ColorSequence.new(kp)
	end
	return ColorSequence.new(C.vari(v, Color3.new(1, 1, 1)))
end

local function ankkuri(pos, koko)
	local p = Instance.new("Part")
	p.Name = "ElokuvaEfekti"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = koko or Vector3.new(0.4, 0.4, 0.4)
	p.CFrame = CFrame.new(pos)
	p.Parent = kansio()
	table.insert(luodut, p)
	return p
end

-- palauttaa sijainnin, seurattavan osan ja siirron (kohta: "jalat" | "keski" | "paa")
local function sijainti(kohde, kohta)
	if kohde == nil then
		local cf = C.cam.CFrame
		return cf.Position + cf.LookVector * 10
	end
	if typeof(kohde) == "Vector3" then return kohde end
	if typeof(kohde) == "CFrame" then return kohde.Position end
	local o = kohde
	if type(kohde) == "string" then o = C.etsi(kohde) or C.etsiOsa(kohde) end
	if typeof(o) ~= "Instance" then error("efekti: paikkaa '" .. tostring(kohde) .. "' ei löydy") end
	if o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") and C.juuri(o) then
		local r = C.juuri(o)
		local _, jalat = C.hahmonMitat(o)
		if kohta == "jalat" then
			local dy = jalat + 0.1 - r.Position.Y
			return r.Position + Vector3.new(0, dy, 0), r, Vector3.new(0, dy, 0), o
		elseif kohta == "paa" then
			local head = o:FindFirstChild("Head") or r
			return head.Position, head, Vector3.zero, o
		end
		return r.Position, r, Vector3.zero, o
	end
	if o:IsA("BasePart") and o.Parent and o.Parent.Name == "Pisteet" then
		local pohja = o.Position - Vector3.new(0, o.Size.Y / 2, 0)
		if kohta == "jalat" then return pohja + Vector3.new(0, 0.1, 0) end
		if kohta == "paa" then return pohja + Vector3.new(0, 5, 0) end
		return pohja + Vector3.new(0, 2.5, 0)
	end
	local p = C.paikka(o)
	if not p then error("efekti: paikkaa '" .. tostring(kohde) .. "' ei löydy") end
	return p
end
M.sijainti = sijainti

local function seuraa(p, osa, siirto)
	if osa then seurattavat[p] = { osa = osa, siirto = siirto or Vector3.zero } end
end

local function teeEmitteri(spec, vari, koko, parent)
	local e = Instance.new("ParticleEmitter")
	e.Texture = K.TEKSTUURIT[spec.tekstuuri or "sparkles"] or spec.tekstuuri
	e.Color = cs(vari or spec.vari or Color3.new(1, 1, 1))
	e.Size = ns(spec.koko or 1, koko)
	e.Transparency = ns(spec.lapi or { 0, 1 })
	e.Lifetime = nr(spec.elinika or 1)
	e.Speed = nr(spec.nopeus or 5, koko)
	local lev = spec.levinta or { 0, 0 }
	e.SpreadAngle = Vector2.new(lev[1], lev[2] or lev[1])
	e.Acceleration = (spec.kiihtyvyys or Vector3.zero) * koko
	e.Drag = spec.vastus or 0
	e.LightEmission = spec.valo or 0
	e.LightInfluence = spec.valo and 0 or 1
	e.Rotation = nr(spec.kierto or 0)
	e.RotSpeed = nr(spec.kiertonopeus or 0)
	e.EmissionDirection = Enum.NormalId[spec.suunta or "Top"]
	if spec.litistys then e.Squash = ns(spec.litistys) end
	e.Rate = 0
	e.Enabled = false
	e.TimeScale = math.clamp(C.kello.skaala, 0, 1)
	e.Parent = parent
	table.insert(emitterit, e)
	return e
end

local function elinMax(spec)
	local l = spec.elinika or 1
	return type(l) == "number" and l or (l[2] or l[1])
end

local function partikkelit(spec, kohde, ev)
	local koko = ev.koko or 1
	local kohta = spec.kohta or (((spec.korkeus or 0) < 0) and "jalat") or "keski"
	local pos, osa, siirto = sijainti(kohde, kohta)
	local p = ankkuri(pos, (spec.alue or Vector3.new(0.5, 0.5, 0.5)) * koko)
	local lista = {}
	if spec.varit and not ev.vari then
		for _, v in ipairs(spec.varit) do table.insert(lista, teeEmitteri(spec, C.vari(v), koko, p)) end
	else
		table.insert(lista, teeEmitteri(spec, ev.vari and C.vari(ev.vari) or nil, koko, p))
	end
	if spec.valonvari then
		local l = Instance.new("PointLight")
		l.Color = spec.valonvari
		l.Brightness = 2
		l.Range = 10 * koko
		l.Parent = p
	end
	local kerroin = tonumber(ev.maara) or 1
	if spec.tiheys then
		for _, e in ipairs(lista) do
			e.Rate = spec.tiheys * kerroin / #lista
			e.Enabled = true
		end
		seuraa(p, osa, siirto)
		C.viive(ev.kesto or spec.kesto or 2, function()
			for _, e in ipairs(lista) do e.Enabled = false end
			C.viive(elinMax(spec) + 0.2, function()
				seurattavat[p] = nil
				p:Destroy()
			end)
		end)
	else
		local n = math.max(1, math.floor((spec.maara or 20) * kerroin / #lista))
		for _, e in ipairs(lista) do e:Emit(n) end
		C.viive(elinMax(spec) + 0.3, function() p:Destroy() end)
	end
	return p
end

---------------------------------------------------------------- kelluvat emojit
local function pg() return C.player:FindFirstChildOfClass("PlayerGui") end

local function kellujat(spec, kohde, ev)
	local pos, osa = sijainti(kohde, "paa")
	local ank = osa
	if not ank then ank = ankkuri(pos) end
	local n = tonumber(ev.maara) or spec.maara or 1
	local kesto = ev.kesto or 1.6
	local koko = ev.koko or 1
	local rnd = Random.new(n * 13 + #tostring(spec[1]))
	for i = 1, n do
		local bb = Instance.new("BillboardGui")
		bb.Name = "ElokuvaKelluja"
		bb.Adornee = ank
		bb.AlwaysOnTop = true
		bb.LightInfluence = 0
		bb.Size = UDim2.fromScale(1.1 * koko, 1.1 * koko)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromScale(1, 1)
		l.TextScaled = true
		l.Text = spec[1]
		l.Font = Enum.Font.GothamBold
		l.TextTransparency = 1
		l.Parent = bb
		bb.Parent = pg()
		table.insert(kelluvat, { bb = bb, l = l, liike = spec.liike or "nousee", alku = os.clock() + (i - 1) * 0.15, kesto = kesto,
			i = i, n = n, x = rnd:NextNumber(-0.8, 0.8), koko = koko })
	end
end

local function paivitaKelluvat()
	local nyt = os.clock()
	local i = 1
	while i <= #kelluvat do
		local k = kelluvat[i]
		local t = nyt - k.alku
		if not k.bb.Parent or t > k.kesto then
			if k.bb.Parent then k.bb:Destroy() end
			table.remove(kelluvat, i)
		else
			if t >= 0 then
				local s = t / k.kesto
				local lapi = (s < 0.15 and (1 - s / 0.15)) or (s > 0.75 and ((s - 0.75) / 0.25)) or 0
				k.l.TextTransparency = lapi
				if k.liike == "nousee" then
					k.bb.StudsOffsetWorldSpace = Vector3.new(k.x, 1.2 + s * 2.2, 0)
				elseif k.liike == "kiertaa" then
					local a = t * 4 + (k.i / k.n) * math.pi * 2
					k.bb.StudsOffsetWorldSpace = Vector3.new(math.cos(a) * 1.1, 0.9 + math.sin(t * 6) * 0.05, math.sin(a) * 1.1)
				elseif k.liike == "valuu" then
					k.bb.StudsOffsetWorldSpace = Vector3.new(0.65, 0.45 - s * 0.6, 0)
				else
					k.bb.StudsOffsetWorldSpace = Vector3.new(0.8, 0.9, 0)
					k.bb.Size = UDim2.fromScale(1.1 * k.koko * (1 + 0.15 * math.sin(t * 12)), 1.1 * k.koko * (1 + 0.15 * math.sin(t * 12)))
				end
			end
			i += 1
		end
	end
end

---------------------------------------------------------------- erikoisefektit
local ERIKOIS = {}

local function rengas(pos, koko, vari, kesto, paksuus)
	local ank = ankkuri(pos)
	local bb = Instance.new("BillboardGui")
	bb.Name = "ElokuvaRengasAalto"
	bb.Adornee = ank
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.Size = UDim2.fromScale(0.5, 0.5)
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundTransparency = 1
	f.Parent = bb
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = f
	local st = Instance.new("UIStroke") st.Color = vari st.Thickness = paksuus or 14 st.Parent = f
	bb.Parent = pg()
	local info = TweenInfo.new(kesto, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(bb, info, { Size = UDim2.fromScale(koko, koko) }):Play()
	TweenService:Create(st, info, { Thickness = 1, Transparency = 1 }):Play()
	task.delay(kesto + 0.05, function() bb:Destroy() end)
end

ERIKOIS.shokkiaalto = function(kohde, ev)
	local pos = sijainti(kohde, "keski")
	rengas(pos, 14 * (ev.koko or 1), C.vari(ev.vari, Color3.new(1, 1, 1)), ev.kesto or 0.45)
end

ERIKOIS.rajahdys = function(kohde, ev)
	local koko = ev.koko or 1
	local pos = sijainti(kohde, "keski")
	local p = ankkuri(pos)
	local valo = Instance.new("PointLight")
	valo.Color = Color3.fromRGB(255, 170, 70)
	valo.Brightness = 8
	valo.Range = 30 * koko
	valo.Parent = p
	C.tween(function(v) valo.Brightness = v end, 8, 0, 0.5, "Quad")
	local ydin = teeEmitteri({ tekstuuri = "core", vari = { Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 90, 20) }, koko = { 3, 8 }, lapi = { 0, 1 },
		elinika = { 0.3, 0.6 }, nopeus = { 5, 12 }, levinta = { 180, 180 }, valo = 1, kierto = { 0, 360 }, kiertonopeus = { -90, 90 } }, nil, koko, p)
	local savu = teeEmitteri({ tekstuuri = "esmoke", vari = { Color3.fromRGB(90, 85, 80), Color3.fromRGB(40, 40, 40) }, koko = { 4, 10 }, lapi = { 0.1, 1 },
		elinika = { 1.2, 2 }, nopeus = { 6, 12 }, levinta = { 180, 180 }, vastus = 3, kiihtyvyys = Vector3.new(0, 3, 0), kierto = { 0, 360 },
		kiertonopeus = { -40, 40 } }, nil, koko, p)
	local kip = teeEmitteri({ tekstuuri = "firesparks", vari = { Color3.fromRGB(255, 230, 120) }, koko = { 0.5, 0 }, elinika = { 0.4, 0.9 },
		nopeus = { 25, 45 }, levinta = { 180, 180 }, kiihtyvyys = Vector3.new(0, -35, 0), valo = 1 }, nil, koko, p)
	ydin:Emit(22)
	savu:Emit(26)
	kip:Emit(40)
	rengas(pos, 18 * koko, Color3.fromRGB(255, 220, 160), 0.4, 18)
	if C.Kamera then C.Kamera.heilunta(2.5 * math.min(2, koko), 0.55) end
	if ev.valahdys ~= false then C.Ruutu.haivytys("valahdys", 0.25, Color3.fromRGB(255, 230, 180)) end
	C.viive(2.3, function() p:Destroy() end)
end

ERIKOIS.salama = function(kohde, ev)
	local pos = sijainti(kohde, "jalat")
	local rnd = Random.new(math.floor(pos.X * 7 + pos.Z * 13))
	local alku = pos + Vector3.new(rnd:NextNumber(-8, 8), 70, rnd:NextNumber(-8, 8))
	local malli = Instance.new("Model")
	malli.Name = "ElokuvaSalama"
	local vari = C.vari(ev.vari, Color3.fromRGB(200, 225, 255))
	local function haara(a, b, osia, paksuus)
		local prev = a
		for i = 1, osia do
			local t = i / osia
			local p = a:Lerp(b, t)
			if i < osia then p += Vector3.new(rnd:NextNumber(-2.5, 2.5), 0, rnd:NextNumber(-2.5, 2.5)) end
			local seg = Instance.new("Part")
			seg.Anchored = true seg.CanCollide = false seg.CanQuery = false seg.CanTouch = false seg.CastShadow = false
			seg.Material = Enum.Material.Neon
			seg.Color = vari
			seg.Size = Vector3.new(paksuus, paksuus, (p - prev).Magnitude)
			seg.CFrame = CFrame.lookAt((prev + p) / 2, p)
			seg.Parent = malli
			prev = p
		end
	end
	haara(alku, pos, 12, 0.35)
	for _ = 1, 2 do
		local k = alku:Lerp(pos, rnd:NextNumber(0.3, 0.6))
		haara(k, k + Vector3.new(rnd:NextNumber(-12, 12), -rnd:NextNumber(10, 20), rnd:NextNumber(-12, 12)), 5, 0.18)
	end
	local valo = Instance.new("PointLight")
	valo.Color = vari valo.Brightness = 10 valo.Range = 40
	local p = ankkuri(pos + Vector3.new(0, 3, 0))
	valo.Parent = p
	malli.Parent = kansio()
	table.insert(luodut, malli)
	C.Ruutu.haivytys("valahdys", 0.35, Color3.fromRGB(215, 230, 255))
	if C.Kamera then C.Kamera.heilunta(1.2, 0.3) end
	task.spawn(function()
		for i = 1, 4 do
			task.wait(0.05)
			for _, s in ipairs(malli:GetChildren()) do s.Transparency = (i % 2 == 1) and 0.7 or 0 end
		end
		task.wait(0.08)
		malli:Destroy()
		p:Destroy()
	end)
end

ERIKOIS.kyyneleet = function(kohde, ev)
	local _, head = sijainti(kohde, "paa")
	if not head then error("kyyneleet: anna hahmo") end
	local kesto = ev.kesto or 2
	for _, x in ipairs({ -0.22, 0.22 }) do
		local p = ankkuri(head.Position)
		local e = teeEmitteri({ tekstuuri = "sparkles", vari = { Color3.fromRGB(120, 190, 255) }, koko = { 0.18, 0.12 }, lapi = { 0.1, 0.6 },
			elinika = { 0.6, 0.9 }, nopeus = { 0.5, 1.5 }, suunta = "Bottom", levinta = { 15, 15 }, kiihtyvyys = Vector3.new(0, -14, 0) }, nil, 1, p)
		e.Rate = 14
		e.Enabled = true
		seurattavat[p] = { osa = head, cf = CFrame.new(x, 0.05, -0.55) }
		C.viive(kesto, function()
			e.Enabled = false
			C.viive(1, function() seurattavat[p] = nil p:Destroy() end)
		end)
	end
end

-- anime-tyylinen iskuruutu: kaksi kontrastista mustavalkoista ruutua (tumma, vaalea); reaaliaikaa, toimii pysäytyksessä
ERIKOIS.iskuruutu = function(_, ev)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ElokuvaIskuruutu"
	cc.Saturation = -1
	cc.Contrast = 1
	cc.Brightness = -0.25
	cc.TintColor = C.vari(ev.vari, Color3.new(1, 1, 1))
	cc.Parent = Lighting
	table.insert(luodut, cc)
	local kesto = ev.kesto or 0.14
	task.delay(kesto * 0.45, function()
		if cc.Parent then cc.Brightness = 0.3 end
	end)
	task.delay(kesto, function() cc:Destroy() end)
end

ERIKOIS.valahdys = function(_, ev) C.Ruutu.haivytys("valahdys", ev.kesto or 0.3, ev.vari) end
ERIKOIS.rewind = function(_, ev) C.Ruutu.rewind(ev.kesto) end
ERIKOIS.vinjetti = function(_, ev) C.Ruutu.vinjetti(ev.kesto, ev.voima) end
ERIKOIS.vinjetti_pois = function() C.Ruutu.vinjettiPois() end
-- iskuruutu (impact frame): 2–3 ruudun mustavalko-/kontrastivälähdys + tärähdys, anime-/taistelushortsien tyyliin
ERIKOIS.iskuruutu = function(_, ev)
	if C.esikelaus then return end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ElokuvaIskuruutu"
	cc.Saturation, cc.Contrast, cc.Brightness = -1, 2.5, 0.15
	cc.Parent = Lighting
	local kesto = ev.kesto or 0.14
	local vari = ev.vari and C.vari(ev.vari) or nil
	task.delay(kesto * 0.4, function()
		if not cc.Parent then return end
		cc.Brightness, cc.Contrast = -0.35, 3
		cc.TintColor = vari or Color3.fromRGB(255, 70, 70)
	end)
	task.delay(kesto, function() cc:Destroy() end)
	if C.Kamera and C.Kamera.heilunta then C.Kamera.heilunta(ev.voima or 1.8, 0.3) end
	if C.Ruutu and C.Ruutu.vauhtiviivat then C.Ruutu.vauhtiviivat({ vauhtiviivat = true, kesto = kesto + 0.12, vari = "musta", voima = 1.2, maara = 36 }) end
end
-- glitch: digitaalinen häiriö (siirtyvät kaistaleet, värivälähdykset, tärinä) – anomalia-, kauhu- ja "järjestelmävirhe"-hetkiin
ERIKOIS.glitch = function(_, ev)
	if C.esikelaus then return end
	C.Ruutu.glitch(ev.kesto, ev.voima)
	if C.Kamera and C.Kamera.heilunta then C.Kamera.heilunta(1.2 * (ev.voima or 1), ev.kesto or 0.45) end
end
M.ERIKOIS = ERIKOIS

function M.aja(nimi, kohde, ev)
	ev = ev or {}
	if ERIKOIS[nimi] then return ERIKOIS[nimi](kohde, ev) end
	local spec = K.PARTIKKELIT[nimi]
	if spec then return partikkelit(spec, kohde, ev) end
	local kel = K.KELLUJAT[nimi]
	if kel then return kellujat(kel, kohde, ev) end
	error("tuntematon efekti: " .. tostring(nimi))
end

function M.onEfekti(nimi)
	return ERIKOIS[nimi] ~= nil or K.PARTIKKELIT[nimi] ~= nil or K.KELLUJAT[nimi] ~= nil
end

---------------------------------------------------------------- filtterit
local function asetaFiltteri(ev)
	local nimi = ev.filtteri
	local spec = (nimi == false or nimi == "pois") and K.FILTTERIT.normaali or K.FILTTERIT[nimi]
	if not spec then error("tuntematon filtteri: " .. tostring(nimi)) end
	local kesto = ev.kesto or 0.3
	if not (filtteri.cc and filtteri.cc.Parent) then
		filtteri.cc = Instance.new("ColorCorrectionEffect")
		filtteri.cc.Name = "ElokuvaFiltteri"
		filtteri.cc.Parent = Lighting
		filtteri.blur = Instance.new("BlurEffect")
		filtteri.blur.Name = "ElokuvaFiltteriBlur"
		filtteri.blur.Size = 0
		filtteri.blur.Parent = Lighting
		filtteri.bloom = Instance.new("BloomEffect")
		filtteri.bloom.Name = "ElokuvaFiltteriBloom"
		filtteri.bloom.Intensity = 0
		filtteri.bloom.Size = 30
		filtteri.bloom.Threshold = 0.85
		filtteri.bloom.Parent = Lighting
	end
	local info = TweenInfo.new(kesto, Enum.EasingStyle.Sine)
	TweenService:Create(filtteri.cc, info, {
		Brightness = spec.Brightness or 0, Contrast = spec.Contrast or 0, Saturation = spec.Saturation or 0,
		TintColor = spec.TintColor or Color3.new(1, 1, 1),
	}):Play()
	TweenService:Create(filtteri.blur, info, { Size = spec.sumennus or 0 }):Play()
	TweenService:Create(filtteri.bloom, info, { Intensity = spec.bloom or 0 }):Play()
	if filtteri.vinjetti and filtteri.vinjetti.Parent then filtteri.vinjetti:Destroy() end
	filtteri.vinjetti = spec.vinjetti and C.Ruutu.vinjetti(nil, spec.vinjetti) or nil
	if ev.pois then
		local oma = {}
		filtteri.id = oma
		C.viive(ev.pois, function()
			if filtteri.id == oma then asetaFiltteri({ filtteri = false, kesto = 0.25 }) end
		end, true)
	else
		filtteri.id = nil
	end
end

M.asetaFiltteri = asetaFiltteri

---------------------------------------------------------------- sää ja sumu
local function asetaSaa(ev)
	if saa then saa.p:Destroy() saa = nil end
	if ev.saa == false or ev.saa == "pois" then return end
	local p = ankkuri(C.cam.CFrame.Position + Vector3.new(0, 25, 0), Vector3.new(70, 1, 70))
	local voima = ev.voima or 1
	local e
	if ev.saa == "sade" then
		e = teeEmitteri({ tekstuuri = "sparkles", vari = { Color3.fromRGB(190, 205, 225) }, koko = { 0.12, 0.12 }, lapi = { 0.35, 0.35 },
			elinika = { 0.6, 0.8 }, nopeus = { 60, 75 }, suunta = "Bottom", levinta = { 3, 3 }, litistys = 2.5 }, nil, 1, p)
		e.Orientation = Enum.ParticleOrientation.VelocityParallel
		e.Rate = 700 * voima
	elseif ev.saa == "lumi" then
		e = teeEmitteri({ tekstuuri = "sparkles", vari = { Color3.new(1, 1, 1) }, koko = { 0.25, 0.25 }, lapi = { 0.1, 0.4 },
			elinika = { 6, 8 }, nopeus = { 3, 6 }, suunta = "Bottom", levinta = { 30, 30 }, kiihtyvyys = Vector3.new(1, 0, 0.5),
			kiertonopeus = { -60, 60 } }, nil, 1, p)
		e.Rate = 180 * voima
	else
		error("tuntematon sää: " .. tostring(ev.saa) .. " (sade/lumi/false)")
	end
	e.Enabled = true
	saa = { p = p, e = e }
end

local function asetaSumu(ev)
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	if not sumu then
		if not atm then
			atm = Instance.new("Atmosphere")
			atm.Density = 0
			atm.Parent = Lighting
			sumu = { atm = atm, luotu = true }
		else
			sumu = { atm = atm, Density = atm.Density, Haze = atm.Haze, Color = atm.Color }
		end
	end
	local pois = ev.sumu == false
	local tavoite = pois and (sumu.Density or 0) or ev.sumu
	if ev.vari then atm.Color = C.vari(ev.vari, atm.Color) end
	TweenService:Create(sumu.atm, TweenInfo.new(ev.kesto or 1.5), { Density = tavoite, Haze = pois and (sumu.Haze or 0) or math.max(sumu.atm.Haze, 1.5) }):Play()
end

---------------------------------------------------------------- valaistus (tunnelmat) ja kasvovalot
local valo -- { alkup = { [olio] = { ominaisuus = arvo } }, luodut = {}, tw }
local VALO_OM = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation", "EnvironmentDiffuseScale",
	"EnvironmentSpecularScale", "ShadowSoftness", "GeographicLatitude" }
local VALO_OSAT = { atmosfaari = "Atmosphere", bloom = "BloomEffect", auringonsateet = "SunRaysEffect", savy = "ColorCorrectionEffect" }

local function arvoksi(v)
	if type(v) == "table" then return Color3.fromRGB(v[1], v[2], v[3]) end
	return v
end

-- nimi: Kirjasto.VALAISTUKSET-nimi tai taulu. kesto = siirtymä (kohtausaika). pysyva = Edit-tilan käyttö (ei palautusta).
function M.asetaValaistus(nimi, kesto, pysyva, ohitaKello)
	local spec = type(nimi) == "table" and nimi or K.VALAISTUKSET[nimi]
	if not spec then error("tuntematon valaistus: " .. tostring(nimi)) end
	if not pysyva and not valo then valo = { alkup = {}, luodut = {} } end
	local muutokset = {}
	local function muuta(olio, om, arvo)
		if arvo == nil then return end
		if valo and not pysyva then
			valo.alkup[olio] = valo.alkup[olio] or {}
			if valo.alkup[olio][om] == nil then valo.alkup[olio][om] = olio[om] end
		end
		table.insert(muutokset, { olio, om, olio[om], arvoksi(arvo) })
	end
	for _, om in ipairs(VALO_OM) do
		if not (om == "ClockTime" and ohitaKello) then muuta(Lighting, om, spec[om]) end
	end
	for avain, luokka in pairs(VALO_OSAT) do
		local o = spec[avain]
		if o then
			local nimiO = (pysyva and "Elokuva_" or "ElokuvaValo_") .. luokka
			local olio = Lighting:FindFirstChild(nimiO)
			-- käytä paikan omaa efektiä (esim. käyttäjän Bloom), ettei kaksi bloomia kasaudu ja kuva ylivalotu
			if not olio then
				for _, e in ipairs(Lighting:GetChildren()) do
					if e.ClassName == luokka and not e.Name:find("^ElokuvaFiltteri") then olio = e break end
				end
			end
			if not olio then
				olio = Instance.new(luokka)
				olio.Name = nimiO
				if luokka == "BloomEffect" then olio.Intensity, olio.Size, olio.Threshold = 0, 24, 2 end
				if luokka == "SunRaysEffect" then olio.Intensity = 0 end
				if luokka == "Atmosphere" then olio.Density = 0 end
				olio.Parent = Lighting
				if valo and not pysyva then table.insert(valo.luodut, olio) end
			end
			for om, arvo in pairs(o) do muuta(olio, om, arvo) end
		end
	end
	if valo then C.peru(valo.tw) end
	-- elokuvamainen reunojen tummennus (vain ajossa)
	if valo and not pysyva and C.Ruutu and C.ui.ruutu then
		if valo.vinj and valo.vinj.Parent then valo.vinj:Destroy() end
		valo.vinj = spec.vinjetti and C.Ruutu.vinjetti(nil, spec.vinjetti) or nil
	end
	local function aseta(e)
		for _, x in ipairs(muutokset) do
			local olio, om, a, b = x[1], x[2], x[3], x[4]
			if om == "ClockTime" then
				local d = ((b - a + 12) % 24) - 12 -- lyhin reitti vuorokauden ympäri
				olio[om] = (a + d * e) % 24
			else
				olio[om] = C.lerp(a, b, e)
			end
		end
	end
	if not kesto or kesto <= 0 then
		aseta(1)
	else
		local tw = C.tween(aseta, 0, 1, kesto, "Sine")
		if valo then valo.tw = tw end
	end
end

local function palautaValaistus()
	if not valo then return end
	C.peru(valo.tw)
	for olio, arvot in pairs(valo.alkup) do
		if olio.Parent or olio == Lighting then
			for om, v in pairs(arvot) do pcall(function() olio[om] = v end) end
		end
	end
	for _, o in ipairs(valo.luodut) do o:Destroy() end
	if valo.vinj and valo.vinj.Parent then valo.vinj:Destroy() end
	valo = nil
end

-- kasvovalo: pehmeä täytevalo kasvojen eteen + viileä reunavalo takaa (hahmo irtoaa taustasta)
local kasvovalot, kasvovaloAika, kasvovaloVaroitus = {}, -math.huge, false
local function tasaaKasvovalot()
	if C.aika()-kasvovaloAika < 0.1 then return end
	kasvovaloAika = C.aika()
	local paat = {}
	for l,s in pairs(kasvovalot) do
		if not l.Parent or not s.head.Parent then kasvovalot[l] = nil else paat[s.head] = true end
	end
	for l,s in pairs(kasvovalot) do
		local n = 0
		for head in pairs(paat) do
			if (head.Position-s.head.Position).Magnitude <= l.Range*2 then n += 1 end
		end
		l.Brightness = s.kirkkaus/math.max(1,n)
		if n >= 5 and not kasvovaloVaroitus then
			kasvovaloVaroitus = true
			warn("Elokuva: lähekkäisten hahmojen kasvovalojen kirkkautta pienennettiin ("..n.." hahmoa)")
		end
	end
end
local function kasvovalo(m, v)
	local head = m:FindFirstChild("Head")
	if not head then return end
	for _, n in ipairs({ "ElokuvaKasvovalo", "ElokuvaReunavalo" }) do
		local o = head:FindFirstChild(n)
		if o then o:Destroy() end
	end
	if v == false then return end
	local o = type(v) == "table" and v or {}
	local k = head.Size.Y / 1.2
	local function tee(nimi, siirto, kirkkaus, kantama, vari)
		local a = Instance.new("Attachment")
		a.Name = nimi
		a.Position = siirto * k
		local l = Instance.new("PointLight")
		l.Brightness = kirkkaus
		l.Range = kantama * k
		l.Color = vari
		l.Shadows = false
		l.Parent = a
		a.Parent = head
		kasvovalot[l] = { head=head, kirkkaus=kirkkaus }
		table.insert(luodut, a)
	end
	tee("ElokuvaKasvovalo", Vector3.new(0.7, 0.5, -3.2), o.kirkkaus or 0.8, o.kantama or 7, C.vari(o.vari, Color3.fromRGB(255, 242, 228)))
	if o.reuna ~= false then
		tee("ElokuvaReunavalo", Vector3.new(-0.9, 1.8, 2.8), o.reunakirkkaus or 1.2, 5.5, C.vari(o.reunavari, Color3.fromRGB(185, 212, 255)))
	end
end

---------------------------------------------------------------- ääriviivat: sarjakuvamainen reunaviiva hahmoille (Highlight kamerassa, ei kopioidu klooneihin)
local aariviivat = {} -- m -> Highlight
local function aariviiva(m, v)
	local h = aariviivat[m]
	if v == false then
		if h then h:Destroy() end
		aariviivat[m] = nil
		return
	end
	if not (h and h.Parent) then
		local n = 0
		for _ in pairs(aariviivat) do n += 1 end
		if n >= 25 then
			warn("Elokuva: ääriviivoja voi olla enintään 25 (Robloxin Highlight-raja 31)")
			return
		end
		h = Instance.new("Highlight")
		h.Name = "ElokuvaAariviiva"
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.FillTransparency = 1
		h.Adornee = m
		h.Parent = C.cam
		aariviivat[m] = h
	end
	local o = type(v) == "table" and v or {}
	h.OutlineColor = C.vari(type(v) == "table" and o.vari or v, Color3.new(0, 0, 0))
	h.OutlineTransparency = o.lapinakyvyys or 0
end
M.aariviiva = aariviiva

---------------------------------------------------------------- init
function M.init(c)
	C = c
	K = C.K

	C.kun("paivitys", function()
		tasaaKasvovalot()
		for p, s in pairs(seurattavat) do
			if p.Parent and s.osa.Parent then
				if s.cf then p.CFrame = s.osa.CFrame * s.cf else p.CFrame = CFrame.new(s.osa.Position + s.siirto) end
			else
				seurattavat[p] = nil
			end
		end
		if saa and saa.p.Parent then saa.p.CFrame = CFrame.new(C.cam.CFrame.Position + Vector3.new(0, 25, 0)) end
		paivitaKelluvat()
	end)

	C.kun("skaala", function(s)
		local i = 1
		while i <= #emitterit do
			local e = emitterit[i]
			if e.Parent then
				e.TimeScale = math.clamp(s, 0, 1)
				i += 1
			else
				table.remove(emitterit, i)
			end
		end
	end)

	C.kun("palauta", function()
		table.clear(kasvovalot)
		kasvovaloAika, kasvovaloVaroitus = -math.huge, false
		for _, p in ipairs(luodut) do if p.Parent then p:Destroy() end end
		table.clear(luodut)
		table.clear(emitterit)
		table.clear(seurattavat)
		for _, k in ipairs(kelluvat) do if k.bb.Parent then k.bb:Destroy() end end
		table.clear(kelluvat)
		if saa then saa.p:Destroy() saa = nil end
		for _, n in ipairs({ "cc", "blur", "bloom" }) do
			if filtteri[n] then filtteri[n]:Destroy() end
		end
		filtteri = {}
		if sumu then
			if sumu.luotu then sumu.atm:Destroy()
			elseif sumu.atm.Parent then
				sumu.atm.Density = sumu.Density
				sumu.atm.Haze = sumu.Haze
				sumu.atm.Color = sumu.Color
			end
			sumu = nil
		end
		palautaValaistus()
		for _, h in pairs(aariviivat) do h:Destroy() end
		table.clear(aariviivat)
		for _, d in ipairs(Lighting:GetChildren()) do
			if d.Name == "ElokuvaIskuruutu" or d.Name == "ElokuvaGlitch" then d:Destroy() end
		end
		local f = workspace:FindFirstChild("ElokuvaTilapaiset")
		if f then f:ClearAllChildren() end
		local pgui = pg()
		for _, d in ipairs(pgui and pgui:GetChildren() or {}) do
			if d.Name == "ElokuvaKelluja" or d.Name == "ElokuvaRengasAalto" then d:Destroy() end
		end
	end)

	C.kun("aloita", function(kohtaus, as)
		if as.valaistus then M.asetaValaistus(as.valaistus, 0, false, type(as.kellonaika) == "number") end
		if as.kasvovalot then
			local fo = C.kansio("Hahmot")
			for _, m in ipairs(fo and fo:GetChildren() or {}) do
				if m:IsA("Model") then kasvovalo(m, as.kasvovalot) end
			end
		end
		if as.aariviivat then
			local fo = C.kansio("Hahmot")
			for _, m in ipairs(fo and fo:GetChildren() or {}) do
				if m:IsA("Model") then aariviiva(m, as.aariviivat) end
			end
		end
		if as.filtteri then asetaFiltteri({ filtteri = as.filtteri, kesto = 0 }) end
		if as.saa then asetaSaa({ saa = as.saa }) end
		if as.sumu then asetaSumu({ sumu = as.sumu, kesto = 0 }) end
	end)

	C.parametrit({ "paikka", "koko", "kesto", "vari", "maara", "pois", "rikas", "valahdys", "voima" })

	C.rekisteroi("efekti", function(ev) M.aja(ev.efekti, ev.paikka, ev) end)
	C.rekisteroiHahmo("efekti", function(m, ev) M.aja(ev.efekti, m, ev) end)
	C.rekisteroi("filtteri", asetaFiltteri)
	C.rekisteroi("saa", asetaSaa)
	C.rekisteroi("sumu", asetaSumu)
	C.rekisteroi("valaistus", function(ev) M.asetaValaistus(ev.valaistus, ev.kesto or 1.5) end)
	C.rekisteroiHahmo("kasvovalo", function(m, ev) kasvovalo(m, ev.kasvovalo) end)
	C.rekisteroiHahmo("aariviiva", function(m, ev) aariviiva(m, ev.aariviiva) end, { lisa = true })
	C.rekisteroi("rajahdys", function(ev)
		local pos = sijainti(ev.rajahdys, "keski")
		if ev.rikas then
			ERIKOIS.rajahdys(pos, ev)
		else
			local ex = Instance.new("Explosion")
			ex.Position = C.paikka(C.etsi(ev.rajahdys) or C.etsiOsa(ev.rajahdys)) or pos
			ex.BlastRadius = ev.koko or 8
			ex.BlastPressure = 0
			ex.DestroyJointRadiusPercent = 0
			ex.Parent = workspace
		end
	end)

	C.tarkistaja(function(ev, v)
		if type(ev.efekti) == "string" and not M.onEfekti(ev.efekti) then v("tuntematon efekti '" .. ev.efekti .. "'") end
		if ev.filtteri ~= nil and ev.filtteri ~= false and ev.filtteri ~= "pois" and not K.FILTTERIT[ev.filtteri] then
			v("tuntematon filtteri '" .. tostring(ev.filtteri) .. "'")
		end
		if ev.valaistus ~= nil and not (type(ev.valaistus) == "table" or K.VALAISTUKSET[ev.valaistus]) then
			v("tuntematon valaistus '" .. tostring(ev.valaistus) .. "'")
		end
		if ev.saa ~= nil and not (ev.saa == false or ev.saa == "pois" or ev.saa == "sade" or ev.saa == "lumi") then
			v("tuntematon sää '" .. tostring(ev.saa) .. "'")
		end
		if ev.efekti and ev.hahmo == nil and type(ev.paikka) == "string" and not (C.etsi(ev.paikka) or C.etsiOsa(ev.paikka)) then
			v("efekti: paikkaa '" .. ev.paikka .. "' ei löydy")
		end
		if type(ev.rajahdys) == "string" and not (C.etsi(ev.rajahdys) or C.etsiOsa(ev.rajahdys)) then
			v("rajahdys: '" .. ev.rajahdys .. "' ei löydy")
		end
	end)
end

return M
