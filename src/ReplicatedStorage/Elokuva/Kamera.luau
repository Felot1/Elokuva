-- Elokuva.Kamera – kamerat: kamera-osat, hahmoon suhteutetut kuvakoot ja kulmat, olan yli, POV, seuranta,
-- kiertävä kamera, siirtymät (pyyhkäisy, zoomi, pyöräys, välähdys, musta), zoomi-isku, ajo, käsivara,
-- kallistus, tärähdys, syväterävyys (tarkennus, liukuva tarkennus), vertigo (dolly zoom), ryhmäkuva (kohde = {"A","B"}),
-- nimetyt kameraliikkeet (liike = "kaari"|"nosto"|"tyonto"...), kamerarata (rata = {"K1","K2","K3"}),
-- yleiskuva tilasta (kamera = { tila = "Luokka" }) ja reaktiokamera (asetukset.reaktiokamera).
local M = {}
local C
local Kehys = require(script.Parent.Kehys)
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local S = { base = CFrame.new(), fov = 70, zoomi = 1, ajo = CFrame.new(), kasivara = 0, kallistus = 0,
	heilunta = { voima = 0, loppu = 0, kesto = 1 }, whip = { yaw = 0, pitch = 0, roll = 0, zoom = 1 }, tw = {}, piilotetut = {} }
M.S = S
local blur, dof, alkuDof

-- h = kuvan korkeus hahmon pituuksina, w = kuvan leveys hahmon leveyksinä (isompi voittaa, pystykuvassa leveys ratkaisee),
-- yla = kuinka paljon kuvan keskipiste on pään alapuolella (osuus kuvan korkeudesta)
local RAJAUS = {
	erlahi = { h = 0.2, w = 0.3, kohta = "paa", yla = -0.03, dof = 0.45 },
	lahi = { h = 0.36, w = 0.55, kohta = "paa", yla = 0.25, dof = 0.35 },
	puoli = { h = 0.62, w = 0.75, kohta = "paa", yla = 0.3, dof = 0.22 },
	amerikkalainen = { h = 0.85, w = 0.9, kohta = "paa", yla = 0.36, dof = 0.12 },
	insertti = { h = 1.2, w = 1 / 0.6, kohta = "keski", dof = 0.16 },
	koko = { h = 1.3, w = 1.1, kohta = "keski" },
	laaja = { h = 2.6, w = 2.2, kohta = "keski" },
	erlaaja = { h = 5.5, w = 4.5, kohta = "keski" },
}
local KULMAT = {
	edesta = { 0, 3 }, takaa = { 180, 6 }, oikea = { 90, 3 }, vasen = { -90, 3 }, sivulta = { 90, 3 },
	vino = { 35, 6 }, vino_oikea = { 35, 6 }, vino_vasen = { -35, 6 }, takavino = { 145, 8 }, takavino_vasen = { -145, 8 },
	yla = { 0, 30 }, ylhaalta = { 0, 30 }, ala = { 0, -20 }, alhaalta = { 0, -20 }, lintu = { 0, 82 }, sammakko = { 0, -40 },
	laaja = { 0, 0 },
}
local PISTEKORKEUS = { paa = 5.0, keski = 2.7 }

local function kuvasuhde()
	if C.asetukset.pystyruutu ~= false then return 9 / 16 end
	local v = C.cam.ViewportSize
	return v.Y > 0 and v.X / v.Y or 16 / 9
end

local function hahmonLeveys(m)
	local ut = m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso")
	local ua = m:FindFirstChild("RightUpperArm") or m:FindFirstChild("Right Arm")
	return (ut and ut.Size.X or 2) + 2 * (ua and ua.Size.X or 1)
end
M.RAJAUS, M.KULMAT = RAJAUS, KULMAT

local function peruTw(n)
	if S.tw[n] then C.peru(S.tw[n]) S.tw[n] = nil end
end

---------------------------------------------------------------- POV: oman pään piilotus
local function palautaPov()
	for o, v in pairs(S.piilotetut) do
		if o.Parent then o.LocalTransparencyModifier = v end
	end
	table.clear(S.piilotetut)
end

local function piilotaPov(m)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name == "Head" or d:FindFirstAncestorOfClass("Accessory")) or (d:IsA("Decal") and d.Parent and d.Parent.Name == "Head") then
			S.piilotetut[d] = d.LocalTransparencyModifier
			d.LocalTransparencyModifier = 1
		end
	end
end

---------------------------------------------------------------- seinät: kamera ei mene seinän taakse
local function kyselyOhitukset(ohita)
	local lista = table.clone(ohita or {})
	for _, n in ipairs({ "Kamerat", "Pisteet", "ElokuvaTilapaiset" }) do
		local f = C.kansio(n)
		if f then table.insert(lista, f) end
	end
	if C.player and C.player.Character then table.insert(lista, C.player.Character) end
	return lista
end

-- Ohitetaan näkymättömät apuosat myös Edit-tilassa.
function M.nakyvaOsuma(alku, suunta, ohita)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local lista = kyselyOhitukset(ohita)
	for _ = 1, 24 do
		p.FilterDescendantsInstances = lista
		local osuma = workspace:Raycast(alku, suunta, p)
		if not osuma then return nil end
		local osa = osuma.Instance
		if not osa:IsA("BasePart") or (osa.Transparency <= 0.5 and osa.LocalTransparencyModifier <= 0.5) then return osuma end
		table.insert(lista, osa)
	end
	return { Instance = workspace, Position = alku, Distance = 0 } -- epäselvä säde ei ole varmasti vapaa
end

local sisaOsa
function M.sisalla(pos, ohita)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = kyselyOhitukset(ohita)
	local ehdokkaat = {}
	for _, osa in ipairs(workspace:GetPartBoundsInRadius(pos, 0.2, op)) do
		if osa.Transparency < 0.95 and osa.LocalTransparencyModifier < 0.95 then table.insert(ehdokkaat, osa) end
	end
	if #ehdokkaat == 0 then return nil end
	-- Tarkka jatkokysely: ontto MeshPart ei estä kameraa koko bounding boxinsa alueella.
	if not sisaOsa or not sisaOsa.Parent then
		sisaOsa = Instance.new("Part") -- vain tämän moduulin omistama kertakäyttöosa
		sisaOsa.Name, sisaOsa.Shape = "ElokuvaKamerakysely", Enum.PartType.Ball
		sisaOsa.Size = Vector3.new(0.01, 0.01, 0.01)
		sisaOsa.Anchored, sisaOsa.CanCollide, sisaOsa.CanTouch, sisaOsa.CanQuery = true, false, false, false
		sisaOsa.Transparency, sisaOsa.Parent = 1, C.cam
	end
	sisaOsa.CFrame = CFrame.new(pos)
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = ehdokkaat
	local ok, osat = pcall(workspace.GetPartsInPart, workspace, sisaOsa, op)
	-- Edit-tarkistus ei jätä tallennettavaa apuosaa placeen, myöskään virhetilanteessa.
	if not RunService:IsRunning() then sisaOsa:Destroy() sisaOsa = nil end
	if not ok then error(osat) end
	local kiintea, lasi
	for _, osa in ipairs(osat) do
		if osa.Transparency <= 0.5 and osa.LocalTransparencyModifier <= 0.5 then kiintea = osa else lasi = osa end
	end
	return kiintea, lasi
end

function M.aikajananPaikat(lista, aika)
	local paikat, epavarmat = {}, {}
	local rivit = {}
	for _, x in ipairs(lista) do table.insert(rivit, table.clone(x)) end
	C.ajoitaSiirrot(rivit)
	for _, x in ipairs(rivit) do
		local ev = x.ev
		if x.ohita or type(ev.t) ~= "number" or ev.t > aika then continue end
		for _, m in ipairs(ev.hahmo and C.hahmot(ev.hahmo) or {}) do
			local r = C.juuri(m)
			if not r then continue end
			if ev.siirra then
				local o = type(ev.siirra) == "string" and C.etsiMika(ev.siirra)
				local cf = typeof(ev.siirra) == "CFrame" and ev.siirra or (o and o:IsA("BasePart") and o.CFrame)
				local p = cf and cf.Position or (typeof(ev.siirra) == "Vector3" and ev.siirra)
				if p then
					local ennen = paikat[m] or r.CFrame
					local look = cf and cf.LookVector or ennen.LookVector
					look = look * Vector3.new(1,0,1)
					if look.Magnitude<0.01 then look=Vector3.new(0,0,-1) end
					local y = ennen.Position.Y
					if o then
						local hum=m:FindFirstChildOfClass("Humanoid")
						local uusiY=p.Y-o.Size.Y/2+(hum and hum.HipHeight or 2)+r.Size.Y/2
						if math.abs(uusiY-y)>0.75 or ev.taso then y=uusiY end
					end
					p=Vector3.new(p.X,y,p.Z)
					paikat[m], epavarmat[m] = CFrame.lookAt(p,p+look), nil
				else epavarmat[m]=true end
			elseif ev.kavele or ev.juokse or ev.hyppaa or ev.istu or ev.kyydissa or ev.vaella or ev.vierella then
				epavarmat[m]=true -- ei arvata dynaamisen liikkeen paikkaa
			end
		end
	end
	return paikat, epavarmat
end

function M.tarkistaKamerat(lista, v)
	local kamerat = C.kansio("Kamerat")
	local kaytetyt = {}
	local function lisaa(nimi)
		local osa = type(nimi) == "string" and kamerat and kamerat:FindFirstChild(nimi)
		if osa then kaytetyt[osa] = true end
	end
	for _, x in ipairs(lista) do
		lisaa(x.ev.kamera)
		for _, nimi in ipairs(type(x.ev.rata) == "table" and x.ev.rata or {}) do lisaa(nimi) end
	end
	for osa in pairs(kaytetyt) do
		if not osa:IsA("BasePart") then continue end
		local sisalla, lasi = M.sisalla(osa.Position)
		if sisalla then v(("kamera %s on osan %s sisällä"):format(osa.Name, sisalla:GetFullName())) end
		if lasi then v(("kamera %s leikkaa läpinäkyvää osaa %s (lievä huomio, ei kiinteä este)"):format(osa.Name, lasi:GetFullName())) end
		local osuma = M.nakyvaOsuma(osa.Position, osa.CFrame.LookVector * 256)
		if osuma and osuma.Distance < 1 then v(("kamera %s: ensimmäinen osuma alle nastan päässä (%s)"):format(osa.Name, osuma.Instance.Name)) end
		local alas = M.nakyvaOsuma(osa.Position, Vector3.new(0, -256, 0))
		local minY = M.lattiaraja(osa.Position)
		if minY and osa.Position.Y < minY then
			v(("kamera %s: turvaraja nostaisi Y %.2f → %.2f (%.2f nastaa); siirrä kameraosa käsin"):format(
				osa.Name, osa.Position.Y, minY, minY-osa.Position.Y))
		end
		local katto = alas and alas.Instance
		if katto and (katto.Name:lower():find("katto") or katto.Name:lower():find("roof") or katto:GetAttribute("Katto") == true) then
			v(("kamera %s on katon %s yläpuolella; tarkista kuvakulma"):format(osa.Name, katto:GetFullName()))
		end
	end
	for _, x in ipairs(lista) do
		local ev = x.ev
		if x.ohita then continue end
		local k = ev.kamera
		local nimet = ev.kuvakohteet or (type(k) == "table" and (type(k.kehys) == "table" and k.kehys or k.kohde))
		if not nimet or C.kaynnissa then continue end
		local paikat, epavarmat = M.aikajananPaikat(lista, ev.t or 0)
		local ohita = false
		for _, m in ipairs(C.hahmot(nimet)) do if epavarmat[m] then ohita=true end end
		if ohita then continue end
		-- Säde käyttää laskettuja pään kulmia. Siirrettyjen hahmojen vanhat
		-- Edit-rungot eivät saa peittää uutta paikkaa; keskinäinen peitto testataan Playssa.
		local sivuutetut = C.hahmot(nimet)
		for m in pairs(paikat) do if not table.find(sivuutetut,m) then table.insert(sivuutetut,m) end end
		local onnistui, virhe = xpcall(function()
			local cf = type(k) == "string" and kamerat and kamerat:FindFirstChild(k)
			cf = cf and cf.CFrame
			if type(k) == "table" and k.kohde and not (k.pov or k.yli) then cf = M.laske(k, paikat, sivuutetut) end
			if cf then
				local _, _, paat = Kehys.kohteet(C, nimet, {paikat=paikat, ohita=sivuutetut})
				for _, h in ipairs(Kehys.peitto(C, cf, paat)) do
					v(("t=%.2f kamera: %s pää %speitossa (%s); aikajanan siirtojen Edit-arvio"):format(
						ev.t or 0, h.hahmo.Name, h.osittain and "osittain " or "", h.este:GetFullName()))
				end
			end
		end, debug.traceback)
		if not onnistui then v("kameran aikajana-arvio epäonnistui: " .. tostring(virhe)) end
	end
