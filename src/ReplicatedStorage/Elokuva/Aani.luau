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

	C.parametrit({ "voimakkuus", "savel", "alku", "pituus", "looppi", "kesto" })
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
		for _, a in ipairs({ "aani", "musiikki" }) do
			local x = ev[a]
			if type(x) == "string" and x ~= "pois" and not tonumber(x) and not K.AANET[x] and not x:find("rbxasset") then
				v("tuntematon ääni '" .. x .. "'")
			end
		end
	end)
end

return M
