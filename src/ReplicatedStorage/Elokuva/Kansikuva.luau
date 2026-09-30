-- Elokuva.Kansikuva – thumbnail-generaattori. Lisää videoon pysäytetyn kansikuvan, jonka voi valita Shortsin
-- kansikuvaksi (YouTube-sovellus valitsee kansikuvan videon ruuduista). Etsii automaattisesti videon parhaan
-- reaktiohetken (hahmo, ilme, poosi, kamera), lavastaa sen uudelleen liioitellulla ilmeellä ja katse kameraan,
-- erottaa hahmon taustasta (sumennus tai taustalevy + ääriviiva), säätää värit ja lisää ison tekstin, nuolen,
-- ympyrän, emojit ja reaktiomerkin. asetukset.kansikuva = {...} lisää kuvan videon loppuun,
-- rivi { t = .., kansikuva = {...} } mihin tahansa kohtaan. Tyylit: Kirjasto.KANSIKUVAT.
local M = {}
local C, K
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")

local AVAIMET = {
	hahmo = 1, ilme = 1, poosi = 1, katse = 1, ilmevoima = 1, muut = 1, hetki = 1, t = 1, efekti = 1,
	kamera = 1, fov = 1, kallistus = 1, tyyli = 1, siirtyma = 1, aani = 1, kesto = 1,
	teksti = 1, tekstipaikka = 1, tekstikoko = 1, tekstivari = 1, korostusvari = 1, tekstireuna = 1, fontti = 1, tekstikulma = 1, isot = 1,
	tausta = 1, taustavari = 1, taustavari2 = 1, reuna = 1, hehku = 1, sumeus = 1, vinjetti = 1, viivat = 1,
	kyllaisyys = 1, kontrasti = 1, kirkkaus = 1, savy = 1,
	nuoli = 1, nuolisuunta = 1, nuolivari = 1, ympyra = 1, emoji = 1, merkki = 1,
}
local TAUSTAT = { sumea = true, sateet = true, vari = true }
local TEKSTIPAIKAT = { yla = 0.2, keski = 0.5, ala = 0.72 }
-- kameran ylätila tekstille (Kamera.laske: yla = pään etäisyys kuvan keskeltä)
local TEKSTITILA = { yla = { lahi = 0.02, puoli = 0.1, amerikkalainen = 0.16 }, ala = { lahi = 0.3, puoli = 0.36, amerikkalainen = 0.4 } }
local LAHIKUVAT = { erlahi = true, lahi = true, puoli = true, amerikkalainen = true }
local TAKAKULMAT = { takaa = true, takavino = true, takavino_vasen = true }
local SUUNNAT = { vasen = Vector2.new(-1, 0), oikea = Vector2.new(1, 0), yla = Vector2.new(0, -1), ala = Vector2.new(0, 1) }
local EMOJIPAIKAT = { { 0.83, 0.44, 12 }, { 0.17, 0.62, -12 }, { 0.84, 0.66, 8 } }

local nykyinen -- ajossa oleva kohtaus (aloita-koukku)
local tila -- näkyvän kansikuvan tila: { osat, piilotetut, jaadytetty, kamera }

---------------------------------------------------------------- apurit
-- true | "Hahmo" | { ... } -> uusi taulukko (käyttäjän taulukkoa ei muuteta)
local function normalisoi(k)
	if k == true then return {} end
	if type(k) == "string" then return { hahmo = k } end
	if type(k) == "table" then return table.clone(k) end
	return nil
end
M.normalisoi = normalisoi

-- rivin hahmonimet (merkkijono tai lista; joukot "Zombi_*" ohitetaan)
local function nimet(h)
	local out = {}
	for _, n in ipairs(type(h) == "table" and h or { h }) do
		if type(n) == "string" and n:sub(-1) ~= "*" then table.insert(out, n) end
	end
	return out
end

-- videon loppu: myöhäisin rivi + sen kesto (kansikuvarivejä ei lasketa)
local function loppuAika(lista)
	local loppu = 0
	for _, x in ipairs(lista) do
		local ev = x.ev
		if ev.kansikuva == nil then
			local h = 0
			for _, a in ipairs({ "kesto", "pysayta", "pois" }) do
				local v = ev[a]
				if type(v) == "number" and v < 60 then h = math.max(h, v) end
			end
			loppu = math.max(loppu, (ev.t or 0) + h)
		end
	end
	return loppu
end

-- kansikuvan aika kohtauksessa (ensimmäinen kansikuva-rivi tai asetukset.kansikuva videon lopussa)
function M.aika(kohtaus)
	local lista = C.laajenna((kohtaus and kohtaus.tapahtumat) or {})
	local paras
	for _, x in ipairs(lista) do
		if x.ev.kansikuva ~= nil and x.ev.kansikuva ~= false then
			local t = x.ev.t or 0
			if not paras or t < paras then paras = t end
		end
	end
	if paras then return paras end
	local s = normalisoi(((kohtaus and kohtaus.asetukset) or {}).kansikuva)
	if not s then return nil end
	return type(s.t) == "number" and s.t or (loppuAika(lista) + 0.3)
end

---------------------------------------------------------------- paras hetki (automaattinen)
-- kamera kelpaa, jos se on hahmoon suhteutettu, hahmon edestä ja riittävän lähellä
local function kelpaavaKamera(k, hahmo)
	if type(k) ~= "table" or k.kohde ~= hahmo or k.pov or k.yli then return nil end
	if not LAHIKUVAT[k.rajaus or "puoli"] then return nil end
	if TAKAKULMAT[k.kulma] or (type(k.suunta) == "number" and math.abs(k.suunta) > 90) then return nil end
	return k
