-- Elokuva.Aani – ääniefektit nimellä (Kirjasto.AANET) tai id:llä, taustamusiikki häivytyksin ja voimakkuuden säätö.
local M = {}
local C, K
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local aanet = {}
local musiikki

local function aaniId(v)
	if type(v) == "number" or tonumber(v) then return "rbxassetid://" .. tostring(v) end
	if type(v) == "string" then
		if K.AANET[v] then return K.AANET[v] end
		if v:find("rbxasset") then return v end
	end
	error("tuntematon ääni: " .. tostring(v))
end
M.id = aaniId

function M.soita(nimi, voimakkuus, savel, alku, pituus)
	if C.esikelaus then return nil end
	local s = Instance.new("Sound")
	s.Name = "ElokuvaAani"
	s.SoundId = aaniId(nimi)
	s.Volume = voimakkuus or 0.8
	s.PlaybackSpeed = savel or 1
	s.Parent = SoundService
	if alku then s.TimePosition = alku end
	s:Play()
	table.insert(aanet, s)
	s.Ended:Connect(function() s:Destroy() end)
	if pituus then
		task.delay(pituus, function()
			if s.Parent then
				TweenService:Create(s, TweenInfo.new(0.08), { Volume = 0 }):Play()
				task.wait(0.09)
				s:Destroy()
			end
		end)
	end
	return s
end

