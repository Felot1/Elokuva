-- Elokuva v4.0 – aikajanapohjainen kohtaustyökalu Roblox-videoille (YDIN)
-- Ydin: kohtauskello (hidastus/pysäytys), tween-moottori, aikajana, jakelija, tarkistus.
-- Moduulit (lapsina): Kirjasto (data), Ruutu (UI), Kamera, Keho (liike/fysiikka/rekvisiitta),
--   Ilmaisu (poosit/eleet/ilmeet/katse), Efektit, Aani, Lavaste (osa/kyltti/valot), Kansikuva (thumbnail),
--   Tyokalut (Edit-apurit).
-- Kohtausten kirjoittaja ei tarvitse tätä tiedostoa: komennot on kuvattu roblox-elokuva-taidossa.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local E = {}
local C = {}
E.C = C
C.versio = "4.0"
C.player = Players.LocalPlayer
C.cam = workspace.CurrentCamera
C.ajoId = 0
C.uudelleenTunniste = workspace:GetAttribute("ElokuvaUudelleen")
C.asetukset = {}
C.hahmoData = {}
C.ui = {}

---------------------------------------------------------------- yleiset apurit
function C.kansio(n) return workspace:FindFirstChild(n) end

function C.etsi(nimi) -- Hahmot, Pisteet, Kamerat
	if typeof(nimi) == "Instance" then return nimi end
	if type(nimi) ~= "string" then return nil end
	for _, k in ipairs({ "Hahmot", "Pisteet", "Kamerat" }) do
		local f = C.kansio(k)
		local o = f and f:FindFirstChild(nimi)
		if o then return o end
	end
	return nil
end

function C.etsiOsa(nimi) -- Anomaliat, Lavaste, Rekvisiitta, lopuksi koko workspace
	if typeof(nimi) == "Instance" then return nimi end
	if type(nimi) ~= "string" then return nil end
	if nimi:find("/", 1, true) then
		local osat = string.split(nimi, "/")
		local o = (osat[1] == "workspace" or osat[1] == "Workspace") and workspace or C.etsiOsa(osat[1])
		for i = 2, #osat do o = o and o:FindFirstChild(osat[i]) end
		return o
	end
	for _, k in ipairs({ "Anomaliat", "Lavaste", "Rekvisiitta" }) do
		local f = C.kansio(k)
		if f then
			if f.Name == nimi then return f end
			local o = f:FindFirstChild(nimi, true)
			if o then return o end
		end
	end
	return workspace:FindFirstChild(nimi, true)
end

function C.etsiMika(nimi) return C.etsi(nimi) or C.etsiOsa(nimi) end

function C.nimiosumat(nimi)
	local tulos = {}
	if type(nimi) ~= "string" or nimi == "kamera" or nimi:find("/",1,true) then return tulos end
	for _, o in ipairs(workspace.GetDescendants and workspace:GetDescendants() or {}) do
		if o.Name == nimi then table.insert(tulos,o) end
	end
	return tulos
end

function C.hahmo(nimi)
	if typeof(nimi) == "Instance" then return nimi end
	local f = C.kansio("Hahmot")
	return f and type(nimi) == "string" and f:FindFirstChild(nimi) or nil
end

local function luonnollinen(a, b)
	local pa, na = a.Name:match("^(.-)(%d*)$")
	local pb, nb = b.Name:match("^(.-)(%d*)$")
	if pa ~= pb then return a.Name < b.Name end
	return (tonumber(na) or 0) < (tonumber(nb) or 0)
end

-- hahmo="Nimi" | {"A","B"} | "Zombi*" (kaikki joiden nimi alkaa Zombi)
function C.hahmot(nimi)
	local tulos = {}
	if type(nimi) == "table" then
		for _, n in ipairs(nimi) do
			for _, m in ipairs(C.hahmot(n)) do table.insert(tulos, m) end
		end
		return tulos
	end
	local f = C.kansio("Hahmot")
	if not f then return tulos end
	if type(nimi) == "string" and nimi:sub(-1) == "*" then
		local alku = nimi:sub(1, -2)
		for _, m in ipairs(f:GetChildren()) do
			if m:IsA("Model") and m.Name:sub(1, #alku) == alku and m:FindFirstChild("HumanoidRootPart") then
				table.insert(tulos, m)
			end
		end
		table.sort(tulos, luonnollinen)
		return tulos
	end
	local m = C.hahmo(nimi)
	if m then table.insert(tulos, m) end
	return tulos
end

function C.juuri(m) return m and m:FindFirstChild("HumanoidRootPart") end

function C.paikka(o)
	if typeof(o) == "Vector3" then return o end
	if typeof(o) == "CFrame" then return o.Position end
	if type(o) == "string" then o = C.etsiMika(o) end
	if typeof(o) ~= "Instance" then return nil end
	if o:IsA("Model") then
		local r = C.juuri(o)
		return r and r.Position or o:GetPivot().Position
	elseif o:IsA("BasePart") then
		return o.Position
	elseif o:IsA("Attachment") then
		return o.WorldPosition
	elseif o:IsA("PVInstance") then
		return o:GetPivot().Position
	end
	return nil
end

function C.paa(m)
	local h = m:FindFirstChild("Head")
	return h and h.Position or ((C.paikka(m) or Vector3.zero) + Vector3.new(0, 1.5, 0))
end

-- katsekohta: hahmolle pää, muulle keskipiste
function C.kohdePiste(o)
	if typeof(o) == "Vector3" then return o end
	if type(o) == "string" then
		if o == "kamera" then return C.cam.CFrame.Position end
		o = C.etsiMika(o)
	end
	if typeof(o) == "Instance" and o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") then return C.paa(o) end
	return C.paikka(o)
end

function C.vari(v, oletus)
	if typeof(v) == "Color3" then return v end
	if type(v) == "string" then
		local k = C.K and C.K.VARIT[v]
		if k then return k end
		local ok, c = pcall(Color3.fromHex, v)
		if ok then return c end
	end
	return oletus
end

-- animaation laatutaso (asetukset.laatu = 2: lomitus, hengitys, silmät, pehmeä tärähdys...) ja elävyyden voimakkuus
function C.laatu() return tonumber(C.asetukset.laatu) or 1 end
function C.elavyys() return tonumber(C.asetukset.elavyys) or 1 end

function C.tyyli(n)
	if typeof(n) == "EnumItem" then return n end
	local ok, s = pcall(function() return Enum.EasingStyle[n or "Sine"] end)
	return ok and s or Enum.EasingStyle.Sine
end

function C.suunta(n, oletus)
	if typeof(n) == "EnumItem" then return n end
	local ok, s = pcall(function() return Enum.EasingDirection[n] end)
	return (n and ok and s) or oletus or Enum.EasingDirection.Out
end

-- lattian korkeus pisteen alla (ohittaa hahmot ja apuosat)
function C.lattia(pos, ohita)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local lista = {}
	for _, n in ipairs({ "Hahmot", "Kamerat", "Pisteet" }) do
		local f = C.kansio(n)
		if f then table.insert(lista, f) end
	end
	for _, x in ipairs(ohita or {}) do table.insert(lista, x) end
	p.FilterDescendantsInstances = lista
	local r = workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -80, 0), p)
	return r and r.Position.Y or nil
end

-- hahmon korkeus (jalat -> pään yläreuna) ja jalkojen taso
function C.hahmonMitat(m)
	local r = C.juuri(m)
	local hum = m:FindFirstChildOfClass("Humanoid")
	local head = m:FindFirstChild("Head")
	if not (r and hum and head) then return 5.5, (r and r.Position.Y - 3) or 0 end
	local jalat = r.Position.Y - (hum.HipHeight + r.Size.Y / 2)
	local yla = head.Position.Y + head.Size.Y / 2
	return math.max(1, yla - jalat), jalat