end

-- pisteyttää reaktiohetket (ilme + kombo/zoomi/tärähdys + reaktiomerkki + lähikuva) ja palauttaa parhaan
-- { t, hahmo, ilme, poosi, kamera, merkki }; rajaaHahmo/hetki rajaavat ehdokkaita
function M.parasHetki(tapahtumat, rajaaHahmo, hetki, merkit)
	local P = K.KANSIKUVAPISTEET
	local rivit = {}
	for i, ev in ipairs(C.ratkaiseAjat(tapahtumat or {}, merkit)) do
		if type(ev.t) == "number" and ev.kansikuva == nil then table.insert(rivit, { ev = ev, i = i, t = ev.t }) end
	end
	table.sort(rivit, function(a, b)
		if a.t == b.t then return a.i < b.i end
		return a.t < b.t
	end)
	local ehdokkaat, laskuri, kamerat = {}, {}, {}
	for _, r in ipairs(rivit) do
		local ev = r.ev
		if ev.kamera ~= nil then table.insert(kamerat, r) end
		for _, h in ipairs(nimet(ev.hahmo)) do
			laskuri[h] = (laskuri[h] or 0) + 1
			local ilme = type(ev.ilme) == "string" and ev.ilme or nil
			if not ilme and type(ev.poosi) == "string" and K.POOSIT[ev.poosi] then ilme = K.POOSIT[ev.poosi].ilme end
			local p = ilme and P.ilmeet[ilme]
			if p and (not rajaaHahmo or rajaaHahmo == h) and (not hetki or math.abs(r.t - hetki) <= 0.6) then
				table.insert(ehdokkaat, { t = r.t, hahmo = h, ilme = ilme, pisteet = p })
			end
		end
	end
	local paras
	for _, e in ipairs(ehdokkaat) do
		local poosiEro
		for _, r in ipairs(rivit) do
			local ev, dt = r.ev, r.t - e.t
			if math.abs(dt) <= 0.35 then
				local oma = ev.hahmo ~= nil and table.find(nimet(ev.hahmo), e.hahmo) ~= nil
				if (oma or ev.hahmo == nil) and type(ev.kombo) == "string" then e.pisteet += P.kombot[ev.kombo] or 0 end
				if oma then
					if type(ev.poosi) == "string" and ev.poosi ~= "pois" and (not poosiEro or math.abs(dt) < poosiEro) then
						e.poosi, poosiEro = ev.poosi, math.abs(dt)
					end
					if ev.reaktio ~= nil and not e.merkki then
						e.pisteet += P.reaktio
						e.merkki = ev.reaktio
					end
					if ev.napakka then e.pisteet += P.napakka end
					if type(ev.vapina) == "number" and ev.vapina > 0 then e.pisteet += P.vapina end
				elseif ev.hahmo == nil then
					if type(ev.zoomi) == "number" and ev.zoomi >= 1.1 then e.pisteet += P.zoomi end
					if type(ev.heilunta) == "number" and ev.heilunta >= 1 then e.pisteet += P.heilunta end
				end
			end
		end
		-- viimeisin kamera (tai heti reaktion jälkeen leikattu lähikuva)
		local k
		for _, r in ipairs(kamerat) do
			if r.t <= e.t + 0.3 then k = r.ev.kamera end
		end
		local kk = kelpaavaKamera(k, e.hahmo)
		if kk then
			e.kamera = kk
			e.pisteet += P.rajaus[kk.rajaus or "puoli"] or 0
		end
		if not paras or e.pisteet > paras.pisteet or (e.pisteet == paras.pisteet and e.t > paras.t) then paras = e end
	end
	if paras then return paras end
	-- ei reaktioita: eniten käytetty hahmo shokissa
	local h, n = rajaaHahmo, 0
	if not h then
		for nimi, x in pairs(laskuri) do
			if x > n and C.hahmo(nimi) then h, n = nimi, x end
		end
	end
	if not h then
		local f = C.kansio("Hahmot")
		for _, m in ipairs(f and f:GetChildren() or {}) do
			if m:IsA("Model") and C.juuri(m) then h = m.Name break end
		end
	end
	return h and { t = hetki or 0, hahmo = h, ilme = "shokki", pisteet = 0 } or nil
end

-- lopullinen suunnitelma: käyttäjän arvot voittavat, puuttuvat haetaan parhaasta hetkestä ja tyylistä
local function suunnitelma(spec, tapahtumat, merkit)
	local tyyli = K.KANSIKUVAT[spec.tyyli or "meemi"] or K.KANSIKUVAT.meemi
	local o = table.clone(tyyli)
	for a, v in pairs(spec) do o[a] = v end
	local autom = (not spec.hahmo or not spec.ilme or spec.hetki) and tapahtumat
		and M.parasHetki(tapahtumat, spec.hahmo, spec.hetki, merkit) or nil
	o.hahmo = spec.hahmo or (autom and autom.hahmo)
	if o.ilme == nil then o.ilme = autom and autom.ilme or "shokki" end
	if o.poosi == nil and autom and autom.hahmo == o.hahmo then o.poosi = autom.poosi end
	if o.merkki == nil and autom and autom.hahmo == o.hahmo then o.merkki = autom.merkki end
	-- kamera: hetken lähikuva tai oletus edestä; tekstille jätetään tilaa
	local k = spec.kamera
	if type(k) ~= "table" then
		k = autom and autom.hahmo == o.hahmo and autom.kamera or { kohde = o.hahmo, rajaus = "lahi", kulma = "edesta", vali = 0.9 }
	end
	k = table.clone(k)
	k.seuraa = nil
	local paikka = type(o.tekstipaikka) == "string" and o.tekstipaikka or "yla"
	if o.teksti and not (type(spec.kamera) == "table" and spec.kamera.yla ~= nil) and not k.pov and not k.yli then
		if k.rajaus == "erlahi" then k.rajaus = "lahi" end
		local tt = TEKSTITILA[paikka]
		k.yla = tt and tt[k.rajaus or "puoli"] or k.yla
	end
	o.kamera = k
	if o.katse == nil then o.katse = "kamera" end
	if type(o.emoji) == "string" then o.emoji = { o.emoji } end
	return o