---------------------------------------------------------------- siansaksa (puheääni tavuittain)
-- hahmon puheääni: rivin siansaksa > asetukset.puheaanet[nimi] > asetukset.siansaksa (nimi) > oletus nimen mukaan
function M.puheaani(m, rivi)
	local as = C.asetukset
	local v = rivi
	if v == nil or v == true then v = (as.puheaanet and as.puheaanet[m.Name]) or (type(as.siansaksa) == "string" and as.siansaksa) or nil end
	local hajautus = 0
	for i = 1, #m.Name do hajautus += m.Name:byte(i) * i end
	if v == nil then v = K.PUHEAANI_OLETUS[hajautus % #K.PUHEAANI_OLETUS + 1] end
	local spec = type(v) == "table" and v or K.PUHEAANET[v]
	if not spec then error("tuntematon puheääni: " .. tostring(v)) end
	-- sama hahmo kuulostaa aina samalta, eri hahmot eri korkeuksilta
	return spec, 1 + ((hajautus % 7) - 3) * 0.04
end

function M.siansaksa(m, tavut, rivi, huuto)
	if C.esikelaus then return end
	local spec, kerroin = M.puheaani(m, rivi)
	local id = spec.aani
	local vol = (spec.voimakkuus or 0.4) * (huuto and 1.5 or 1) * (C.asetukset.puhevoimakkuus or 1)
	local oma = C.ajoId
	for _, tv in ipairs(tavut) do
		C.viive(tv.t, function()
			if oma ~= C.ajoId then return end
			local savel = (spec.savel or 1) * kerroin * (1 + (math.random() * 2 - 1) * (spec.vaihtelu or 0.2))
			if tv.kys then savel *= 1.18 end
			if tv.p then savel *= 1.08 end
			local alku = spec.alku and (spec.alku[1] + math.random() * (spec.alku[2] - spec.alku[1])) or nil
			M.soita(id, vol * (tv.p and 1.2 or 1), savel, alku, math.min(spec.pituus or 0.08, tv.d * 0.9))
		end)
	end
end

---------------------------------------------------------------- oikea puhe (Robloxin AudioTextToSpeech)
-- asetukset.tts = true | "aani" | { Max = "sigma", Mom = { aani = "us_nainen", savel = 2, nopeus = 1.1, voimakkuus = 1, suodin = "puhelin" }, kertoja = "juontaja" }
-- rivillä: tts = false | "aani" | { ... } (vain tämä repliikki), lausu = "ääneen luettava teksti" | false, suodin = "puhelin"
-- Repliikit ladataan ennen kohtausta (Roblox rajoittaa latauksia). Sama repliikki ladataan vain kerran per Play-istunto.
local ttsVarasto = {} -- avain -> { obj, tila = "jonossa"|"lataa"|"valmis"|"virhe", pituus, loppu, verho }
local ttsJono = {}
local ttsLataaja, ttsOnnistui = false, false
local ttsPois -- syy, jos TTS ei ole käytettävissä (puhe korvataan siansaksalla tai hiljaisella suulla)
local soivat = {} -- e -> true (soivat repliikit: hidastus ja pysäytys koskevat myös niitä)
local autoAanet, autoN, autoAs = {}, 0, nil
local ulostulo
local TTS_TAVU = 0.21 -- englanninkielinen TTS-puhe noin 0.21 s tavulta (arvio ennen latausta)

local function ttsKaytossa(ev)
	if ttsPois or ev.tts == false or ev.lausu == false then return false end
	local as = C.asetukset.tts
	return (as ~= nil and as ~= false) or ev.tts ~= nil
end
M.ttsKaytossa = ttsKaytossa

-- hahmoille, joilla ei ole omaa ääntä, jaetaan eri äänet (asetuksissa jo käytetyt ohitetaan)
local function autoAani(nimi)
	if autoAs ~= C.asetukset then
		autoAanet, autoN, autoAs = {}, 0, C.asetukset
	end
	local a = autoAanet[nimi]
	if a then return a end
	if nimi == "kertoja" then
		a = K.TTS_KERTOJA
	else
		local varatut = {}
		local cfg = C.asetukset.tts
		if type(cfg) == "table" then
			for _, x in pairs(cfg) do
				local n = type(x) == "table" and x.aani or x
				if n ~= nil then
					varatut[tostring(n)] = true
					if K.TTS_AANET[n] then varatut[K.TTS_AANET[n].id] = true end
				end
			end
		end
		for n, x in pairs(autoAanet) do
			if n ~= "kertoja" then varatut[x] = true end
		end
		local L = K.TTS_OLETUS
		for _, n in ipairs(L) do
			if not varatut[n] and not varatut[K.TTS_AANET[n].id] then a = n break end
		end
		a = a or L[autoN % #L + 1]
		autoN += 1
	end
	autoAanet[nimi] = a
	return a
end

local function ttsYhdista(s, x)
	if x == nil or x == true then return s end
	if type(x) == "table" then
		if x.aani ~= nil then ttsYhdista(s, x.aani) end
		for _, k in ipairs({ "savel", "nopeus", "voimakkuus", "suodin" }) do
			if x[k] ~= nil then s[k] = x[k] end
		end
		return s
	end
	local p = K.TTS_AANET[x]
	if p then
		s.id, s.savel, s.nopeus = p.id, p.savel, p.nopeus
		if p.voimakkuus then s.voimakkuus = p.voimakkuus end
	elseif tonumber(x) then
		s.id = tostring(x)
	else
		error("tuntematon TTS-ääni: " .. tostring(x))
	end
	return s
end

-- hahmon (tai "kertoja") ääni repliikille: { id, savel, nopeus, voimakkuus, suodin }
local function ttsAani(nimi, ev)
	local cfg = C.asetukset.tts
	local perus
	if type(cfg) == "table" then perus = cfg[nimi] elseif type(cfg) == "string" or type(cfg) == "number" then perus = cfg end
	if perus == nil or perus == true then perus = autoAani(nimi) end
	local s = ttsYhdista({}, perus)
	if ev.tts ~= nil and ev.tts ~= true then ttsYhdista(s, ev.tts) end
	local huuto = ev.huuto and not ev.ajatus
	s.id = s.id or "3"
	s.savel = math.clamp((s.savel or 0) + (huuto and 1.5 or 0), -12, 12)
	s.nopeus = math.clamp((s.nopeus or 1) * (ev.tempo or 1) * (huuto and 1.06 or 1), 0.5, 2)
	s.voimakkuus = (s.voimakkuus or 1) * (huuto and 1.35 or 1) * (ev.ajatus and 0.85 or 1)
	s.suodin = ev.suodin or s.suodin or (ev.ajatus and "ajatus") or nil
	return s
end
M.ttsAani = ttsAani

-- ääneen luettava teksti: lausu-avain tai repliikki ilman RichText-tageja ja emojeja (nil = ei puhuttavaa)
local function lausuttava(ev, teksti)
	local s = type(ev.lausu) == "string" and ev.lausu or tostring(teksti)
	s = s:gsub("<[^>]*>", "")
	local out = {}
	local ok = pcall(function()
		for _, c in utf8.codes(s) do
			if c < 0x2000 then table.insert(out, utf8.char(c))
			elseif c == 0x2018 or c == 0x2019 then table.insert(out, "'")
			elseif c == 0x201C or c == 0x201D then table.insert(out, '"')
			elseif c == 0x2026 then table.insert(out, "...")
			else table.insert(out, " ") end
		end
	end)
	s = ok and table.concat(out) or s:gsub("[\128-\255]", "")
	s = s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
	if not s:find("%w") then return nil end
	local raja = utf8.offset(s, 301)
	if raja then s = s:sub(1, raja - 1) end
	return s
end
M.lausuttava = lausuttava

local function ttsUlostulo()
	if ulostulo and ulostulo.Parent then return ulostulo end
	ulostulo = Instance.new("AudioDeviceOutput")
	ulostulo.Name = "ElokuvaPuheUlos"
	ulostulo.Parent = SoundService
	return ulostulo
end

local function johda(a, b)
	local w = Instance.new("Wire")
	w.SourceInstance = a
	w.TargetInstance = b
	w.Parent = a
end

local function ttsLuo(s, teksti)
	local f = SoundService:FindFirstChild("ElokuvaPuheet")
	if not f then
		f = Instance.new("Folder")
		f.Name = "ElokuvaPuheet"
		f.Parent = SoundService
	end
	local o = Instance.new("AudioTextToSpeech")
	o.Text = teksti
	o.VoiceId = s.id
	pcall(function() o.Pitch = s.savel end)
	pcall(function() o.Speed = s.nopeus end)
	o.Parent = f
	-- efektiketju: TTS -> suotimet -> kaiuttimet
	local ed = o
	for _, osa in ipairs((s.suodin and K.AANISUOTIMET[s.suodin]) or {}) do
		local ok, fx = pcall(Instance.new, osa[1])
		if ok then
			for k, v in pairs(osa[2]) do pcall(function() fx[k] = v end) end
			fx.Parent = o
			johda(ed, fx)
			ed = fx
		end
	end
	johda(ed, ttsUlostulo())
	return o
end

-- äänen voimakkuusverho 30 Hz:n välein (suun liike) ja puheen todellinen loppu (loppuhiljaisuus pois)
local function ttsVerho(o, pituus)
	if not pituus or pituus <= 0 then return nil, pituus end
	local ok, arr = pcall(function()
		return o:GetWaveformAsync(NumberRange.new(0, pituus), math.clamp(math.floor(pituus * 240), 32, 4096))
	end)
	if not ok or type(arr) ~= "table" or #arr < 8 then return nil, pituus end
	local HZ = 30
	local N = math.max(1, math.ceil(pituus * HZ))
	local env = table.create(N, 0)
	for i, x in ipairs(arr) do
		local f = math.min(N, math.floor((i - 1) / #arr * N) + 1)
		local a = math.abs(tonumber(x) or 0)
		if a > env[f] then env[f] = a end
	end
	local jarj = table.clone(env)
	table.sort(jarj)
	local ref = jarj[math.max(1, math.floor(#jarj * 0.9))]
	if ref < 1e-4 then return nil, pituus end
	local tulos, loppu = table.create(N, 0), 0
	for f = 1, N do
		local v = math.clamp((env[f] * 2 + (env[f - 1] or env[f]) + (env[f + 1] or env[f])) / 4 / ref, 0, 1)
		if v < 0.12 then v = 0 end
		tulos[f] = v
		if v > 0 then loppu = f / HZ end
	end
	return tulos, math.clamp(loppu + 0.08, 0.2, pituus)
end

-- lataa yhden repliikin; API-virheellä ei yritetä uudelleen, epäonnistunut lataus (esim. rajoitus) yritetään taukojen jälkeen
local function ttsLataa(e)
	local yrityksia = ttsOnnistui and 6 or 3
	local syy
	for i = 1, yrityksia do
		local ok, st = pcall(function() return e.obj:LoadAsync() end)
		if not ok then return false, tostring(st) end
		if st == Enum.AssetFetchStatus.Success then return true end
		syy = tostring(st)
		if i < yrityksia then task.wait(math.min(40, 4 * 2 ^ (i - 1))) end
	end
	return false, syy
end

local function ttsKaynnista()
	if ttsLataaja then return end
	ttsLataaja = true
	task.spawn(function()
		local virheita = 0
		while #ttsJono > 0 and not ttsPois do
			local e = table.remove(ttsJono, 1)
			e.tila = "lataa"
			local ok, syy = ttsLataa(e)
			if ok then
				ttsOnnistui, virheita = true, 0
				e.pituus = e.obj.TimeLength
				e.verho, e.loppu = ttsVerho(e.obj, e.pituus)
				e.tila = "valmis"
			else
				e.tila, e.syy = "virhe", syy
				virheita += 1
				warn(("Elokuva: puheen lataus epäonnistui (%s): %s"):format(tostring(syy), e.obj.Text:sub(1, 40)))
				if not ttsOnnistui and virheita >= 2 then ttsPois = "TTS-lataus ei onnistu (" .. tostring(syy) .. ")" end
			end
		end
		if ttsPois then
			for _, e in ipairs(ttsJono) do e.tila = "virhe" end
			table.clear(ttsJono)
			warn("Elokuva: " .. ttsPois .. " – puhe korvataan siansaksalla (jos päällä) tai hiljaisella suulla")
		end
		ttsLataaja = false
	end)
end

-- hakee repliikin; jonoon = true luo ja jonottaa latauksen, jos sitä ei vielä ole
local function ttsHae(s, teksti, jonoon)
	local avain = table.concat({ s.id, ("%.2f"):format(s.savel), ("%.2f"):format(s.nopeus), s.suodin or "", teksti }, "|")
	local e = ttsVarasto[avain]
	if not e and jonoon and not ttsPois then
		local ok, o = pcall(ttsLuo, s, teksti)
		if not ok then
			ttsPois = "AudioTextToSpeech ei ole käytettävissä (" .. tostring(o) .. ")"
			warn("Elokuva: " .. ttsPois .. " – puhe korvataan siansaksalla (jos päällä) tai hiljaisella suulla")
			return nil
		end
		e = { obj = o, tila = "jonossa" }
		o.Ended:Connect(function() e.soi = false end)
		ttsVarasto[avain] = e
		table.insert(ttsJono, e)
		ttsKaynnista()
	end
	return e
end

-- repliikin puhujat: hahmojen nimet (yli 3 hahmon kuoro puhuu ensimmäisen äänellä) tai "kertoja"
local function puhujat(ev)
	if ev.puhu == nil then return { "kertoja" } end
	local nimet = {}
	for _, m in ipairs(C.hahmot(ev.hahmo)) do table.insert(nimet, m.Name) end
	if #nimet == 0 then
		for _, n in ipairs(type(ev.hahmo) == "table" and ev.hahmo or { ev.hahmo }) do table.insert(nimet, tostring(n)) end
	end
	if #nimet > 3 then nimet = { nimet[1] } end
	return nimet
end

-- kohtauksen kaikki TTS-repliikit (luo ja jonottaa lataamattomat)
local function ttsRepliikit(kohtaus)
	local lista, nahty = {}, {}
	for _, x in ipairs(C.laajenna((kohtaus and kohtaus.tapahtumat) or {})) do
		local ev = x.ev
		local teksti = (ev.puhu ~= nil and ev.hahmo ~= nil) and ev.puhu or ev.kertoja
		if teksti ~= nil and ttsKaytossa(ev) then
			for _, n in ipairs(puhujat(ev)) do
				local ok, s = pcall(ttsAani, n, ev)
				local lt = ok and lausuttava(ev, teksti)
				local e = lt and ttsHae(s, lt, true)
				if e and not nahty[e] then
					nahty[e] = true
					table.insert(lista, e)
				end
			end
		end
	end
	return lista
end

-- soittaa repliikin nyt. Palauttaa { pituus, loppu, verho } tai nil (TTS pois, ei puhuttavaa tai ei ladattu)
function M.puhuTTS(nimi, ev, teksti)
	if C.esikelaus or not ttsKaytossa(ev) then return nil end
	local s = ttsAani(nimi, ev)
	local lt = lausuttava(ev, teksti)
	local e = lt and ttsHae(s, lt, true)
	if not (e and e.tila == "valmis") then
		if e and not e.varoitettu then
			e.varoitettu = true
			warn("Elokuva: puhe ei ollut valmis (" .. tostring(e.syy or e.tila) .. "): " .. lt:sub(1, 40))
		end
		return nil
	end
	local o = e.obj
	o.Volume = math.clamp(s.voimakkuus * (C.asetukset.puhevoimakkuus or 1), 0, 3)
	o.TimePosition = 0
	local sk = C.kello.skaala
	o.PlaybackSpeed = math.max(0.01, sk)
	e.tauolla = sk <= 0
	if not e.tauolla then o:Play() end
	e.soi = true
	soivat[e] = true
	return e
end

function M.musiikki(ev)
	local kesto = ev.kesto or 0.5
	if ev.musiikki == false or ev.musiikki == "pois" then
		if musiikki then
			local s = musiikki
			musiikki = nil
			TweenService:Create(s, TweenInfo.new(kesto), { Volume = 0 }):Play()
			task.delay(kesto + 0.05, function() s:Destroy() end)
		end
		return
	end
	if musiikki then musiikki:Destroy() end
	local s = Instance.new("Sound")
	s.Name = "ElokuvaMusiikki"
	s.SoundId = aaniId(ev.musiikki)
	s.Looped = ev.looppi ~= false
	s.Volume = 0
	s.PlaybackSpeed = ev.savel or 1
	s.Parent = SoundService
	if ev.alku then s.TimePosition = ev.alku end
	s:Play()
	TweenService:Create(s, TweenInfo.new(math.max(0.01, kesto)), { Volume = ev.voimakkuus or 0.4 }):Play()
	musiikki = s
end

function M.init(c)
	C = c
	K = C.K

	C.kun("palauta", function()
		for e in pairs(soivat) do
			e.soi, e.tauolla = false, false
			pcall(function() e.obj:Pause() e.obj.TimePosition = 0 end)
		end
		table.clear(soivat)
		for _, s in ipairs(aanet) do if s.Parent then s:Destroy() end end
		table.clear(aanet)
		if musiikki then musiikki:Destroy() musiikki = nil end
		for _, s in ipairs(SoundService:GetChildren()) do
			if s.Name == "ElokuvaAani" or s.Name == "ElokuvaMusiikki" then s:Destroy() end
		end
	end)

	-- esilataa kohtauksen äänet, ettei ensimmäinen soitto jää hiljaiseksi
	C.kun("valmistele", function(kohtaus, as)
		local idt, nahty = {}, {}
		local function lisaa(v)
			if v == nil or v == false or v == "pois" then return end
			local ok, id = pcall(aaniId, v)
			if ok and not nahty[id] then
				nahty[id] = true
				table.insert(idt, id)
			end
		end
		lisaa(as.musiikki)
		if as.siansaksa then
			for _, spec in pairs(K.PUHEAANET) do lisaa(spec.aani) end
			for _, spec in pairs(as.puheaanet or {}) do lisaa(type(spec) == "table" and spec.aani or (K.PUHEAANET[spec] or {}).aani) end
		end
		for _, x in ipairs(C.laajenna((kohtaus and kohtaus.tapahtumat) or {})) do
			lisaa(x.ev.aani)
			lisaa(x.ev.musiikki)
		end
		if #idt > 0 then
			task.spawn(function()
				local lista = {}
				for _, id in ipairs(idt) do
					local s = Instance.new("Sound")
					s.SoundId = id
					table.insert(lista, s)
				end
				pcall(function() game:GetService("ContentProvider"):PreloadAsync(lista) end)
			end)
		end
	end)

	C.kun("aloita", function(kohtaus, as)
		if as.musiikki then M.musiikki({ musiikki = as.musiikki, voimakkuus = as.musiikkiVoimakkuus or 0.35, kesto = 0.01 }) end
	end)

	-- TTS: repliikit jonoon heti kun kohtaus valmistellaan (Play), käynnistys (R) odottaa, että ne ovat valmiita
	C.kun("valmistele", function(kohtaus)
		if not ttsPois then ttsRepliikit(kohtaus) end
	end)
	C.kun("esilataa", function(kohtaus, as, id)
		if ttsPois then return end
		local lista = ttsRepliikit(kohtaus)
		local alku = os.clock()
		while #lista > 0 and not ttsPois and id == C.ajoId do
			local valmiit = 0
			for _, e in ipairs(lista) do
				if e.tila == "valmis" or e.tila == "virhe" then valmiit += 1 end
			end
			if valmiit >= #lista then break end
			if C.Ruutu and C.Ruutu.tila then
				C.Ruutu.tila(("Ladataan puheita %d / %d (%d s) – Roblox rajoittaa latausnopeutta"):format(valmiit, #lista, math.floor(os.clock() - alku)))
			end
			task.wait(0.25)
		end
		if C.Ruutu and C.Ruutu.tila then C.Ruutu.tila(nil) end
	end)
	-- hidastus muuttaa puheen nopeutta ja sävelkorkeutta, pysäytys pysäyttää puheen
	C.kun("skaala", function(sk)
		for e in pairs(soivat) do
			if not e.soi then
				soivat[e] = nil
			elseif sk <= 0 then
				if not e.tauolla then
					e.tauolla = true
					pcall(function() e.obj:Pause() end)
				end
			else
				pcall(function() e.obj.PlaybackSpeed = sk end)
				if e.tauolla then
					e.tauolla = false
					pcall(function() e.obj:Play() end)
				end
			end
		end
	end)

	-- repliikin kesto aikajanalle (jalkeen = ...): TTS:n todellinen pituus, jos ladattu, muuten arvio
	C.puheKesto = function(ev)
		local teksti = ev.puhu ~= nil and ev.puhu or ev.kertoja
		if teksti == nil then return ev.kesto or 0 end
		teksti = tostring(teksti)
		if ttsKaytossa(ev) then
			local d
			for _, n in ipairs(puhujat(ev)) do
				local ok, s = pcall(ttsAani, n, ev)
				local lt = ok and lausuttava(ev, teksti)
				local e = lt and ttsHae(s, lt, false)
				if e and e.tila == "valmis" then
					d = math.max(d or 0, e.loppu or e.pituus or 0)
				elseif lt and C.Ilmaisu then
					d = math.max(d or 0, C.Ilmaisu.arvioiKesto(lt, s.nopeus, TTS_TAVU))
				end
			end
			if d then return math.max(ev.kesto or 0, d) end
		end
		if ev.puhu == nil then return ev.kesto or (C.Ilmaisu and C.Ilmaisu.arvioiKesto(teksti, ev.tempo, TTS_TAVU)) or 2 end
		if ev.kesto then return ev.kesto end
		if ev.ajatus then return 2 end
		return C.Ilmaisu and C.Ilmaisu.arvioiKesto(teksti, ev.tempo) or 2
	end

	C.parametrit({ "voimakkuus", "savel", "alku", "pituus", "looppi", "kesto", "tts", "lausu", "suodin" })
	local function soitaEv(ev) M.soita(ev.aani, ev.voimakkuus, ev.savel, ev.alku, ev.pituus) end
	C.rekisteroi("aani", function(ev) soitaEv(ev) end, { lisa = true })
	C.rekisteroiHahmo("aani", function(m, ev) soitaEv(ev) end, { lisa = true })
	C.rekisteroi("musiikki", M.musiikki)
	C.rekisteroi("musiikkivoimakkuus", function(ev)
		if musiikki then
			TweenService:Create(musiikki, TweenInfo.new(ev.kesto or 0.4), { Volume = ev.musiikkivoimakkuus }):Play()
		end
	end)

	C.tarkistaja(function(ev, v)
		if type(ev.siansaksa) == "string" and not K.PUHEAANET[ev.siansaksa] then v("tuntematon puheääni '" .. ev.siansaksa .. "'") end
		local tts = type(ev.tts) == "table" and ev.tts.aani or ev.tts
		if type(tts) == "string" and not K.TTS_AANET[tts] and not tonumber(tts) then v("tuntematon TTS-ääni '" .. tts .. "'") end
		if ev.suodin ~= nil and not K.AANISUOTIMET[ev.suodin] then v("tuntematon suodin '" .. tostring(ev.suodin) .. "'") end
		if type(ev.lausu) == "string" and utf8.len(ev.lausu) and utf8.len(ev.lausu) > 300 then v("lausu on yli 300 merkkiä (Robloxin TTS-raja)") end
		for _, a in ipairs({ "aani", "musiikki" }) do
			local x = ev[a]
			if type(x) == "string" and x ~= "pois" and not tonumber(x) and not K.AANET[x] and not x:find("rbxasset") then
				v("tuntematon ääni '" .. x .. "'")
			end
		end
	end)
end

return M
