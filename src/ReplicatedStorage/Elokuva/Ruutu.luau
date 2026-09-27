-- Elokuva.Ruutu – ruudun päälle tulevat asiat: tekstit (tyylit, kirjoituskone), otsikko, puhekuplat,
-- häivytykset, laskuri, korostus, rewind, vinjetti, välikortti, kuvat, emojit, vauhtiviivat, reaktiomerkit.
-- UI-ajat ovat reaaliaikaa (eivät hidastu).
local M = {}
local C
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")

local laskuriLabel, otsikkoLabel, viivat

local function ruutuKoko()
	local r = C.ui.ruutu
	if r then return r.AbsoluteSize end
	return C.cam.ViewportSize
end
M.ruutuKoko = ruutuKoko

local function pgui() return C.player:FindFirstChildOfClass("PlayerGui") end

local function fontti(n, oletus)
	local ok, f = pcall(function() return Enum.Font[n] end)
	return (n and ok and f) or oletus or Enum.Font.GothamBold
end

local function isoiksi(s)
	local out, i = {}, 1
	while true do
		local a, b = s:find("<[^>]*>", i)
		if not a then
			table.insert(out, s:sub(i):upper())
			break
		end
		table.insert(out, s:sub(i, a - 1):upper())
		table.insert(out, s:sub(a, b))
		i = b + 1
	end
	return table.concat(out)
end
M.isoiksi, M.fontti = isoiksi, fontti

local function kirjoituskone(l, nopeus)
	l.MaxVisibleGraphemes = 0
	task.spawn(function()
		local n, t0 = 0, os.clock()
		while l.Parent and l.MaxVisibleGraphemes ~= -1 do
			n = math.floor((os.clock() - t0) * (nopeus or 38))
			if n >= utf8.len(l.ContentText or l.Text) then
				l.MaxVisibleGraphemes = -1
				break
			end
			l.MaxVisibleGraphemes = n
			task.wait()
		end
	end)
end

---------------------------------------------------------------- GUI
local function teeGui(pysty)
	local ui = C.ui
	if ui.gui then ui.gui:Destroy() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ElokuvaGui"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50
	gui.Parent = C.player:WaitForChild("PlayerGui")

	local ruutu = Instance.new("Frame")
	ruutu.Name = "Ruutu"
	ruutu.BackgroundTransparency = 1
	ruutu.AnchorPoint = Vector2.new(0.5, 0.5)
	ruutu.Position = UDim2.fromScale(0.5, 0.5)
	ruutu.Size = UDim2.fromScale(1, 1)
	ruutu.ZIndex = 2
	ruutu.ClipsDescendants = true
	ruutu.Parent = gui

	if pysty then
		local ar = Instance.new("UIAspectRatioConstraint")
		ar.AspectRatio = 9 / 16
		ar.Parent = ruutu
		for _, puoli in ipairs({ 0, 1 }) do
			local palkki = Instance.new("Frame")
			palkki.BackgroundColor3 = Color3.new(0, 0, 0)
			palkki.BorderSizePixel = 0
			palkki.AnchorPoint = Vector2.new(puoli, 0)
			palkki.Position = UDim2.fromScale(puoli, 0)
			palkki.ZIndex = 40
			palkki.Parent = gui
			local function paivita()
				local w = (gui.AbsoluteSize.X - ruutu.AbsoluteSize.X) / 2
				palkki.Size = UDim2.new(0, math.max(0, math.ceil(w)), 1, 0)
			end
			ruutu:GetPropertyChangedSignal("AbsoluteSize"):Connect(paivita)
			paivita()
		end
	end

	local peite = Instance.new("Frame")
	peite.Name = "Peite"
	peite.Size = UDim2.fromScale(1, 1)
	peite.BorderSizePixel = 0
	peite.BackgroundColor3 = Color3.new(0, 0, 0)
	peite.BackgroundTransparency = 1
	peite.ZIndex = 20
	peite.Parent = gui
	ui.gui, ui.ruutu, ui.peite = gui, ruutu, peite