end
M.suunnitelma = suunnitelma

---------------------------------------------------------------- tila, piilotus ja siivous
local function lisaa(st, o)
	table.insert(st.osat, o)
	return o
end

local function piilota(st, o, kentta)
	if o[kentta] then
		st.piilotetut[o] = kentta
		o[kentta] = false
	end
end

-- muu UI pois kuvasta: tekstit, otsikko, laskuri, kuvat, emojit, kuplat, reaktiot (palautetaan siivouksessa)
local function piilotaUI(st)
	local ui = C.ui
	if ui.ruutu then
		for _, c in ipairs(ui.ruutu:GetChildren()) do
			if c:IsA("GuiObject") then piilota(st, c, "Visible") end
		end
	end
	if ui.gui then
		for _, c in ipairs(ui.gui:GetChildren()) do
			if c:IsA("TextLabel") then piilota(st, c, "Visible") end
		end
	end
	local pg = C.player:FindFirstChildOfClass("PlayerGui")
	for _, c in ipairs(pg and pg:GetChildren() or {}) do
		if c:IsA("BillboardGui") then piilota(st, c, "Enabled") end
	end
end

local function siivoa(jatka)
	local st = tila
	if not st then return end
	tila = nil
	for _, o in ipairs(st.osat) do o:Destroy() end
	for o, kentta in pairs(st.piilotetut) do
		if o.Parent then o[kentta] = true end
	end
	C.rapytysPois = false
	workspace:SetAttribute("ElokuvaKansikuvaValmis", nil)
	if st.kamera and C.Kamera then
		local S = C.Kamera.S
		S.fov, S.kasivara, S.tarkennus = st.kamera.fov, st.kamera.kasivara, nil
	end
	if jatka and st.jaadytetty then C.sulata() end
end
M.siivoa = siivoa

local function tilapaiset()
	local f = workspace:FindFirstChild("ElokuvaTilapaiset")
	if not f then
		f = Instance.new("Folder")
		f.Name = "ElokuvaTilapaiset"
		f.Parent = workspace
	end
	return f
end

---------------------------------------------------------------- ruudun elementit
local function kehys()
	local r = C.ui.ruutu
	local k = r and r.AbsoluteSize or C.cam.ViewportSize
	return r, k.X, k.Y
end

-- maailmanpiste -> ruutu-kehyksen pikselit (nil jos kameran takana)
local function ruudulle(p)
	local v = C.cam:WorldToViewportPoint(p)
	if v.Z <= 0 then return nil end
	local r = C.ui.ruutu
	return Vector2.new(v.X, v.Y) - (r and r.AbsolutePosition or Vector2.zero)
end

-- kohteen keskipiste ja säde (nastoina): hahmolle pää, osalle/mallille rajauslaatikko
local function kohdeAlue(k)
	if typeof(k) == "Vector3" then return k, 1 end
	local o = C.etsiMika(k)
	if not o then return nil, 0 end
	if o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") then
		local head = o:FindFirstChild("Head")
		return head and head.Position or C.paikka(o), 1.4
	end
	if o:IsA("Model") then
		local cf, koko = o:GetBoundingBox()
		return cf.Position, math.clamp(math.max(koko.X, koko.Y, koko.Z) * 0.6, 0.6, 8)
	elseif o:IsA("BasePart") then
		return o.Position, math.clamp(math.max(o.Size.X, o.Size.Y, o.Size.Z) * 0.6, 0.6, 8)
	end
	return C.paikka(o), 1
end

local function pomppaa(o, loppu, viive)
	local us = o:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	us.Scale = 0
	us.Parent = o
	task.delay(viive or 0, function()
		TweenService:Create(us, TweenInfo.new(0.28, Enum.EasingStyle.Back), { Scale = loppu or 1 }):Play()
	end)
	return us
end