end

---------------------------------------------------------------- kohtauskello ja tween-moottori
local kello = { aika = 0, skaala = 1 }
C.kello = kello
function C.aika() return kello.aika end

local function lerpCF(a, b, e)
	if e >= 0 and e <= 1 then return a:Lerp(b, e) end
	local rel = a.Rotation:Inverse() * b.Rotation
	local ax, kulma = rel:ToAxisAngle()
	local rot = a.Rotation * CFrame.fromAxisAngle(ax, kulma * e)
	return rot + (a.Position + (b.Position - a.Position) * e)
end
C.lerpCF = lerpCF

local function lerp(a, b, e)
	local t = typeof(a)
	if t == "number" then return a + (b - a) * e end
	if t == "CFrame" then return lerpCF(a, b, e) end
	if t == "Color3" then return a:Lerp(b, math.clamp(e, 0, 1)) end
	return a:Lerp(b, e)
end
C.lerp = lerp

local tweenit = {}
-- C.tween(aseta, a, b, kesto, tyyli, suunta, {reaali=true, valmis=fn})
-- kohtausaika (oletus) seuraa hidastusta/pysäytystä, reaali=true kulkee aina normaalisti
function C.tween(aseta, a, b, kesto, tyyliNimi, suunta, opt)
	opt = opt or {}
	local tw = {
		aseta = aseta, a = a, b = b, kesto = kesto or 0, t = 0,
		tyyli = C.tyyli(tyyliNimi), suunta = C.suunta(suunta, Enum.EasingDirection.Out),
		reaali = opt.reaali, valmis = opt.valmis,
	}
	if tw.kesto <= 0 then
		pcall(aseta, b)
		tw.ohi = true
		if tw.valmis then task.spawn(tw.valmis) end
		return tw
	end
	pcall(aseta, a)
	table.insert(tweenit, tw)
	return tw
end

function C.peru(tw) if tw then tw.ohi = true end end

local function paivitaTweenit(dts, dt)
	local i = 1
	while i <= #tweenit do
		local tw = tweenit[i]
		if tw.ohi then
			table.remove(tweenit, i)
		else
			tw.t += tw.reaali and dt or dts
			local al = math.clamp(tw.t / tw.kesto, 0, 1)
			local e = TweenService:GetValue(al, tw.tyyli, tw.suunta)
			local ok, err = pcall(tw.aseta, lerp(tw.a, tw.b, e))
			if not ok then
				warn("Elokuva (tween): " .. tostring(err))
				tw.ohi = true
			end
			if al >= 1 then
				tw.ohi = true
				if tw.valmis then task.spawn(tw.valmis) end
			end
			i += 1
		end
	end
end

-- viiveet kohtausajassa (tai reaali=true); perutaan automaattisesti kun kohtaus aloitetaan alusta
local viiveet = {}
function C.viive(s, fn, reaali)
	local v = { jaljella = s or 0, fn = fn, id = C.ajoId, reaali = reaali }
	table.insert(viiveet, v)
	return v
end

local function paivitaViiveet(dts, dt)
	-- Irrota kierroksen jono: herätetty säie voi lisätä uuden odotuksen.
	-- Uusi odotus ei saa kuluttaa saman ruudun dt:tä uudelleen.
	local kierros = viiveet
	viiveet = {}
	for _, v in ipairs(kierros) do
		v.jaljella -= v.reaali and dt or dts
		if v.peruttu or v.id ~= C.ajoId then continue end
		if v.jaljella <= 0 then
			task.spawn(function()
				local ok, err = pcall(v.fn)
				if not ok then warn("Elokuva (viive): " .. tostring(err)) end
			end)
		else
			table.insert(viiveet, v)
		end
	end
end

-- odottaa kohtausajassa (vain korutiineissa)
function C.odota(s, reaali)
	local th = coroutine.running()
	C.viive(s, function() if coroutine.status(th)=="suspended" then task.spawn(th) end end, reaali)
	coroutine.yield()
end

---------------------------------------------------------------- koukut
local HOOK = { paivitys = {}, kamera = {}, kuvanJalkeen = {}, leikkaus = {}, rivi = {}, ennenAnimaatiota = {}, esisim = {}, jalkisim = {}, palauta = {}, valmistele = {}, aloita = {}, skaala = {}, esilataa = {} }
function C.kun(tyyppi, fn)
	assert(HOOK[tyyppi], "tuntematon koukku " .. tostring(tyyppi))
	table.insert(HOOK[tyyppi], fn)
end

local varoitetut = {}
local function ajaKoukut(lista, ...)
	for _, f in ipairs(lista) do
		local ok, err = pcall(f, ...)
		if not ok then
			local s = tostring(err)
			if not varoitetut[s] then
				varoitetut[s] = true
				warn("Elokuva: " .. s)
			end
		end
	end
end

function C.asetaSkaala(s)
	kello.skaala = C.ajovirhe and 0 or math.max(0, s)
	ajaKoukut(HOOK.skaala, kello.skaala)
end

---------------------------------------------------------------- animaatiot (yhteiset)
local ANIM = {
	idle = 507766388, kavely = 507777826, juoksu = 507767714, hyppy = 507765000,
	putoaminen = 507767968, istu = 2506281703, vilkutus = 507770239, osoitus = 507770453,
	hurraus = 507770677, nauru = 507770818, tanssi = 507771019, tanssi2 = 507776043, tanssi3 = 507777268,
}
C.ANIM = ANIM

function C.data(m)
	local d = C.hahmoData[m]
	if not d then
		local hum = m:FindFirstChildOfClass("Humanoid")
		local an = hum and hum:FindFirstChildOfClass("Animator")
		if hum and not an then
			an = Instance.new("Animator")
			an.Parent = hum
		end
		d = { animator = an, cache = {}, nopeudet = {} }
		C.hahmoData[m] = d
	end
	return d
end

function C.lataaAnim(m, nimi)
	local d = C.data(m)
	if not d.animator then return nil end
	local key = tostring(nimi)
	if d.cache[key] then return d.cache[key] end
	local id = ANIM[nimi] or tonumber(nimi)
	local a = Instance.new("Animation")
	a.AnimationId = id and ("rbxassetid://" .. id) or tostring(nimi)
	local t = d.animator:LoadAnimation(a)
	d.cache[key] = t
	return t
end

function C.soita(m, nimi, looppi, nopeus, prio, haivytys)
	local t = C.lataaAnim(m, nimi)
	if not t then return nil end
	local d = C.data(m)
	t.Looped = looppi and true or false
	t.Priority = prio or Enum.AnimationPriority.Action
	t:Play(haivytys or 0.2)
	d.nopeudet[t] = nopeus or 1
	t:AdjustSpeed((nopeus or 1) * kello.skaala)
	return t
end

function C.animNopeus(m, t, nopeus)
	if not t then return end
	C.data(m).nopeudet[t] = nopeus
	t:AdjustSpeed(nopeus * kello.skaala)
end

function C.lopetaAnim(m, nimi, haivytys)
	local d = C.data(m)
	for n, t in pairs(d.cache) do
		if nimi == "kaikki" or n == tostring(nimi) then t:Stop(haivytys or 0.2) end
	end
end

C.kun("skaala", function(s)
	for m, d in pairs(C.hahmoData) do
		for t, n in pairs(d.nopeudet) do
			if t.IsPlaying then t:AdjustSpeed(n * s) end
		end
	end
end)

