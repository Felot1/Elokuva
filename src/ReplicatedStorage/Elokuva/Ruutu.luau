-- Elokuva.Ruutu – ruudun päälle tulevat asiat: tekstit (tyylit, kirjoituskone), otsikko, puhekuplat,
-- häivytykset, laskuri, korostus, rewind, vinjetti, välikortti, kuvat, emojit, vauhtiviivat, reaktiomerkit.
-- UI-ajat ovat reaaliaikaa (eivät hidastu).
local M = {}
local C
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")

local laskuriLabel, otsikkoLabel, viivat
local kaistat -- elokuvakaistat { yla, ala, korkeus }
local valvonta -- valvontakamerakehys { f, piste, nimi, kello, alku, t0, ampm }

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
-- asetukset.turvaalue: YouTube Shortsin painikkeet ja tekstit peittävät alareunan (~20 %), oikean reunan ja yläreunan
local PAIKAT_TURVA = { ylin = 0.1, yla = 0.175, keski = 0.5, ala = 0.7, alin = 0.76 }
local function turva() return C.asetukset.turvaalue end

-- o: teksti, kesto, paikka, koko, ylin, pop, tyyli, kirjoitus, vari
function M.teksti(o)
	local ty = C.K.TEKSTITYYLIT[o.tyyli or "tiktok"] or C.K.TEKSTITYYLIT.tiktok
	local teksti = tostring(o.teksti)
	if ty.isot then teksti = isoiksi(teksti) end
	local h = ruutuKoko().Y
	local paikka = o.paikka or ty.paikka or "ala"
	local y = type(paikka) == "number" and paikka or (turva() and PAIKAT_TURVA[paikka]) or PAIKAT[paikka] or 0.78
	local l = Instance.new("TextLabel")
	l.Name = "Teksti"
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, y)
	local ts = h * 0.036 * (o.koko or 1) * (ty.koko or 1)
	local sk = math.max(1, ts / 100)
	l.Size = UDim2.fromScale((turva() and 0.74 or 0.88) / sk, 0.3 / sk)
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