-- iso teksti: *sana* = korostusväri, RichText käy; mitoitetaan mahtumaan (UIScale ohittaa 100 px rajan)
local function teksti(parent, W, H, o)
	local fontti = C.Ruutu.fontti(o.fontti, Enum.Font.LuckiestGuy)
	local korostus = C.vari(o.korostusvari, Color3.fromRGB(255, 212, 0))
	local rich = tostring(o.teksti):gsub("%*([^%*]+)%*", function(sana)
		return '<font color="#' .. korostus:ToHex() .. '">' .. sana .. "</font>"
	end)
	if o.isot ~= false then rich = C.Ruutu.isoiksi(rich) end
	local puhdas = (rich:gsub("<[^>]*>", ""))
	local kerroin = tonumber(o.tekstikoko) or 1
	local maxW, maxH = W * 0.9, H * 0.3 * kerroin
	local koko = H * 0.095 * kerroin
	local sk, vk, mitat = 1, koko, Vector2.zero
	for _ = 1, 40 do
		sk = math.max(1, koko / 96)
		vk = math.floor(koko / sk)
		mitat = TextService:GetTextSize(puhdas, vk, fontti, Vector2.new(maxW / sk, 10000)) * sk
		if (mitat.X <= maxW and mitat.Y <= maxH) or koko < 14 then break end
		koko *= 0.93
	end
	local y = type(o.tekstipaikka) == "number" and o.tekstipaikka or TEKSTIPAIKAT[o.tekstipaikka or "yla"] or 0.2
	local function tee(nimi, sisalto, vari, reunavari, dx, dy, z)
		local l = Instance.new("TextLabel")
		l.Name = nimi
		l.BackgroundTransparency = 1
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.new(0.5, dx, y, dy)
		l.Size = UDim2.fromOffset(maxW / sk, mitat.Y / sk * 1.2 + 6)
		l.Font = fontti
		l.TextSize = vk
		l.RichText = true
		l.TextWrapped = true
		l.Text = sisalto
		l.TextColor3 = vari
		l.Rotation = tonumber(o.tekstikulma) or 0
		l.ZIndex = z
		local s = Instance.new("UIStroke")
		s.Color = reunavari
		s.Thickness = math.max(2, H * 0.009 / sk)
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = l
		l.Parent = parent
		pomppaa(l, sk)
		return l
	end
	tee("KansiVarjo", puhdas, Color3.new(0, 0, 0), Color3.new(0, 0, 0), H * 0.006, H * 0.009, 16)
	tee("KansiTeksti", rich, C.vari(o.tekstivari, Color3.new(1, 1, 1)), C.vari(o.tekstireuna, Color3.new(0, 0, 0)), 0, 0, 17)
	return y
end

-- sarjakuvanuoli ruudun pisteeseen P (kärki kohti P:tä, tulee suunnasta d); musta reunus alla
local function nuoli(parent, P, d, H, vari, rako, z)
	local paksuus = math.max(6, H * 0.022)
	local L = H * 0.2
	local karki = P + d * rako
	local hanta = karki + d * L
	local keski = (karki + hanta) / 2
	local suunta = karki - hanta
	local cont = Instance.new("Frame")
	cont.Name = "KansiNuoli"
	cont.BackgroundTransparency = 1
	cont.AnchorPoint = Vector2.new(0.5, 0.5)
	cont.Position = UDim2.fromOffset(keski.X, keski.Y)
	cont.Size = UDim2.fromOffset(L, paksuus * 5)
	cont.Rotation = math.deg(math.atan2(suunta.Y, suunta.X))
	cont.ZIndex = z
	local cy = paksuus * 2.5
	local karkiL = Vector2.new(L, cy)
	local kulma = math.rad(38)
	local tera = paksuus * 3.4
	local reuna = paksuus * 0.35
	local function pala(c, pituus, rot, paks, v, zz)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(c.X, c.Y)
		f.Size = UDim2.fromOffset(pituus, paks)
		f.Rotation = rot
		f.BackgroundColor3 = v
		f.BorderSizePixel = 0
		f.ZIndex = zz
		local uc = Instance.new("UICorner")
		uc.CornerRadius = UDim.new(0.5, 0)
		uc.Parent = f
		f.Parent = cont
	end
	for kerros = 1, 2 do
		local paks = kerros == 1 and (paksuus + reuna * 2) or paksuus
		local lisa = kerros == 1 and reuna * 2 or 0
		local v = kerros == 1 and Color3.new(0, 0, 0) or vari
		local varsi = L - paksuus * 0.6
		pala(Vector2.new(varsi / 2, cy), varsi + lisa, 0, paks, v, z + kerros - 1)
		for _, s in ipairs({ -1, 1 }) do
			local dir = Vector2.new(-math.cos(kulma), s * math.sin(kulma))
			pala(karkiL + dir * (tera / 2 - paksuus / 2), tera + lisa, math.deg(math.atan2(dir.Y, dir.X)), paks, v, z + kerros - 1)
		end
	end
	cont.Parent = parent
	pomppaa(cont, 1, 0.12)
	return cont
end

-- punainen ympyrä (musta reunus) ruudun pisteen P ympärille, säde r pikseleinä
local function rengas(parent, P, r, H, vari, z)
	local paks = math.max(4, H * 0.012)
	local reuna = paks * 0.4
	for kerros = 1, 2 do
		local f = Instance.new("Frame")
		f.Name = "KansiYmpyra"
		f.BackgroundTransparency = 1
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(P.X, P.Y)
		f.ZIndex = z + kerros - 1
		local uc = Instance.new("UICorner")
		uc.CornerRadius = UDim.new(0.5, 0)
		uc.Parent = f
		local s = Instance.new("UIStroke")
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		local keskitetty = pcall(function() s.BorderStrokePosition = Enum.BorderStrokePosition.Center end)
		local rr = (kerros == 1 and not keskitetty) and (r - reuna) or r
		f.Size = UDim2.fromOffset(rr * 2, rr * 2)
		s.Color = kerros == 1 and Color3.new(0, 0, 0) or vari
		s.Thickness = kerros == 1 and (paks + reuna * 2) or paks
		s.Parent = f
		f.Parent = parent
		pomppaa(f, 1, 0.08)
	end