end

---------------------------------------------------------------- tekstit
local PAIKAT = { ylin = 0.075, yla = 0.165, keski = 0.5, ala = 0.78, alin = 0.88 }

-- o: teksti, kesto, paikka, koko, ylin, pop, tyyli, kirjoitus, vari
function M.teksti(o)
	local ty = C.K.TEKSTITYYLIT[o.tyyli or "tiktok"] or C.K.TEKSTITYYLIT.tiktok
	local teksti = tostring(o.teksti)
	if ty.isot then teksti = isoiksi(teksti) end
	local h = ruutuKoko().Y
	local paikka = o.paikka or ty.paikka or "ala"
	local y = type(paikka) == "number" and paikka or PAIKAT[paikka] or 0.78
	local l = Instance.new("TextLabel")
	l.Name = "Teksti"
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, y)
	local ts = h * 0.036 * (o.koko or 1) * (ty.koko or 1)
	local sk = math.max(1, ts / 100)
	l.Size = UDim2.fromScale(0.88 / sk, 0.3 / sk)
	l.RichText = true
	l.TextWrapped = true
	l.Font = fontti(ty.fontti)
	l.TextSize = math.floor(math.min(ts, 100))
	local us = Instance.new("UIScale")
	us.Scale = sk
	us.Parent = l
	l.TextColor3 = C.vari(o.vari, ty.vari or Color3.new(1, 1, 1))
	l.Text = teksti
	l.TextTransparency = 1
	l.ZIndex = o.ylin and 25 or 5
	local s
	if ty.reuna then
		s = Instance.new("UIStroke")
		s.Color = ty.reuna
		s.Thickness = math.max(2, h * 0.003 / sk) * (ty.paksuus or 1)
		s.Transparency = 1
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = l
	end
	if ty.tausta then
		l.BackgroundColor3 = ty.tausta
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromScale(1 / sk, 0.07 / sk * (o.koko or 1) * 1.6)
		l.TextWrapped = true
	end
	l.Parent = o.ylin and C.ui.gui or C.ui.ruutu
	local sisaan = TweenInfo.new(0.2)
	if o.pop or ty.pop then
		l.TextTransparency = 0
		if s then s.Transparency = 0 end
		if ty.tausta then l.BackgroundTransparency = 0.05 end
		us.Scale = sk * 1.8
		TweenService:Create(us, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Scale = sk }):Play()
	else
		TweenService:Create(l, sisaan, { TextTransparency = 0, BackgroundTransparency = ty.tausta and 0.05 or 1 }):Play()
		if s then TweenService:Create(s, sisaan, { Transparency = 0 }):Play() end
	end
	if o.kirjoitus or ty.kirjoitus then kirjoituskone(l) end
	local kesto = o.kesto or 3
	if kesto < math.huge then
		task.delay(math.max(0.3, kesto - 0.2), function()
			if not l.Parent then return end
			TweenService:Create(l, sisaan, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
			if s then TweenService:Create(s, sisaan, { Transparency = 1 }):Play() end
			task.wait(0.25)
			l:Destroy()
		end)
	end
	return l
end

local function haivytaPois(l)
	if not (l and l.Parent) then return end
	local s = l:FindFirstChildOfClass("UIStroke")
	TweenService:Create(l, TweenInfo.new(0.2), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
	if s then TweenService:Create(s, TweenInfo.new(0.2), { Transparency = 1 }):Play() end
	task.delay(0.25, function() l:Destroy() end)
end

function M.otsikko(ev)
	if ev.otsikko == false then
		haivytaPois(otsikkoLabel)
		otsikkoLabel = nil
		return
	end
	if otsikkoLabel then otsikkoLabel:Destroy() end
	otsikkoLabel = M.teksti({ teksti = ev.otsikko, kesto = math.huge, paikka = ev.paikka or "yla", koko = ev.koko or 1,
		tyyli = ev.tyyli, pop = ev.pop, vari = ev.vari, kirjoitus = ev.kirjoitus })
	otsikkoLabel.Name = "Otsikko"
end

---------------------------------------------------------------- puhekupla
function M.puhu(m, ev)
	local teksti = tostring(ev.puhu)
	local kesto = ev.kesto or 2
	if ev.tekstitys then
		M.teksti({ teksti = "<b>" .. (ev.nimi or m.Name) .. ":</b> " .. teksti, kesto = kesto, tyyli = "tekstitys", kirjoitus = ev.kirjoitus })
	else
		local head = m:FindFirstChild("Head") or C.juuri(m)
		if not head then return end
		for _, c in ipairs(pgui():GetChildren()) do
			if c.Name == "Kupla_" .. m.Name then c:Destroy() end
		end
		local rk = ruutuKoko()
		local fontSize = math.floor(rk.Y * 0.03 * (ev.huuto and 1.3 or 1) * (ev.koko or 1))
		local fnt = ev.ajatus and Enum.Font.SourceSansItalic or (ev.huuto and Enum.Font.GothamBlack or Enum.Font.GothamBold)
		local maxW = rk.X * 0.7
		local puhdas = (teksti:gsub("<[^>]*>", ""))
		local tk = TextService:GetTextSize(puhdas, fontSize, fnt, Vector2.new(maxW, 2000))
		local pad = fontSize * 0.7
		local w, hgt = tk.X + pad * 2, tk.Y + pad * 1.4

		local bb = Instance.new("BillboardGui")
		bb.Name = "Kupla_" .. m.Name
		bb.Adornee = head
		bb.AlwaysOnTop = true
		bb.LightInfluence = 0
		bb.Size = UDim2.fromOffset(w, hgt + (ev.ajatus and fontSize * 1.2 or 0))
		bb.StudsOffsetWorldSpace = Vector3.new(0, 1.9, 0)
		bb.ResetOnSpawn = false

		local f = Instance.new("TextLabel")
		f.Size = UDim2.new(1, 0, 0, hgt)
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Position = UDim2.fromScale(0.5, 0)
		f.BackgroundColor3 = ev.ajatus and Color3.fromRGB(235, 240, 250) or Color3.new(1, 1, 1)
		f.TextColor3 = ev.huuto and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(20, 20, 20)
		f.Font = fnt
		f.TextSize = fontSize
		f.TextWrapped = true
		f.RichText = true
		f.Text = teksti
		f.Parent = bb
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, math.floor(fontSize * (ev.ajatus and 1.2 or 0.6)))
		c.Parent = f
		local st = Instance.new("UIStroke")
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Thickness = ev.huuto and 4 or 2
		st.Color = ev.huuto and Color3.fromRGB(220, 20, 20) or Color3.fromRGB(40, 40, 40)
		st.Parent = f
		if ev.ajatus then
			for i, s in ipairs({ 0.45, 0.28 }) do
				local d = Instance.new("Frame")
				local r = fontSize * s
				d.Size = UDim2.fromOffset(r * 2, r * 2)
				d.AnchorPoint = Vector2.new(0.5, 0)
				d.Position = UDim2.new(0.5, -i * fontSize * 0.5, 0, hgt + (i - 1) * fontSize * 0.55 + 2)
				d.BackgroundColor3 = f.BackgroundColor3
				d.Parent = bb
				local dc = Instance.new("UICorner") dc.CornerRadius = UDim.new(0.5, 0) dc.Parent = d
				local ds = Instance.new("UIStroke") ds.ApplyStrokeMode = Enum.ApplyStrokeMode.Border ds.Thickness = 2 ds.Color = st.Color ds.Parent = d
			end
		end
		local sc = Instance.new("UIScale")
		sc.Scale = 0.3
		sc.Parent = f
		bb.Parent = pgui()
		TweenService:Create(sc, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		if ev.kirjoitus then kirjoituskone(f, 45) end
		if ev.huuto then
			task.spawn(function()
				local loppu = os.clock() + kesto
				while bb.Parent and os.clock() < loppu do
					f.Position = UDim2.new(0.5, math.random(-3, 3), 0, math.random(-2, 2))
					task.wait(0.03)
				end
			end)
		end
		task.delay(kesto, function()
			if not bb.Parent then return end
			TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 0 }):Play()
			task.wait(0.13)
			bb:Destroy()
		end)
	end
	if not ev.ajatus and C.asetukset.huulet ~= false and C.Ilmaisu and C.Ilmaisu.puhe then
		C.Ilmaisu.puhe(m, math.min(kesto * 0.85, 0.07 * #teksti + 0.3))
	end
end

---------------------------------------------------------------- häivytykset
function M.haivytys(tapa, kesto, vari)
	local peite = C.ui.peite
	kesto = kesto or 1
	if tapa == "auki" then
		peite.BackgroundTransparency = 0
		TweenService:Create(peite, TweenInfo.new(kesto), { BackgroundTransparency = 1 }):Play()
	elseif tapa == "mustaan" or tapa == "valkoiseen" then
		peite.BackgroundColor3 = C.vari(vari, tapa == "mustaan" and Color3.new(0, 0, 0) or Color3.new(1, 1, 1))
		TweenService:Create(peite, TweenInfo.new(kesto), { BackgroundTransparency = 0 }):Play()
	elseif tapa == "valahdys" then
		peite.BackgroundColor3 = C.vari(vari, Color3.new(1, 1, 1))
		peite.BackgroundTransparency = vari and 0.35 or 0
		TweenService:Create(peite, TweenInfo.new(kesto, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
	else
		error("tuntematon haivytys: " .. tostring(tapa))
	end
end

---------------------------------------------------------------- laskuri, korostus, rewind, vinjetti
function M.laskuri(teksti, vari)
	if teksti == false then
		if laskuriLabel then laskuriLabel:Destroy() laskuriLabel = nil end
		return
	end
	local h = ruutuKoko().Y
	if not laskuriLabel or not laskuriLabel.Parent then
		local l = Instance.new("TextLabel")
		l.Name = "Laskuri"
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(0.5, 0.245)
		l.Size = UDim2.fromOffset(h * 0.22, h * 0.045)
		l.BackgroundColor3 = Color3.new(0, 0, 0)
		l.BackgroundTransparency = 0.35
		l.Font = Enum.Font.GothamBlack
		l.TextSize = math.floor(h * 0.027)
		l.ZIndex = 6
		local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = l
		local st = Instance.new("UIStroke") st.Thickness = 3 st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border st.Parent = l
		local sc = Instance.new("UIScale") sc.Parent = l
		l.Parent = C.ui.ruutu
		laskuriLabel = l
	end
	local v = C.vari(vari, Color3.fromRGB(255, 205, 0))
	laskuriLabel.Text = tostring(teksti)
	laskuriLabel.TextColor3 = v
	laskuriLabel:FindFirstChildOfClass("UIStroke").Color = v
	local sc = laskuriLabel:FindFirstChildOfClass("UIScale")
	sc.Scale = 1.35
	TweenService:Create(sc, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

function M.korosta(nimi, teksti, kesto)
	local o = C.etsiMika(nimi)
	if not o then error("korostettavaa '" .. tostring(nimi) .. "' ei löydy") end
	local cf, koko
	if o:IsA("Model") then cf, koko = o:GetBoundingBox() else cf, koko = o.CFrame, o.Size end
	local d = math.max(koko.X, koko.Y, koko.Z)
	if o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") then d = koko.Y * 0.85 end
	d = math.clamp(d * 1.2, 1.5, 14)
	local ank = Instance.new("Part")
	ank.Name = "ElokuvaKorostus"
	ank.Anchored = true ank.CanCollide = false ank.CanQuery = false ank.CanTouch = false
	ank.Transparency = 1 ank.Size = Vector3.new(0.1, 0.1, 0.1) ank.CFrame = CFrame.new(cf.Position)
	ank.Parent = workspace
	local bb = Instance.new("BillboardGui")
	bb.Name = "ElokuvaRengas"
	bb.Adornee = ank bb.AlwaysOnTop = true bb.LightInfluence = 0 bb.Size = UDim2.fromScale(d, d)
	bb.Parent = pgui()
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5) ring.Position = UDim2.fromScale(0.5, 0.5) ring.Size = UDim2.fromScale(1, 1)
	ring.BackgroundTransparency = 1 ring.Parent = bb
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = ring
	local st = Instance.new("UIStroke") st.Color = Color3.fromRGB(255, 45, 45) st.Thickness = math.max(5, ruutuKoko().Y * 0.006) st.Parent = ring
	local sc = Instance.new("UIScale") sc.Scale = 1.8 sc.Parent = ring
	TweenService:Create(sc, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.spawn(function()
		task.wait(0.4)
		while bb.Parent do
			TweenService:Create(sc, TweenInfo.new(0.3, Enum.EasingStyle.Sine), { Scale = 1.12 }):Play()
			task.wait(0.3)
			if not bb.Parent then break end
			TweenService:Create(sc, TweenInfo.new(0.3, Enum.EasingStyle.Sine), { Scale = 1 }):Play()
			task.wait(0.3)
		end
	end)
	if teksti then M.teksti({ teksti = '<font color="#FF4A4A">🔴 ' .. teksti .. '</font>', kesto = kesto or 2, paikka = "ala" }) end
	task.delay(kesto or 2, function() bb:Destroy() ank:Destroy() end)
end

function M.rewind(kesto)
	local h = ruutuKoko().Y
	local f = Instance.new("Frame")
	f.Name = "Rewind" f.Size = UDim2.fromScale(1, 1) f.BackgroundColor3 = Color3.fromRGB(40, 60, 95)
	f.BackgroundTransparency = 0.8 f.BorderSizePixel = 0 f.ZIndex = 8 f.Parent = C.ui.ruutu
	for i = 0, 15 do
		local v = Instance.new("Frame")
		v.Size = UDim2.new(1, 0, 0, 2) v.Position = UDim2.fromScale(0, i / 16)
		v.BackgroundColor3 = Color3.new(1, 1, 1) v.BackgroundTransparency = 0.88 v.BorderSizePixel = 0 v.ZIndex = 8 v.Parent = f
	end
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1 t.Position = UDim2.fromScale(0.07, 0.285) t.Size = UDim2.fromScale(0.6, 0.05)
	t.TextXAlignment = Enum.TextXAlignment.Left t.Font = Enum.Font.GothamBlack t.Text = "⏪ REWIND"
	t.TextColor3 = Color3.new(1, 1, 1) t.TextSize = math.floor(h * 0.032) t.ZIndex = 9 t.Parent = f
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ElokuvaRewind" cc.Saturation = -0.75 cc.Contrast = 0.15 cc.TintColor = Color3.fromRGB(205, 220, 255)
	cc.Parent = Lighting
	task.spawn(function()
		while f.Parent do t.Visible = not t.Visible task.wait(0.28) end
	end)
	task.delay(kesto or 1.5, function() f:Destroy() cc:Destroy() end)
end

function M.vinjetti(kesto, voima)
	local f = Instance.new("Frame")
	f.Name = "Vinjetti" f.Size = UDim2.fromScale(1, 1) f.BackgroundTransparency = 1 f.ZIndex = 3 f.Parent = C.ui.ruutu
	local v = voima or 0.9
	local reunat = {
		{ UDim2.fromScale(1, 0.35), UDim2.fromScale(0, 0), 90 },
		{ UDim2.fromScale(1, 0.35), UDim2.fromScale(0, 0.65), -90 },
		{ UDim2.fromScale(0.35, 1), UDim2.fromScale(0, 0), 0 },
		{ UDim2.fromScale(0.35, 1), UDim2.fromScale(0.65, 0), 180 },
	}
	for _, r in ipairs(reunat) do
		local e = Instance.new("Frame")
		e.Size = r[1] e.Position = r[2] e.BackgroundColor3 = Color3.new(0, 0, 0) e.BorderSizePixel = 0 e.ZIndex = 3 e.Parent = f
		local g = Instance.new("UIGradient")
		g.Rotation = r[3]
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - v), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = e
	end
	if kesto then task.delay(kesto, function() f:Destroy() end) end
	return f
end

function M.vinjettiPois()
	for _, c in ipairs(C.ui.ruutu:GetChildren()) do
		if c.Name == "Vinjetti" then c:Destroy() end
	end
end

---------------------------------------------------------------- välikortti ("2 HOURS LATER...")
function M.valikortti(ev)
	local kesto = ev.kesto or 1.6
	local vari = C.vari(ev.vari, Color3.fromRGB(255, 200, 40))
	local f = Instance.new("Frame")
	f.Name = "Valikortti"
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = vari
	f.BorderSizePixel = 0
	f.ZIndex = 30
	f.Parent = C.ui.ruutu
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(vari:Lerp(Color3.new(1, 1, 1), 0.35), vari:Lerp(Color3.new(0, 0, 0), 0.25))
	g.Rotation = 90
	g.Parent = f
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, 0.5)
	l.Size = UDim2.fromScale(0.85, 0.25)
	l.Font = fontti(ev.fontti, Enum.Font.Bangers)
	l.TextScaled = true
	l.RichText = true
	l.Text = tostring(ev.valikortti)
	l.TextColor3 = C.vari(ev.tekstivari, Color3.new(1, 1, 1))
	l.ZIndex = 31
	l.Parent = f
	local st = Instance.new("UIStroke") st.Thickness = math.max(3, ruutuKoko().Y * 0.006) st.Parent = l
	local sc = Instance.new("UIScale") sc.Scale = 0.85 sc.Parent = l
	TweenService:Create(sc, TweenInfo.new(kesto, Enum.EasingStyle.Sine), { Scale = 1.05 }):Play()
	task.delay(kesto, function()
		if f.Parent then f:Destroy() end
	end)
end

---------------------------------------------------------------- kuvat ja emojit
local KUVAPAIKAT = { yla = 0.26, keski = 0.5, ala = 0.72 }
local function kuvaPaikka(p)
	if typeof(p) == "UDim2" then return p end
	if typeof(p) == "Vector2" then return UDim2.fromScale(p.X, p.Y) end
	return UDim2.fromScale(0.5, type(p) == "number" and p or KUVAPAIKAT[p or "keski"] or 0.5)
end

local function poppaa(obj, kesto, heilu)
	local sc = Instance.new("UIScale")
	sc.Scale = 0
	sc.Parent = obj
	TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if heilu then
		task.spawn(function()
			local t0 = os.clock()
			while obj.Parent do
				local t = os.clock() - t0
				obj.Rotation = math.sin(t * 3.2) * 6
				task.wait()
			end
		end)
	end
	if kesto and kesto < math.huge then
		task.delay(math.max(0.1, kesto - 0.15), function()
			if not obj.Parent then return end
			TweenService:Create(sc, TweenInfo.new(0.15), { Scale = 0 }):Play()
			task.wait(0.16)
			obj:Destroy()
		end)
	end
end

function M.kuva(ev)
	local img = Instance.new("ImageLabel")
	img.Name = "Kuva"
	img.BackgroundTransparency = 1
	local id = ev.kuva
	img.Image = tonumber(id) and ("rbxassetid://" .. id) or tostring(id)
	img.ScaleType = Enum.ScaleType.Fit
	img.SizeConstraint = Enum.SizeConstraint.RelativeXX
	img.Size = UDim2.fromScale(ev.koko or 0.45, ev.koko or 0.45)
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = kuvaPaikka(ev.paikka)
	img.ZIndex = 7
	img.Parent = C.ui.ruutu
	poppaa(img, ev.kesto or 2, ev.heilu)
end

function M.emoji(ev)
	local l = Instance.new("TextLabel")
	l.Name = "Emoji"
	l.BackgroundTransparency = 1
	l.Text = tostring(ev.emoji)
	l.TextScaled = true
	l.Font = Enum.Font.GothamBold
	l.SizeConstraint = Enum.SizeConstraint.RelativeXX
	l.Size = UDim2.fromScale(ev.koko or 0.35, ev.koko or 0.35)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = kuvaPaikka(ev.paikka)
	l.ZIndex = 7
	l.Parent = C.ui.ruutu
	poppaa(l, ev.kesto or 2, ev.heilu ~= false)
end

---------------------------------------------------------------- vauhtiviivat (anime)
function M.vauhtiviivat(ev)
	if viivat and viivat.f.Parent then viivat.f:Destroy() end
	viivat = nil
	if ev.vauhtiviivat == false then return end
	local f = Instance.new("Frame")
	f.Name = "Vauhtiviivat"
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundTransparency = 1
	f.ZIndex = 6
	f.Parent = C.ui.ruutu
	local vari = C.vari(ev.vari, Color3.new(1, 1, 1))
	local lista = {}
	local N = ev.maara or 40
	for i = 1, N do
		local l = Instance.new("Frame")
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.BorderSizePixel = 0
		l.BackgroundColor3 = vari
		l.ZIndex = 6
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.1) })
		g.Parent = l
		l.Parent = f
		table.insert(lista, { l = l, kulma = (i / N) * 360 })
	end
	viivat = { f = f, lista = lista, seur = 0, voima = ev.voima or 1 }
	if ev.kesto then
		local oma = viivat
		task.delay(ev.kesto, function()
			if oma.f.Parent then oma.f:Destroy() end
		end)
	end