end

-- Raycast lähtee kohteen kohdalta, ei rajauksen mahdollisesti lattian alle laskemasta tähtäyspisteestä.
function M.lattiaraja(kohde, ohita)
	local lista = table.clone(ohita or {})
	local hahmot = C.kansio("Hahmot")
	if hahmot then table.insert(lista, hahmot) end
	local osuma = M.nakyvaOsuma(kohde + Vector3.new(0, 0.1, 0), Vector3.new(0, -512, 0), lista)
	return osuma and osuma.Normal and osuma.Normal.Y > 0.4 and osuma.Position.Y + 0.5 or nil
end

local function nostaLattialta(pos, minY)
	return minY and pos.Y < minY and Vector3.new(pos.X, minY, pos.Z) or pos
end

-- Vain tarkistettu, oikeasti renderöity kuva kelpaa varakuvaksi.
function M.turvallinen(cf, minY, ohita)
	local function kelpaa(v, raja)
		return v and (not raja or v.Position.Y >= raja - 0.001) and not M.sisalla(v.Position, ohita)
	end
	if kelpaa(cf, minY) then S.viimeHyva = cf return cf end
	if kelpaa(S.viimeHyva, minY) then return S.viimeHyva end
	local nostettu = cf.Rotation + nostaLattialta(cf.Position, minY)
	if kelpaa(nostettu, minY) then S.viimeHyva = nostettu return nostettu end
	return nil
end

function M.nakyy(m)
	local cam = C.cam
	local tan = math.tan(math.rad(cam.FieldOfView) / 2)
	local suhde = kuvasuhde()
	for _, osa in ipairs(m:GetDescendants()) do
		if not osa:IsA("BasePart") or osa.Transparency >= 0.95 or osa.LocalTransparencyModifier >= 0.95 then continue end
		local pisteet = { osa.Position }
		for _, x in ipairs({ -0.5, 0.5 }) do
			for _, y in ipairs({ -0.5, 0.5 }) do
				for _, z in ipairs({ -0.5, 0.5 }) do table.insert(pisteet, osa.CFrame * Vector3.new(x * osa.Size.X, y * osa.Size.Y, z * osa.Size.Z)) end
			end
		end
		for _, piste in ipairs(pisteet) do
			local p = cam.CFrame:PointToObjectSpace(piste)
			if -p.Z > 0.1 and math.abs(p.X) <= -p.Z * tan * suhde and math.abs(p.Y) <= -p.Z * tan then
				if not M.nakyvaOsuma(cam.CFrame.Position, piste - cam.CFrame.Position, { m }) then return true end
			end
		end
	end
	return false
end

-- palauttaa vapaan kohdan aim -> pos -suoralla ja vapaan osuuden (0..1). ohita = kohdehahmo tms.
-- sade = pallon säde (Spherecast): kamera pysyy näin kaukana kaikesta (myös seinästä ulkonevista listoista).
local function esteeton(aim, pos, ohita, sade)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local lista = {}
	for _, n in ipairs({ "Kamerat", "Pisteet", "ElokuvaTilapaiset" }) do
		local f = workspace:FindFirstChild(n)
		if f then table.insert(lista, f) end
	end
	for _, x in ipairs(ohita or {}) do table.insert(lista, x) end
	local d = pos - aim
	if d.Magnitude < 0.001 then return pos, 0 end
	for _ = 1, 6 do
		p.FilterDescendantsInstances = lista
		local pallo = sade and workspace.Spherecast ~= nil
		local r = pallo and workspace:Spherecast(aim, sade, d, p) or (not pallo and workspace:Raycast(aim, d, p)) or nil
		if not r then return pos, 1 end
		local i = r.Instance
		if i.Transparency <= 0.5 and i.LocalTransparencyModifier <= 0.5 and not i:FindFirstAncestorOfClass("Accessory") then
			local matka
			if pallo then
				matka = math.max(0, r.Distance - 0.05)
			else
				-- 0.35 nastan vara pinnasta (ei säteen suunnassa): vinossa kulmassa pelkkä säteen vara jättäisi kameran seinään
				local kulma = r.Normal and math.abs(d.Unit:Dot(r.Normal)) or 1
				matka = math.max(0, (r.Position - aim).Magnitude - 0.35 / math.max(kulma, 0.25))
			end
			return aim + d.Unit * matka, matka / d.Magnitude
		end
		table.insert(lista, i)
	end
	return pos, 1
end
M.esteeton = esteeton

-- etsii lähimmän esteettömän kulman (kiertää kohdetta sivuttain)
local KOKEILUT = { 0, 20, -20, 40, -40, 65, -65, 90, -90, 130, -130, 180 }
local function vapaaSuunta(aim, eteen, oikea, yaw, pitch, dist, ohita, tarkka, minY)
	local paras, parasOsuus
	for _, lisa in ipairs(tarkka and { 0 } or KOKEILUT) do
		local y = yaw + math.rad(lisa)
		local dir = (eteen * math.cos(y) + oikea * math.sin(y)) * math.cos(pitch) + Vector3.yAxis * math.sin(pitch)
		local pos, osuus = esteeton(aim, aim + dir * dist, ohita)
		pos = nostaLattialta(pos, minY)
		if M.sisalla(pos, ohita) then continue end
		if osuus >= 0.9 then return pos end
		if not parasOsuus or osuus > parasOsuus + 0.15 then
			paras, parasOsuus = pos, osuus
		end
	end
	return paras
end

---------------------------------------------------------------- kuvakoon laskenta
local function ankkuri(m, raj, frameH, paikat)
	local head = m:FindFirstChild("Head")
	if raj.kohta == "paa" and head then return Kehys.siirretty(C,m,head.CFrame,paikat).Position - Vector3.new(0, frameH * (raj.yla or 0), 0) end
	local h, jalat = C.hahmonMitat(m)
	local r = C.juuri(m)
	local p = Kehys.siirretty(C,m,r.CFrame,paikat).Position
	return Vector3.new(p.X, jalat + (p.Y-r.Position.Y) + h / 2, p.Z)
end

-- Esineen todellinen rajalaatikko, myös useasta osasta koostuvalla mallilla.
-- Palautetaan mallin suunta, jotta insertti katsoo esinettä edestä.
function M.esineMitat(o)
	if typeof(o) ~= "Instance" then return nil end
	if o:IsA("BasePart") then return o.CFrame, o.Size end
	if o:IsA("Model") then return o:GetBoundingBox() end
	return nil
end