end

-- mangan keskityslinjat reunoille (paikallaan pysyvät)
local function viivat(parent, W, H, vari, z)
	local f = Instance.new("Frame")
	f.Name = "KansiViivat"
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(1, 1)
	f.ZIndex = z
	local rnd = Random.new(7)
	local diag = math.sqrt(W * W + H * H) / 2
	for i = 1, 44 do
		local a = (i / 44) * math.pi * 2 + rnd:NextNumber(-0.05, 0.05)
		local pituus = diag * rnd:NextNumber(0.22, 0.42)
		local rc = diag * rnd:NextNumber(0.6, 0.76) + pituus / 2
		local l = Instance.new("Frame")
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.BorderSizePixel = 0
		l.BackgroundColor3 = vari
		l.Position = UDim2.new(0.5, math.cos(a) * rc, 0.5, math.sin(a) * rc)
		l.Size = UDim2.fromOffset(pituus, math.max(2, H * rnd:NextNumber(0.003, 0.008)))
		l.Rotation = math.deg(a)
		l.ZIndex = z
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.15) })
		g.Parent = l
		l.Parent = f
	end
	f.Parent = parent
end

local function emojit(parent, lista, z)
	for i, e in ipairs(lista) do
		local p = EMOJIPAIKAT[i]
		if not p then break end
		local l = Instance.new("TextLabel")
		l.Name = "KansiEmoji"
		l.BackgroundTransparency = 1
		l.Text = tostring(e)
		l.TextScaled = true
		l.Font = Enum.Font.GothamBold
		l.SizeConstraint = Enum.SizeConstraint.RelativeXX
		l.Size = UDim2.fromScale(0.24, 0.24)
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(p[1], p[2])
		l.Rotation = p[3]
		l.ZIndex = z
		l.Parent = parent
		pomppaa(l, 1, 0.05 * i)
	end
end

-- reaktiomerkki ("!", "?!", "kallo"...) pään viereen, paikallaan
local function merkki(st, m, mk, S)
	local head = m:FindFirstChild("Head")
	local pg = C.player:FindFirstChildOfClass("PlayerGui")
	if not (head and pg) then return end
	local spec = K.REAKTIOT[mk] or { tostring(mk) }
	local bb = Instance.new("BillboardGui")
	bb.Name = "KansiMerkki"
	bb.Adornee = head
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Size = UDim2.fromScale(2.4, 2.4)
	bb.StudsOffsetWorldSpace = S.base.RightVector * 1.35 + Vector3.new(0, 1.45, 0)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.TextScaled = true
	l.Font = Enum.Font.LuckiestGuy
	l.Text = spec[1]
	l.TextColor3 = C.vari(spec[2], Color3.new(1, 1, 1))
	l.Rotation = 10
	l.Parent = bb
	local s = Instance.new("UIStroke")
	s.Thickness = 4
	s.Parent = l
	bb.Parent = pg
	lisaa(st, bb)
	pomppaa(l, 1, 0.1)
end

---------------------------------------------------------------- taustalevy (3D, hahmon takana)
-- 16 kiilan säteilevä kuvio; kiila rakennetaan levenevistä paloista (näyttää kiilalta pienessä koossa)
local function sateet(parent, cw, ch, vari, z)
	local keski = Vector2.new(cw / 2, ch / 2)
	local hv = ch / 1.35 / 2
	local puoliKulma = math.rad(180 / 16 / 2)
	local rajat = { 0.1, 0.2, 0.32, 0.46, 0.62, 0.82, 1.06, 1.36, 1.75, 2.3 }
	for i = 0, 15 do
		local a = math.rad(i * 22.5)
		local dir = Vector2.new(math.cos(a), math.sin(a))
		for j = 1, #rajat - 1 do
			local r0, r1 = rajat[j] * hv, rajat[j + 1] * hv
			local c = keski + dir * ((r0 + r1) / 2)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromOffset(c.X, c.Y)
			f.Size = UDim2.fromOffset(r1 - r0 + 1, 2 * r1 * math.tan(puoliKulma))
			f.Rotation = math.deg(a)
			f.BackgroundColor3 = vari
			f.BackgroundTransparency = 0.15
			f.BorderSizePixel = 0
			f.ZIndex = z
			f.Parent = parent
		end
	end
end