end

local function paivitaViivat(dt)
	if not (viivat and viivat.f.Parent) then return end
	viivat.seur -= dt
	if viivat.seur > 0 then return end
	viivat.seur = 1 / 30
	local k = ruutuKoko()
	local diag = math.sqrt(k.X * k.X + k.Y * k.Y) / 2
	for _, v in ipairs(viivat.lista) do
		local a = math.rad(v.kulma + math.random(-40, 40) / 10)
		local pituus = diag * (0.25 + math.random() * 0.3) * viivat.voima
		local r0 = diag * (0.55 + math.random() * 0.3)
		local rc = r0 + pituus / 2
		v.l.Position = UDim2.new(0.5, math.cos(a) * rc, 0.5, math.sin(a) * rc)
		v.l.Size = UDim2.fromOffset(pituus, math.random(2, 7))
		v.l.Rotation = math.deg(a)
		v.l.Visible = math.random() > 0.15
	end
end

---------------------------------------------------------------- reaktiomerkki pään yläpuolelle
function M.reaktio(m, ev, onLisa)
	local head = m:FindFirstChild("Head") or C.juuri(m)
	if not head then return end
	local spec = C.K.REAKTIOT[ev.reaktio] or { tostring(ev.reaktio) }
	for _, c in ipairs(pgui():GetChildren()) do
		if c.Name == "Reaktio_" .. m.Name then c:Destroy() end
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "Reaktio_" .. m.Name
	bb.Adornee = head
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Size = UDim2.fromScale(2.2, 2.2)
	bb.StudsOffsetWorldSpace = Vector3.new(0.9, 1.9, 0)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.TextScaled = true
	l.Font = Enum.Font.LuckiestGuy
	l.Text = spec[1]
	l.TextColor3 = C.vari(spec[2], Color3.new(1, 1, 1))
	l.Parent = bb
	local st = Instance.new("UIStroke") st.Thickness = 3 st.Parent = l
	bb.Parent = pgui()
	poppaa(l, (not onLisa and ev.kesto) or 1.2, true)
	task.delay(((not onLisa and ev.kesto) or 1.2) + 0.3, function() if bb.Parent then bb:Destroy() end end)