-- sanoittaiset tekstitykset: 1–4 sanaa kerrallaan, nykyinen sana korostettuna (retention-tyyli)
-- o: teksti, sanoittain = sanaa ryhmässä (true = 3), tahti = s/sana tai kesto = koko teksti, paikka, koko, tyyli, vari, korostus,
--    painotettu = true: kesto jaetaan sanoille pituuden mukaan (puheen tahti; kesto = puheen pituus)
function M.sanoittain(o)
	local sanat = {}
	for w in tostring(o.teksti):gmatch("%S+") do table.insert(sanat, w) end
	if #sanat == 0 then return end
	local ryhma = type(o.sanoittain) == "number" and o.sanoittain or 3
	local tahti = o.tahti or (o.kesto and o.kesto / (#sanat + 1)) or 0.32
	local kestot = {}
	if o.painotettu and o.kesto then
		local summa = 0
		for i, w in ipairs(sanat) do
			kestot[i] = #(w:gsub("<[^>]*>", ""):gsub("[^%w]", "")) + 2
			summa += kestot[i]
		end
		for i in ipairs(kestot) do kestot[i] = kestot[i] / summa * o.kesto end
		tahti = math.clamp(o.kesto / #sanat, 0.2, 0.5)
	end
	local korostus = o.korostus or "#FFE14D"
	local tyyliNimi = o.tyyli or "meemi"
	local ty = C.K.TEKSTITYYLIT[tyyliNimi] or C.K.TEKSTITYYLIT.meemi
	local l = M.teksti({ teksti = " ", kesto = math.huge, paikka = o.paikka or "ala", koko = o.koko or 1.1, tyyli = tyyliNimi, vari = o.vari, pop = true })
	local us = l:FindFirstChildOfClass("UIScale")
	local sk = us and us.Scale or 1
	task.spawn(function()
		local edRyhma
		for i = 1, #sanat do
			if not l.Parent then return end
			local alku = math.floor((i - 1) / ryhma) * ryhma + 1
			local osat = {}
			for j = alku, math.min(alku + ryhma - 1, #sanat) do
				local w = ty.isot and isoiksi(sanat[j]) or sanat[j]
				table.insert(osat, j == i and ('<font color="' .. korostus .. '">' .. w .. "</font>") or w)
			end
			l.Text = table.concat(osat, " ")
			if us and alku ~= edRyhma then
				us.Scale = sk * 1.25
				TweenService:Create(us, TweenInfo.new(0.14, Enum.EasingStyle.Back), { Scale = sk }):Play()
			end
			edRyhma = alku
			task.wait(kestot[i] or tahti)
		end
		task.wait(tahti)
		haivytaPois(l)
	end)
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

---------------------------------------------------------------- ruudun tason sijoittelu (kuplat ja reaktiot pysyvät 9:16-kuvan sisällä)
local kuplat, reaktiot = {}, {}

-- maailman piste -> ruutu-kehyksen paikallinen piste (pikseleinä), onko kameran edessä
local function ruutuPiste(p)
	local v = C.cam:WorldToViewportPoint(p)
	local ap = C.ui.ruutu.AbsolutePosition
	return Vector2.new(v.X - ap.X, v.Y - ap.Y), v.Z > 0
end

-- pään yläreuna ja pään säde ruudulla
local function paaRuudulla(head)
	local yla = head.Position + Vector3.new(0, head.Size.Y * 0.55, 0)
	local p, naky = ruutuPiste(yla)
	local sivu = ruutuPiste(yla + C.cam.CFrame.RightVector * head.Size.X * 0.5)
	return p, naky, math.abs(sivu.X - p.X)
end

-- alue, jonka alle kuplat eivät nouse (otsikko, laskuri)
local function ylaRaja(H)
	local raja = H * math.max(turva() and 0.08 or 0.045, kaistat and (kaistat.korkeus + 0.015) or 0)
	local r0 = C.ui.ruutu.AbsolutePosition.Y
	if otsikkoLabel and otsikkoLabel.Parent and otsikkoLabel.TextTransparency < 0.9 then
		local sc = otsikkoLabel:FindFirstChildOfClass("UIScale")
		local th = math.min(otsikkoLabel.AbsoluteSize.Y, otsikkoLabel.TextBounds.Y * (sc and sc.Scale or 1))
		raja = math.max(raja, otsikkoLabel.AbsolutePosition.Y - r0 + otsikkoLabel.AbsoluteSize.Y / 2 + th / 2 + H * 0.015)
	end
	if laskuriLabel and laskuriLabel.Parent then
		raja = math.max(raja, laskuriLabel.AbsolutePosition.Y - r0 + laskuriLabel.AbsoluteSize.Y + H * 0.01)
	end
	return raja
end

local function paallekkain(a, b)
	return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

local function paivitaKuplat()
	if (#kuplat == 0 and #reaktiot == 0) or not C.ui.ruutu then return end
	local W, H = C.ui.ruutu.AbsoluteSize.X, C.ui.ruutu.AbsoluteSize.Y
	local marg = W * 0.035
	local margO = turva() and W * 0.14 or marg -- oikea reuna (Shortsin painikkeet)
	local yla, ala = ylaRaja(H), H * math.min(turva() and 0.7 or 0.76, kaistat and (0.985 - kaistat.korkeus) or 1)
	local varatut = {}
	for i = #kuplat, 1, -1 do
		if not kuplat[i].f.Parent then table.remove(kuplat, i) end
	end
	for _, k in ipairs(kuplat) do
		local p, naky, sade = paaRuudulla(k.head)
		naky = naky and k.head.Parent ~= nil and p.X > -W * 0.1 and p.X < W * 1.1
		if naky then k.viim = p elseif k.viim then p = k.viim else p = Vector2.new(W / 2, H * 0.45) end
		local w, h = k.w, k.h
		local rako = k.hanta + sade * 0.2
		local x = math.clamp(p.X - w / 2, marg, math.max(marg, W - margO - w))
		local y = math.clamp(p.Y - rako - h, yla, math.max(yla, ala - h))
		-- ei päällekkäin aiempien kuplien kanssa
		local rect = { x = x, y = y, w = w, h = h }
		for _ = 1, 3 do
			local siirretty = false
			for _, o in ipairs(varatut) do
				if paallekkain(rect, o) then
					local ylos = o.y - h - H * 0.012
					rect.y = ylos >= yla and ylos or (o.y + o.h + H * 0.012)
					siirretty = true
				end
			end
			if not siirretty then break end
		end
		table.insert(varatut, rect)
		local dx, dy = 0, 0
		if k.huuto and os.clock() < k.loppu then dx, dy = math.random(-3, 3), math.random(-2, 2) end
		k.f.Position = UDim2.fromOffset(rect.x + w / 2 + dx, rect.y + h + dy)
		-- häntä osoittaa puhujaan; piiloon jos puhuja ei näy
		local hx = math.clamp(p.X - rect.x, w * 0.18, w * 0.82)
		if k.hantaOsa then
			k.hantaOsa.Visible = naky
			k.peite.Visible = naky
			k.hantaOsa.Position = UDim2.fromOffset(hx, h)
			k.peite.Position = UDim2.fromOffset(hx, h + k.peiteY)
		end
		for i, d in ipairs(k.pisteet) do
			local t = i / (#k.pisteet + 1)
			local alku = Vector2.new(hx, h)
			local loppu = p - Vector2.new(rect.x, rect.y)
			local q = alku:Lerp(loppu, t * 0.7)
			d.Position = UDim2.fromOffset(q.X, q.Y)
			d.Visible = naky
		end
		if k.tavutKesto and k.label.MaxVisibleGraphemes ~= -1 then
			local e = (C.aika() - k.puheAlku) / k.tavutKesto
			local n = utf8.len(k.label.ContentText) or 0
			if e >= 1 then k.label.MaxVisibleGraphemes = -1 else k.label.MaxVisibleGraphemes = math.floor(n * e + 1) end
		end
	end
	-- reaktiomerkit pään viereen, ruudun keskustan puolelle (ja kuplan ohi)
	for i = #reaktiot, 1, -1 do
		local k = reaktiot[i]
		if not k.l.Parent then
			table.remove(reaktiot, i)
		else
			local p, naky, sade = paaRuudulla(k.head)
			k.l.Visible = naky and k.head.Parent ~= nil
			local koko = math.clamp(sade * 2.6 * (k.koko or 1), H * 0.045, H * 0.13)
			local puoli = k.puoli or ((p.X > W * 0.62) and -1 or 1)
			k.l.Size = UDim2.fromOffset(koko, koko)
			local x = p.X + puoli * (sade * 1.1 + koko * 0.45)
			local y = p.Y - koko * 0.35
			local rect = { x = x - koko / 2, y = y - koko / 2, w = koko, h = koko }
			for _, o in ipairs(varatut) do
				if paallekkain(rect, o) then rect.y = o.y + o.h + 2 end
			end
			x = math.clamp(rect.x + koko / 2, marg + koko / 2, W - margO - koko / 2)
			y = math.clamp(rect.y + koko / 2, yla + koko / 2, H * (turva() and 0.72 or 0.8))
			k.l.Position = UDim2.fromOffset(x, y)
		end
	end
end

---------------------------------------------------------------- puhekupla
function M.puhu(m, ev, i, n)
	local teksti = tostring(ev.puhu)
	local kesto = ev.kesto
	-- oikea ääni (TTS): pituus ja suun liike äänestä; yli 3 hahmon kuorossa ääni vain ensimmäiseltä
	local aani = ((i or 1) == 1 or (n or 1) <= 3) and C.Aani and C.Aani.puhuTTS and C.Aani.puhuTTS(m.Name, ev, teksti) or nil
	-- tavutus: suu, ääni ja kirjoitus samaan tahtiin
	local tavut, puheKesto
	if not ev.ajatus and C.Ilmaisu and C.Ilmaisu.tavuta then
		tavut, puheKesto = C.Ilmaisu.tavuta(teksti, ev.tempo)
		if aani and puheKesto > 0 then
			-- tavut venytetään äänen mittaisiksi
			local k = (aani.loppu or aani.pituus) / puheKesto
			for _, tv in ipairs(tavut) do tv.t *= k tv.d *= k end
			puheKesto = aani.loppu or aani.pituus
		elseif kesto and puheKesto > kesto * 0.9 and puheKesto > 0 then
			local k = kesto * 0.9 / puheKesto
			for _, tv in ipairs(tavut) do tv.t *= k tv.d *= k end
			puheKesto = kesto * 0.9
		end
	end
	if aani then kesto = math.max(kesto or 0, aani.pituus + 0.6, 1.6) end
	kesto = kesto or math.max(2, (puheKesto or 0) + 0.8)
	local head = m:FindFirstChild("Head") or C.juuri(m)
	local tekstitys = ev.tekstitys
	if tekstitys == nil then tekstitys = C.asetukset.tekstitys end
	if tekstitys == "sanoittain" then
		-- sanoittainen tekstitys puheen tahdissa kuplan sijaan (vain kerran kuorossa)
		if (i or 1) == 1 then
			M.sanoittain({ teksti = teksti, kesto = puheKesto or math.max(0.6, kesto - 0.8), painotettu = true, paikka = ev.paikka or "ala",
				koko = ev.koko, vari = ev.vari, korostus = ev.korostus })
		end
	elseif tekstitys then
		M.teksti({ teksti = "<b>" .. (ev.nimi or m.Name) .. ":</b> " .. teksti, kesto = kesto, tyyli = "tekstitys", kirjoitus = ev.kirjoitus })
	elseif head then
		for _, k in ipairs(kuplat) do
			if k.m == m and k.f.Parent then k.f:Destroy() end
		end
		local rk = ruutuKoko()
		local fontSize = math.floor(rk.Y * 0.03 * (ev.huuto and 1.3 or 1) * (ev.koko or 1))
		local fnt = ev.ajatus and Enum.Font.SourceSansItalic or (ev.huuto and Enum.Font.GothamBlack or Enum.Font.GothamBold)
		local maxW = rk.X * 0.7
		local puhdas = (teksti:gsub("<[^>]*>", ""))
		local tk = TextService:GetTextSize(puhdas, fontSize, fnt, Vector2.new(maxW, 2000))
		local pad = fontSize * 0.7
		local w, hgt = tk.X + pad * 2, tk.Y + pad * 1.4
		local tausta = ev.ajatus and Color3.fromRGB(235, 240, 250) or C.vari(ev.vari, Color3.new(1, 1, 1))
		local reunaVari = ev.huuto and Color3.fromRGB(220, 20, 20) or Color3.fromRGB(40, 40, 40)

		local kehys = Instance.new("Frame")
		kehys.Name = "Kupla_" .. m.Name
		kehys.BackgroundTransparency = 1
		kehys.AnchorPoint = Vector2.new(0.5, 1)
		kehys.Size = UDim2.fromOffset(w, hgt)
		kehys.Position = UDim2.fromOffset(-w, -hgt)
		kehys.ZIndex = 4

		local f = Instance.new("TextLabel")
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundColor3 = tausta
		f.TextColor3 = ev.huuto and Color3.fromRGB(200, 0, 0) or C.vari(ev.tekstivari, Color3.fromRGB(20, 20, 20))
		f.Font = fnt
		f.TextSize = fontSize
		f.TextWrapped = true
		f.RichText = true
		f.Text = teksti
		f.ZIndex = 4
		f.Parent = kehys
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, math.floor(fontSize * (ev.ajatus and 1.2 or 0.6)))
		c.Parent = f
		local st = Instance.new("UIStroke")
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Thickness = ev.huuto and 4 or 2
		st.Color = reunaVari
		st.Parent = f

		local k = { m = m, head = head, f = kehys, label = f, w = w, h = hgt, hanta = fontSize * 0.55, pisteet = {},
			huuto = ev.huuto, loppu = os.clock() + kesto }
		if ev.ajatus then
			for _, sk in ipairs({ 0.42, 0.3, 0.2 }) do
				local d = Instance.new("Frame")
				local r = fontSize * sk
				d.Size = UDim2.fromOffset(r * 2, r * 2)
				d.AnchorPoint = Vector2.new(0.5, 0.5)
				d.BackgroundColor3 = tausta
				d.ZIndex = 4
				d.Parent = kehys
				local dc = Instance.new("UICorner") dc.CornerRadius = UDim.new(0.5, 0) dc.Parent = d
				local ds = Instance.new("UIStroke") ds.ApplyStrokeMode = Enum.ApplyStrokeMode.Border ds.Thickness = 2 ds.Color = reunaVari ds.Parent = d
				table.insert(k.pisteet, d)
			end
			k.hanta = fontSize * 1.6
		else
			-- häntä: vinoneliö kuplan alareunassa, peite piilottaa liitoskohdan reunaviivan
			local sivu = fontSize * 0.55
			local hn = Instance.new("Frame")
			hn.Size = UDim2.fromOffset(sivu, sivu)
			hn.AnchorPoint = Vector2.new(0.5, 0.5)
			hn.Rotation = 45
			hn.BackgroundColor3 = tausta
			hn.ZIndex = 5
			hn.Parent = kehys
			local hs = Instance.new("UIStroke") hs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border hs.Thickness = st.Thickness hs.Color = reunaVari hs.Parent = hn
			local pe = Instance.new("Frame")
			local diag = sivu * 1.414
			pe.Size = UDim2.fromOffset(diag + 1, diag / 2 + st.Thickness)
			pe.AnchorPoint = Vector2.new(0.5, 1)
			pe.BackgroundColor3 = tausta
			pe.BorderSizePixel = 0
			pe.ZIndex = 6
			pe.Parent = kehys
			k.hantaOsa, k.peite, k.peiteY = hn, pe, st.Thickness
		end
		local sc = Instance.new("UIScale")
		sc.Scale = 0.3
		sc.Parent = kehys
		kehys.Parent = C.ui.ruutu
		table.insert(kuplat, k)
		TweenService:Create(sc, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		if ev.kirjoitus then
			if tavut and puheKesto and puheKesto > 0 then
				f.MaxVisibleGraphemes = 0
				k.tavutKesto, k.puheAlku = puheKesto, C.aika()
			else
				kirjoituskone(f, 45)
			end
		end
		paivitaKuplat()
		task.delay(kesto, function()
			if not kehys.Parent then return end
			TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 0 }):Play()
			task.wait(0.13)
			kehys:Destroy()
		end)
	end
	if C.asetukset.automaattikamera and ev.kamera == nil and C.Kamera and C.Kamera.automaattiPuhe then C.Kamera.automaattiPuhe(m) end
	if tavut and C.asetukset.huulet ~= false and C.Ilmaisu and C.Ilmaisu.puheTeksti then
		C.Ilmaisu.puheTeksti(m, teksti, { tavut = tavut, huuto = ev.huuto, verho = aani and aani.verho })
		if C.asetukset.kuuntelijat and C.Ilmaisu.kuuntele then C.Ilmaisu.kuuntele(m, puheKesto, ev.huuto) end
		if C.asetukset.puhe_eleet and ev.ele == nil and C.Ilmaisu.puheEle then C.Ilmaisu.puheEle(m, puheKesto) end
	end
	-- siansaksa, jos oikeaa ääntä ei ole (TTS pois tai lataus epäonnistui)
	if tavut and not aani and ev.siansaksa ~= false and (ev.siansaksa or C.asetukset.siansaksa) and C.Aani and C.Aani.siansaksa then
		C.Aani.siansaksa(m, tavut, ev.siansaksa, ev.huuto)
	end
end

---------------------------------------------------------------- kertoja (voiceover + sanoittainen tekstitys äänen tahdissa)
-- kertoja = "teksti", tts = "aani" (oletus asetukset.tts.kertoja / juontaja), tekstitys = false (vain ääni), sanoittain = 3, paikka, koko, tyyli, vari, korostus
function M.kertoja(ev)
	local teksti = tostring(ev.kertoja)
	local aani = C.Aani and C.Aani.puhuTTS and C.Aani.puhuTTS("kertoja", ev, teksti)
	local kesto = aani and (aani.loppu or aani.pituus) or C.puheKesto(ev)
	if ev.tekstitys ~= false then
		M.sanoittain({ teksti = teksti, sanoittain = ev.sanoittain or 3, kesto = kesto, painotettu = true, paikka = ev.paikka or "ala",
			koko = ev.koko, tyyli = ev.tyyli, vari = ev.vari, korostus = ev.korostus })
	end
end

---------------------------------------------------------------- tilarivi (esim. puheiden lataus)
-- vasempaan yläkulmaan; pystyruudussa mustan reunan päälle, joten se ei näy rajatussa videossa
local tilaLabel
function M.tila(teksti)
	if not teksti then
		if tilaLabel then tilaLabel:Destroy() tilaLabel = nil end
		return
	end
	if not (tilaLabel and tilaLabel.Parent) then
		if not C.ui.gui then return end
		local l = Instance.new("TextLabel")
		l.Name = "ElokuvaTila"
		l.AutomaticSize = Enum.AutomaticSize.XY
		l.Size = UDim2.fromOffset(0, 0)
		l.Position = UDim2.fromOffset(10, 10)
		l.BackgroundColor3 = Color3.new(0, 0, 0)
		l.BackgroundTransparency = 0.25
		l.TextColor3 = Color3.new(1, 1, 1)
		l.Font = Enum.Font.GothamMedium
		l.TextSize = 16
		l.ZIndex = 60
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
		pad.Parent = l
		l.Parent = C.ui.gui
		tilaLabel = l
	end
	tilaLabel.Text = teksti
end

---------------------------------------------------------------- häivytykset
function M.haivytys(tapa, kesto, vari)
	local peite = C.ui.peite
	kesto = kesto or 1
	C.peiteAsti = os.clock() + kesto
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

---------------------------------------------------------------- valvontakamera (CCTV-kehys)
-- valvonta = "04:02 AM" | "23:10:05" | true, nimi = "CAM 1": vilkkuva REC-piste, kohtausajassa juokseva kello,
-- kameran nimi, kulmakehykset ja juovat. Uusi rivi vaihtaa kellonajan (seuraava tallenne), valvonta = false poistaa.

-- "04:02 AM" / "4:02:17 pm" / "23:10" -> sekunnit vuorokauden alusta ja onko 12 h -muoto (nil = ei kelpaa)
function M.valvontaAika(s)
	if s == true then return 0, true end
	if type(s) ~= "string" then return nil end
	local h, m, sek, ap = s:match("^%s*(%d%d?):(%d%d):?(%d*)%s*(%a*)%s*$")
	if not h then return nil end
	h, m, sek, ap = tonumber(h), tonumber(m), tonumber(sek) or 0, ap:upper()
	if m > 59 or sek > 59 then return nil end
	if ap == "" then
		if h > 23 then return nil end
		return h * 3600 + m * 60 + sek, false
	end
	if (ap ~= "AM" and ap ~= "PM") or h < 1 or h > 12 then return nil end
	h = h % 12 + (ap == "PM" and 12 or 0)
	return h * 3600 + m * 60 + sek, true
end

function M.muotoileAika(s, ampm)
	s = math.floor(s) % 86400
	local h, m, sek = s // 3600, s // 60 % 60, s % 60
	if not ampm then return string.format("%02d:%02d:%02d", h, m, sek) end
	local h12 = h % 12
	return string.format("%02d:%02d:%02d %s", h12 == 0 and 12 or h12, m, sek, h < 12 and "AM" or "PM")
end

local function teeValvonta()
	local h = ruutuKoko().Y
	local f = Instance.new("Frame")
	f.Name = "Valvonta"
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundTransparency = 1
	f.ZIndex = 7
	f.Parent = C.ui.ruutu
	-- juovat
	for i = 0, 63 do
		local j = Instance.new("Frame")
		j.BorderSizePixel = 0
		j.BackgroundColor3 = Color3.new(0, 0, 0)
		j.BackgroundTransparency = 0.92
		j.Position = UDim2.fromScale(0, i / 64)
		j.Size = UDim2.new(1, 0, 0, math.max(1, math.floor(h / 256)))
		j.ZIndex = 7
		j.Parent = f
	end
	-- kulmakehykset turva-alueen sisään
	local x0, y0, y1 = 0.05, turva() and 0.085 or 0.04, turva() and 0.785 or 0.96
	local paksuus = math.max(2, math.floor(h * 0.0035))
	for _, k in ipairs({ { x0, y0, 0, 0 }, { 1 - x0, y0, 1, 0 }, { x0, y1, 0, 1 }, { 1 - x0, y1, 1, 1 } }) do
		for _, vaaka in ipairs({ true, false }) do
			local v = Instance.new("Frame")
			v.BorderSizePixel = 0
			v.BackgroundColor3 = Color3.new(1, 1, 1)
			v.BackgroundTransparency = 0.1
			v.AnchorPoint = Vector2.new(k[3], k[4])
			v.Position = UDim2.fromScale(k[1], k[2])
			v.Size = vaaka and UDim2.new(0.1, 0, 0, paksuus) or UDim2.new(0, paksuus, 0.055, 0)
			v.ZIndex = 8
			v.Parent = f
		end
	end
	local function teksti(nimi, ankkuri, paikka)
		local l = Instance.new("TextLabel")
		l.Name = nimi
		l.BackgroundTransparency = 1
		l.AnchorPoint = ankkuri
		l.Position = paikka
		l.Size = UDim2.fromOffset(h * 0.3, h * 0.034)
		l.Font = Enum.Font.RobotoMono
		l.TextSize = math.floor(h * 0.028)
		l.TextColor3 = Color3.new(1, 1, 1)
		l.TextXAlignment = ankkuri.X == 0 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
		l.ZIndex = 8
		local st = Instance.new("UIStroke") st.Thickness = 1.5 st.Transparency = 0.4 st.Parent = l
		l.Parent = f
		return l
	end
	teksti("Rec", Vector2.new(0, 0), UDim2.new(x0 + 0.025, h * 0.03, y0 + 0.018, 0)).Text = "REC"
	local piste = Instance.new("Frame")
	piste.Name = "Piste"
	piste.BorderSizePixel = 0
	piste.BackgroundColor3 = Color3.fromRGB(255, 35, 35)
	piste.AnchorPoint = Vector2.new(0, 0.5)
	piste.Position = UDim2.new(x0 + 0.025, 0, y0 + 0.018, h * 0.017)
	piste.Size = UDim2.fromOffset(h * 0.02, h * 0.02)
	piste.ZIndex = 8
	local pc = Instance.new("UICorner") pc.CornerRadius = UDim.new(0.5, 0) pc.Parent = piste
	piste.Parent = f
	return { f = f, piste = piste, nimi = teksti("Nimi", Vector2.new(1, 0), UDim2.fromScale(1 - x0 - 0.025, y0 + 0.018)),
		kello = teksti("Kello", Vector2.new(0, 1), UDim2.fromScale(x0 + 0.025, y1 - 0.018)) }
end

function M.valvonta(ev)
	if ev.valvonta == false then
		if valvonta then valvonta.f:Destroy() valvonta = nil end
		return
	end
	local alku, ampm = M.valvontaAika(ev.valvonta)
	if not alku then error("valvonta: kellonaika '" .. tostring(ev.valvonta) .. "' ei kelpaa (esim. \"04:02 AM\")") end
	if not valvonta or not valvonta.f.Parent then valvonta = teeValvonta() end
	valvonta.alku, valvonta.ampm, valvonta.t0 = alku, ampm, C.aika()
	valvonta.nimi.Text = ev.nimi or "CAM 1"
	valvonta.kello.Text = M.muotoileAika(alku, ampm)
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

---------------------------------------------------------------- hahmoesittely (pysäytyskuva + nimikortti, "this is Max")
-- hahmo = "Max", esittely = "MAX", teksti = "the class clown", kesto = 1.6, vari, pysayta = false (ei pysäytystä)
function M.esittely(m, ev)
	local kesto = ev.kesto or 1.6
	if ev.pysayta ~= false and not C.esikelaus then C.jaadyta(kesto) end
	local h = ruutuKoko().Y
	local vari = C.vari(ev.vari, Color3.fromRGB(255, 205, 40))
	local kortti = Instance.new("Frame")
	kortti.Name = "Esittely"
	kortti.AnchorPoint = Vector2.new(0, 0.5)
	kortti.Position = UDim2.fromScale(-0.9, ev.paikka or 0.66)
	kortti.Size = UDim2.new(0.78, 0, 0, h * (ev.teksti and 0.105 or 0.07))
	kortti.BackgroundColor3 = vari
	kortti.BorderSizePixel = 0
	kortti.Rotation = -4
	kortti.ZIndex = 26
	kortti.Parent = C.ui.ruutu
	local st = Instance.new("UIStroke") st.Thickness = math.max(3, h * 0.004) st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border st.Parent = kortti
	local nimi = Instance.new("TextLabel")
	nimi.BackgroundTransparency = 1
	nimi.Position = UDim2.fromScale(0.06, 0.05)
	nimi.Size = UDim2.fromScale(0.9, ev.teksti and 0.55 or 0.9)
	nimi.TextXAlignment = Enum.TextXAlignment.Left
	nimi.Font = Enum.Font.LuckiestGuy
	nimi.TextScaled = true
	nimi.Text = isoiksi(tostring(ev.esittely == true and m.Name or ev.esittely))
	nimi.TextColor3 = Color3.new(1, 1, 1)
	nimi.ZIndex = 27
	nimi.Parent = kortti
	local ns = Instance.new("UIStroke") ns.Thickness = math.max(2, h * 0.003) ns.Parent = nimi
	if ev.teksti then
		local ala = Instance.new("TextLabel")
		ala.BackgroundTransparency = 1
		ala.Position = UDim2.fromScale(0.06, 0.58)
		ala.Size = UDim2.fromScale(0.9, 0.36)
		ala.TextXAlignment = Enum.TextXAlignment.Left
		ala.Font = Enum.Font.GothamBold
		ala.TextScaled = true
		ala.RichText = true
		ala.Text = tostring(ev.teksti)
		ala.TextColor3 = Color3.fromRGB(25, 25, 25)
		ala.ZIndex = 27
		ala.Parent = kortti
	end
	TweenService:Create(kortti, TweenInfo.new(0.28, Enum.EasingStyle.Back), { Position = UDim2.fromScale(0.04, ev.paikka or 0.66) }):Play()
	-- nuoli kortista hahmoon
	local head = m:FindFirstChild("Head")
	if head and C.ui.ruutu then
		local p = C.cam:WorldToViewportPoint(head.Position)
		local ap = C.ui.ruutu.AbsolutePosition
		local nuoli = Instance.new("TextLabel")
		nuoli.BackgroundTransparency = 1
		nuoli.AnchorPoint = Vector2.new(0.5, 0.5)
		nuoli.Size = UDim2.fromOffset(h * 0.07, h * 0.07)
		nuoli.Position = UDim2.fromOffset(math.clamp(p.X - ap.X, h * 0.05, C.ui.ruutu.AbsoluteSize.X - h * 0.05), math.clamp(p.Y - ap.Y + h * 0.09, h * 0.1, h * 0.55))
		nuoli.Text = "⬆"
		nuoli.TextScaled = true
		nuoli.Font = Enum.Font.GothamBlack
		nuoli.TextColor3 = vari
		nuoli.ZIndex = 26
		nuoli.Parent = C.ui.ruutu
		local ns2 = Instance.new("UIStroke") ns2.Thickness = 3 ns2.Parent = nuoli
		poppaa(nuoli, kesto, false)
	end
	task.delay(kesto - 0.2, function()
		if not kortti.Parent then return end
		TweenService:Create(kortti, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromScale(1.1, ev.paikka or 0.66) }):Play()
		task.wait(0.22)
		kortti:Destroy()
	end)
end

---------------------------------------------------------------- tekstiviestit (puhelinnäkymä: viestit pinoutuvat, oma = oikealla sinisenä)
-- viesti = "hey", lahettaja = "Mom" (otsikko), oma = true, paikka = "yla"|"keski" | viesti = "..." = kirjoittaa-pallot | viestit = false (piilota)
local chat
local function chatPaneeli(ev)
	if chat and chat.f.Parent then return chat end
	local h = ruutuKoko().Y
	local f = Instance.new("Frame")
	f.Name = "Viestit"
	f.AnchorPoint = Vector2.new(0.5, 0)
	f.Position = UDim2.fromScale(turva() and 0.46 or 0.5, ev.paikka == "keski" and 0.3 or 0.2)
	f.Size = UDim2.new(turva() and 0.76 or 0.86, 0, 0, h * 0.34)
	f.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
	f.BackgroundTransparency = 0.08
	f.ZIndex = 22
	f.ClipsDescendants = true
	f.Parent = C.ui.ruutu
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, h * 0.025) c.Parent = f
	local otsikko = Instance.new("TextLabel")
	otsikko.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
	otsikko.Size = UDim2.new(1, 0, 0, h * 0.045)
	otsikko.Font = Enum.Font.GothamBold
	otsikko.TextSize = math.floor(h * 0.022)
	otsikko.TextColor3 = Color3.new(1, 1, 1)
	otsikko.Text = tostring(ev.lahettaja or "Messages")
	otsikko.ZIndex = 23
	otsikko.Parent = f
	local lista = Instance.new("Frame")
	lista.BackgroundTransparency = 1
	lista.Position = UDim2.new(0, 0, 0, h * 0.055)
	lista.Size = UDim2.new(1, 0, 1, -h * 0.065)
	lista.ZIndex = 23
	lista.Parent = f
	local ll = Instance.new("UIListLayout")
	ll.SortOrder = Enum.SortOrder.LayoutOrder
	ll.VerticalAlignment = Enum.VerticalAlignment.Bottom
	ll.Padding = UDim.new(0, h * 0.008)
	ll.Parent = lista
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0.04, 0), UDim.new(0.04, 0)
	pad.Parent = lista
	local sc = Instance.new("UIScale") sc.Scale = 0.6 sc.Parent = f
	TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	chat = { f = f, lista = lista, otsikko = otsikko, n = 0 }
	return chat
end

function M.viesti(ev)
	if ev.viestit == false or ev.viesti == false then
		if chat and chat.f.Parent then
			local f = chat.f
			TweenService:Create(f:FindFirstChildOfClass("UIScale"), TweenInfo.new(0.15), { Scale = 0 }):Play()
			task.delay(0.16, function() f:Destroy() end)
		end
		chat = nil
		return
	end
	local ch = chatPaneeli(ev)
	if ev.lahettaja then ch.otsikko.Text = tostring(ev.lahettaja) end
	-- edellinen kirjoittaa-ilmaisin pois
	for _, c in ipairs(ch.lista:GetChildren()) do
		if c.Name == "Kirjoittaa" then c:Destroy() end
	end
	local h = ruutuKoko().Y
	local fs = math.floor(h * 0.021)
	local teksti = tostring(ev.viesti)
	local kirjoittaa = teksti == "..."
	local rivi = Instance.new("Frame")
	rivi.Name = kirjoittaa and "Kirjoittaa" or "Viesti"
	rivi.BackgroundTransparency = 1
	rivi.AutomaticSize = Enum.AutomaticSize.Y
	rivi.Size = UDim2.fromScale(1, 0)
	ch.n += 1
	rivi.LayoutOrder = ch.n
	rivi.ZIndex = 23
	local kupla = Instance.new("TextLabel")
	kupla.AnchorPoint = Vector2.new(ev.oma and 1 or 0, 0)
	kupla.Position = UDim2.fromScale(ev.oma and 1 or 0, 0)
	kupla.AutomaticSize = Enum.AutomaticSize.XY
	kupla.Size = UDim2.fromOffset(0, 0)
	kupla.BackgroundColor3 = ev.oma and Color3.fromRGB(10, 132, 255) or Color3.fromRGB(58, 58, 64)
	kupla.TextColor3 = Color3.new(1, 1, 1)
	kupla.Font = Enum.Font.GothamMedium
	kupla.TextSize = fs
	kupla.RichText = true
	kupla.TextWrapped = true
	kupla.Text = kirjoittaa and "● ● ●" or teksti
	kupla.ZIndex = 24
	local raja = Instance.new("UISizeConstraint") raja.MaxSize = Vector2.new(ruutuKoko().X * 0.86 * 0.72, math.huge) raja.Parent = kupla
	local kp = Instance.new("UIPadding")
	kp.PaddingLeft, kp.PaddingRight = UDim.new(0, fs * 0.7), UDim.new(0, fs * 0.7)
	kp.PaddingTop, kp.PaddingBottom = UDim.new(0, fs * 0.45), UDim.new(0, fs * 0.45)
	kp.Parent = kupla
	local kc = Instance.new("UICorner") kc.CornerRadius = UDim.new(0, fs) kc.Parent = kupla
	kupla.Parent = rivi
	rivi.Parent = ch.lista
	local sc = Instance.new("UIScale") sc.Scale = 0.2 sc.Parent = kupla
	TweenService:Create(sc, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if kirjoittaa then
		task.spawn(function()
			local i = 0
			while kupla.Parent do
				i += 1
				local p = {}
				for j = 1, 3 do p[j] = (j == i % 3 + 1) and "●" or "<font transparency=\"0.6\">●</font>" end
				kupla.Text = table.concat(p, " ")
				task.wait(0.25)
			end
		end)
	end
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

---------------------------------------------------------------- reaktiomerkki pään viereen
-- ev.puoli = "vasen"|"oikea" pakottaa puolen (muuten ruudun keskustan puolelle), ev.koko skaalaa
function M.reaktio(m, ev, onLisa)
	local head = m:FindFirstChild("Head") or C.juuri(m)
	if not head then return end
	if C.asetukset.reaktiokamera and ev.kamera == nil and C.Kamera and C.Kamera.automaattiReaktio then C.Kamera.automaattiReaktio(m) end
	local spec = C.K.REAKTIOT[ev.reaktio] or { tostring(ev.reaktio) }
	for _, k in ipairs(reaktiot) do
		if k.m == m and k.l.Parent then k.l:Destroy() end
	end
	local l = Instance.new("TextLabel")
	l.Name = "Reaktio_" .. m.Name
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromOffset(-500, -500)
	l.TextScaled = true
	l.Font = Enum.Font.LuckiestGuy
	l.Text = spec[1]
	if ev.reaktiotyyli=="sarjakuva2d" then
		l.Font=Enum.Font.GothamBlack
		l.Text=({hiki="|||",["!"]="!",["!!"]="!!",["?"]="?"})[ev.reaktio] or tostring(ev.reaktio)
		l.Rotation=ev.reaktio=="hiki" and -15 or 0
	end
	l.TextColor3 = C.vari(spec[2], Color3.new(1, 1, 1))
	if ev.reaktiotyyli=="sarjakuva2d" then l.TextColor3=ev.reaktio=="hiki" and Color3.fromRGB(90,205,255) or Color3.new(1,1,1) end
	l.ZIndex = 6
	l.Parent = C.ui.ruutu
	local st = Instance.new("UIStroke") st.Thickness = math.max(3, ruutuKoko().Y * 0.004) st.Parent = l
	local puoli = (ev.puoli == "vasen" and -1) or (ev.puoli == "oikea" and 1) or nil
	table.insert(reaktiot, { m = m, head = head, l = l, puoli = puoli, koko = (not onLisa and ev.koko) or nil })
	paivitaKuplat()
	poppaa(l, (not onLisa and ev.kesto) or 1.2, true)
end

---------------------------------------------------------------- elokuvakaistat (letterbox): mustat palkit ylös ja alas, "cinematic bars" -meemi
-- kaistat = true | 0.14 (korkeus osuutena) | false, liuku = 0.35, kesto (näkyvissä s, reaaliaikaa)
function M.kaistat(ev)
	local liuku = ev.liuku or 0.35
	if ev.kaistat ~= false and not (kaistat and kaistat.yla.Parent) then
		kaistat = { korkeus = 0 }
		for _, puoli in ipairs({ "yla", "ala" }) do
			local f = Instance.new("Frame")
			f.Name = "Kaista_" .. puoli
			f.BackgroundColor3 = Color3.new(0, 0, 0)
			f.BorderSizePixel = 0
			f.AnchorPoint = Vector2.new(0, puoli == "yla" and 0 or 1)
			f.Position = UDim2.fromScale(0, puoli == "yla" and 0 or 1)
			f.Size = UDim2.fromScale(1, 0)
			f.ZIndex = 12
			f.Parent = C.ui.ruutu
			kaistat[puoli] = f
		end
	end
	if not kaistat then return end
	local korkeus = ev.kaistat == false and 0 or (type(ev.kaistat) == "number" and ev.kaistat or 0.11)
	kaistat.korkeus = korkeus
	for _, f in ipairs({ kaistat.yla, kaistat.ala }) do
		TweenService:Create(f, TweenInfo.new(liuku, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { Size = UDim2.fromScale(1, korkeus) }):Play()
	end
	local oma = {}
	kaistat.id = oma
	if ev.kaistat ~= false and ev.kesto then
		task.delay(ev.kesto, function()
			if kaistat and kaistat.id == oma then M.kaistat({ kaistat = false, liuku = liuku }) end
		end)
	end
end

---------------------------------------------------------------- glitch: siirtyvät kaistaleet ja värivälähdykset (Efektit: efekti = "glitch")
function M.glitch(kesto, voima)
	kesto, voima = kesto or 0.45, voima or 1
	local f = Instance.new("Frame")
	f.Name = "Glitch"
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundTransparency = 1
	f.ZIndex = 18
	f.Parent = C.ui.ruutu
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ElokuvaGlitch"
	cc.Parent = Lighting
	local varit = { Color3.fromRGB(255, 0, 90), Color3.fromRGB(0, 255, 230), Color3.new(1, 1, 1), Color3.new(0, 0, 0) }
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < kesto and f.Parent do
			f:ClearAllChildren()
			for _ = 1, math.random(3, 7) do
				local k = Instance.new("Frame")
				k.BorderSizePixel = 0
				k.BackgroundColor3 = varit[math.random(1, #varit)]
				k.BackgroundTransparency = 0.25 + math.random() * 0.5
				k.Position = UDim2.fromScale(math.random() * 0.3 - 0.15, math.random())
				k.Size = UDim2.fromScale(0.7 + math.random() * 0.6, (0.005 + math.random() * 0.05) * voima)
				k.ZIndex = 18
				k.Parent = f
			end
			cc.TintColor = math.random() > 0.5 and Color3.fromRGB(255, 200, 225) or Color3.fromRGB(195, 255, 250)
			cc.Contrast = 0.3 * voima
			cc.Saturation = math.random() > 0.5 and -0.6 or 0.4
			task.wait(0.04 + math.random() * 0.05)
		end
		f:Destroy()
		cc:Destroy()
	end)
end

---------------------------------------------------------------- turva-alueen näyttö (asetukset.turvaalue = "nayta"; testiajoihin, poista ennen nauhoitusta)
function M.turvaalue()
	local f = Instance.new("Frame")
	f.Name = "Turvaalue"
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundTransparency = 1
	f.ZIndex = 39
	f.Parent = C.ui.ruutu
	for _, a in ipairs({
		{ 0, 0.8, 1, 0.2, "YouTube: otsikko, kanava, musiikki" },
		{ 0.86, 0.42, 0.14, 0.38, "tykkää\nkommentit\njaa" },
		{ 0, 0, 1, 0.07, "haku ja valikko" },
	}) do
		local z = Instance.new("TextLabel")
		z.Position = UDim2.fromScale(a[1], a[2])
		z.Size = UDim2.fromScale(a[3], a[4])
		z.BackgroundColor3 = Color3.fromRGB(255, 40, 40)
		z.BackgroundTransparency = 0.72
		z.BorderSizePixel = 0
		z.Text = a[5]
		z.TextColor3 = Color3.new(1, 1, 1)
		z.TextScaled = true
		z.TextTransparency = 0.3
		z.Font = Enum.Font.GothamBold
		z.ZIndex = 39
		z.Parent = f
		local r = Instance.new("UITextSizeConstraint") r.MaxTextSize = 22 r.Parent = z
	end
	return f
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
		if valvonta then valvonta.f:Destroy() valvonta = nil end
		laskuriLabel, otsikkoLabel, viivat, chat, kaistat = nil, nil, nil, nil, nil
		for _, d in ipairs(Lighting:GetChildren()) do if d.Name == "ElokuvaRewind" then d:Destroy() end end
		for _, d in ipairs(workspace:GetChildren()) do if d.Name == "ElokuvaKorostus" then d:Destroy() end end
		local pg = pgui()
		for _, d in ipairs(pg and pg:GetChildren() or {}) do
			if d.Name == "ElokuvaRengas" or d.Name:sub(1, 6) == "Kupla_" or d.Name:sub(1, 8) == "Reaktio_" then d:Destroy() end
		end
		for _, k in ipairs(kuplat) do k.f:Destroy() end
		for _, k in ipairs(reaktiot) do k.l:Destroy() end
		table.clear(kuplat)
		table.clear(reaktiot)
	end)

	C.kun("aloita", function(kohtaus, as)
		if as.otsikko then M.otsikko({ otsikko = as.otsikko, tyyli = as.otsikkotyyli }) end
		if as.turvaalue == "nayta" then M.turvaalue() end
	end)

	C.kun("paivitys", function(dts, dt)
		paivitaViivat(dt)
		if valvonta and valvonta.f.Parent then
			valvonta.kello.Text = M.muotoileAika(valvonta.alku + (C.aika() - valvonta.t0), valvonta.ampm)
			valvonta.piste.Visible = os.clock() % 1 < 0.6
		end
	end)
	-- kuplat ja reaktiot sijoitetaan kameran päivityksen jälkeen, ettei ne laahaa
	task.defer(function() C.kun("kamera", paivitaKuplat) end)

	C.parametrit({ "reaktiotyyli", "kesto", "paikka", "koko", "ylin", "pop", "tyyli", "kirjoitus", "vari", "tekstivari", "fontti",
		"huuto", "ajatus", "tekstitys", "nimi", "voima", "heilu", "maara", "teksti", "siansaksa", "puoli", "sanoittain", "tahti", "korostus", "lahettaja", "oma" })

	C.rekisteroiHahmo("puhu", function(m, ev, id, i, n) M.puhu(m, ev, i, n) end)
	C.rekisteroi("kertoja", function(ev) M.kertoja(ev) end)
	C.rekisteroiHahmo("esittely", function(m, ev) M.esittely(m, ev) end)
	C.rekisteroiHahmo("reaktio", function(m, ev, id, i, n, onLisa) M.reaktio(m, ev, onLisa) end, { lisa = true })

	C.rekisteroi("korosta", function(ev) M.korosta(ev.korosta, ev.teksti, ev.kesto) end, { prio = 5 })
	C.rekisteroi("laskuri", function(ev) M.laskuri(ev.laskuri, ev.vari) end)
	C.rekisteroi("valvonta", function(ev) M.valvonta(ev) end)
	C.rekisteroi("otsikko", function(ev) M.otsikko(ev) end)
	C.rekisteroi("valikortti", function(ev) M.valikortti(ev) end)
	C.rekisteroi("kuva", function(ev) M.kuva(ev) end)
	C.rekisteroi("emoji", function(ev) M.emoji(ev) end)
	C.rekisteroi("vauhtiviivat", function(ev) M.vauhtiviivat(ev) end)
	C.rekisteroi({ "viesti", "viestit" }, function(ev) M.viesti(ev) end)
	C.rekisteroi("haivytys", function(ev) M.haivytys(ev.haivytys, ev.kesto, ev.vari) end)
	C.rekisteroi("kaistat", function(ev) M.kaistat(ev) end)
	C.rekisteroi("teksti", function(ev)
		if ev.sanoittain then
			M.sanoittain(ev)
			return
		end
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
		if ev.valvonta ~= nil and ev.valvonta ~= false and not M.valvontaAika(ev.valvonta) then
			v("valvonta: kellonaika '" .. tostring(ev.valvonta) .. "' ei kelpaa (esim. \"04:02 AM\")")
		end
	end)
end

return M