local function taustalevy(st, S, hahmot, o)
	local kp, look = S.base.Position, S.base.LookVector
	local syvyys = 0
	for _, m in ipairs(hahmot) do syvyys = math.max(syvyys, (C.paa(m) - kp):Dot(look)) end
	-- seinä hahmon takana: levy juuri sen eteen; aivan seinässä kiinni -> ei levyä (sumennus riittää)
	local head = C.paa(hahmot[1])
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local ohita = {}
	for _, n in ipairs({ "Hahmot", "Kamerat", "Pisteet", "ElokuvaTilapaiset" }) do
		local f = C.kansio(n)
		if f then table.insert(ohita, f) end
	end
	p.FilterDescendantsInstances = ohita
	local d = syvyys + 3
	local r = workspace:Raycast(head, look * 6, p)
	if r then
		if r.Distance < 1.2 then return end
		d = math.min(d, (head - kp):Dot(look) + r.Distance - 0.3)
	end
	local vp = C.cam.ViewportSize
	local suhde = vp.Y > 0 and vp.X / vp.Y or 16 / 9
	local korkeus = 2 * d * math.tan(math.rad(S.fov) / 2) * 1.35
	local leveys = korkeus * suhde * 1.1
	local osa = Instance.new("Part")
	osa.Name = "ElokuvaKansiTausta"
	osa.Anchored = true
	osa.CanCollide = false
	osa.CanQuery = false
	osa.CanTouch = false
	osa.CastShadow = false
	osa.Transparency = 1
	osa.Size = Vector3.new(leveys, korkeus, 0.2)
	osa.CFrame = CFrame.lookAt(kp + look * d, kp, S.base.UpVector)
	local ppn = 24
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Tausta"
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppn
	sg.LightInfluence = 0
	sg.Parent = osa
	local v1 = C.vari(o.taustavari, Color3.fromRGB(30, 144, 255))
	local v2 = C.vari(o.taustavari2, v1:Lerp(Color3.new(1, 1, 1), 0.45))
	local pohja = Instance.new("Frame")
	pohja.Size = UDim2.fromScale(1, 1)
	pohja.BorderSizePixel = 0
	pohja.BackgroundColor3 = Color3.new(1, 1, 1)
	pohja.ZIndex = 1
	pohja.Parent = sg
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, v1:Lerp(Color3.new(0, 0, 0), 0.25)), ColorSequenceKeypoint.new(0.45, v1:Lerp(v2, 0.5)),
		ColorSequenceKeypoint.new(1, v1:Lerp(Color3.new(0, 0, 0), 0.35)) })
	g.Parent = pohja
	if o.tausta == "sateet" then sateet(sg, leveys * ppn, korkeus * ppn, v2, 2) end
	osa.Parent = tilapaiset()
	lisaa(st, osa)
end

---------------------------------------------------------------- hahmot
local function liioittele(nimi, kerroin)
	local arvot = type(nimi) == "table" and nimi or K.ILMEET[nimi]
	if not arvot then return nil end
	local out = {}
	for p, v in pairs(arvot) do out[p] = math.clamp(v * kerroin, 0, 1) end
	return out
end

-- hahmo kuvaan: ragdoll pois, näkyviin, liike seis, poosi, liioiteltu ilme, katse, ei räpytystä/puhetta
local function lavasta(st, rivi, m, h, poosi, ilme, katse, kerroin)
	rivi({ hahmo = h, ragdoll = false })
	rivi({ hahmo = h, nayta = true })
	if C.Keho and C.Keho.pysayta then C.Keho.pysayta(m) end
	if poosi then rivi({ hahmo = h, poosi = poosi, kesto = 0 }) end
	local I = C.Ilmaisu
	if I then
		local arvot = ilme and liioittele(ilme, kerroin)
		if arvot then I.ilme(m, arvot, 0) end
		if I.lopetaPuhe then I.lopetaPuhe(m) end
		if katse then I.katse(m, katse, 0.05) end
	end
	local vanha = m:FindFirstChild("ElokuvaHehku")
	if vanha and vanha:IsA("Highlight") then piilota(st, vanha, "Enabled") end
end

local function reunusta(st, m, o)
	if o.reuna == false and not o.hehku then return end
	local h = Instance.new("Highlight")
	h.Name = "ElokuvaKansiReuna"
	h.Adornee = m
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.OutlineColor = C.vari(o.reuna, Color3.new(1, 1, 1))
	h.OutlineTransparency = o.reuna == false and 1 or 0
	h.FillColor = C.vari(o.hehku, Color3.new(1, 1, 1))
	h.FillTransparency = o.hehku and 0.78 or 1
	h.Parent = m
	lisaa(st, h)
end