---------------------------------------------------------------- rekisteri ja jakelija
local YLA, HAHMO = {}, {}
local TUNNETUT = { t = true, hahmo = true, kombo = true, porrastus = true, hajonta = true, jalkeen = true }
local TARKISTAJAT = {}
local PARAMETRIT = {}

-- avaimet: merkkijono tai lista; ensimmäinen rivillä oleva avain käynnistää fn(ev, id)
-- opt.lisa = true: ajetaan myös toisen toiminnon lisänä samalla rivillä (esim. aani)
-- opt.prio: suurempi voittaa, jos rivillä on useita toimintoavaimia (oletus 0)
local jarjNro = 0
local function lisaaRek(lista, avaimet, fn, opt)
	if type(avaimet) == "string" then avaimet = { avaimet } end
	for _, a in ipairs(avaimet) do
		jarjNro += 1
		table.insert(lista, { avain = a, fn = fn, lisa = opt and opt.lisa, prio = (opt and opt.prio) or 0, nro = jarjNro })
		TUNNETUT[a] = true
	end
	table.sort(lista, function(x, y)
		if x.prio ~= y.prio then return x.prio > y.prio end
		return x.nro < y.nro
	end)
end
function C.rekisteroi(avaimet, fn, opt) lisaaRek(YLA, avaimet, fn, opt) end

-- hahmon toiminnot: fn(m, ev, id, indeksi, maara, onLisa)
function C.rekisteroiHahmo(avaimet, fn, opt) lisaaRek(HAHMO, avaimet, fn, opt) end

function C.parametrit(lista)
	for _, a in ipairs(lista) do
		TUNNETUT[a] = true
		PARAMETRIT[a] = true
	end
end

-- rivin toiminnot, jotka eivät toteudu: toinen päätoiminto samalla rivillä tai ylätason toiminto hahmorivillä.
-- Avaimet, jotka ovat myös jonkin toiminnon parametreja (esim. teksti, piilota), ohitetaan.
local function toimintoLista(lista, a)
	for _, r in ipairs(lista) do
		if r.avain == a then return r end
	end
	return nil
end

local function ohitetutToiminnot(ev)
	local ohi = {}
	local lista = ev.hahmo ~= nil and HAHMO or YLA
	local paa = nil
	for _, r in ipairs(lista) do
		if ev[r.avain] ~= nil and not r.lisa then paa = r break end
	end
	local nahty = {}
	if paa then nahty[paa.fn] = true end
	for a in pairs(ev) do
		if type(a) == "string" and not PARAMETRIT[a] then
			local r = toimintoLista(lista, a)
			if r then
				if not r.lisa and not nahty[r.fn] then
					nahty[r.fn] = true
					table.insert(ohi, ("'%s' jää pois, koska rivin päätoiminto on '%s' (yksi päätoiminto per rivi: tee oma rivi samalla t:llä, t = \"+0\")"):format(a, paa and paa.avain or "?"))
				end
			elseif ev.hahmo ~= nil and toimintoLista(YLA, a) then
				table.insert(ohi, ("'%s' ei toimi hahmorivillä (hahmo = ...), tee sille oma rivi ilman hahmoa"):format(a))
			end
		end
	end
	table.sort(ohi)
	return ohi
end

-- fn(ev, v) jossa v(teksti) kirjaa virheen
function C.tarkistaja(fn) table.insert(TARKISTAJAT, fn) end

-- Kameramallit avataan jo aikajanan rakentamisessa, myös Edit-tarkistusta varten.
-- Liikeperheen oma avain voittaa myös toisen nimisen preset-liikkeen (esim. liike vs pushIn).
local KAMERALIIKKEET = { pushIn = true, pullOut = true, kaariajo = true, dollyZoom = true, liike = true }
local function avaaKameramalli(ev)
	local mallit = C.K and C.K.KAMERAMALLIT
	local malli = mallit and mallit[ev.kameramalli]
	if not malli then return ev end -- tuntematon nimi säilyy C.tarkistajan VIRHEEKSI
	local uusi = table.clone(ev)
	local omaLiike = false
	for avain in pairs(KAMERALIIKKEET) do
		if ev[avain] ~= nil then omaLiike = true break end
	end
	for avain, arvo in pairs(malli) do
		local korvattuLiike = omaLiike and (KAMERALIIKKEET[avain] or (arvo == "$kohde" and malli.dollyZoom ~= nil))
		if uusi[avain] == nil and not korvattuLiike then
			if arvo == "$kohde" then
				local kamera = type(ev.kamera) == "table" and ev.kamera or {}
				local kuvassa = type(ev.kuvakohteet) == "table" and ev.kuvakohteet[1] or nil
				local kohde = ev.kohde or kamera.kohde or kuvassa
				if type(kohde) == "table" then kohde = kohde[1] end
				uusi[avain] = kohde or "$kohde" -- puuttuva kohde antaa tarkistuksessa VIRHEEN
			else
				uusi[avain] = arvo
			end
		end
	end
	return uusi
end

C.parametrit({ "kameramalli", "huippu" })
function C.tyylipohja(as)
	local nimi = (as or C.asetukset).tyylipohja or "foxblox"
	return C.K and C.K.TYYLIPOHJAT[nimi]
end
C.tarkistaja(function(ev, v)
	if ev.kameramalli == nil then return end
	if type(ev.kameramalli) ~= "string" or not (C.K and C.K.KAMERAMALLIT[ev.kameramalli]) then
		v("tuntematon kameramalli '" .. tostring(ev.kameramalli) .. "'")
	elseif ev.hahmo ~= nil then
		v("kameramalli kuuluu kamerariville ilman hahmo-avainta")
	elseif ev.dollyZoom ~= nil and ev.kameramalli == "huono_uutinen"
		and (ev.kohde == nil or ev.kohde == false or ev.kohde == "$kohde") then
		v("kameramalli '" .. ev.kameramalli .. "': kohde puuttuu (anna kohde, kamera.kohde tai kuvakohteet[1])")
	end
end)

local function valitse(lista, ev)
	local paa
	for _, r in ipairs(lista) do
		if ev[r.avain] ~= nil and not r.lisa then paa = r break end
	end
	if not paa then
		for _, r in ipairs(lista) do
			if ev[r.avain] ~= nil then paa = r break end
		end
	end
	local lisat, nahty = {}, {}
	if paa then nahty[paa.fn] = true end
	for _, r in ipairs(lista) do
		if r.lisa and ev[r.avain] ~= nil and not nahty[r.fn] then
			nahty[r.fn] = true
			table.insert(lisat, r)
		end
	end
	return paa, lisat
end

