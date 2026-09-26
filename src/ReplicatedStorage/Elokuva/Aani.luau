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
		for _, a in ipairs({ "aani", "musiikki" }) do
			local x = ev[a]
			if type(x) == "string" and x ~= "pois" and not tonumber(x) and not K.AANET[x] and not x:find("rbxasset") then
				v("tuntematon ääni '" .. x .. "'")
			end
		end
	end)
end

return M