end

---------------------------------------------------------------- init
function M.init(c)
	C = c
	C.ruutuKoko = ruutuKoko

	C.kun("valmistele", function(kohtaus, as)
		teeGui(as.pystyruutu ~= false)
		if as.aloitaMustasta ~= false then C.ui.peite.BackgroundTransparency = 0 end
	end)

	C.kun("palauta", function()
		laskuriLabel, otsikkoLabel, viivat = nil, nil, nil
		for _, d in ipairs(Lighting:GetChildren()) do if d.Name == "ElokuvaRewind" then d:Destroy() end end
		for _, d in ipairs(workspace:GetChildren()) do if d.Name == "ElokuvaKorostus" then d:Destroy() end end
		local pg = pgui()
		for _, d in ipairs(pg and pg:GetChildren() or {}) do
			if d.Name == "ElokuvaRengas" or d.Name:sub(1, 6) == "Kupla_" or d.Name:sub(1, 8) == "Reaktio_" then d:Destroy() end
		end
	end)

	C.kun("aloita", function(kohtaus, as)
		if as.otsikko then M.otsikko({ otsikko = as.otsikko, tyyli = as.otsikkotyyli }) end
	end)

	C.kun("paivitys", function(dts, dt) paivitaViivat(dt) end)

	C.parametrit({ "kesto", "paikka", "koko", "ylin", "pop", "tyyli", "kirjoitus", "vari", "tekstivari", "fontti",
		"huuto", "ajatus", "tekstitys", "nimi", "voima", "heilu", "maara", "teksti" })

	C.rekisteroiHahmo("puhu", function(m, ev) M.puhu(m, ev) end)
	C.rekisteroiHahmo("reaktio", function(m, ev, id, i, n, onLisa) M.reaktio(m, ev, onLisa) end, { lisa = true })

	C.rekisteroi("korosta", function(ev) M.korosta(ev.korosta, ev.teksti, ev.kesto) end, { prio = 5 })
	C.rekisteroi("laskuri", function(ev) M.laskuri(ev.laskuri, ev.vari) end)
	C.rekisteroi("otsikko", function(ev) M.otsikko(ev) end)
	C.rekisteroi("valikortti", function(ev) M.valikortti(ev) end)
	C.rekisteroi("kuva", function(ev) M.kuva(ev) end)
	C.rekisteroi("emoji", function(ev) M.emoji(ev) end)
	C.rekisteroi("vauhtiviivat", function(ev) M.vauhtiviivat(ev) end)
	C.rekisteroi("haivytys", function(ev) M.haivytys(ev.haivytys, ev.kesto, ev.vari) end)
	C.rekisteroi("teksti", function(ev)
		M.teksti({ teksti = ev.teksti, kesto = ev.kesto, paikka = ev.paikka, koko = ev.koko, ylin = ev.ylin, pop = ev.pop,
			tyyli = ev.tyyli, kirjoitus = ev.kirjoitus, vari = ev.vari })
	end, { prio = -5 })

	C.tarkistaja(function(ev, v)
		if ev.teksti and ev.tyyli and not ev.hahmo and not (ev.kamera or ev.zoomi) and type(ev.tyyli) == "string"
			and not C.K.TEKSTITYYLIT[ev.tyyli] and not pcall(function() return Enum.EasingStyle[ev.tyyli] end) then
			v("tuntematon tekstityyli '" .. ev.tyyli .. "'")
		end
		if ev.haivytys and not ({ auki = 1, mustaan = 1, valkoiseen = 1, valahdys = 1 })[ev.haivytys] then
			v("tuntematon haivytys '" .. tostring(ev.haivytys) .. "'")
		end
		if ev.korosta and not C.etsiMika(ev.korosta) then v("korosta: '" .. tostring(ev.korosta) .. "' ei löydy") end
	end)
end

return M