local function kasittele(ev, id)
	ajaKoukut(HOOK.rivi,ev)
	if ev.hahmo ~= nil then
		local lista = C.hahmot(ev.hahmo)
		if #lista == 0 then error("hahmoa '" .. tostring(ev.hahmo) .. "' ei löydy kansiosta Hahmot") end
		local paa, lisat = valitse(HAHMO, ev)
		if not paa then error("hahmolle ei annettu toimintoa") end
		local porr = ev.porrastus or 0
		for i, m in ipairs(lista) do
			local function tee()
				if id ~= C.ajoId then return end
				paa.fn(m, ev, id, i, #lista, false)
				for _, r in ipairs(lisat) do
					local ok, err = pcall(r.fn, m, ev, id, i, #lista, true)
					if not ok then warn("Elokuva (" .. r.avain .. "): " .. tostring(err)) end
				end
			end
			if porr > 0 and i > 1 then C.viive(porr * (i - 1), tee) else tee() end
		end
		return
	end
	local paa, lisat = valitse(YLA, ev)
	if not paa then error("tuntematon tapahtuma (ei toimintoa)") end
	paa.fn(ev, id, false)
	for _, r in ipairs(lisat) do
		local ok, err = pcall(r.fn, ev, id, true)
		if not ok then warn("Elokuva (" .. r.avain .. "): " .. tostring(err)) end
	end
end

---------------------------------------------------------------- suhteellinen ajoitus
-- t = "+0.5" / "-0.2": edellisen rivin (tiedostojärjestyksessä) ajasta. jalkeen = 0.3 (true = 0.25): kun kaikki
-- edelliset repliikit (puhu/kertoja) ovat loppuneet, kuitenkin aikaisintaan edellisen rivin jälkeen; ohittaa t:n.

-- repliikin kesto aikajanalle; Aani tarkentaa (TTS:n oikea pituus tai tavuarvio)
function C.puheKesto(ev) return ev.kesto or 2 end

-- palauttaa rivit t ratkaistuna numeroksi; muutetut rivit kopioidaan (kohtaustiedoston taulukoita ei muuteta)
function C.ratkaiseAjat(tapahtumat, merkit, alku, syvyys)
	local out = {}
	merkit = merkit or C.asetukset.merkit or {}
	alku, syvyys = alku or 0, syvyys or 0
	local ed, puheLoppu = alku, nil
	for i, ev in ipairs(tapahtumat) do
		local t = ev.t
		if ev.jalkeen ~= nil and ev.jalkeen ~= false then
			t = math.max(puheLoppu or ed, ed) + (type(ev.jalkeen) == "number" and ev.jalkeen or 0.25)
		elseif type(t) == "string" then
			if t:sub(1, 1) == "@" then
				t = C.Ajoitus.merkki(t, merkit) or t
			else
				local d = tonumber((t:gsub("^%s*%+", "")))
				if d then t = ed + d end
			end
		elseif type(t) == "number" then
			t += alku
		end
		if t ~= ev.t then
			ev = table.clone(ev)
			ev.t = t
		end
		if ev.osio ~= nil then
			local kelpaa = type(ev.osio) == "string" and type(ev.tapahtumat) == "table" and C.Ajoitus.alku(t) and syvyys < 8
			for k in pairs(ev) do if not ({ osio=1, t=1, tapahtumat=1, jalkeen=1 })[k] then kelpaa = false end end
			if kelpaa then
				local lapset, viime, puhe = C.ratkaiseAjat(ev.tapahtumat, merkit, t, syvyys + 1)
				for _, lapsi in ipairs(lapset) do table.insert(out, lapsi) end
				ed = viime
				if puhe then puheLoppu = math.max(puheLoppu or puhe, puhe) end
			else
				table.insert(out, ev) -- säilytä virheellinen osio tarkistukselle, älä aja lapsia väärässä ajassa
			end
			continue
		end
		table.insert(out, ev)
		if C.Ajoitus.alku(t) then
			ed = t
			if ev.puhu ~= nil or ev.kertoja ~= nil then
				local ok, d = pcall(C.puheKesto, ev)
				local loppu = t + ((ok and type(d) == "number") and d or 2)
				puheLoppu = math.max(puheLoppu or loppu, loppu)
			end
		end
	end
	return out, ed, puheLoppu
end

-- moduulit voivat ajaa rivin suoraan (esim. kansikuva: kamera, poosi); virheet nousevat kutsujalle
function C.suoritaRivi(ev, id) kasittele(ev, id or C.ajoId) end

---------------------------------------------------------------- kombot (Kirjasto.KOMBOT) avataan ennen ajoa
local function laajenna(tapahtumat, merkit)
	local out = {}
	local function lisaa(ev, n, syvyys)
		if ev.kameramalli ~= nil then ev = avaaKameramalli(ev) end
		if ev.kombo ~= nil and syvyys < 5 then
			local k = C.K.KOMBOT[ev.kombo]
			if not k then
				warn(("Tapahtuma #%d: tuntematon kombo '%s'"):format(n, tostring(ev.kombo)))
				table.insert(out, { n = n, ev = ev })
				return
			end
			local alku, kaytetyt = #out + 1, {}
			-- "$nimi" = kombotapahtuman arvo, "$nimi|oletus" = oletusarvolla (myös dt:ssä, esim. dt = "$kesto|1.6")
			local function arvo(v)
				if type(v) == "string" and v:sub(1, 1) == "$" then
					local nimi, oletus = v:match("^%$([%w_]+)|(.*)$")
					if not nimi then nimi = v:sub(2) end
					kaytetyt[nimi] = true
					v = ev[nimi]
					if v == nil and oletus then v = tonumber(oletus) or oletus end
				end
				return v
			end
			for _, osa in ipairs(k) do
				local uusi = {}
				for a, v in pairs(osa) do
					v = arvo(v)
					if a ~= "dt" and v ~= nil then uusi[a] = v end
				end
				local dt = tonumber(arvo(osa.dt)) or 0
				-- virheellinen t (esim. t = "abc") siirtyy osille, jotta tarkistus huomaa sen
				if ev.t == nil or type(ev.t) == "number" then uusi.t = (ev.t or 0) + dt else uusi.t = ev.t end
				lisaa(uusi, n, syvyys + 1)
			end
			-- Kombon parametrit eivät ole uusia toimintoja. Rivin omat toiminnot ja lisät säilyvät.
			local oma = table.clone(ev)
			oma.kombo = nil
			local lisat = { ilme = true, katse = true, reaktio = true, aani = true }
			for a in pairs(kaytetyt) do
				if toimintoLista(ev.hahmo ~= nil and HAHMO or YLA, a) and not lisat[a] then oma[a] = nil end
			end
			for a in pairs(lisat) do
				for j = alku, #out do
					local osa = out[j].ev
					if osa.t == ev.t and osa.hahmo == ev.hahmo and osa[a] == ev[a] then oma[a] = nil break end
				end
			end
			local paa = valitse(ev.hahmo ~= nil and HAHMO or YLA, oma)
			if paa or oma.ilme ~= nil or oma.katse ~= nil or oma.reaktio ~= nil then table.insert(out, { n = n, ev = oma }) end
		else
			table.insert(out, { n = n, ev = ev })
		end
	end
	for i, ev in ipairs(C.ratkaiseAjat(tapahtumat, merkit)) do lisaa(ev, i, 0) end
	return out
end
C.laajenna = laajenna

-- moduulit voivat lisätä kohtaukseen rivejä (esim. asetukset.kansikuva videon loppuun): fn(kohtaus, lista)
local LISARIVIT = {}
function C.lisaRivit(fn) table.insert(LISARIVIT, fn) end

local function kaikkiRivit(kohtaus)
	local lista = laajenna((kohtaus and kohtaus.tapahtumat) or {}, (kohtaus and kohtaus.asetukset and kohtaus.asetukset.merkit) or {})
	for _, f in ipairs(LISARIVIT) do
		local ok, err = pcall(f, kohtaus or {}, lista)
		if not ok then warn("Elokuva (lisärivit): " .. tostring(err)) end
	end
	return lista
end
C.kaikkiRivit = kaikkiRivit

function C.onKameranvaihto(ev)
	return ev.hahmo == nil and (ev.kamera ~= nil or ev.katso ~= nil or ev.seuraa ~= nil or ev.seuranta ~= nil or ev.whipPan ~= nil or ev.kiertaa ~= nil or ev.rata ~= nil)
end

-- Vakaa järjestys myös kombon osille. Kamera käynnistyy ennen saman ajan siirtoja.
function C.jarjestaRivit(lista)
	for i, x in ipairs(lista) do x.jarj = i end
	table.sort(lista, function(a, b)
		local ta, tb = tonumber(a.ev.t) or 0, tonumber(b.ev.t) or 0
		if ta ~= tb then return ta < tb end
		local ka, kb = C.onKameranvaihto(a.ev), C.onKameranvaihto(b.ev)
		if not not ka ~= not not kb then return not not ka end
		return a.jarj < b.jarj
	end)
	return lista
end

function C.ajoitaSiirrot(lista)
	C.jarjestaRivit(lista)
	for _, x in ipairs(lista) do
		if x.ev.siirra ~= nil and x.ev.leikkauksessa then
			for _, kamera in ipairs(lista) do
				if C.onKameranvaihto(kamera.ev) and (kamera.ev.t or 0) >= (x.ev.t or 0) then
					x.odotaKamera = kamera.ev
					break
				end
			end
			if x.odotaKamera then
				x.ev = table.clone(x.ev)
				x.ev.t = x.odotaKamera.t
			else
				x.ohita = true -- tarkistus kertoo puuttuvasta leikkauksesta
			end
		end
	end
	return C.jarjestaRivit(lista)
end

local leikkausJonot, tehdytLeikkaukset = {}, {}
function C.kameraVaihtui(ev)
	tehdytLeikkaukset[ev] = true
	local jono = leikkausJonot[ev]
	leikkausJonot[ev] = nil
	for _, fn in ipairs(jono or {}) do fn() end
	ajaKoukut(HOOK.leikkaus,ev)
end
C.kun("palauta", function()
	table.clear(leikkausJonot)
	table.clear(tehdytLeikkaukset)
end)
C.parametrit({ "leikkauksessa" })

---------------------------------------------------------------- ajan hallinta
local skaalaTw
local jaa = nil -- jäädytys: { ennen = skaala }; hidastukset päivittävät vain muistettua arvoa
function C.kelloTila()
	return { aika = kello.aika, skaala = kello.skaala, jaa = jaa and table.clone(jaa),
		pysahtynyt = C.pysahtynyt, kaynnissa = C.kaynnissa, alku = C.alku, esikelaus = C.esikelaus }
end
function C.palautaKello(s)
	if C.ajovirhe then return end -- mittausapuri ei saa ohittaa juuren turvapysäytystä
	kello.aika, jaa = s.aika, s.jaa
	C.pysahtynyt, C.kaynnissa, C.alku, C.esikelaus = s.pysahtynyt, s.kaynnissa, s.alku, s.esikelaus
	C.asetaSkaala(s.skaala)
	workspace:SetAttribute("ElokuvaAika", s.aika)
end
local function perusSkaala(s)
	if jaa then jaa.ennen = s else C.asetaSkaala(s) end
end
local function hidastusTw(a, b, liuku, tyyli)
	C.peru(skaalaTw)
	skaalaTw = C.tween(perusSkaala, a, b, liuku, tyyli or "Quad", Enum.EasingDirection.InOut, { reaali = true })
end

C.rekisteroi({ "hidastus", "pikakelaus" }, function(ev, id)
	if C.esikelaus then return end
	local kohde = ev.hidastus or ev.pikakelaus
	local liuku = ev.liuku or 0
	hidastusTw(jaa and jaa.ennen or kello.skaala, kohde, liuku, ev.tyyli)
	if ev.kesto then
		C.viive(ev.kesto + liuku, function()
			hidastusTw(jaa and jaa.ennen or kello.skaala, 1, liuku, ev.tyyli)
		end, true)
	end
end)

function C.jaadyta(kesto)
	if not jaa then jaa = { ennen = kello.skaala > 0 and kello.skaala or 1 } end
	C.asetaSkaala(0)
	local oma = {}
	jaa.id = oma
	if kesto then
		C.viive(kesto, function()
			if jaa and jaa.id == oma then C.sulata() end
		end, true)
	end
end

function C.sulata()
	if C.ajovirhe then return end
	if not jaa then return end
	local e = jaa.ennen
	jaa = nil
	C.asetaSkaala(e)
end

-- normaali tahti heti: perutaan hidastus, pysäytys ja pikakelaus (kansikuva tarvitsee tasaisen kellon)
function C.normaaliAika()
	C.peru(skaalaTw)
	jaa = nil
	C.esikelaus = false
	C.asetaSkaala(1)
end

C.rekisteroi("pysayta", function(ev, id)
	if C.esikelaus then return end
	C.jaadyta(ev.pysayta)
end)

---------------------------------------------------------------- tarkistus (toimii myös Edit-tilassa)
-- Häivytykset ovat reaaliaikaa; Edit-tarkistus käyttää ilmoitettuja kestoja (normaalinopeus).
function C.peitettyAikana(lista, t, as)
	local suljettu, asti = (as or {}).aloitaMustasta ~= false, -math.huge
	for _, x in ipairs(lista) do
		local ev = x.ev
		if type(ev.t) ~= "number" or ev.t > t then continue end
		if ev.haivytys then
			suljettu = ev.haivytys == "mustaan" or ev.haivytys == "valkoiseen"
			asti = ev.t + (ev.kesto or 1)
		elseif C.onKameranvaihto(ev) and (ev.siirtyma == "musta" or ev.siirtyma == "valahdys") then
			suljettu, asti = false, ev.t + (ev.siirtyma == "musta" and 0.25 or 0.3)
		end
	end
	return suljettu or t <= asti
end

function C.ruutuPeitetty()
	local peite = C.ui.peite
	return (C.peiteAsti and os.clock() <= C.peiteAsti) or (peite and peite.BackgroundTransparency <= 0.02) or false
end
C.kun("palauta", function() C.peiteAsti = nil end)

-- muokkausetäisyys kirjoitusvirheen ehdotukseen (kaanna → kaanny)
local function muokkausEtaisyys(a, b)
	local m, n = #a, #b
	if math.abs(m - n) > 2 then return 99 end
	local ed = {}
	for j = 0, n do ed[j] = j end
	for i = 1, m do
		local vasen = ed[0]
		ed[0] = i
		for j = 1, n do
			local ylos = ed[j]
			ed[j] = math.min(ed[j] + 1, ed[j - 1] + 1, vasen + (a:byte(i) == b:byte(j) and 0 or 1))
			vasen = ylos
		end
	end
	return ed[n]
end

-- hahmorivi, jolla ei ole yhtään hahmotoimintoa: kaatuisi vasta ajossa ("hahmolle ei annettu toimintoa")
local function hahmorivinToimintoVirhe(ev)
	local outot = {}
	for a in pairs(ev) do
		if type(a) == "string" and a ~= "t" and a ~= "hahmo" and not toimintoLista(HAHMO, a) then
			local paras, etaisyys = nil, 3
			for _, r in ipairs(HAHMO) do
				local d = muokkausEtaisyys(a, r.avain)
				if d < etaisyys then paras, etaisyys = r.avain, d end
			end
			table.insert(outot, paras and ("'%s' (tarkoititko '%s'?)"):format(a, paras) or ("'%s'"):format(a))
		end
	end
	table.sort(outot)
	return "hahmorivillä ei ole hahmotoimintoa" .. (#outot > 0 and (": ei toimi hahmolle: " .. table.concat(outot, ", ")) or "")
		.. " (esim. kavele, kaanny, poosi, anim, ele, istu, pitele)"
end

function E.tarkista(kohtaus, hiljaa, tarkistettavat)
	-- asetukset vaikuttavat ajoitukseen (esim. TTS-puheen pituus), myös Edit-tilan tarkistuksessa
	if kohtaus and kohtaus.asetukset then C.asetukset = kohtaus.asetukset end
	local virheet, varoitukset = 0, 0
	local viestit = {}
	local lista = tarkistettavat or kaikkiRivit(kohtaus)
	C.jarjestaRivit(lista)
	local function kirjaa(teksti, virhe)
		if virhe then virheet += 1 else varoitukset += 1 end
		local s = (virhe and "VIRHE: " or "VAROITUS: ") .. teksti
		table.insert(viestit, s)
		if not hiljaa then warn(s) end
	end
	for _, x in ipairs(lista) do
		local ev, i = x.ev, x.n
		local function v(teksti)
			x.ohita = true
			kirjaa(("Tapahtuma #%d: %s; rivi ohitetaan"):format(i, teksti), true)
		end
		local function w(teksti)
			kirjaa(("Tapahtuma #%d: %s"):format(i, teksti), false)
		end
		for _, avain in ipairs({"osa","kyltti","katse"}) do
			local osumat = C.nimiosumat(ev[avain])
			if #osumat > 1 then
				w(avain .. " '" .. ev[avain] .. "' löytyy " .. #osumat .. " kertaa; käytä polkua (esim. Lavaste/Huone/Osa)")
			end
		end
		if ev.kombo ~= nil then v("komboa ei voitu laajentaa (tuntematon nimi tai yli 5 sisäkkäistä komboa)") end
		if ev.osio ~= nil then v("virheellinen osio: tarkista nimi, t, tapahtumat, osion avaimet ja enintään 8 sisäkkäistä osiota") end
		if ev.hahmo == nil then
			for _, a in ipairs({ "ilme", "katse", "reaktio" }) do
				if ev[a] ~= nil and not toimintoLista(YLA, a) then v(a .. ": lisältä puuttuu hahmo") end
			end
		end
		if ev.siirra ~= nil and type(ev.t) == "number" then
			local seuraava
			for _, y in ipairs(lista) do
				if C.onKameranvaihto(y.ev) and type(y.ev.t) == "number" and y.ev.t >= ev.t then seuraava = y.ev.t break end
			end
			if ev.leikkauksessa and not seuraava then
				v("leikkauksessa: seuraavaa kameranvaihtoa ei ole; siirtorivi ohitetaan")
			elseif not ev.leikkauksessa and seuraava and seuraava > ev.t and seuraava - ev.t < 0.3
				and not C.peitettyAikana(lista, ev.t, C.asetukset) then
				w(("siirra on %.2f s ennen kameranvaihtoa; tarkista näkyvyys tai käytä leikkauksessa = true"):format(seuraava - ev.t))
			end
		end
		if ev.t == nil then
			v("t puuttuu (t = 1.5, t = \"+0.4\" tai jalkeen = 0.3)")
		elseif not C.Ajoitus.alku(ev.t) then
			local _, syy
			if type(ev.t) == "string" and ev.t:sub(1,1) == "@" then _, syy = C.Ajoitus.merkki(ev.t, C.asetukset.merkit) end
			v(syy or ("t = '" .. tostring(ev.t) .. "' ei kelpaa (numero, @Merkki+0.1, +0.4 tai jalkeen = 0.3)"))
		end
		for a in pairs(ev) do
			if not TUNNETUT[a] then v("tuntematon avain '" .. tostring(a) .. "' (kirjoitusvirhe?)") end
		end
		if ev.hahmo ~= nil then
			local nimet = type(ev.hahmo) == "table" and ev.hahmo or { ev.hahmo }
			for _, n in ipairs(nimet) do
				if type(n) == "string" and n:sub(-1) ~= "*" and not C.hahmo(n) then
					v("hahmoa '" .. n .. "' ei löydy kansiosta Hahmot")
				end
			end
		end
		if ev.hahmo ~= nil and ev.kombo == nil and ev.osio == nil and not valitse(HAHMO, ev) then
			v(hahmorivinToimintoVirhe(ev))
		end
		for _, teksti in ipairs(ohitetutToiminnot(ev)) do w(teksti) end
		for _, f in ipairs(TARKISTAJAT) do
			local ok, err = pcall(f, ev, v, w)
			if not ok then w("tarkistus epäonnistui: " .. tostring(err)) end
		end
	end
	if C.Kamera and C.Kamera.tarkistaKamerat then
		local ok, err = pcall(C.Kamera.tarkistaKamerat, lista, function(s) kirjaa(s, false) end)
		if not ok then kirjaa("kameratarkistus epäonnistui: " .. tostring(err), false) end
	end
	if C.Keho and C.Keho.tarkistaReitit then
		local ok, err = pcall(C.Keho.tarkistaReitit, lista, function(s) kirjaa(s,false) end)
		if not ok then kirjaa("reittitarkistus epäonnistui: " .. tostring(err),false) end
	end
	-- aloitaMustasta (oletus päällä): kuva pysyy mustana, kunnes häivytys avaa sen
	local as = kohtaus and kohtaus.asetukset
	if as and as.tyylipohja ~= nil and not (C.K and C.K.TYYLIPOHJAT[as.tyylipohja]) then
		kirjaa("asetukset.tyylipohja: tuntematon tyyli '" .. tostring(as.tyylipohja) .. "' (foxblox)", true)
	end
	for _, key in ipairs({ "istuinsovitus", "poosiversio" }) do
		if as and as[key] ~= nil and as[key] ~= 1 and as[key] ~= 2 then kirjaa("asetukset." .. key .. ": 1 tai 2", true) end
	end
	for _, key in ipairs({ "alkukuva", "sailytaIstuminen", "ikTurva", "kameraTurva", "kasivaraKello" }) do
		if as and as[key] ~= nil and type(as[key]) ~= "boolean" then kirjaa("asetukset." .. key .. ": true tai false", true) end
	end
	if as and as.kameraElo ~= nil then
		local x = as.kameraElo
		if type(x) ~= "number" or x ~= x or x < 0 or x > 1 then kirjaa("asetukset.kameraElo: luku 0…1", true) end
	end
	if as and as.aloitaMustasta ~= false and #lista > 0 then
		local avattu = false
		for _, x in ipairs(lista) do
			local h = x.ev.haivytys
			if (h == "auki" or h == "valahdys") and type(x.ev.t) == "number" and x.ev.t <= 1.5 then avattu = true break end
		end
		if not avattu then
			local s = "Kuva alkaa mustana (asetukset.aloitaMustasta), mutta mikään rivi ei avaa sitä alussa: lisää { t = 0, haivytys = \"auki\", kesto = 0.5 } tai aseta aloitaMustasta = false"
			kirjaa(s, false)
		end
	end
	return virheet, viestit, varoitukset
end

---------------------------------------------------------------- pääsilmukka
local jono, jonoI = {}, 1
local yhteydet = {}

-- Pelkkä lukutarkistus. Myös vääristynyt kiertomatriisi (NaN/Inf) hylätään.
function C.juuriVirhe()
	local kansio = C.kansio("Hahmot")
	for _, m in ipairs(kansio and kansio:GetChildren() or {}) do
		local r = C.juuri(m)
		if not r then continue end
		local cf, p = r.CFrame, r.Position
		local viallinen = p.X*p.X + p.Y*p.Y + p.Z*p.Z > 1e10
		for _, a in ipairs({cf:GetComponents()}) do
			if a ~= a or math.abs(a) == math.huge then viallinen = true end
		end
		if viallinen then
			return ("VIRHE: %s HumanoidRootPart on yli 100000 nastan päässä origosta tai sisältää NaN/Inf-arvon; ajo pysäytetty. Korjaa hahmo Editissä."):format(m.Name)
		end
	end
end

function C.tarkistaAjonJuuret()
	if C.ajovirhe then return false end
	local virhe = C.juuriVirhe()
	if not virhe then return true end
	C.ajovirhe = virhe
	C.ajoId += 1 -- vanhat odottavat tapahtumat eivät saa jatkaa
	C.kaynnissa, C.esikelaus, C.pysahtynyt = false, false, true
	jono, jonoI = {}, 1
	table.clear(viiveet)
	for _, tw in ipairs(tweenit) do tw.ohi = true end
	table.clear(leikkausJonot)
	C.jaadyta()
	warn("Elokuva: " .. virhe)
	return false
end

function C.seuraavaKameranvaihto()
	for i = jonoI, #jono do
		if C.onKameranvaihto(jono[i].ev) then return jono[i].ev.t end
	end
	return nil
end

local function suorita(ev, n, id)
	if id ~= C.ajoId then return end
	if not C.tarkistaAjonJuuret() then return end
	local ok, err = pcall(kasittele, ev, id)
	if not ok then warn(("Tapahtuma #%d: %s"):format(n, tostring(err))) end
	C.tarkistaAjonJuuret()
end

local function alkuasennot(kohtaus)
	local lista = kaikkiRivit(kohtaus)
	E.tarkista(kohtaus, true, lista)
	C.ajoitaSiirrot(lista)
	-- Siirrot ensin riippumatta lähteen rivijärjestyksestä, sitten poosit ja istuinsovitus.
	for _, avain in ipairs({ "siirra", "poosi" }) do
		for _, x in ipairs(lista) do
			local ev = x.ev
			if not x.ohita and ev.t == 0 and ev.hahmo and ev[avain] ~= nil then
				local rivi = table.clone(ev)
				-- Parametrit säilyvät, mutta saman rivin lisät kuuluvat vain aikajonoon.
				for _, rek in ipairs(HAHMO) do
					if rek.avain ~= avain and rek.avain ~= "pohja" then rivi[rek.avain] = nil end
				end
				rivi.kesto = 0
				suorita(rivi, x.n, C.ajoId)
			end
		end
	end
	if C.Ilmaisu and C.Ilmaisu.alkukuva then C.Ilmaisu.alkukuva() end
end

local function kaynnista()
	if #yhteydet > 0 then return end
	table.insert(yhteydet, RunService.RenderStepped:Connect(function(dt)
		if not C.tarkistaAjonJuuret() then return end
		-- Attribuuttisignaali voi tulla RenderSteppedin jälkeen. Vanha ajo ei saa
		-- kuluttaa uuden ajon pysäytyspyyntöä odottaessaan Ohjaajan callbackia.
		if workspace:GetAttribute("ElokuvaUudelleen") ~= C.uudelleenTunniste then return end
		if C.esikelaus then
			C.esikelausKierrokset = (C.esikelausKierrokset or 0) + 1
			if C.esikelausKierrokset > 3000 then
				C.esikelausVirhe = "Esikelaus ylitti 3000 päivitystä; tarkista pysäytysaika ja kellon nopeus"
				C.esikelaus = false
				C.jaadyta()
				warn("Elokuva: "..C.esikelausVirhe)
			end
		else C.esikelausKierrokset = 0 end
		local dts = dt * kello.skaala
		local ps = workspace:GetAttribute("ElokuvaPysahdy")
		C.pysahdyPyynto = type(ps) == "number" and ps == ps and ps >= 0 and ps < math.huge and ps or nil
		local raja = C.pysahdyPyynto
		if C.kaynnissa and raja then dts = math.min(dts, math.max(0, raja-kello.aika)) end
		if C.Kuvatarkastus then dts = C.Kuvatarkastus.rajaaAskel(dts) end
		-- pikakelaus ei ylitä kohdetta (muuten kuva jää jopa 0.17 s liian myöhäiseen kohtaan)
		if C.esikelaus and C.alku and kello.aika < C.alku then dts = math.min(dts, C.alku - kello.aika) end
		kello.aika += dts
		local as = C.asetukset
		if C.esikelaus and kello.aika >= (C.alku or 0) then
			C.esikelaus = false
			C.asetaSkaala(1)
		end
		if as.pysahdy and not C.pysahtynyt and kello.aika >= as.pysahdy and C.kaynnissa then
			C.pysahtynyt = true
			C.jaadyta()
		end
		workspace:SetAttribute("ElokuvaAika", kello.aika)
		-- testiohjaus attribuuteilla: ElokuvaPysahdy = aika (pysäyttää kuvan), ElokuvaJatka = true
		if raja and C.kaynnissa and kello.aika >= raja then
			workspace:SetAttribute("ElokuvaPysahdy", nil)
			C.pysahdyPyynto = nil
			C.jaadyta()
		end
		if workspace:GetAttribute("ElokuvaJatka") then
			workspace:SetAttribute("ElokuvaJatka", nil)
			C.sulata()
		end
		-- ElokuvaHyppaa = t: pikakelaa äänettömästi kohtaan t ja jäädyttää kuvan siihen (taaksepäin: ajo alusta kohtaan t).
		-- Seuraava hyppy tai ElokuvaJatka = true vapauttaa. Ei tarvitse odottaa kohtauksen alkua uudelleen.
		local hy = workspace:GetAttribute("ElokuvaHyppaa")
		if type(hy) == "number" and C.kaynnissa and C.kohtaus then
			workspace:SetAttribute("ElokuvaHyppaa", nil)
			workspace:SetAttribute("ElokuvaPysahdy", hy)
			if hy <= kello.aika + 0.02 then
				task.spawn(E.aja, C.kohtaus, { alku = math.max(hy, 0.01) })
			else
				C.sulata()
				C.alku = hy
				C.esikelaus = true
				C.asetaSkaala((C.asetukset and C.asetukset.kelausnopeus) or 10)
			end
		end
		while jonoI <= #jono and (jono[jonoI].ev.t or 0) <= kello.aika do
			local x = jono[jonoI]
			if C.Kuvatarkastus and C.Kuvatarkastus.estaaRivin(x.ev) then break end
			jonoI += 1
			if x.ohita then continue end
			local id = C.ajoId
			local function aja() task.spawn(suorita, x.ev, x.n, id) end
			if x.odotaKamera and not tehdytLeikkaukset[x.odotaKamera] then
				local odottaa = leikkausJonot[x.odotaKamera] or {}
				leikkausJonot[x.odotaKamera] = odottaa
				table.insert(odottaa, aja)
			else
				aja()
			end
		end
		paivitaViiveet(dts, dt)
		paivitaTweenit(dts, dt)
		if not C.tarkistaAjonJuuret() then return end
		ajaKoukut(HOOK.paivitys, dts, dt)
		if not C.tarkistaAjonJuuret() then return end
		ajaKoukut(HOOK.kamera, dts, dt)
		ajaKoukut(HOOK.kuvanJalkeen, dts, dt)
	end))
	table.insert(yhteydet, RunService.PreAnimation:Connect(function()
		if not C.tarkistaAjonJuuret() then return end
		ajaKoukut(HOOK.ennenAnimaatiota)
	end))
	table.insert(yhteydet, RunService.PreSimulation:Connect(function(dt)
		if not C.tarkistaAjonJuuret() then return end
		ajaKoukut(HOOK.esisim, dt * kello.skaala, dt)
		C.tarkistaAjonJuuret()
	end))
	table.insert(yhteydet, RunService.PostSimulation:Connect(function(dt)
		if not C.tarkistaAjonJuuret() then return end
		ajaKoukut(HOOK.jalkisim, dt * kello.skaala, dt)
		C.tarkistaAjonJuuret()
	end))
end

function E.valmistele(kohtaus)
	if not C.tarkistaAjonJuuret() then return false end
	local as = (kohtaus and kohtaus.asetukset) or {}
	C.asetukset = as
	-- Talteen ennen ensimmäistäkään poosia, sovitusta tai valmistelukoukkua.
	if C.Keho and C.Keho.tallennaAlut then C.Keho.tallennaAlut() end
	if type(as.kellonaika) == "number" then game:GetService("Lighting").ClockTime = as.kellonaika end
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
	task.spawn(function()
		for _ = 1, 40 do
			local ok = pcall(function() StarterGui:SetCore("TopbarEnabled", false) end)
			if ok then break end
			task.wait(0.25)
		end
	end)
	UserInputService.MouseIconEnabled = false
	pcall(function() UserInputService.ModalEnabled = true end)
	pcall(function() game:GetService("GuiService").TouchControlsEnabled = false end)
	local pg = C.player:FindFirstChildOfClass("PlayerGui")
	local tg = pg and pg:FindFirstChild("TouchGui")
	if tg then tg.Enabled = false end
	for _, k in ipairs({ "Pisteet", "Kamerat" }) do
		local f = C.kansio(k)
		if f then
			for _, p in ipairs(f:GetDescendants()) do
				if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end
			end
		end
	end
	local ch = C.player.Character
	if ch then
		for _, d in ipairs(ch:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 1 end
		end
	end
	ajaKoukut(HOOK.valmistele, kohtaus, as)
	if not C.tarkistaAjonJuuret() then return false end
	kaynnista()
end

-- opt.alku: aloita kohdasta (pikakelaus hiljaa), ohittaa asetukset.alku (esim. kansikuvan esikatselu)
function E.aja(kohtaus, opt)
	C.ajovirhe = nil
	if not C.tarkistaAjonJuuret() then return false end
	C.uudelleenTunniste = workspace:GetAttribute("ElokuvaUudelleen")
	local pysahdy = workspace:GetAttribute("ElokuvaPysahdy")
	C.pysahdyPyynto = type(pysahdy) == "number" and pysahdy == pysahdy and pysahdy >= 0 and pysahdy < math.huge and pysahdy or nil
	C.esikelausKierrokset, C.esikelausVirhe = 0, nil
	C.ajoId += 1
	local oma = C.ajoId
	-- ei pysäytyksiä (asetukset.pysahdy, ElokuvaPysahdy) ennen kuin uusi ajo alkaa (esilataus voi kestää)
	C.kaynnissa = false
	C.kohtaus = kohtaus
	local as = kohtaus.asetukset or {}
	C.asetukset = as
	if C.Keho and C.Keho.tallennaAlut then C.Keho.tallennaAlut() end
	for _, tw in ipairs(tweenit) do tw.ohi = true end
	table.clear(viiveet)
	jono, jonoI = {}, 1
	kello.aika = 0
	jaa = nil
	C.peru(skaalaTw)
	C.asetaSkaala(1)
	for _, f in ipairs(HOOK.palauta) do
		local ok, err = pcall(f)
		if not ok then warn("Elokuva (palauta): " .. tostring(err)) end
	end
	-- Palautuskoukut purkavat vanhat liikkeet, poosikerrokset ja skaalaukset.
	-- Viimeinen juurikirjoitus on absoluuttinen: ei riippuvuutta lopputilasta.
	if C.Keho and C.Keho.palautaAlut then C.Keho.palautaAlut() end
	if E.valmistele(kohtaus) == false or C.ajovirhe then return false end
	if as.alkukuva == true then alkuasennot(kohtaus) end
	if not C.tarkistaAjonJuuret() then return false end
	-- esilataus (TTS-puheet): koukku saa odottaa, uusi käynnistys (R) keskeyttää odotuksen
	for _, f in ipairs(HOOK.esilataa) do
		local ok, err = pcall(f, kohtaus, as, oma)
		if not ok then warn("Elokuva (esilataa): " .. tostring(err)) end
		if oma ~= C.ajoId then return end
	end
	local tarkistettavat = kaikkiRivit(kohtaus)
	local virheet, _, varoitukset = E.tarkista(kohtaus, false, tarkistettavat)
	if virheet + varoitukset > 0 then
		warn(("Elokuva: %d VIRHETTÄ (merkityt rivit ohitetaan), %d VAROITUSTA (rivit suoritetaan)"):format(virheet, varoitukset))
	end
	for _, f in ipairs(HOOK.aloita) do
		local ok, err = pcall(f, kohtaus, as)
		if not ok then warn("Elokuva (aloita): " .. tostring(err)) end
	end
	local lista = {}
	for _, x in ipairs(tarkistettavat) do
		if not x.ohita then table.insert(lista, x) end
	end
	C.ajoitaSiirrot(lista)
	kello.aika = 0
	if not C.tarkistaAjonJuuret() then return false end
	for _, x in ipairs(lista) do
		if as.alkukuva == true and x.ev.t == 0 and x.ev.hahmo and (x.ev.siirra ~= nil or x.ev.poosi ~= nil) then
			x.ev = table.clone(x.ev)
			x.ev.siirra, x.ev.poosi = nil, nil -- lisät ajetaan, alkuasentoa ei vapauteta uudelleen
			if not valitse(HAHMO,x.ev) then x.ohita=true end
		end
	end
	jono, jonoI = lista, 1
	C.kaynnissa = true
	C.pysahtynyt = false
	-- testaus: asetukset.alku = aloita kohdasta (pikakelaus hiljaa), asetukset.pysahdy = pysäytä kuva kohdassa
	C.alku = (opt and opt.alku) or as.alku
	if C.alku and C.alku > 0 then
		C.esikelaus = true
		C.asetaSkaala(as.kelausnopeus or 10)
	else
		C.esikelaus = false
	end
end

-- kansikuvan esikatselu: kelaa kohtauksen kansikuvaan asti (Ohjaaja: K tai attribuutti ElokuvaKansikuva)
function E.kansikuva(kohtaus)
	local t = C.Kansikuva and C.Kansikuva.aika(kohtaus)
	if not t then
		warn("Elokuva: kohtauksessa ei ole kansikuvaa (asetukset.kansikuva tai kansikuva-rivi)")
		return
	end
	E.aja(kohtaus, { alku = math.max(0.01, t - 0.05) })
end

-- pysäyttää kohtauksen (kello jatkuu, tapahtumat eivät)
function E.seis()
	C.ajoId += 1
	jono, jonoI = {}, 1
end

---------------------------------------------------------------- moduulit
local JARJESTYS = { "Kirjasto", "Ajoitus", "Ruutu", "Kamera", "Keho", "Ilmaisu", "Efektit", "Aani", "Lavaste", "Kansikuva", "Kuvatarkastus", "Aanilista" }
for _, n in ipairs(JARJESTYS) do
	local ms = script:FindFirstChild(n)
	if not ms then
		warn("Elokuva: moduuli puuttuu: " .. n)
	else
		local mod = require(ms)
		if n == "Kirjasto" then
			C.K = mod
		else
			C[n] = mod
			if mod.init then mod.init(C) end
		end
	end
end

return E