-- spec: kohde (nimi tai lista = ryhmäkuva), rajaus, kulma, suunta (astetta, + = hahmon oikealle), korkeus (astetta), etaisyys,
-- sommittelu ("vasen"/"oikea"). Palauttaa CFrame, päähahmo, rajaus, etäisyys kohteeseen.
function M.laske(spec, paikat, sivuutetut)
	local function juuriCF(m) return paikat and paikat[m] or C.juuri(m).CFrame end
	local function paaPos(m) return Kehys.siirretty(C,m,m:FindFirstChild("Head").CFrame,paikat).Position end
	spec = M.lahikuvaKehys(spec, paikat ~= nil)
	local kohde = spec.kohde
	local ryhma = type(kohde) == "table" and kohde or nil
	local m = not ryhma and C.hahmo(kohde) or nil
	if m and not C.juuri(m) then m = nil end
	local raj = RAJAUS[spec.rajaus or (ryhma and "amerikkalainen" or "puoli")] or RAJAUS.puoli
	-- ylätila: spec.yla ohittaa, asetukset.otsikkotila laskee päätä pois ylätekstin alta
	local yla = spec.yla
	if yla == nil and raj.kohta == "paa" and (raj.yla or 0) > 0 then
		yla = raj.yla - (C.asetukset.otsikkotila or 0)
	end
	if yla ~= nil and yla ~= raj.yla then
		raj = table.clone(raj)
		raj.yla = yla
	end
	local suhde = kuvasuhde()
	local h, aim, eteen, frameH, ylinPaa, lattiaKohta
	local ohita = { m }
	if ryhma then
		-- ryhmäkuva: kaikki hahmot kuvaan. Kamera on kohtisuorassa hahmojen väliseen linjaan sillä puolella, jonne hahmot
		-- katsovat, tai kasvotusten olevilla sillä puolella, jolla kamera jo on (180°-sääntö: puoli ei vaihdu leikatessa)
		local mallit, summa, katse, lev = {}, Vector3.zero, Vector3.zero, 0
		h = 0
		ylinPaa = -math.huge
		for _, n in ipairs(ryhma) do
			local mm = C.hahmo(n)
			if not (mm and C.juuri(mm)) then error("kamera: hahmoa '" .. tostring(n) .. "' ei löydy") end
			table.insert(mallit, mm)
			local head = mm:FindFirstChild("Head")
			if head then ylinPaa = math.max(ylinPaa, paaPos(mm).Y) end
			summa += (raj.kohta == "paa" and head) and paaPos(mm) or ankkuri(mm, RAJAUS.koko, 0, paikat)
			katse += juuriCF(mm).LookVector
			h = math.max(h, (C.hahmonMitat(mm)))
			lev = math.max(lev, hahmonLeveys(mm))
		end
		if #mallit == 0 then error("kamera: kohde-lista on tyhjä") end
		m, ohita = mallit[1], mallit
		local keski = summa / #mallit
		lattiaKohta = keski
		local a, b = juuriCF(mallit[1]).Position, juuriCF(mallit[#mallit]).Position
		local akseli = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
		if akseli.Magnitude < 0.2 then akseli = juuriCF(mallit[1]).RightVector end
		akseli = Vector3.new(akseli.X, 0, akseli.Z).Unit
		local normaali = akseli:Cross(Vector3.yAxis)
		katse = Vector3.new(katse.X, 0, katse.Z)
		-- katseet linjan suuntaisesti (jonossa kävely) -> puoli ei ratkea katseesta, pysytään kameran puolella (ei hyppyä)
		local vertailu = S.base.Position - keski
		if katse.Magnitude > 0.35 * #mallit and math.abs(katse.Unit:Dot(normaali)) > 0.3 then vertailu = katse end
		eteen = (vertailu:Dot(normaali) >= 0) and normaali or -normaali
		-- kuvan leveys: hahmojen hajonta linjalla (vino kulma kaventaa) + hahmon leveys
		local lo, hi = math.huge, -math.huge
		for _, mm in ipairs(mallit) do
			local d = (juuriCF(mm).Position - keski):Dot(akseli)
			lo, hi = math.min(lo, d), math.max(hi, d)
		end
		local k0 = KULMAT[spec.kulma or "vino"] or KULMAT.vino
		local leveys = (hi - lo) * math.abs(math.cos(math.rad(spec.suunta or k0[1]))) + lev * raj.w
		frameH = math.max(h * raj.h, leveys / suhde) * (spec.vali or 1)
		aim = keski - Vector3.new(0, raj.kohta == "paa" and frameH * (raj.yla or 0) or 0, 0)
	elseif m then
		lattiaKohta = juuriCF(m).Position
		h = C.hahmonMitat(m)
		frameH = math.max(h * raj.h, hahmonLeveys(m) * raj.w / suhde) * (spec.vali or 1)
		aim = ankkuri(m, raj, frameH, paikat)
		local look = spec._eteen or juuriCF(m).LookVector
		eteen = Vector3.new(look.X, 0, look.Z)
	else
		local o = C.etsiMika(kohde)
		local p = C.paikka(o or kohde)
		if not p then error("kamera: kohdetta '" .. tostring(kohde) .. "' ei löydy") end
		lattiaKohta = p
		local cf, koko = M.esineMitat(o)
		if cf and spec.rajaus == "insertti" then
			h = math.max(koko.Y, 0.1)
			-- 9:16-insertissä esine vie noin 60 % kuvan leveydestä.
			-- Myös korkea esine säilyy kokonaan kuvassa.
			frameH = math.max(h * raj.h, koko.X * raj.w / suhde) * (spec.vali or 1)
			aim = cf.Position
			lattiaKohta = cf.Position
			table.insert(ohita, o)
		else
			-- Pisteet ja muut vanhat kohdemuodot säilyttävät aikaisemman rajauksen.
			h = 5.5
			frameH = math.max(h * raj.h, 4 * raj.w / suhde) * (spec.vali or 1)
			aim = p + Vector3.new(0, raj.kohta == "paa" and (PISTEKORKEUS.paa - frameH * (raj.yla or 0)) or PISTEKORKEUS.keski, 0)
		end
		local look = (cf and o:IsA("BasePart")) and cf.LookVector
			or (cf and spec.rajaus == "insertti" and cf.LookVector) or Vector3.new(0, 0, -1)
		eteen = Vector3.new(look.X, 0, look.Z)
	end
	if spec.kulma == "laaja" and m then
		local vartalo = m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso")
		if vartalo then
			aim = Vector3.new(aim.X, Kehys.siirretty(C, m, vartalo.CFrame, paikat).Position.Y, aim.Z)
		end
	end
	ohita = sivuutetut or ohita
	if not m and not ryhma and spec.rajaus == "insertti" then
		local o = C.etsiMika(kohde)
		if M.esineMitat(o) and not table.find(ohita, o) then table.insert(ohita, o) end
	end
	local minY = M.lattiaraja(lattiaKohta, ohita)
	aim = nostaLattialta(aim, minY)
	if eteen.Magnitude < 0.01 then eteen = Vector3.new(0, 0, -1) end
	eteen = eteen.Unit
	local oikea = eteen:Cross(Vector3.yAxis)
	local kulma = KULMAT[spec.kulma or (ryhma and "vino" or "edesta")] or KULMAT.edesta
	if spec.rajaus == "insertti" and spec.kulma == nil then kulma = { 0, 12 } end
	local yaw = math.rad(spec.suunta or kulma[1])
	local pitch = math.rad(math.clamp(spec.korkeus or kulma[2], -85, 85))
	-- Laaja-kulma levittää perspektiiviä samoilta kuvausetäisyyksiltä.
	local fovEtays = spec.kulma == "laaja" and (S.laajaKulmaFov or S.fov) or S.fov
	local dist = spec.etaisyys or (frameH / 2) / math.tan(math.rad(fovEtays) / 2)
	-- ryhmäkuva pystykuvassa: leveä ryhmä kasvattaa kuva-alaa ja laskisi kameran vyötärön korkeudelle (pöytien sekaan).
	-- Kamera nostetaan silmien korkeudelle ja se katsoo loivasti alas, ellei korkeutta ole annettu.
	if ryhma and ylinPaa and ylinPaa > -math.huge and spec.korkeus == nil and spec.kulma == nil then
		local tavoite = ylinPaa - 0.4
		if aim.Y + math.sin(pitch) * dist < tavoite then
			local vaaka = math.cos(pitch) * dist
			pitch = math.atan2(tavoite - aim.Y, vaaka)
			dist = math.sqrt(vaaka * vaaka + (tavoite - aim.Y) ^ 2)
		end
	end
	local dir = (eteen * math.cos(yaw) + oikea * math.sin(yaw)) * math.cos(pitch) + Vector3.yAxis * math.sin(pitch)
	local pos = nostaLattialta(aim + dir * dist, minY)
	if not spec.lapi and not spec.kehys then
		pos = vapaaSuunta(aim, eteen, oikea, yaw, pitch, dist, ohita, spec.tarkka or spec.suunta ~= nil, minY)
		if not pos then return nil, m, raj, nil, ohita, minY end
		dir = (pos - aim).Magnitude > 0.01 and (pos - aim).Unit or dir
	end
	-- ryhmäkuva: päät pysyvät kuvan yläosassa myös, kun este tuo kameran lähemmäs (katse nousee tarvittaessa)
	if ryhma and ylinPaa and ylinPaa > -math.huge and raj.kohta == "paa" and spec.korkeus == nil and spec.kulma == nil then
		local vaaka = Vector3.new(aim.X - pos.X, 0, aim.Z - pos.Z).Magnitude
		if vaaka > 0.5 then
			local ylaKulma = math.atan2(ylinPaa + 0.6 - pos.Y, vaaka)
			local katse = math.max(math.atan2(aim.Y - pos.Y, vaaka), ylaKulma - math.rad(S.fov) / 2 * 0.7)
			aim = Vector3.new(aim.X, pos.Y + math.tan(katse) * vaaka, aim.Z)
		end
	end
	if spec.sommittelu then
		local right = (-dir):Cross(Vector3.yAxis)
		if right.Magnitude > 0.01 then
			local sivu = (spec.sommittelu == "vasen" and 1 or -1) * frameH * suhde * 0.2
			pos += right.Unit * sivu
			aim += right.Unit * sivu
		end
	end
	pos = nostaLattialta(pos, minY)
	if not spec.kehys and M.sisalla(pos, ohita) then
		pos = vapaaSuunta(aim, eteen, oikea, yaw, pitch, dist, ohita, false, minY)
		if not pos then return nil, m, raj, nil, ohita, minY end
	end
	local cf = CFrame.lookAt(pos, aim)
	if spec.kehys then
		local nimet = type(spec.kehys) == "table" and spec.kehys or kohde
		local kuva, havainnot, d, kohteet = Kehys.laske(C, cf, nimet,
			{ paikat=paikat, ohita=sivuutetut, fov=S.fov, suhde=suhde, marginaali=spec.marginaali, hyppy=not paikat, vaista=not spec.tarkka, sailytaEtaisyys=true })
		return kuva, m, raj, d, kohteet, minY, havainnot
	end
	return cf, m, raj, (aim - pos).Magnitude, ohita, minY
end

-- Istuma-asennossa päätä ei voi päätellä HRP:n ja seisomakorkeuden perusteella.
function M.lahikuvaKehys(spec, vainLuku)
	local raj = RAJAUS[spec.rajaus or "puoli"]
	local m = type(spec.kohde) == "string" and C.hahmo(spec.kohde)
	local d = m and C.hahmoData and C.hahmoData[m]
	if m and not d and not vainLuku then d = C.data(m) end
	local istuu = d and (d.istuin or d.valvontaIstuin)
	if not istuu and m and C.Ilmaisu and C.Ilmaisu.valvontaTila then istuu = C.Ilmaisu.valvontaTila(m) end
	if spec.kehys == nil and raj and raj.kohta == "paa" and istuu and not spec.pov and not spec.yli then
		spec = table.clone(spec)
		spec.kehys = true
	end
	return spec
end

-- Tuleva kääntö on opt-in-kehyksen suuntana jo leikkausruudussa.
function M.kaannonSuunta(m, t)
	local r = C.juuri(m)
	if not r then return nil end
	local d = C.data(m)
	if d.kaannosAlku and math.abs(d.kaannosAlku-t) <= 0.2 then return d.kaannosLook end
	for _, x in ipairs(S.rivit or {}) do
		local ev = x.ev
		if ev.kaanny ~= nil and type(ev.t) == "number" and math.abs(ev.t-t) <= 0.2 then
			for _, h in ipairs(C.hahmot(ev.hahmo)) do
				if h == m then
					if type(ev.kaanny) == "number" then return (r.CFrame.Rotation * CFrame.Angles(0,-math.rad(ev.kaanny),0)).LookVector end
					local p = ev.kaanny == "kamera" and C.cam.CFrame.Position or C.paikka(C.etsiMika(ev.kaanny) or ev.kaanny)
					if p then
						local v = (p-r.Position)*Vector3.new(1,0,1)
						if v.Magnitude > 0.01 then return v.Unit end
					end
				end
			end
		end
	end
	return r.CFrame.LookVector
end

---------------------------------------------------------------- yleiskuva tilasta (establishing shot)
-- spec.tila = huoneen nimi (L:huone / L:valmisHuone) tai alueen nimi (L:valmisAlue -> ryhmä "<nimi>_Alue").
-- Huone: kamera nurkassa katon rajassa, katse huoneen poikki. Alue: ylhäältä vinosti (korkeus astetta, etaisyys).
-- nurkka = "etu_oikea" (oletus) | "etu_vasen" | "taka_oikea" | "taka_vasen" (huoneen omissa suunnissa, etu = -Z)
local NURKAT = { etu_oikea = { 1, -1 }, etu_vasen = { -1, -1 }, taka_oikea = { 1, 1 }, taka_vasen = { -1, 1 } }
M.NURKAT = NURKAT

local function tilaRyhma(nimi)
	local g = C.etsiOsa(nimi)
	if g and g:IsA("Model") and g:FindFirstChild("Lattia") then return g, true end
	local a = C.etsiOsa(tostring(nimi) .. "_Alue")
	if a and a:IsA("Model") then return a, false end
	if g and g:IsA("Model") then return g, false end
	return nil, false
end
M.tilaRyhma = tilaRyhma

function M.tilaKuva(spec)
	local g, sisa = tilaRyhma(spec.tila)
	if not g then error("kamera.tila: tilaa '" .. tostring(spec.tila) .. "' ei löydy") end
	local nk = NURKAT[spec.nurkka or "etu_oikea"] or NURKAT.etu_oikea
	if sisa then
		local lattia = g:FindFirstChild("Lattia")
		local pk = lattia.Size.Y
		local hx, hz = (lattia.Size.X - 2 * pk) / 2, (lattia.Size.Z - 2 * pk) / 2
		local H = 0
		for _, p in ipairs(g:GetChildren()) do
			if p:IsA("BasePart") and p.Name:find("^Seina_") and not p.Name:find("_Yla$") then H = math.max(H, p.Size.Y) end
		end
		if H == 0 then H = 10 end
		local b = CFrame.new(lattia.Position.X, lattia.Position.Y + pk / 2, lattia.Position.Z) * lattia.CFrame.Rotation
		local pos = (b * CFrame.new(nk[1] * (hx - 1.2), math.min(H - 0.9, H * 0.82), nk[2] * (hz - 1.2))).Position
		-- katse hieman keskipisteen ohi: koko huone ja lattia kuvaan
		local aim = (b * CFrame.new(-nk[1] * hx * 0.15, H * 0.2, -nk[2] * hz * 0.15)).Position
		if not spec.lapi then pos = esteeton(aim, pos) end
		return CFrame.lookAt(pos, aim)
	end
	local cf, koko = g:GetBoundingBox()
	local maa = cf.Position.Y - koko.Y / 2
	local keski = Vector3.new(cf.Position.X, maa + 2, cf.Position.Z)
	local vaaka = cf.Rotation * Vector3.new(nk[1] * koko.X, 0, nk[2] * koko.Z)
	vaaka = Vector3.new(vaaka.X, 0, vaaka.Z)
	vaaka = vaaka.Magnitude > 0.01 and vaaka.Unit or Vector3.new(0, 0, -1)
	local e = math.rad(math.clamp(spec.korkeus or 30, 5, 85))
	local tanL = math.tan(math.rad(S.fov) / 2) * kuvasuhde() -- vaakasuora puolikulma
	local dist = spec.etaisyys or math.max(20, 0.3 * math.sqrt(koko.X ^ 2 + koko.Z ^ 2) / tanL)
	return CFrame.lookAt(keski + (vaaka * math.cos(e) + Vector3.yAxis * math.sin(e)) * dist, keski)
end

---------------------------------------------------------------- nimetyt kameraliikkeet ja kamerarata (puhdas laskenta, testattavissa)
-- oletusmäärä: kaari astetta (kiertää kohdetta), nosto/lasku astetta (kamera nousee/laskee katse kohteessa),
-- tyonto/veto osuus etäisyydestä, sivuliuku nastaa (sivuttain ilman kääntöä)
local LIIKKEET = { kaari = 30, kaari_vasen = -30, nosto = 18, lasku = -18, tyonto = 0.3, veto = -0.3, sivuliuku = 3, sivuliuku_vasen = -3 }
M.LIIKKEET = LIIKKEET

-- Nopeus on suhteellinen: integraali normalisoidaan, joten päätepiste säilyy.
function M.edistyma(x, tyyli, suunta, ramppi)
	x = math.clamp(x, 0, 1)
	if ramppi then
		local a, b = ramppi.alku or 1, ramppi.loppu or 1
		x = (a * x + (b - a) * x * x / 2) / ((a + b) / 2)
	end
	return TweenService:GetValue(x, C.tyyli(tyyli or "Sine"), C.suunta(suunta, Enum.EasingDirection.InOut))
end

function M.liukuCF(a, b, e, kaari)
	local cf = a:Lerp(b, e)
	local v = typeof(kaari) == "Vector3" and kaari or Vector3.new(0, tonumber(kaari) or 0, 0)
	return cf + a:VectorToWorldSpace(v) * (4 * e * (1 - e))
end

function M.dollyArvot(d0, fov0, kerroin, e)
	local d = d0 * (1 + (kerroin - 1) * e)
	return d, math.clamp(math.deg(2 * math.atan(math.tan(math.rad(fov0) / 2) * d0 / d)), 4, 115)
end

function M.elo(as, ev)
	if ev and ev.drift ~= nil then return ev.drift == false and 0 or ev.drift end
	if type(as.kameraElo) == "number" and as.kameraElo == as.kameraElo then return math.clamp(as.kameraElo, 0, 1) end
	if as.elavakamera ~= nil then return as.elavakamera == false and 0 or (type(as.elavakamera) == "number" and as.elavakamera or 0.35) end
	return 0
end

function M.kameraAvaimet(ev)
	local r = table.clone(ev)
	if r.seuranta then r.seuraa = r.seuranta end
	if r.pushIn then r.liike, r.maara = "tyonto", (r.kameramalli and r.maara) or r.pushIn end
	if r.pullOut then r.liike, r.maara = "veto", (r.kameramalli and r.maara) or r.pullOut end
	if r.kaariajo then r.liike, r.maara = r.kaariajo < 0 and "kaari_vasen" or "kaari", (r.kameramalli and r.maara) or math.abs(r.kaariajo) end
	if r.dollyZoom then r.vertigo = r.dollyZoom end
	return r
end

-- cf = kuvan perus-CFrame, L = { tapa, alku, kesto, maara, d0 = etäisyys kohteeseen }, nyt = kohtausaika
function M.liikeCF(cf, L, nyt)
	local perus = LIIKKEET[L.tapa]
	if not perus then return cf end
	local x = math.clamp((nyt - L.alku) / math.max(0.01, L.kesto), 0, 1)
	local e = M.edistyma(x, L.tyyli, L.suunta, L.nopeusramppi)
	local maara = (L.maara and math.abs(L.maara) or math.abs(perus)) * (perus < 0 and -1 or 1) * e
	local d0 = L.d0 or 10
	local P = cf.Position + cf.LookVector * d0
	local siirto = cf.Position - P
	if L.tapa == "kaari" or L.tapa == "kaari_vasen" then
		return CFrame.lookAt(P + CFrame.Angles(0, math.rad(maara), 0) * siirto, P)
	elseif L.tapa == "nosto" or L.tapa == "lasku" then
		local vaaka = Vector3.new(siirto.X, 0, siirto.Z)
		local suunta = vaaka.Magnitude > 0.01 and vaaka.Unit or Vector3.new(-cf.LookVector.X, 0, -cf.LookVector.Z).Unit
		local kulma = math.clamp(math.atan2(siirto.Y, vaaka.Magnitude) + math.rad(maara), -1.4, 1.4)
		return CFrame.lookAt(P + suunta * (d0 * math.cos(kulma)) + Vector3.yAxis * (d0 * math.sin(kulma)), P)
	elseif L.tapa == "tyonto" or L.tapa == "veto" then
		return cf + cf.LookVector * (d0 * maara)
	end
	return cf + cf.RightVector * maara
end

-- kamerarata: pisteet = CFramet, s = 0..1. Paikka Catmull-Rom-käyrää pitkin, suunta liukuu pisteestä toiseen.
function M.rataCF(pisteet, s)
	local n = #pisteet
	local x = math.clamp(s, 0, 1) * (n - 1)
	local i = math.clamp(math.floor(x) + 1, 1, n - 1)
	local u = x - (i - 1)
	local p0 = pisteet[math.max(1, i - 1)].Position
	local p1, p2 = pisteet[i].Position, pisteet[i + 1].Position
	local p3 = pisteet[math.min(n, i + 2)].Position
	local pos = (p1 * 2 + (p2 - p0) * u + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * (u * u) + (p1 * 3 - p0 - p2 * 3 + p3) * (u * u * u)) * 0.5
	return pisteet[i].Rotation:Lerp(pisteet[i + 1].Rotation, u) + pos
end

function M.olanYli(spec)
	local A = C.hahmo(spec.yli)
	if not A then error("kamera: hahmoa '" .. tostring(spec.yli) .. "' ei löydy") end
	local hA = C.paa(A)
	local aimB
	local B = spec.kohde and C.hahmo(spec.kohde)
	if B then
		aimB = C.paa(B) - Vector3.new(0, 0.3, 0)
	elseif spec.kohde then
		aimB = C.kohdePiste(spec.kohde)
	else
		aimB = hA + C.juuri(A).CFrame.LookVector * 10
	end
	local d = aimB - hA
	local dh = Vector3.new(d.X, 0, d.Z)
	if dh.Magnitude < 0.01 then dh = Vector3.new(0, 0, -1) end
	dh = dh.Unit
	local right = dh:Cross(Vector3.yAxis).Unit
	local puoli = (spec.puoli == "vasen") and -1 or 1
	local pos = hA - dh * (spec.etaisyys or 3) + right * (1.35 * puoli) + Vector3.new(0, 0.3, 0)
	if not spec.lapi then pos = esteeton(hA + right * (0.6 * puoli), pos, { A, B }) end
	return CFrame.lookAt(pos, aimB + right * (0.35 * puoli))
end

function M.pov(spec)
	local A = C.hahmo(spec.pov)
	if not A then error("kamera: hahmoa '" .. tostring(spec.pov) .. "' ei löydy") end
	local head = A:FindFirstChild("Head")
	local pos = head.Position + head.CFrame.LookVector * 0.45 + Vector3.new(0, 0.1, 0)
	local target = spec.kohde and C.kohdePiste(spec.kohde) or (pos + head.CFrame.LookVector * 20)
	return CFrame.lookAt(pos, target), A
end

---------------------------------------------------------------- tilat
local function asetaStaattinen(cf, liuku, tyyli, ev)
	S.moodi = nil
	peruTw("base")
	if liuku and liuku > 0 then
		local alku = S.base
		ev = ev or {}
		S.tw.base = C.tween(function(x)
			S.base = M.liukuCF(alku, cf, M.edistyma(x, tyyli, ev.suunta, ev.nopeusramppi), ev.kaari)
		end, 0, 1, liuku, "Linear", Enum.EasingDirection.InOut)
	else
		S.base = cf
	end
end

local function asetaMoodi(fn, liuku, tyyli, pehmeys, snap)
	peruTw("base")
	local blend = (liuku and liuku > 0) and { alku = S.base, t = 0, kesto = liuku, tyyli = C.tyyli(tyyli or "Sine") } or nil
	S.moodi = { fn = fn, pehmeys = pehmeys or 0, eka = (snap ~= false) and not blend, blend = blend }
end

local function autoDof(m, sumeus, ev)
	if ev and ev.tarkennus ~= nil then return end
	if C.asetukset.automaattitarkennus == false then return end
	if m and sumeus then
		S.tarkennus = { kohde = m, sumeus = sumeus, auto = true }
	elseif S.tarkennus and S.tarkennus.auto then
		S.tarkennus = nil
	end
end

local function leikkaus(ev)
	S.viimeLeikkaus = C.aika()
	-- Uusi nimetty otos lopettaa vanhan otoksen S.liikkeen myös drift-only-presetillä.
	-- Uusi malliliike asetetaan kameraTapahtumassa heti leikkauksen jälkeen.
	if ev.kameramalli ~= nil then S.liike = nil end
	S.liikkumaton = nil
	S.elo = M.elo(C.asetukset, ev)
	S.uusiElo = ev.drift ~= nil or C.asetukset.kameraElo ~= nil
	S.otosKesto = math.huge
	for _, x in ipairs(S.rivit or {}) do
		if C.onKameranvaihto(x.ev) and x.ev.t > S.viimeLeikkaus then S.otosKesto = math.min(S.otosKesto, x.ev.t - S.viimeLeikkaus) end
	end
	S.elavaTapa = ((S.elavaTapa or 0) % 5) + 1
	local liuku, tyyli = ev.liuku, ev.tyyli
	local k = ev.kamera
	if type(k) == "table" then k = M.lahikuvaKehys(k) end
	if type(k) == "table" and k.kehys then k = table.clone(k) end
	-- Kulman väliaikainen FOV ei saa jäädä seuraavaan tavalliseen kuvaan.
	local palautettavaLaaja = S.laajaKulmaFov
	if palautettavaLaaja then
		S.fov, S.laajaKulmaFov = palautettavaLaaja, nil
	end
	local oliLeikkaus = true
	S.kohde, S.lahikuva = nil, false
	S.fokus = nil
	S.kameraosa = type(k) == "string" and k or nil
	S.paikkaVaroitus = nil
	S.turvaKohde = type(k) == "table" and (k.kohde or k.pov or k.yli) or (C.asetukset.kameraTurva == true and ev.kuvakohteet) or ev.seuraa or ev.kiertaa or ev.katso
	palautaPov()
	if type(k) == "string" then
		local kf = C.kansio("Kamerat")
		local osa = kf and kf:FindFirstChild(k)
		if not osa then error("kameraa '" .. k .. "' ei löydy kansiosta Kamerat") end
		asetaStaattinen(osa.CFrame, liuku, tyyli, ev)
		autoDof(nil, nil, ev)
	elseif type(k) == "table" then
		if k.pov then
			local cf, A = M.pov(k)
			piilotaPov(A)
			if k.seuraa ~= false then
				asetaMoodi(function() return (M.pov(k)) end, liuku, tyyli, 0)
			else
				asetaStaattinen(cf, liuku, tyyli)
			end
			autoDof(nil, nil, ev)
		elseif k.yli then
			if k.seuraa then
				asetaMoodi(function() return M.olanYli(k) end, liuku, tyyli, k.pehmeys or 6)
			else
				asetaStaattinen(M.olanYli(k), liuku, tyyli)
			end
			local B = k.kohde and C.hahmo(k.kohde)
			S.kohde, S.lahikuva = B, true
			autoDof(B, B and 0.3, ev)
		elseif k.tila then
			asetaStaattinen(M.tilaKuva(k), liuku, tyyli)
			autoDof(nil, nil, ev)
		else
			local ryhmalista = type(k.kohde) == "table" and k.kohde or nil
			local m = C.hahmo(ryhmalista and ryhmalista[1] or k.kohde)
			local raj = RAJAUS[k.rajaus or (ryhmalista and "amerikkalainen" or "puoli")] or RAJAUS.puoli
			if type(k.kohde) ~= "table" then S.kohde, S.lahikuva = m, raj.kohta == "paa" end
			-- liike (kaari...) kiertää kuvan omaa kohdetta ja väistää esteitä (ei, jos lapi = true)
			S.fokus = { lapi = k.lapi or k.kehys }
			local ryhma = type(k.kohde) == "table" and k.seuraa ~= false
			local eka, edelliset, viimeCF = true, {}, S.base
			asetaMoodi(function()
				local muuttui = eka or k.seuraa or k.kehys
				if k.kehys and m and k._eteen == nil then k._eteen = M.kaannonSuunta(m, S.viimeLeikkaus) end
				if ryhma then
					for _, nimi in ipairs(k.kohde) do
						local juuri = C.juuri(C.hahmo(nimi))
						if juuri and edelliset[juuri] ~= juuri.CFrame then muuttui = true edelliset[juuri] = juuri.CFrame end
					end
				end
				if muuttui then
					-- Renderissä saman ruudun siirrot ovat jo valmistuneet.
					local cf2, _, _, d2, oh2, minY, peitto = M.laske(k)
					if peitto and #peitto > 0 and not S.paikkaVaroitus then
						warn("Elokuva VAROITUS: kehys mahtuu kuvaan, mutta kasvoja peittää " .. peitto[1].este:GetFullName())
						S.paikkaVaroitus = true
					end
					if S.fokus then S.fokus.d, S.fokus.ohita, S.fokus.minY = d2, oh2, minY end
					if not cf2 then
						if not S.paikkaVaroitus then
							warn("Elokuva VAROITUS: kameralle ei löydy vapaata paikkaa; säilytetään viimeinen toimiva kuva. Käytä ahtaassa lavasteessa nimettyä kameraosaa.")
							S.paikkaVaroitus = true
						end
						eka = true -- yritetään uudelleen, kun geometria tai hahmot liikkuvat
						return S.viimeHyva or viimeCF
					end
					viimeCF, eka = cf2, false
				end
				return viimeCF
			end, liuku, tyyli, k.kehys and 0 or ((k.seuraa or ryhma) and (k.pehmeys or 7) or 0))
			local tarkennettava = m or (k.rajaus == "insertti" and C.etsiMika(k.kohde))
			autoDof(tarkennettava, tarkennettava and raj.dof, ev)
		end
	elseif ev.katso then
		oliLeikkaus = false
		S.moodi = nil
		local p = C.kohdePiste(ev.katso)
		if not p then error("katso: '" .. tostring(ev.katso) .. "' ei löydy") end
		asetaStaattinen(CFrame.lookAt(S.base.Position, p), liuku, tyyli)
	elseif ev.whipPan then
		local w, paikka = ev.whipPan, S.base.Position
		local alku = C.kohdePiste(w.alku)
		local loppu = C.kohdePiste(w.loppu)
		assert(alku and loppu and (alku-paikka).Magnitude > 0.01 and (loppu-paikka).Magnitude > 0.01, "whipPan: tarvitaan kaksi kamerasta erillistä kohdetta")
		local t0 = C.aika()
		asetaMoodi(function()
			local a, b = C.kohdePiste(w.alku) or alku, C.kohdePiste(w.loppu) or loppu
			local e = M.edistyma((C.aika()-t0)/(ev.kesto or 0.25), ev.tyyli or "Quad", ev.suunta, ev.nopeusramppi)
			return CFrame.lookAt(paikka, a):Lerp(CFrame.lookAt(paikka, b), e)
		end, nil, nil, 0, true)
	elseif ev.seuraa then
		local m = C.hahmo(ev.seuraa)
		if not m then error("seuraa: hahmoa '" .. tostring(ev.seuraa) .. "' ei löydy") end
		local off = ev.etaisyys or Vector3.new(0, 3, 10)
		asetaMoodi(function()
			local r = C.juuri(m)
			return CFrame.lookAt((r.CFrame * CFrame.new(off)).Position, C.paa(m))
		end, ev.seuranta and liuku or nil, ev.seuranta and tyyli or nil, ev.seuranta and 1/(ev.seurantaViive or 0.18) or 6, not liuku)
		if ev.seuranta then S.moodi.eksponentiaalinen = true end
	elseif ev.rata then
		-- kamerarata kameraosien kautta ("kamera" = nykyinen kuva)
		local pisteet = {}
		local kf = C.kansio("Kamerat")
		for _, x in ipairs(ev.rata) do
			if x == "kamera" then
				table.insert(pisteet, S.base * S.ajo)
			elseif typeof(x) == "CFrame" then
				table.insert(pisteet, x)
			else
				local osa = (type(x) == "string" and kf and kf:FindFirstChild(x)) or C.etsiOsa(x)
				if not (osa and osa:IsA("BasePart")) then error("rata: kameraa '" .. tostring(x) .. "' ei löydy") end
				table.insert(pisteet, osa.CFrame)
			end
		end
		if #pisteet < 2 then error("rata tarvitsee vähintään 2 pistettä") end
		local st = { alku = C.aika(), kesto = ev.kesto or 4, tyyli = C.tyyli(ev.tyyli or "Sine") }
		asetaMoodi(function()
			local x = math.clamp((C.aika() - st.alku) / st.kesto, 0, 1)
			return M.rataCF(pisteet, M.edistyma(x, ev.tyyli, ev.suunta, ev.nopeusramppi))
		end, nil, nil, 0, true)
		autoDof(nil, nil, ev)
	elseif ev.kiertaa then
		local m = C.hahmo(ev.kiertaa)
		if not m then error("kiertaa: hahmoa '" .. tostring(ev.kiertaa) .. "' ei löydy") end
		local rel = S.base.Position - C.paikka(m)
		local st = { sade = ev.sade or 10, korkeus = ev.korkeus or 3, kierrokset = ev.kierrokset or 0.5, kesto = ev.kesto or 4,
			alku = C.aika(), kulma0 = math.atan2(rel.Z, rel.X) }
		asetaMoodi(function()
			local a = math.clamp((C.aika() - st.alku) / st.kesto, 0, 1)
			local kulma = st.kulma0 + math.pi * 2 * st.kierrokset * a
			local keski = C.paikka(m)
			local pos = keski + Vector3.new(math.cos(kulma) * st.sade, st.korkeus, math.sin(kulma) * st.sade)
			return CFrame.lookAt(pos, keski + Vector3.new(0, 1.5, 0))
		end, nil, nil, 0, true)
	end
	if oliLeikkaus then
		if ev.zoomi == nil then peruTw("zoomi") S.zoomi = 1 end
		if ev.ajo == nil then peruTw("ajo") S.ajo = CFrame.new() end
		if ev.liike == nil then S.liike = nil end
		-- vertigo päättyy leikkaukseen: FOV takaisin
		peruTw("vertigo")
		S.vertigo = nil
		if S.vertigoFov then
			if ev.ajo ~= nil then S.ajo = CFrame.new() end
			S.fov, S.vertigoFov = S.vertigoFov, nil
		end
		if palautettavaLaaja then S.fov = palautettavaLaaja end
		if type(k) == "table" and k.kulma == "laaja" then
			S.laajaKulmaFov = S.fov
			S.fov = 95
		end
	end
	C.kameraVaihtui(ev._alkuperainen or ev) -- aikajanan rivin identiteetti säilyy aliasavaimissa
end

---------------------------------------------------------------- siirtymät
local function whipTw(kentta, a, b, kesto, suunta)
	return C.tween(function(v) S.whip[kentta] = v end, a, b, kesto, "Quad", suunta, { reaali = true })
end
local function blurTw(a, b, kesto)
	if not blur then return end
	C.tween(function(v) blur.Size = v end, a, b, kesto, "Quad", Enum.EasingDirection.Out, { reaali = true })
end

local function siirtyma(tapa, id, leikkaa)
	local suunta = tostring(tapa):find("vasen") and -1 or 1
	if tapa == "valahdys" then
		C.Ruutu.haivytys("valahdys", 0.3)
		if leikkaa then leikkaa() end
		return
	elseif tapa == "musta" then
		C.Ruutu.haivytys("mustaan", 0.08)
		task.wait(0.1)
		if id ~= C.ajoId then return end
		if leikkaa then leikkaa() end
		C.Ruutu.haivytys("auki", 0.15)
		return
	end
	local kentta, arvo = "yaw", -55 * suunta
	if tapa:find("ylos") then kentta, arvo = "pitch", 45 elseif tapa:find("alas") then kentta, arvo = "pitch", -45 end
	if tapa:sub(1, 5) == "zoomi" then kentta, arvo = "zoom", 2.3 end
	if tapa:sub(1, 7) == "pyorays" then kentta, arvo = "roll", -110 * suunta end
	local lepo = kentta == "zoom" and 1 or 0
	whipTw(kentta, lepo, arvo, 0.09, Enum.EasingDirection.In)
	blurTw(0, 22, 0.09)
	task.wait(0.09)
	if id ~= C.ajoId then return end
	if leikkaa then leikkaa() end
	local vastaan = kentta == "zoom" and arvo or -arvo
	if not leikkaa then vastaan = arvo end
	whipTw(kentta, vastaan, lepo, 0.13, Enum.EasingDirection.Out)
	blurTw(22, 0, 0.16)
end

-- etäisyys kameran edessä olevaan kohteeseen (vertigo, kameraliikkeet): kohde, tarkennettu hahmo tai kuvan keskipisteen osuma
local function kohdeEtaisyys(cf0, kohde)
	kohde = kohde or (S.tarkennus and S.tarkennus.kohde)
	local p = kohde and C.kohdePiste(kohde)
	local d0 = p and (p - cf0.Position):Dot(cf0.LookVector)
	if not d0 or d0 < 1 then
		local _, osuus = esteeton(cf0.Position, cf0.Position + cf0.LookVector * 40)
		d0 = 40 * osuus
	end
	return math.clamp(d0, 2, 60)
end

---------------------------------------------------------------- tapahtuma
local function kameraTapahtuma(ev, id)
	local alkuperainen = ev
	ev = M.kameraAvaimet(ev)
	ev._alkuperainen = alkuperainen
	local leikkaa = ev.kamera ~= nil or ev.seuraa ~= nil or ev.kiertaa ~= nil or ev.katso ~= nil or ev.rata ~= nil or ev.whipPan ~= nil
	if leikkaa then S.viimeLeikkaus = C.aika() end
	if leikkaa and ev.siirtyma then
		siirtyma(ev.siirtyma, id, function() leikkaus(ev) end)
		if id ~= C.ajoId then return end
	elseif leikkaa then
		leikkaus(ev)
	end
	if ev.drift ~= nil then S.elo, S.uusiElo = M.elo(C.asetukset, ev), true end
	if ev.fov then
		peruTw("fov")
		local l = ev.liuku or 0
		S.tw.fov = C.tween(function(v) S.fov = v end, S.fov, ev.fov, l, ev.tyyli or "Sine", Enum.EasingDirection.InOut)
	end
	if ev.zoomi then
		peruTw("zoomi")
		S.tw.zoomi = C.tween(function(v) S.zoomi = v end, S.zoomi, ev.zoomi, ev.kesto or 0.12, ev.tyyli or "Quad", Enum.EasingDirection.Out, { reaali = true })
		if ev.palaa then
			local oma = S.tw.zoomi
			C.viive(ev.palaa, function()
				if S.tw.zoomi ~= oma then return end
				S.tw.zoomi = C.tween(function(v) S.zoomi = v end, S.zoomi, 1, 0.3, "Quad", Enum.EasingDirection.InOut, { reaali = true })
			end, true)
		end
	end
	if ev.ajo then
		peruTw("ajo")
		local v = ev.ajo
		local kohde = typeof(v) == "Vector3" and CFrame.new(v.X, v.Y, -v.Z) or CFrame.new(0, 0, -tonumber(v))
		S.tw.ajo = C.tween(function(x) S.ajo = x end, S.ajo, S.ajo * kohde, ev.kesto or 2, ev.tyyli or "Sine", Enum.EasingDirection.InOut)
	end
	-- vertigo (dolly zoom): kamera ajaa taakse (> 1) tai eteen (< 1) ja FOV kompensoi, joten kohde pysyy saman kokoisena ja tausta venyy
	if ev.vertigo then
		peruTw("ajo") peruTw("fov") peruTw("vertigo")
		local k = math.clamp(tonumber(ev.vertigo) or 1.8, 0.25, 4)
		S.vertigoFov = S.vertigoFov or S.fov
		-- Etäisyys otetaan vasta uuden kameran ja saman ajan siirtojen ratkettua renderissä.
		if ev.dollyZoom then
			S.vertigo = { alku=C.aika(), kesto=ev.kesto or 1.2, kerroin=k, ajo0=S.ajo, fov0=S.fov,
				kohde=ev.kohde, tyyli=ev.tyyli, suunta=ev.suunta, nopeusramppi=ev.nopeusramppi }
		else
			-- Vanhan vertigo-rivin lähtöetäisyys ja tweenin ajoitus säilyvät.
			S.vertigo = nil
			local d0, ajo0 = kohdeEtaisyys(S.base * S.ajo, ev.kohde), S.ajo
			local fov0 = S.fov
			S.tw.vertigo = C.tween(function(e)
				local d, fov = M.dollyArvot(d0, fov0, k, e)
				S.ajo, S.fov = ajo0 * CFrame.new(0, 0, d-d0), fov
			end, 0, 1, ev.kesto or 1.2, ev.tyyli or "Sine", Enum.EasingDirection.InOut)
		end
	end
	if ev.kasivara then
		peruTw("kasivara")
		S.tw.kasivara = C.tween(function(v) S.kasivara = v end, S.kasivara, ev.kasivara, 0.3, "Sine", nil, { reaali = true })
	end
	if ev.kallistus then
		peruTw("kallistus")
		S.tw.kallistus = C.tween(function(v) S.kallistus = v end, S.kallistus, ev.kallistus, ev.liuku or 0.25, ev.tyyli or "Sine", Enum.EasingDirection.InOut, { reaali = true })
	end
	if ev.heilunta then
		local k = ev.kesto or 0.8
		S.heilunta = { voima = ev.heilunta, loppu = os.clock() + k, kesto = k, tasainen = ev.tasainen }
	end
	if ev.pyyhkaisy and not leikkaa then
		siirtyma("pyyhkaisy_" .. tostring(ev.pyyhkaisy), id, nil)
	end
	if ev.tarkennus ~= nil then
		if ev.tarkennus == false then
			S.tarkennus = nil
		else
			-- liuku = tarkennuksen siirto (rack focus) edellisestä kohteesta uuteen
			local d0 = dof and dof.Enabled and dof.FocusDistance or nil
			S.tarkennus = { kohde = ev.tarkennus, sumeus = ev.sumeus or 0.4, auto = false }
			if ev.liuku and ev.liuku > 0 and d0 then S.tarkennus.siirto = { alku = C.aika(), kesto = ev.liuku, d0 = d0 } end
		end
	end
	-- nimetty kameraliike kuvan ajaksi (etäisyys kohteeseen lasketaan ensimmäisessä ruudussa); leikkaus lopettaa
	if ev.liike ~= nil then
		S.liike = ev.liike ~= false and { tapa = ev.liike, alku = C.aika(), kesto = ev.kesto or 2.5, maara = ev.maara, kohde = ev.kohde,
			tyyli = (ev.pushIn or ev.pullOut or ev.kaariajo or ev.suunta or ev.nopeusramppi) and ev.tyyli or nil,
			suunta = ev.suunta, nopeusramppi = ev.nopeusramppi } or nil
	end
end

-- automaattikamera (asetukset.automaattikamera = true): puheen alkaessa leikataan puhujaan, jos samalle hetkelle
-- ei ole kirjoitettu kameraa. Sama puhuja uudelleen -> rajaus vaihtuu (puoli <-> lahi), uusi puhuja -> olan yli kuulijasta.
local auto = { n = 0 }
function M.automaattiPuhe(m)
	local t0 = C.aika()
	local oma = C.ajoId
	C.viive(0.03, function()
		if oma ~= C.ajoId or (S.viimeLeikkaus or -1) >= t0 - 0.05 then return end
		local pp = C.paikka(m)
		local kuulija, paras
		local fo = C.kansio("Hahmot")
		for _, o in ipairs(fo and fo:GetChildren() or {}) do
			local head = o ~= m and o:IsA("Model") and o:FindFirstChild("Head")
			local po = head and C.paikka(o)
			if po and pp and head.LocalTransparencyModifier < 0.9 then
				local d = (po - pp).Magnitude
				if d < 25 and (not paras or d < paras) then kuulija, paras = o, d end
			end
		end
		auto.n += 1
		local spec
		if auto.edellinen == m then
			spec = { kohde = m.Name, rajaus = (auto.n % 2 == 0) and "lahi" or "puoli", kulma = (auto.n % 3 == 0) and "vino_vasen" or "vino" }
		elseif kuulija and auto.n % 3 ~= 0 then
			spec = { yli = kuulija.Name, kohde = m.Name, rajaus = "puoli" }
		else
			spec = { kohde = m.Name, rajaus = "puoli", kulma = "vino" }
		end
		auto.edellinen = m
		leikkaus({ kamera = spec })
	end)
end

-- reaktiokamera (asetukset.reaktiokamera = true | { rajaus = "lahi", kesto = 1.1, palaa = true }): reaktiomerkki
-- (reaktio = "!") leikkaa reagoijan lähikuvaan ja palaa kesto sekunnin jälkeen edelliseen kuvaan (cutaway), ellei välissä
-- ole muuta leikkausta. Samalle hetkelle kirjoitettu leikkaus voittaa; jo lähikuvassa oleva reagoija ei tarvitse insertiä.
-- Samaan aikaan reagoivat hahmot tulevat yhteiseen kuvaan. Zoomi-isku (esim. reaktiokombon) jatkuu insertissä.
local reakt = { jono = {} }
function M.automaattiReaktio(m)
	local as = C.asetukset.reaktiokamera
	if not as or C.esikelaus then return end
	table.insert(reakt.jono, m)
	if #reakt.jono > 1 then return end
	local t0 = C.aika()
	local oma = C.ajoId
	C.viive(0.03, function()
		local lista = reakt.jono
		reakt.jono = {}
		if oma ~= C.ajoId or (S.viimeLeikkaus or -1) >= t0 - 0.05 then return end
		if #lista == 1 and S.kohde == lista[1] and S.lahikuva then return end
		local o = type(as) == "table" and as or {}
		local nimet = {}
		for _, x in ipairs(lista) do
			if not table.find(nimet, x.Name) then table.insert(nimet, x.Name) end
		end
		local ennen = { base = S.base, moodi = S.moodi, kohde = S.kohde, lahikuva = S.lahikuva, tarkennus = S.tarkennus, liike = S.liike, fokus = S.fokus,
			fov = S.fov, laajaKulmaFov = S.laajaKulmaFov }
		local spec = #nimet == 1 and { kohde = nimet[1], rajaus = o.rajaus or "lahi", kulma = "vino" } or { kohde = nimet, rajaus = "puoli" }
		leikkaus({ kamera = spec, zoomi = false })
		local insertti = S.viimeLeikkaus
		if o.palaa == false then return end
		C.viive(o.kesto or 1.1, function()
			if oma ~= C.ajoId or S.viimeLeikkaus ~= insertti then return end
			-- takaisin edelliseen kuvaan (liike jatkuu kuin kuva olisi pyörinyt koko ajan)
			peruTw("base")
			S.base, S.moodi, S.kohde, S.lahikuva, S.tarkennus, S.liike = ennen.base, ennen.moodi, ennen.kohde, ennen.lahikuva, ennen.tarkennus, ennen.liike
			S.fokus = ennen.fokus
			S.fov, S.laajaKulmaFov = ennen.fov, ennen.laajaKulmaFov
			if S.moodi then S.moodi.blend, S.moodi.eka = nil, true end
			S.viimeLeikkaus = C.aika()
		end)
	end)
end

function M.heilunta(voima, kesto)
	S.heilunta = { voima = voima, loppu = os.clock() + kesto, kesto = kesto }
end

-- kansikuva: kamera tyyneksi (ei tärähdystä, käsivaraa, pyyhkäisyä, kallistusta, zoomia eikä ajoa)
function M.rauhoita()
	for _, n in ipairs({ "zoomi", "ajo", "kasivara", "kallistus", "fov" }) do peruTw(n) end
	S.heilunta = { voima = 0, loppu = 0, kesto = 1 }
	S.whip = { yaw = 0, pitch = 0, roll = 0, zoom = 1 }
	S.zoomi = 1
	S.ajo = CFrame.new()
	S.kasivara = 0
	S.kallistus = 0
	if blur then blur.Size = 0 end
end

function M.cf() return C.cam.CFrame end

---------------------------------------------------------------- render
local function render(dts, dt)
	local mo = S.moodi
	if mo then
		local ok, target = pcall(mo.fn, dts, dt)
		if not ok and mo.virhe ~= tostring(target) then
			mo.virhe = tostring(target)
			warn("Elokuva (kamera): " .. mo.virhe)
		end
		if ok and typeof(target) == "CFrame" then
			if mo.blend then
				mo.blend.t += dts
				local e = TweenService:GetValue(math.clamp(mo.blend.t / mo.blend.kesto, 0, 1), mo.blend.tyyli, Enum.EasingDirection.InOut)
				S.base = mo.blend.alku:Lerp(target, e)
				if mo.blend.t >= mo.blend.kesto then mo.blend = nil end
			elseif mo.eka or mo.pehmeys <= 0 then
				S.base = target
				mo.eka = false
			else
				S.base = S.base:Lerp(target, mo.eksponentiaalinen and (1-math.exp(-dts*mo.pehmeys)) or math.min(1, dts * mo.pehmeys))
			end
		end
	end
	local vertigo = S.vertigo
	if vertigo then
		vertigo.d0 = vertigo.d0 or kohdeEtaisyys(S.base * vertigo.ajo0, vertigo.kohde)
		local e = M.edistyma((C.aika()-vertigo.alku)/math.max(0.001,vertigo.kesto), vertigo.tyyli, vertigo.suunta, vertigo.nopeusramppi)
		local d, fov = M.dollyArvot(vertigo.d0, vertigo.fov0, vertigo.kerroin, e)
		S.ajo, S.fov = vertigo.ajo0 * CFrame.new(0,0,d-vertigo.d0), fov
	end
	local cf = S.base * S.ajo
	local perus = cf
	local L = S.liike
	local liikkui = false
	if L then
		if not L.d0 then
			L.d0 = (not L.kohde and S.fokus and S.fokus.d) and math.clamp(S.fokus.d, 2, 60) or kohdeEtaisyys(cf, L.kohde)
		end
		cf = M.liikeCF(cf, L, C.aika())
		liikkui = true
	end
	-- elävä kamera: jokaisessa kuvassa hidas liike (työntö / sivuttaisliuku / nosto / veto) leikkauksesta alkaen
	local ek = S.elo or M.elo(C.asetukset)
	local uusiElo = S.uusiElo or C.asetukset.kameraElo ~= nil
	if ek > 0 and (not uusiElo or ((S.otosKesto or math.huge) > 1 and not S.vertigoFov)) and not L and next(S.piilotetut) == nil then
		local nopeus = type(ek) == "number" and ek or 0.35
		local x = math.max(0, C.aika() - (S.viimeLeikkaus or 0))
		local m = nopeus * x * x / (x + 0.6) -- pehmeä alku
		local tapa = S.elavaTapa or 1
		if tapa == 1 or tapa == 3 then
			cf = cf * CFrame.new(0, 0, -m)
		elseif tapa == 2 then
			cf = cf * CFrame.new(m * 0.7, 0, 0) * CFrame.Angles(0, math.atan2(m * 0.7, 9), 0)
		elseif tapa == 4 then
			cf = cf * CFrame.new(0, m * 0.5, 0) * CFrame.Angles(-math.atan2(m * 0.5, 9), 0, 0)
		else
			cf = cf * CFrame.new(0, 0, m * 0.8)
		end
		liikkui = m > 0.01
	end
	-- liike ja elävä kamera eivät vie kameraa seinän, kalusteen tai toisen hahmon taakse. Vain jos perusasento
	-- näkee kohteen esteettä (tahallinen kuva lasin tai oviaukon läpi säilyy), eikä kuvassa ole lapi = true.
	if liikkui and not (S.fokus and S.fokus.lapi) then
		local d = (L and L.d0) or (S.fokus and S.fokus.d) or kohdeEtaisyys(perus)
		local P = perus.Position + perus.LookVector * d
		local ohita = (S.fokus and S.fokus.ohita) or { S.kohde }
		local _, o1 = esteeton(P, perus.Position, ohita)
		if o1 >= 0.97 then
			local p2, o2 = esteeton(P, cf.Position, ohita, 0.45)
			if o2 < 1 then cf = CFrame.new(p2) * cf.Rotation end
		end
	end
	if S.kasivara > 0 then
		local t = C.asetukset.kasivaraKello == true and C.aika() or os.clock()
		local a = S.kasivara
		cf = cf * CFrame.new(math.noise(t * 0.5, 11.3) * 0.08 * a, math.noise(t * 0.45, 23.1) * 0.06 * a, 0)
			* CFrame.Angles(math.rad(math.noise(t * 0.4, 5.7) * 2.2 * a), math.rad(math.noise(t * 0.35, 9.2) * 2.8 * a), math.rad(math.noise(t * 0.3, 1.9) * 1.6 * a))
	end
	local nyt = os.clock()
	if nyt < S.heilunta.loppu then
		local k = S.heilunta.tasainen and 1 or math.clamp((S.heilunta.loppu - nyt) / S.heilunta.kesto, 0, 1)
		if C.laatu() >= 2 then
			-- laatu 2: jatkuva kohinatärähdys, joka vaimenee pehmeästi (trauma²) eikä nyi satunnaisesti
			local v = S.heilunta.voima * (S.heilunta.tasainen and 1 or k * k) * 1.25
			local x = nyt * 24
			cf = cf * CFrame.new(math.noise(x, 1.7) * 0.1 * v, math.noise(x, 5.3) * 0.1 * v, 0)
				* CFrame.Angles(math.rad(math.noise(x, 9.1) * 1.2 * v), math.rad(math.noise(x, 13.9) * 1.2 * v), math.rad(math.noise(x, 21.3) * 0.7 * v))
		else
			local v = S.heilunta.voima * (0.35 + 0.65 * k)
			cf = cf * CFrame.new((math.random() - 0.5) * 0.08 * v, (math.random() - 0.5) * 0.08 * v, 0)
				* CFrame.Angles(math.rad((math.random() - 0.5) * 0.8 * v), math.rad((math.random() - 0.5) * 0.8 * v), 0)
		end
	end
	local w = S.whip
	if w.yaw ~= 0 or w.pitch ~= 0 or w.roll ~= 0 then
		cf = cf * CFrame.Angles(math.rad(w.pitch), math.rad(w.yaw), math.rad(w.roll))
	end
	if S.kallistus ~= 0 then cf = cf * CFrame.Angles(0, 0, math.rad(S.kallistus)) end
	local zoom = math.max(0.05, S.zoomi * w.zoom)
	local fovEff = math.deg(2 * math.atan(math.tan(math.rad(S.fov) / 2) / zoom))
	local cam = C.cam
	cam.CameraType = Enum.CameraType.Scriptable
	local ohita = S.fokus and S.fokus.ohita or {}
	local minY = S.fokus and S.fokus.minY
	local kohteet = type(S.turvaKohde) == "table" and S.turvaKohde or { S.turvaKohde }
	for _, kohde in ipairs(kohteet) do
		local p = C.kohdePiste(kohde)
		local y = p and M.lattiaraja(p, ohita)
		if y then minY = math.max(minY or y, y) end
	end
	if not minY then
		local p = cf.Position
		local y = math.max(p.Y, S.viimeHyva and S.viimeHyva.Position.Y or p.Y)
		minY = M.lattiaraja(Vector3.new(p.X, y, p.Z), ohita)
	end
	-- Koskee myös kameraosia, ratoja, liukuja ja kuvan päälle lisättyjä liikkeitä.
	local turvallinen = M.turvallinen(cf, minY, ohita)
	if S.kameraosa then
		-- Nimetty leikkaus on tekijän valinta. Viallinen osa ei saa jättää edellistä otosta ruutuun.
		turvallinen = cf.Rotation + nostaLattialta(cf.Position, minY)
		local osa = M.sisalla(turvallinen.Position, ohita)
		if osa and not S.paikkaVaroitus then
			warn(("Elokuva VAROITUS t=%.2f: kamera %s on osan %s sisällä; leikkaus tehtiin"):format(C.aika(),S.kameraosa,osa:GetFullName()))
			S.paikkaVaroitus = true
		end
	end
	if turvallinen and turvallinen.Position.Y > cf.Position.Y + 0.01 and S.nostoLeikkaus ~= S.viimeLeikkaus then
		S.nostoLeikkaus = S.viimeLeikkaus
		warn(("Elokuva VAROITUS t=%.2f: kameran Y muuttui turvarajalla %.2f → %.2f; tarkista kuva"):format(
			C.aika(), cf.Position.Y, turvallinen.Position.Y))
	end
	if turvallinen then cf = turvallinen cam.CFrame = cf else cf = cam.CFrame end
	cam.FieldOfView = math.clamp(fovEff, 1, 120)
	-- Toteutunut liike: myös esteeseen pysähtynyt automaattiajo huomataan.
	local nyt = C.aika()
	local kohde = S.kohde and C.paikka(S.kohde)
	local nivelet = {}
	-- Pelkkä juuren seuranta tulkitsisi käsieleen ja pään liikkeen virheellisesti pysähdykseksi.
	for _, nimi in ipairs(kohteet) do
		local hahmo = type(nimi) == "string" and C.hahmo(nimi)
		if hahmo then
			for _, osaNimi in ipairs({"Head", "LeftHand", "RightHand", "UpperTorso"}) do
				local osa = hahmo:FindFirstChild(osaNimi)
				if osa and osa:IsA("BasePart") then nivelet[osa] = osa.CFrame end
			end
		end
	end
	local se = S.liikkumaton
	if not se then
		S.liikkumaton = { aika=nyt, alku=nyt, cf=cam.CFrame, kohde=kohde, nivelet=nivelet, fov=cam.FieldOfView }
	elseif nyt-se.aika>=0.2 then
		local liike = (cam.CFrame.Position-se.cf.Position).Magnitude>0.02
			or cam.CFrame.LookVector:Dot(se.cf.LookVector)<0.99999 or math.abs(cam.FieldOfView-se.fov)>0.05
			or (kohde and se.kohde and (kohde-se.kohde).Magnitude>0.02)
		for osa, cfOsa in pairs(nivelet) do
			local vanha = se.nivelet and se.nivelet[osa]
			if vanha and ((cfOsa.Position-vanha.Position).Magnitude>0.02 or cfOsa.LookVector:Dot(vanha.LookVector)<0.99999) then liike=true end
		end
		if liike then se.alku=nyt end
		if not liike and nyt-se.alku>1.5 and not se.varoitettu and C.kaynnissa and not C.esikelaus then
			warn(("Elokuva VAROITUS t=%.2f: kamera ja kohde paikallaan yli 1.5 s; lisää kameraliike tai toiminta"):format(nyt))
			se.varoitettu=true
		end
		se.aika, se.cf, se.kohde, se.fov = nyt, cam.CFrame, kohde, cam.FieldOfView
		se.nivelet = nivelet
	end
	if dof then
		local t = S.tarkennus
		local p = t and C.kohdePiste(t.kohde)
		if p then
			local d = (p - cf.Position).Magnitude
			if t.siirto then
				local x = math.clamp((C.aika() - t.siirto.alku) / t.siirto.kesto, 0, 1)
				d = t.siirto.d0 + (d - t.siirto.d0) * (0.5 - 0.5 * math.cos(math.pi * x))
				if x >= 1 then t.siirto = nil end
			end
			dof.Enabled = true
			dof.FocusDistance = d
			dof.InFocusRadius = math.max(0.8, d * 0.18)
			dof.FarIntensity = t.sumeus
			dof.NearIntensity = t.lahi or 0
			if alkuDof then alkuDof.obj.Enabled = false end
		else
			dof.Enabled = false
			if alkuDof and alkuDof.obj.Parent then alkuDof.obj.Enabled = alkuDof.enabled end
		end
	end
end

---------------------------------------------------------------- init
function M.init(c)
	C = c
	if not RunService:IsRunning() then
		local vanha = C.cam and C.cam:FindFirstChild("ElokuvaKamerakysely")
		if vanha then vanha:Destroy() end
	end
	C.kun("palauta", function()
		auto = { n = 0 }
		reakt.jono = {}
		S.viimeLeikkaus = nil
		S.paikkaVaroitus = nil
		S.nostoLeikkaus = nil
		S.kohde, S.lahikuva = nil, false
	end)

	C.kun("valmistele", function(kohtaus, as)
		if not (blur and blur.Parent) then
			blur = Instance.new("BlurEffect")
			blur.Name = "ElokuvaBlur"
			blur.Size = 0
			blur.Parent = Lighting
		end
		if not (dof and dof.Parent) then
			for _, d in ipairs(Lighting:GetChildren()) do
				if d:IsA("DepthOfFieldEffect") and d.Name ~= "ElokuvaDOF" then
					alkuDof = { obj = d, enabled = d.Enabled }
					break
				end
			end
			dof = Instance.new("DepthOfFieldEffect")
			dof.Name = "ElokuvaDOF"
			dof.Enabled = false
			dof.Parent = Lighting
		end
		S.fov = as.fov or 70
		S.base = S.viimeHyva or C.cam.CFrame
		local eka
		for _, ev in ipairs(C.ratkaiseAjat((kohtaus and kohtaus.tapahtumat) or {}, as.merkit or {})) do
			if ev.kamera then eka = ev break end
		end
		if eka then
			pcall(function()
				if type(eka.kamera) == "string" then
					local k = C.kansio("Kamerat"):FindFirstChild(eka.kamera)
					if k then S.base = k.CFrame end
				elseif type(eka.kamera) == "table" then
					if eka.kamera.pov then S.base = (M.pov(eka.kamera))
					elseif eka.kamera.yli then S.base = M.olanYli(eka.kamera)
					else S.base = (M.laske(eka.kamera)) or S.base end
				end
			end)
		end
		C.cam.CameraType = Enum.CameraType.Scriptable
		local minY = M.lattiaraja(S.base.Position)
		local turvallinen = M.turvallinen(S.base, minY)
		if turvallinen then S.base = turvallinen C.cam.CFrame = turvallinen end
		C.cam.FieldOfView = S.fov
	end)

	C.kun("palauta", function()
		for n in pairs(S.tw) do peruTw(n) end
		S.moodi = nil
		S.zoomi = 1
		S.ajo = CFrame.new()
		S.kallistus = 0
		S.heilunta = { voima = 0, loppu = 0, kesto = 1 }
		S.whip = { yaw = 0, pitch = 0, roll = 0, zoom = 1 }
		S.tarkennus = nil
		S.vertigoFov = nil
		S.laajaKulmaFov = nil
		S.vertigo = nil
		S.liike = nil
		S.elo, S.otosKesto, S.uusiElo = nil, nil, nil
		S.liikkumaton = nil
		S.fokus = nil
		S.kameraosa = nil
		S.turvaKohde = nil
		if blur then blur.Size = 0 end
		palautaPov()
	end)

	C.kun("aloita", function(kohtaus, as)
		S.kasivara = as.kasivara or 0
		S.fov = as.fov or 70
		S.rivit = C.kaikkiRivit and C.kaikkiRivit(kohtaus) or {}
	end)

	C.kun("kamera", render)

	C.parametrit({ "liuku", "tyyli", "etaisyys", "sade", "korkeus", "kierrokset", "siirtyma", "sumeus", "palaa", "tasainen", "kesto" })
	C.parametrit({ "suunta", "kaari", "nopeusramppi", "seurantaViive" })
	C.rekisteroi({ "kamera", "katso", "seuraa", "kiertaa", "fov", "zoomi", "ajo", "kasivara", "kallistus", "heilunta", "pyyhkaisy", "tarkennus", "vertigo", "rata", "liike",
		"seuranta", "kaariajo", "pushIn", "pullOut", "whipPan", "dollyZoom", "drift" }, kameraTapahtuma)

	C.tarkistaja(function(ev, v)
		for _, a in ipairs({ "pushIn", "pullOut", "kaariajo", "dollyZoom", "seurantaViive" }) do
			local x = ev[a]
			if x ~= nil and (type(x) ~= "number" or x ~= x or math.abs(x) == math.huge or (a ~= "kaariajo" and x <= 0)) then v(a .. ": äärellinen positiivinen luku (kaariajo saa olla negatiivinen)") return end
		end
		if ev.pushIn and ev.pushIn >= 1 then v("pushIn: osuus on alle 1") end
		if ev.drift ~= nil and ev.drift ~= false and (type(ev.drift) ~= "number" or ev.drift ~= ev.drift or ev.drift < 0 or ev.drift > 1) then v("drift: false tai luku 0…1") end
		if ev.suunta ~= nil and not ({ In=true, Out=true, InOut=true })[ev.suunta] then v("suunta: In, Out tai InOut") end
		if ev.nopeusramppi ~= nil then
			local r = ev.nopeusramppi
			if type(r) ~= "table" then v("nopeusramppi: {alku=0.2,loppu=2}") return end
			for _, k in ipairs({"alku","loppu"}) do
				local x = r[k] or 1
				if type(x) ~= "number" or x ~= x or x <= 0 or x == math.huge then v("nopeusramppi: nopeuksien on oltava positiivisia äärellisiä lukuja") return end
			end
		end
		if ev.whipPan ~= nil then
			if type(ev.whipPan) ~= "table" then v("whipPan: {alku=\"Kettu\",loppu=\"Isa\"}") return end
			for _, k in ipairs({"alku","loppu"}) do if not C.kohdePiste(ev.whipPan[k]) then v("whipPan: kohde puuttuu " .. k) end end
		end
		ev = M.kameraAvaimet(ev)
		local k = ev.kamera
		if type(k) == "string" then
			if not (C.kansio("Kamerat") and C.kansio("Kamerat"):FindFirstChild(k)) then v("kameraa '" .. k .. "' ei löydy kansiosta Kamerat") end
		elseif type(k) == "table" then
			for _, a in ipairs({ "kohde", "yli", "pov" }) do
				if type(k[a]) == "table" and a == "kohde" then
					if #k[a] == 0 then v("kamera.kohde-lista on tyhjä") end
					for _, n in ipairs(k[a]) do
						if not C.hahmo(n) then v("kamera.kohde: hahmoa '" .. tostring(n) .. "' ei löydy") end
					end
				elseif k[a] and not C.etsiMika(k[a]) then
					v("kamera." .. a .. ": '" .. tostring(k[a]) .. "' ei löydy")
				end
			end
			if not (k.kohde or k.yli or k.pov or k.tila) then v("kamera-taulukosta puuttuu kohde/yli/pov/tila") end
			if k.tila ~= nil and not tilaRyhma(k.tila) then v("kamera.tila: tilaa '" .. tostring(k.tila) .. "' ei löydy (huoneen tai alueen nimi)") end
			if k.nurkka ~= nil and not NURKAT[k.nurkka] then v("tuntematon nurkka '" .. tostring(k.nurkka) .. "' (etu_oikea, etu_vasen, taka_oikea, taka_vasen)") end
			if k.rajaus and not RAJAUS[k.rajaus] then v("tuntematon rajaus '" .. tostring(k.rajaus) .. "'") end
			if k.kulma and not KULMAT[k.kulma] then v("tuntematon kulma '" .. tostring(k.kulma) .. "'") end
			for a in pairs(k) do
				if not ({ kohde = 1, rajaus = 1, kulma = 1, suunta = 1, korkeus = 1, etaisyys = 1, sommittelu = 1, seuraa = 1, pehmeys = 1, yli = 1, pov = 1, puoli = 1, vali = 1, lapi = 1, tarkka = 1, yla = 1, tila = 1, nurkka = 1, kehys = 1, marginaali = 1 })[a] then
					v("tuntematon kamera-avain '" .. tostring(a) .. "'")
				end
			end
			if k.kehys ~= nil and type(k.kehys) ~= "boolean" and type(k.kehys) ~= "table" then v("kamera.kehys: true tai kohteiden lista") end
			if type(k.kehys) == "table" then
				if #k.kehys == 0 then v("kamera.kehys-lista on tyhjä") end
				for _, n in ipairs(k.kehys) do if not C.etsiMika(n) then v("kamera.kehys: kohdetta ei löydy: " .. tostring(n)) end end
			end
			if k.marginaali ~= nil and (type(k.marginaali) ~= "number" or k.marginaali < 0 or k.marginaali > 0.45) then v("kamera.marginaali: luku 0…0.45") end
		elseif k ~= nil then
			v("kamera pitää olla nimi tai taulukko")
		end
		for _, a in ipairs({ "seuraa", "kiertaa" }) do
			if type(ev[a]) == "string" and not C.hahmo(ev[a]) then v(a .. ": hahmoa '" .. ev[a] .. "' ei löydy") end
		end
		if type(ev.katso) == "string" and ev.katso ~= "kamera" and not C.etsiMika(ev.katso) then v("katso: '" .. ev.katso .. "' ei löydy") end
		if ev.liike ~= nil and ev.liike ~= false and not LIIKKEET[ev.liike] then
			v("tuntematon kameraliike '" .. tostring(ev.liike) .. "' (kaari, kaari_vasen, nosto, lasku, tyonto, veto, sivuliuku, sivuliuku_vasen)")
		end
		if ev.rata ~= nil then
			if type(ev.rata) ~= "table" or #ev.rata < 2 then
				v("rata = { \"K1\", \"K2\", ... } (vähintään 2 kameraa)")
			else
				local kf = C.kansio("Kamerat")
				for _, x in ipairs(ev.rata) do
					if type(x) == "string" and x ~= "kamera" and not ((kf and kf:FindFirstChild(x)) or C.etsiOsa(x)) then v("rata: kameraa '" .. x .. "' ei löydy") end
				end
			end
		end
		if ev.vertigo ~= nil then
			if not tonumber(ev.vertigo) then v("vertigo pitää olla luku (esim. 1.8 = taakse, 0.6 = eteen)") end
			if type(ev.kohde) == "string" and not C.etsiMika(ev.kohde) then v("vertigo: kohdetta '" .. ev.kohde .. "' ei löydy") end
		end
		if ev.siirtyma then
			local s = tostring(ev.siirtyma)
			if not (s == "valahdys" or s == "musta" or s:sub(1, 9) == "pyyhkaisy" or s:sub(1, 5) == "zoomi" or s:sub(1, 7) == "pyorays") then
				v("tuntematon siirtyma '" .. s .. "'")
			end
		end
	end)
end

return M
