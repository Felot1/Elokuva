-- Elokuva.Lavaste – lavasteen osat (osa=...), kyltit (kyltti=...) ja valot (valot=...).
-- Osat palautetaan alkutilaan joka ajossa. Uutta: pudota/heita (paikallinen fysiikka), häivyttävä nayta/piilota.
local M = {}
local C

local osaSnap = {}
local pyorijat = {}
local osaTweenit = {}
local valoAjot = {}

function M.kohdePaikka(kohde)
	if typeof(kohde) == "Vector3" then return kohde end
	if typeof(kohde) == "CFrame" then return kohde.Position end
	local n = type(kohde) == "string" and (kohde:gsub("%.","/"):gsub("/Kasi$","/RightHand")) or kohde
	local o = C.etsiOsa(n)
	if o and o:IsA("Attachment") then return o.WorldPosition end
	if o and o:IsA("PVInstance") then return o:GetPivot().Position end
	return nil
end

local function kaikki(o)
	local t = o:GetDescendants()
	table.insert(t, o)
	return t
end

function M.snap(o)
	if osaSnap[o] then return end
	local s = { pivot = o:IsA("PVInstance") and o:GetPivot() or nil, varit = {}, tekstit = {}, valot = {} }
	if o:IsA("Model") then s.skaala = o:GetScale() end
	for _, d in ipairs(kaikki(o)) do
		if d:IsA("BasePart") then
			s.varit[d] = { d.Color, d.Material }
		elseif d:IsA("TextLabel") then
			s.tekstit[d] = d.Text
		elseif d:IsA("Light") then
			s.valot[d] = { d.Color, d.Brightness, d.Enabled }
		end
	end
	osaSnap[o] = s
end

function M.nakyvyys(o, nakyy, kesto)
	local lista = {}
	for _, d in ipairs(kaikki(o)) do
		if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
			table.insert(lista, d)
		elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
			d.Enabled = nakyy
		elseif d:IsA("Light") then
			d.Enabled = nakyy
		end
	end
	local tavoite = nakyy and 0 or 1
	if kesto and kesto > 0 then
		local alku = lista[1] and lista[1].LocalTransparencyModifier or (1 - tavoite)
		C.tween(function(v) for _, d in ipairs(lista) do d.LocalTransparencyModifier = v end end, alku, tavoite, kesto, "Sine")
	else
		for _, d in ipairs(lista) do d.LocalTransparencyModifier = tavoite end
	end
end
local osaNakyvyys = M.nakyvyys

local function palautaOsat()
	table.clear(valoAjot)
	for _, tw in ipairs(osaTweenit) do C.peru(tw) end
	osaTweenit = {}
	table.clear(pyorijat)
	for o, s in pairs(osaSnap) do
		if o.Parent then
			if s.skaala then o:ScaleTo(s.skaala) end
			if s.pivot then o:PivotTo(s.pivot) end
			for p, v in pairs(s.varit) do if p.Parent then p.Color = v[1] p.Material = v[2] end end
			for l, v in pairs(s.tekstit) do if l.Parent then l.Text = v end end
			osaNakyvyys(o, true)
			for l, v in pairs(s.valot) do if l.Parent then l.Color = v[1] l.Brightness = v[2] l.Enabled = v[3] end end
		end
	end
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:GetAttribute("Piilossa") then osaNakyvyys(d, false) end
	end
end

local function tw(o, ...)
	local t = C.tween(...)
	t.o = o
	table.insert(osaTweenit, t)
	return t
end