---------------------------------------------------------------- kansikuva
local function aja(ev, id)
	local spec = normalisoi(ev.kansikuva)
	if not spec then return end
	local o = suunnitelma(spec, nykyinen and nykyinen.tapahtumat, nykyinen and nykyinen.asetukset and nykyinen.asetukset.merkit)
	local h = o.hahmo
	local m = h and C.hahmo(h)
	if not (m and C.juuri(m)) then error("kansikuva: hahmoa '" .. tostring(h) .. "' ei löydy (anna kansikuva.hahmo)") end
	siivoa(false)
	C.normaaliAika()
	local st = { osat = {}, piilotetut = {} }
	tila = st
	local function rivi(r)
		local ok, err = pcall(C.suoritaRivi, r, id)
		if not ok then warn("Elokuva (kansikuva): " .. tostring(err)) end
	end

	-- 1) välähdys peittää lavastuksen
	local peite = C.ui.peite
	local siirtyma = o.siirtyma
	if siirtyma == nil then siirtyma = "valahdys" end
	if peite then
		peite.BackgroundColor3 = siirtyma == "musta" and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
		TweenService:Create(peite, TweenInfo.new(siirtyma and 0.04 or 0), { BackgroundTransparency = siirtyma and 0 or 1 }):Play()
	end
	if o.aani ~= false and C.Aani then pcall(C.Aani.soita, o.aani or "napsautus", 0.8) end
	piilotaUI(st)

	-- 2) hahmot kuntoon
	local kerroin = tonumber(o.ilmevoima) or 1.25
	C.rapytysPois = true
	lavasta(st, rivi, m, h, o.poosi, o.ilme, o.katse, kerroin)
	local hahmot = { m }
	for _, x in ipairs(type(o.muut) == "table" and o.muut or {}) do
		local mm = type(x) == "table" and C.hahmo(x.hahmo)
		if mm and C.juuri(mm) then
			lavasta(st, rivi, mm, x.hahmo, x.poosi, x.ilme, x.katse, kerroin)
			table.insert(hahmot, mm)
		end
	end
	if o.efekti then
		local ok, err = pcall(C.Efektit.aja, o.efekti, m, {})
		if not ok then warn("Elokuva (kansikuva): " .. tostring(err)) end
	end
	C.odota(0.12, true)
	if id ~= C.ajoId or tila ~= st then return end

	-- 3) kamera (poosi on nyt rigissä, joten rajaus osuu), tausta, reunat ja värit
	local S = C.Kamera.S
	st.kamera = { fov = S.fov, kasivara = S.kasivara }
	C.Kamera.rauhoita()
	S.fov = tonumber(o.fov) or 50
	S.kallistus = tonumber(o.kallistus) or 0
	rivi({ kamera = o.kamera })
	local sumeus = tonumber(o.sumeus) or 0.8
	S.tarkennus = sumeus > 0 and { kohde = m, sumeus = sumeus, auto = false } or nil
	if o.tausta == "sateet" or o.tausta == "vari" then taustalevy(st, S, hahmot, o) end
	for _, x in ipairs(hahmot) do reunusta(st, x, o) end
	pcall(function() C.Efektit.asetaFiltteri({ filtteri = false, kesto = 0 }) end)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ElokuvaKansiVarit"
	cc.Saturation = tonumber(o.kyllaisyys) or 0.3
	cc.Contrast = tonumber(o.kontrasti) or 0.15
	cc.Brightness = tonumber(o.kirkkaus) or 0
	cc.TintColor = C.vari(o.savy, Color3.new(1, 1, 1))
	cc.Parent = Lighting
	lisaa(st, cc)
	local bl = Instance.new("BloomEffect")
	bl.Name = "ElokuvaKansiHehku"
	bl.Intensity = 0.35
	bl.Size = 24
	bl.Threshold = 0.95
	bl.Parent = Lighting
	lisaa(st, bl)

	-- 4) katse ja poosi asettuvat valkoisen alla, sitten kuva jäädytetään
	C.odota(0.32, true)
	if id ~= C.ajoId or tila ~= st then return end
	C.jaadyta()
	st.jaadytetty = true

	-- 5) ruudun päälle: vinjetti, keskityslinjat, teksti, ympyrä, nuoli, emojit, merkki
	local ruutu, W, H = kehys()
	if ruutu then
		if (tonumber(o.vinjetti) or 0) > 0 then lisaa(st, C.Ruutu.vinjetti(nil, tonumber(o.vinjetti))) end
		local ov = Instance.new("Frame")
		ov.Name = "Kansikuva"
		ov.BackgroundTransparency = 1
		ov.Size = UDim2.fromScale(1, 1)
		ov.ZIndex = 15
		ov.Parent = ruutu
		lisaa(st, ov)
		if o.viivat then viivat(ov, W, H, C.vari(o.viivat, Color3.new(1, 1, 1)), 15) end
		local tekstiY = o.teksti and teksti(ov, W, H, o) or nil
		local ympyraP, ympyraR
		if o.ympyra then
			local p, sade = kohdeAlue(o.ympyra)
			local P = p and ruudulle(p)
			local reunaP = P and ruudulle(p + S.base.RightVector * sade)
			if P and reunaP and P.X > 0 and P.X < W and P.Y > 0 and P.Y < H then
				ympyraP, ympyraR = P, math.max(H * 0.03, (reunaP - P).Magnitude)
				rengas(ov, P, ympyraR, H, C.vari(o.nuolivari, Color3.fromRGB(255, 40, 40)), 18)
			else
				warn("Elokuva (kansikuva): ympyrän kohde '" .. tostring(o.ympyra) .. "' ei näy kuvassa")
			end
		end
		if o.nuoli then
			local p, sade = kohdeAlue(o.nuoli)
			local P = p and ruudulle(p)
			if P and P.X > 0 and P.X < W and P.Y > 0 and P.Y < H then
				local reunaP = ruudulle(p + S.base.RightVector * sade)
				local rako = (ympyraP and (ympyraP - P).Magnitude < 2 and ympyraR + H * 0.02)
					or ((reunaP and (reunaP - P).Magnitude or H * 0.04) * 0.9 + H * 0.015)
				local d = SUUNNAT[o.nuolisuunta]
				if not d then
					local kohti = Vector2.new(W * 0.5, H * (tekstiY or 0.35)) - P
					d = kohti.Magnitude > H * 0.05 and kohti.Unit or Vector2.new(0.6, -0.8)
				end
				nuoli(ov, P, d, H, C.vari(o.nuolivari, Color3.fromRGB(255, 40, 40)), rako, 18)
			else
				warn("Elokuva (kansikuva): nuolen kohde '" .. tostring(o.nuoli) .. "' ei näy kuvassa")
			end
		end
		if type(o.emoji) == "table" then emojit(ov, o.emoji, 19) end
	end
	if o.merkki then merkki(st, m, o.merkki == true and "!" or o.merkki, S) end

	-- 6) paljastus
	if peite then TweenService:Create(peite, TweenInfo.new(siirtyma and 0.22 or 0.01, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play() end
	workspace:SetAttribute("ElokuvaKansikuvaValmis", true)
	local kesto = tonumber(ev.kesto) or tonumber(o.kesto)
	if kesto then
		C.viive(kesto, function()
			if tila == st then siivoa(true) end
		end, true)
	end
end

---------------------------------------------------------------- init
function M.init(c)
	C = c
	K = C.K

	C.kun("palauta", function()
		siivoa(false)
		C.rapytysPois = false
		workspace:SetAttribute("ElokuvaKansikuvaValmis", nil)
	end)

	-- esilasketaan kansikuvan poosi (IK), ettei ensimmäinen käyttö nyi
	C.kun("aloita", function(kohtaus)
		nykyinen = kohtaus
		task.spawn(function()
			for _, x in ipairs(C.kaikkiRivit(kohtaus)) do
				local s = normalisoi(x.ev.kansikuva)
				if s then
					local ok, o = pcall(suunnitelma, s, kohtaus.tapahtumat, kohtaus.asetukset and kohtaus.asetukset.merkit)
					local mm = ok and o.hahmo and C.hahmo(o.hahmo)
					if mm and type(o.poosi) == "string" and C.Ilmaisu and K.POOSIT[o.poosi] then pcall(C.Ilmaisu.laske, mm, o.poosi) end
				end
			end
		end)
	end)

	-- asetukset.kansikuva: kansikuva videon loppuun (ellei kohtauksessa ole omaa kansikuva-riviä)
	C.lisaRivit(function(kohtaus, lista)
		local s = normalisoi((kohtaus.asetukset or {}).kansikuva)
		if not s then return end
		for _, x in ipairs(lista) do
			if x.ev.kansikuva ~= nil and x.ev.kansikuva ~= false then return end
		end
		table.insert(lista, { n = 0, ev = { t = type(s.t) == "number" and s.t or (loppuAika(lista) + 0.3), kansikuva = s } })
	end)

	C.rekisteroi("kansikuva", function(ev, id)
		if ev.kansikuva == false then
			siivoa(true)
			return
		end
		aja(ev, id)
	end, { prio = 10 })

	C.tarkistaja(function(ev, v)
		if ev.kansikuva == nil or ev.kansikuva == false then return end
		local s = normalisoi(ev.kansikuva)
		if not s then
			v("kansikuva: anna true, hahmon nimi tai taulukko")
			return
		end
		for a in pairs(s) do
			if not AVAIMET[a] then v("kansikuva: tuntematon avain '" .. tostring(a) .. "' (kirjoitusvirhe?)") end
		end
		if s.hahmo ~= nil and not C.hahmo(s.hahmo) then v("kansikuva.hahmo: hahmoa '" .. tostring(s.hahmo) .. "' ei löydy kansiosta Hahmot") end
		if type(s.poosi) == "string" and not K.POOSIT[s.poosi] then v("kansikuva.poosi: tuntematon poosi '" .. s.poosi .. "'") end
		if type(s.ilme) == "string" and not K.ILMEET[s.ilme] then v("kansikuva.ilme: tuntematon ilme '" .. s.ilme .. "'") end
		if s.tyyli ~= nil and not K.KANSIKUVAT[s.tyyli] then v("kansikuva.tyyli: tuntematon tyyli '" .. tostring(s.tyyli) .. "'") end
		if s.tausta ~= nil and s.tausta ~= false and not TAUSTAT[s.tausta] then v("kansikuva.tausta: tuntematon tausta '" .. tostring(s.tausta) .. "' (sumea/sateet/vari/false)") end
		if s.tekstipaikka ~= nil and type(s.tekstipaikka) ~= "number" and not TEKSTIPAIKAT[s.tekstipaikka] then
			v("kansikuva.tekstipaikka: '" .. tostring(s.tekstipaikka) .. "' (yla/keski/ala tai luku)")
		end
		if s.nuolisuunta ~= nil and not SUUNNAT[s.nuolisuunta] then v("kansikuva.nuolisuunta: '" .. tostring(s.nuolisuunta) .. "' (vasen/oikea/yla/ala)") end
		if type(s.efekti) == "string" and C.Efektit and not C.Efektit.onEfekti(s.efekti) then v("kansikuva.efekti: tuntematon efekti '" .. s.efekti .. "'") end
		for _, a in ipairs({ "nuoli", "ympyra" }) do
			if type(s[a]) == "string" and not C.etsiMika(s[a]) then v("kansikuva." .. a .. ": '" .. s[a] .. "' ei löydy") end
		end
		if type(s.kamera) == "table" then
			for _, a in ipairs({ "kohde", "yli", "pov" }) do
				if s.kamera[a] and not C.etsiMika(s.kamera[a]) then v("kansikuva.kamera." .. a .. ": '" .. tostring(s.kamera[a]) .. "' ei löydy") end
			end
		elseif s.kamera ~= nil then
			v("kansikuva.kamera pitää olla taulukko (kuten kamera = { kohde = .., rajaus = .. })")
		end
		for i, x in ipairs(type(s.muut) == "table" and s.muut or {}) do
			if type(x) ~= "table" or not C.hahmo(x.hahmo) then
				v("kansikuva.muut[" .. i .. "]: anna { hahmo = \"Nimi\", ilme = .., poosi = .. }")
			else
				if type(x.poosi) == "string" and not K.POOSIT[x.poosi] then v("kansikuva.muut[" .. i .. "]: tuntematon poosi '" .. x.poosi .. "'") end
				if type(x.ilme) == "string" and not K.ILMEET[x.ilme] then v("kansikuva.muut[" .. i .. "]: tuntematon ilme '" .. x.ilme .. "'") end
			end
		end
	end)
end

return M