-- Ohjatut lennot ja lattialle jäävä kasa: kohdehahmo ei pysäytä lentoa fysiikkatörmäykseen.
function M.lumivyory(ev,id)
	local lahde=assert(C.etsiOsa(ev.lumivyory),"lumivyory: lähdekansio/malli puuttuu")
	local kohde=assert(C.kohdePiste(ev.kohde),"lumivyory: kohde puuttuu")
	local hahmo=C.hahmo(ev.kohde)
	local lista={}
	for _,o in ipairs(lahde:GetChildren()) do if o:IsA("PVInstance") then table.insert(lista,o) end end
	table.sort(lista,function(a,b) return a.Name<b.Name end)
	assert(#lista>0 and #lista<=40,"lumivyory: lähteessä tarvitaan 1–40 erillistä esinettä (ei kaapin runkoa)")
	for i,o in ipairs(lista) do
		M.snap(o)
		local k,osat=C.Keho.fysiikkaKlooni(o)
		for _,p in ipairs(osat) do p.Anchored=true p.CanCollide=false p.CanQuery=false end
		osaNakyvyys(o,false)
		local alku=k:GetPivot()
		local laatikko,koko
		if k:IsA("BasePart") then laatikko,koko=k.CFrame,k.Size else laatikko,koko=k:GetBoundingBox() end
		local kulma=i*2.399963
		local sade=3+koko.Magnitude/2+0.3*math.floor((i-1)/8)
		local p=kohde+Vector3.new(math.cos(kulma)*sade,0,math.sin(kulma)*sade)
		local ohita={lahde,k.Parent} if hahmo then table.insert(ohita,hahmo) end
		local lattia=C.lattia(p+Vector3.new(0,4,0),ohita)
		local rot=CFrame.Angles(0,kulma,0)
		local suhteessa=alku:ToObjectSpace(laatikko)
		local minY=math.huge
		for _,x in ipairs({-0.5,0.5}) do for _,y in ipairs({-0.5,0.5}) do for _,z in ipairs({-0.5,0.5}) do
			minY=math.min(minY,(rot*(suhteessa*Vector3.new(x*koko.X,y*koko.Y,z*koko.Z))).Y)
		end end end
		local loppu=Vector3.new(p.X,lattia-minY,p.Z)
		C.viive((i-1)*0.04,function()
			if id~=C.ajoId or not k.Parent then return end
			tw(k,function(a)
				if id~=C.ajoId or not k.Parent then return end
				local pos=alku.Position:Lerp(loppu,a)+Vector3.new(0,4*(ev.kaari or 3)*a*(1-a),0)
				k:PivotTo(CFrame.new(pos)*alku.Rotation:Lerp(CFrame.Angles(0,kulma,0),a)*CFrame.Angles(a*(1-a)*math.pi*4,0,0))
			end,0,1,ev.kesto or 1.2,"Linear")
		end)
	end
end

local function osaTapahtuma(ev, id)
	local o = C.etsiOsa(ev.osa)
	if not o then error("osaa '" .. tostring(ev.osa) .. "' ei löydy") end
	M.snap(o)
	if ev.nayta then
		osaNakyvyys(o, true, ev.kesto)
	elseif ev.piilota then
		osaNakyvyys(o, false, ev.kesto)
	elseif ev.palauta then
		local s = osaSnap[o]
		pyorijat[o] = nil
		for _, x in ipairs(osaTweenit) do
			if x.o == o then C.peru(x) end
		end
		if s.skaala then o:ScaleTo(s.skaala) end
		if s.pivot then o:PivotTo(s.pivot) end
		for p, v in pairs(s.varit) do p.Color = v[1] p.Material = v[2] end
	elseif ev.vari then
		local vari = C.vari(ev.vari, Color3.new(1, 1, 1))
		for _, d in ipairs(kaikki(o)) do
			if d:IsA("BasePart") then
				if ev.kesto then
					tw(o, function(v) d.Color = v end, d.Color, vari, ev.kesto, "Sine")
				else
					d.Color = vari
				end
			end
		end
	elseif ev.kierra then
		if ev.kierra == 0 then
			pyorijat[o] = nil
		else
			pyorijat[o] = { nopeus = ev.kierra, loppu = ev.kesto and (C.aika() + ev.kesto), akseli = ev.akseli or "z" }
		end
	elseif ev.skaala then
		local s = osaSnap[o]
		if not s.skaala then error("skaala toimii vain malleille (Model)") end
		if ev.looppi then
			local kesto = ev.kesto or 1
			local function edes(suunta)
				if not o.Parent then return end
				local a, b = s.skaala, s.skaala * ev.skaala
				if not suunta then a, b = b, a end
				tw(o, function(v) o:ScaleTo(v) end, a, b, kesto, "Sine", Enum.EasingDirection.InOut, { valmis = function() edes(not suunta) end })
			end
			edes(true)
		else
			tw(o, function(v) o:ScaleTo(v) end, o:GetScale(), s.skaala * ev.skaala, ev.kesto or 0.01, "Sine")
		end
	elseif ev.paikkaan then
		local alku = o:GetPivot()
		if not M.kohdePaikka(ev.paikkaan) then error("paikkaan: kohdetta ei löydy: " .. tostring(ev.paikkaan)) end
		tw(o, function(s)
			if id ~= C.ajoId or not o.Parent then return end
			local kohde = M.kohdePaikka(ev.paikkaan)
			if not kohde then return end
			local pos = alku.Position:Lerp(kohde,s) + Vector3.new(0,4*(ev.kaari or 0)*s*(1-s),0)
			o:PivotTo(alku.Rotation+pos)
		end,0,1,ev.kesto or 0.5,ev.tyyli or "Sine")
	elseif ev.liiku then
		local kohde = o:GetPivot() + ev.liiku
		if ev.kesto and ev.kesto > 0 then
			tw(o, function(c) if o.Parent then o:PivotTo(c) end end, o:GetPivot(), kohde, ev.kesto, ev.tyyli or "Sine", C.suunta(ev.suunta, Enum.EasingDirection.Out))
		else
			o:PivotTo(kohde)
		end
	elseif ev.kaanna then
		local alku = o:GetPivot()
		tw(o, function(c) if o.Parent then o:PivotTo(c) end end, alku, alku * CFrame.Angles(0, math.rad(ev.kaanna), 0), ev.kesto or 0.3, ev.tyyli or "Quad")
	elseif ev.ravista then
		local p0 = o:GetPivot()
		task.spawn(function()
			local loppu = os.clock() + ev.ravista
			while os.clock() < loppu and C.ajoId == id do
				o:PivotTo(p0 * CFrame.new((math.random() - 0.5) * 0.12, 0, (math.random() - 0.5) * 0.12) * CFrame.Angles(0, math.rad((math.random() - 0.5) * 3), 0))
				task.wait(0.04)
			end
			if o.Parent then o:PivotTo(p0) end
		end)
	elseif ev.pudota or ev.heita then
		local k, osat = C.Keho.fysiikkaKlooni(o)
		osaNakyvyys(o, false)
		if ev.heita then
			local v = typeof(ev.heita) == "Vector3" and ev.heita
			if not v then
				local p = C.kohdePiste(ev.heita)
				if not p then error("heita: kohdetta '" .. tostring(ev.heita) .. "' ei löydy") end
				local alku = o:GetPivot().Position
				local d = p - alku
				local vaaka = Vector3.new(d.X, 0, d.Z)
				local t = math.max(0.3, vaaka.Magnitude / (ev.voima or 30))
				v = vaaka / t + Vector3.new(0, (d.Y + 0.5 * workspace.Gravity * t * t) / t, 0)
			end
			for _, p in ipairs(osat) do p.AssemblyLinearVelocity = v end
			if osat[1] then osat[1].AssemblyAngularVelocity = Vector3.new(5, 2, 7) end
		end
	else
		error("osalle ei annettu toimintoa")
	end
end

local function kylttiTapahtuma(ev)
	local o = C.etsiOsa(ev.kyltti)
	if not o then error("kylttiä '" .. tostring(ev.kyltti) .. "' ei löydy") end
	M.snap(o)
	local l = o:IsA("TextLabel") and o or o:FindFirstChildWhichIsA("TextLabel", true)
	if not l then error("kyltissä '" .. ev.kyltti .. "' ei ole tekstiä") end
	l.Text = ev.teksti or ""
end

local function valoTapahtuma(ev, id)
	local o = C.etsiOsa(ev.valot)
	if not o then error("valoja '" .. tostring(ev.valot) .. "' ei löydy") end
	M.snap(o)
	local osat, valot = {}, {}
	local tunnus = {}
	for _, d in ipairs(kaikki(o)) do
		local alku = osaSnap[o].varit[d]
		if d:IsA("BasePart") and (d.Material == Enum.Material.Neon or (alku and alku[2] == Enum.Material.Neon)) then table.insert(osat, d) end
		if d:IsA("Light") then table.insert(valot, d) end
		valoAjot[d] = tunnus
	end
	if ev.vari then
		local vari = C.vari(ev.vari, Color3.new(1, 1, 1))
		for _, p in ipairs(osat) do p.Color = vari end
		for _, l in ipairs(valot) do l.Color = vari end
	end
	if ev.palauta then
		local s = osaSnap[o]
		for p, v in pairs(s.varit) do p.Color = v[1] p.Material = v[2] end
		for l, v in pairs(s.valot) do l.Color = v[1] l.Brightness = v[2] l.Enabled = v[3] end
	end
	if ev.valkkyy and not ev.sammuta and not ev.sytyta then
		local loppu = C.aika() + ev.valkkyy
		local alku = {}
		for _,p in ipairs(osat) do alku[p] = p.Material end
		for _,l in ipairs(valot) do alku[l] = l.Enabled end
		task.spawn(function()
			while C.aika() < loppu and C.ajoId == id do
				local paalla = math.random() > 0.45
				local elossa = false
				for _, p in ipairs(osat) do
					if p.Parent and valoAjot[p] == tunnus then p.Material = paalla and Enum.Material.Neon or Enum.Material.SmoothPlastic elossa = true end
				end
				for _, l in ipairs(valot) do
					if l.Parent and valoAjot[l] == tunnus then l.Enabled = paalla elossa = true end
				end
				if not elossa then return end
				C.odota(0.04 + math.random() * 0.12)
			end
			if C.ajoId ~= id then return end
			for _, p in ipairs(osat) do if p.Parent and valoAjot[p] == tunnus then p.Material = alku[p] end end
			for _, l in ipairs(valot) do if l.Parent and valoAjot[l] == tunnus then l.Enabled = alku[l] end end
		end)
	end
	if ev.sammuta then
		for _, p in ipairs(osat) do p.Material = Enum.Material.SmoothPlastic end
		for _, l in ipairs(valot) do l.Enabled = false end
	elseif ev.sytyta then
		for _, p in ipairs(osat) do p.Material = Enum.Material.Neon end
		for _, l in ipairs(valot) do l.Enabled = true end
	end
end

function M.init(c)
	C = c
	C.kun("valmistele", function() palautaOsat() end)
	C.kun("palauta", function() palautaOsat() end)
	C.kun("paivitys", function(dts)
		local nyt = C.aika()
		for o, s in pairs(pyorijat) do
			if not o.Parent or (s.loppu and nyt > s.loppu) then
				pyorijat[o] = nil
			else
				local a = math.rad(s.nopeus * dts)
				local rot = s.akseli == "y" and CFrame.Angles(0, a, 0) or s.akseli == "x" and CFrame.Angles(a, 0, 0) or CFrame.Angles(0, 0, a)
				o:PivotTo(o:GetPivot() * rot)
			end
		end
	end)

	C.parametrit({ "paikkaan", "kaari", "nayta", "piilota", "palauta", "vari", "kesto", "kierra", "akseli", "skaala", "looppi", "liiku", "kaanna", "ravista",
		"teksti", "valkkyy", "sammuta", "sytyta", "pudota", "heita", "voima", "tyyli" })
	C.rekisteroi("lumivyory",M.lumivyory,{prio=6})
	C.rekisteroi("osa", osaTapahtuma, { prio = 5 })
	C.rekisteroi("kyltti", kylttiTapahtuma, { prio = 5 })
	C.rekisteroi("valot", valoTapahtuma, { prio = 5 })

	C.tarkistaja(function(ev, v)
		if ev.lumivyory then
			if not C.etsiOsa(ev.lumivyory) then v("lumivyory: lähde puuttuu") end
			if not C.kohdePiste(ev.kohde) then v("lumivyory: kohde puuttuu") end
		end
		if ev.paikkaan ~= nil and not M.kohdePaikka(ev.paikkaan) then v("paikkaan: kohdetta ei löydy") end
		if ev.kaari ~= nil and type(ev.kaari) ~= "number" then v("kaari: anna korkeus numerona") end
		for _, kentta in ipairs({ "osa", "kyltti", "valot" }) do
			if ev[kentta] and not C.etsiOsa(ev[kentta]) then v(kentta .. ": '" .. tostring(ev[kentta]) .. "' ei löydy lavasteesta") end
		end
	end)
end

return M
