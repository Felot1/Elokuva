-- Elokuva.Keho – hahmojen liike ja keho: kävely/juoksu (reitit, joukon hajonta), kääntyminen, siirto,
-- animaatiot, näkyvyys (myös häivyttäen), hyppy, koko, ragdoll-fysiikka, esineet käteen ja heittäminen,
-- hehku, muuttuminen toiseksi hahmoksi, kasvokuva, joukot (kloonit).
-- asetukset.laatu = 2: hypyn ennakointi ja alastulo, idlet eri tahdissa (pehmeä kävely on aina päällä, ks. pehmeakavely).
local M = {}
local C
local Tormaykset = require(script.Parent.Tormaykset)
local Tarkistustila = require(script.Parent.Tarkistustila)

local alkuCF = {}
local ragdollit = {}
local pitelyt = {}
local kloonit = {}
local hehkut = {}
local joukot = {}
local skaalat = {}
local kasvoAlku = {}
local jaatyneet = nil

local function tilapaiskansio()
	local f = workspace:FindFirstChild("ElokuvaTilapaiset")
	if not f then
		f = Instance.new("Folder")
		f.Name = "ElokuvaTilapaiset"
		f.Parent = workspace
	end
	return f
end

local function haeKohde(k)
	if typeof(k) == "Vector3" then return k end
	if typeof(k) == "CFrame" then return k.Position end
	if k == "kamera" then return C.cam.CFrame.Position end
	return C.paikka(C.etsi(k) or C.etsiOsa(k))
end

---------------------------------------------------------------- näkyvyys
local function nakyvyys(m, arvo, kesto)
	local osat = {}
	for _, d in ipairs(m:GetDescendants()) do
		if (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal") then table.insert(osat, d) end
	end
	if kesto and kesto > 0 then
		local alku = osat[1] and osat[1].LocalTransparencyModifier or 0
		C.tween(function(v)
			for _, d in ipairs(osat) do d.LocalTransparencyModifier = v end
		end, alku, arvo, kesto, "Sine")
	else
		for _, d in ipairs(osat) do d.LocalTransparencyModifier = arvo end
	end
end
M.nakyvyys = nakyvyys

---------------------------------------------------------------- liike
local function pysayta(m)
	local d = C.data(m)
	C.peru(d.asentoTw)
	d.asentoTw = nil
	if d.liike and d.liike.kasiPoosi and C.Ilmaisu and C.Ilmaisu.poosiNimi(m) == d.liike.kasiPoosi then C.Ilmaisu.vapauta(m,0.25) end
	d.liike = nil
	d.liikeNopeus = 0
	d.vierella = nil
	d.vaellus = nil
	if d.kavelyAnim then d.kavelyAnim:Stop(0.15) d.kavelyAnim = nil end
end
M.pysayta = pysayta

-- Vain istumapohja poistuu: tavalliset ylävartalon kävelypoosit säilyvät.
local function poisPohjasta(m)
	if C.Ilmaisu and C.Ilmaisu.vapautaJahmetys then C.Ilmaisu.vapautaJahmetys(m) end
	if C.Ilmaisu then C.Ilmaisu.poistaPohja(m, 0.2, true) end
	local d = C.data(m)
	local r = C.juuri(m)
	if d.istuin and r then
		r.CFrame = r.CFrame.Rotation + Vector3.new(r.Position.X, d.istuin.y, r.Position.Z)
	end
	d.istuin = nil
	d.valvontaIstuin = nil
end

local function reitti(m, kohteet, ev, i, n, alku)
	local r = C.juuri(m)
	alku = alku or r.Position
	if type(kohteet) ~= "table" then kohteet = { kohteet } end
	local y = alku.Y
	local lista, prev, matka = {}, alku, 0
	for j, k in ipairs(kohteet) do
		local p = haeKohde(k)
		if not p then error("reitti: '" .. tostring(k) .. "' ei löydy") end
		p = Vector3.new(p.X, y, p.Z)
		if j == #kohteet then
			if type(k) == "string" and C.hahmo(k) then
				local dd = p - prev
				local raja = ev.lahelle or 3
				if dd.Magnitude > raja then p = p - dd.Unit * raja else p = prev end
			end
			if n and n > 1 then
				local rnd = Random.new(i * 7919 + #m.Name)
				local a = rnd:NextNumber(0, math.pi * 2)
				local rr = (ev.hajonta or 2.5) * math.sqrt(rnd:NextNumber())
				p += Vector3.new(math.cos(a) * rr, 0, math.sin(a) * rr)
			end
		end
		matka += (p - prev).Magnitude
		table.insert(lista, p)
		prev = p
	end
	return lista, matka, y
end

---------------------------------------------------------------- esteet: kiertoreitti ja valvonta
local PathfindingService = game:GetService("PathfindingService")

local function ohitettavat()
	local lista = {}
	for _, n in ipairs({ "Hahmot", "Kamerat", "Pisteet", "ElokuvaTilapaiset", "PoosiEsikatselu" }) do
		local f = workspace:FindFirstChild(n)
		if f then table.insert(lista, f) end
	end
	local ch = C.player and C.player.Character
	if ch then table.insert(lista, ch) end
	return lista
end

local function esteParams()
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = ohitettavat()
	pcall(function() p.RespectCanCollide = true end)
	return p
end

-- este suoralla välillä a -> b polven ja rinnan korkeudella (jalat = jalkojen taso); palauttaa osan
local function este(a, b, jalat, params, puoliLeveys)
	local suunta = Vector3.new(b.X-a.X,0,b.Z-a.Z)
	local sivu = suunta.Magnitude > 0.1 and suunta.Unit:Cross(Vector3.yAxis) or Vector3.zero
	local offsetit = { 0 }
	if puoliLeveys and puoliLeveys > 0 then
		-- Enintään 0.2 nastan väli: kolmen säteen väliin jäi kokonaisia pylväitä.
		local valit = math.ceil(2 * puoliLeveys / 0.2)
		for i = 0, valit do table.insert(offsetit, -puoliLeveys + 2 * puoliLeveys * i / valit) end
	end
	for _, h in ipairs({ 1.2, 3.2 }) do
		for _, offset in ipairs(offsetit) do
			local p0 = Vector3.new(a.X, jalat + h, a.Z)
			local d = Vector3.new(b.X, jalat + h, b.Z) - p0
			if d.Magnitude > 0.1 then
				local r = workspace:Raycast(p0+sivu*offset, d, params)
				if r and r.Instance.Transparency < 0.95 then return r.Instance end
			end
		end
	end
	return nil
end
M.este = este

-- Ennakkoarvio seuraa myös aiempia siirtoja. Ei muuta reittiä tai lavastetta.
function M.tarkistaReitit(lista, varoita)
	local sijainnit, params = {}, esteParams()
	Tarkistustila.aja(C, lista, function(x, tila)
		local ev=x.ev
		local kohde=ev.siirra or ev.kavele or ev.juokse or (ev.hyppaa and ev.kohde)
		if x.ohita or not kohde or not ev.hahmo then return end
		local hahmot=C.hahmot(ev.hahmo)
		for i,m in ipairs(hahmot) do
			local r=C.juuri(m)
			if not r then continue end
			local _,jalat=C.hahmonMitat(m)
			local prev=sijainnit[m] or r.Position
			local torso=m:FindFirstChild("UpperTorso")
			local kasi=m:FindFirstChild("RightUpperArm")
			local leveys=(torso and torso.Size.X/2 or 1)+(kasi and kasi.Size.X or 0.5)
			if ev.siirra or ev.hyppaa then
				local p=haeKohde(kohde)
				if p then
					local lattia=C.lattia(ev.hyppaa and p or p+Vector3.new(0,2,0),ohitettavat())
					local hum = ev.hyppaa and m:FindFirstChildOfClass("Humanoid")
					local korkeus = ev.hyppaa and hum and (hum.HipHeight + r.Size.Y/2) or r.Position.Y-jalat
					sijainnit[m]=Vector3.new(p.X,lattia and lattia+korkeus or prev.Y,p.Z)
				end
				continue
			end
			if tila.muuttunut then
				-- PFS ei näe numeerista lavastetilaa. Säilytä vain seuraavan reitin lähtöpiste.
				local pisteet = reitti(m,kohde,ev,i,#hahmot,prev)
				sijainnit[m] = pisteet[#pisteet] or prev
				continue
			end
			local y=C.lattia(prev+Vector3.new(0,2,0),ohitettavat()) or jalat
			local kaytaHakua=ev.esteet == true or (C.asetukset.reitinhaku ~= false and ev.reitinhaku ~= false)
			local ilmoitetut={}
			local function havainto(osa,a,b,eiPolkua,taso)
				if ilmoitetut[osa] then return end
				ilmoitetut[osa]=true
				local d=Vector3.new(b.X-a.X,0,b.Z-a.Z)
				local sivu=d.Magnitude>0.1 and d.Unit:Cross(Vector3.yAxis) or Vector3.xAxis
				local ehdotus
				for _,merkki in ipairs({1,-1}) do
					local e=Vector3.new(osa.Position.X,y,osa.Position.Z)+sivu*merkki*(osa.Size.Magnitude/2+leveys+0.5)
					local lattia=C.lattia(e+Vector3.new(0,4,0),ohitettavat())
					if lattia and not este(a,e,y,params,leveys) and not este(e,b,lattia,params,leveys) then ehdotus=e break end
				end
				local ohje=ehdotus and ("; kokeile välipistettä Vector3.new(%.2f, %.2f, %.2f)"):format(ehdotus.X,ehdotus.Y,ehdotus.Z)
					or "; lisää useampi välipiste"
				local syy=eiPolkua and "reitinhaku ei löytänyt polkua osan ohi: "
					or (kaytaHakua and "reitinhaun polku" or "suora reitti").." leikkaa hahmon leveydellä osan "
				varoita(("t=%.2f %s: %s%s%s"):format(ev.t or 0,m.Name,(taso or "VARTALO")..": "..syy,osa:GetFullName(),ohje))
			end
			local polku, matka=M.suunnitteleReitti(m,kohde,ev,i,#hahmot,{alku=prev,jalat=y,
				virhe=function(osa,a,b,eiPolkua) havainto(osa,a,b,eiPolkua~=false) end})
			if ev.kavele and ((ev.kesto and matka/math.max(ev.kesto,0.001)) or ev.nopeus or 8) > 10 then
				varoita(("t=%.2f %s: kävely vaatii yli 10 nastaa/s; pidennä kestoa tai käytä juokse"):format(ev.t,m.Name))
			end
			for _,p in ipairs(polku) do
				local runko=este(prev,p,y,params,torso and torso.Size.X/2 or 1)
				local osa=runko or este(prev,p,y,params,leveys)
				if osa then havainto(osa,prev,p,false,runko and "VARTALO" or "KÄSI") end
				prev=p
			end
			sijainnit[m]=prev
		end
	end, varoita)
end

-- korvaa esteen läpi kulkevat välit kiertoreitillä (PathfindingService); varoittaa, jos kiertoa ei löydy
function M.reittiLeveys(m)
	local torso=m:FindFirstChild("UpperTorso")
	local kasi=m:FindFirstChild("RightUpperArm")
	return (torso and torso.Size.X/2 or 1)+(kasi and kasi.Size.X or 0.5)
end

local function kierra(m, lista, y, opt)
	opt=opt or {}
	local _, jalat = C.hahmonMitat(m)
	jalat=opt.jalat or jalat
	local params = esteParams()
	local uusi, prev, muutettu = {}, opt.alku or C.juuri(m).Position, false
	local leveys=M.reittiLeveys(m)
	for _, p in ipairs(lista) do
		local osa = este(prev, p, jalat, params,leveys)
		if osa then
			local ok, polku = pcall(function()
				local path = PathfindingService:CreatePath({ AgentRadius = math.ceil(leveys+0.25), AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 3 })
				path:ComputeAsync(Vector3.new(prev.X, jalat + 1, prev.Z), Vector3.new(p.X, jalat + 1, p.Z))
				return path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
			end)
			if ok and polku and #polku > 1 then
				local ensimmainen=#uusi+1
				for j = 2, #polku do
					local w = polku[j].Position
					table.insert(uusi, Vector3.new(w.X, y, w.Z))
				end
				-- PFS:n päätepistettä ei korvata: säilytä viimeinen kiertokulma.
				if (uusi[#uusi]-p).Magnitude>0.01 then table.insert(uusi,p) end
				local ed=prev
				for j=ensimmainen,#uusi do
					local q=uusi[j]
					local osuma=este(ed,q,jalat,params,leveys)
					if osuma then
						if opt.virhe then opt.virhe(osuma,ed,q,false)
						else warn("Elokuva: reitinhaun polku leikkaa hahmon leveydellä "..osuma:GetFullName().."; lisää välipiste") end
					end
					ed=q
				end
				muutettu = true
			else
				if opt.virhe then opt.virhe(osa,prev,p)
				else warn(("Elokuva-tarkistus t=%.1f: %s kävelee osan %s läpi eikä kiertoreittiä löytynyt – lisää välipiste"):format(C.aika(), m.Name, osa:GetFullName())) end
				table.insert(uusi, p)
			end
		else
			table.insert(uusi, p)
		end
		prev = p
	end
	if not muutettu then return lista end
	return uusi
end

-- Sama kohteen sovitus, agentti ja välipisteet Edit-tarkistuksessa ja ajossa.
function M.suunnitteleReitti(m,kohteet,ev,i,n,opt)
	opt=opt or {}
	local alku=opt.alku or C.juuri(m).Position
	local lista,matka,y=reitti(m,kohteet,ev,i,n,alku)
	if matka<0.05 then return lista,matka,y end
	if ev.esteet == true or (C.asetukset.reitinhaku ~= false and ev.reitinhaku ~= false) then lista=kierra(m,lista,y,opt) end
	-- Liikkeen mahdollinen kaarisovitus kuuluu myös tarkistettavaan lopulliseen polkuun.
	if M.reitinKaaret then lista=M.reitinKaaret(m,lista,ev,alku,opt.jalat) end
	matka=0
	local prev=alku
	for _,p in ipairs(lista) do matka+=(p-prev).Magnitude prev=p end
	return lista,matka,y
end

-- valmis = kutsutaan perillä (ei, jos liike keskeytyy)
function M.matkaOsuus(s)
	s=math.clamp(s,0,1)
	return s*s*(3-2*s)
end

function M.pehmennaReitti(alku,lista,sade,hyvaksy)
	local out,prev={},alku
	for i,p in ipairs(lista) do
		local seuraava=lista[i+1]
		local a,b=prev-p,seuraava and seuraava-p
		if not b or a.Magnitude<0.1 or b.Magnitude<0.1 or a.Unit:Dot(b.Unit)>0.8 then
			table.insert(out,p)
		else
			local r=math.min(sade,a.Magnitude*0.25,b.Magnitude*0.25)
			local sisaan,ulos=p+a.Unit*r,p+b.Unit*r
			local kaari={sisaan}
			for j=1,6 do
				local t=j/6
				table.insert(kaari,sisaan*(1-t)^2+p*(2*t*(1-t))+ulos*t*t)
			end
			local ok,last=true,out[#out] or alku
			for _,q in ipairs(kaari) do if hyvaksy and not hyvaksy(last,q) then ok=false break end last=q end
			if ok and hyvaksy and not hyvaksy(last,seuraava) then ok=false end
			if ok then for _,q in ipairs(kaari) do table.insert(out,q) end else table.insert(out,p) end
		end
		prev=p
	end
	return out
end

function M.reitinKaaret(m,lista,ev,alku,jalat)
	if ev.kaaret == false or C.asetukset.kaaret == false or #lista<=1 then return lista end
	if jalat==nil then local _,f=C.hahmonMitat(m) jalat=f end
	local leveys=M.reittiLeveys(m)
	local params=esteParams()
	return M.pehmennaReitti(alku,lista,tonumber(ev.kaaret) or 1.2,function(a,b)
		return not este(a,b,jalat,params,leveys)
	end)
end

local function liiku(m, kohteet, perusnopeus, ev, animNimi, i, n, valmis)
	local r = C.juuri(m)
	if not r then error(m.Name .. ": HumanoidRootPart puuttuu") end
	local oma = C.ajoId
	local lista, matka, y = M.suunnitteleReitti(m, kohteet, ev, i, n)
	if oma ~= C.ajoId then return end
	if matka < 0.05 then
		if valmis then task.spawn(valmis) end
		return
	end
	local kt = ev.kavelytyyli and C.K.KAVELYTYYLIT[ev.kavelytyyli]
	if ev.kavelytyyli and not kt then error("tuntematon kävelytyyli: " .. tostring(ev.kavelytyyli)) end
	local nop = ev.kesto and (matka / math.max(ev.kesto,0.001)) or (ev.nopeus or perusnopeus * (kt and kt[2] or 1))
	local d = C.data(m)
	pysayta(m)
	local h=C.hahmonMitat(m)
	local jako = ev.askelNopeus or C.asetukset.askelNopeus or ((animNimi == "juoksu" and 16 or 10)*math.clamp(h/5.5,0.4,3))
	local animKerroin = nop / jako
	local t = C.soita(m, ev.animaatio or animNimi, true, animKerroin, Enum.AnimationPriority.Movement)
	d.kavelyAnim = t
	if kt and C.Ilmaisu then C.Ilmaisu.poosi(m, kt[1], 0.3, "Sine") end
	local kasiPoosi = ev.kadet == "rauhallinen" and "kadet_rauhalliset" or nil
	if kasiPoosi and C.Ilmaisu then C.Ilmaisu.poosi(m,kasiPoosi,0.2,"Sine") end
	d.liike = { pisteet = lista, i = 1, nop = nop, y = y, anim = t, maasto = ev.maasto, alku = C.aika(), tyyliPoosi = kt and kt[1],
		kasiPoosi=kasiPoosi,
		jako=jako,matka=matka,kesto=ev.kesto,kuljettu=0,animNop=animKerroin,
		pehmea = C.asetukset.pehmeakavely ~= false and ev.pehmea ~= false, valmis = valmis }
end

local function paivitaLiikkeet(dts)
	for m, d in pairs(C.hahmoData) do
		local r = (d.liike or d.hyppy) and m.Parent and C.juuri(m)
		if r then
			local pos = r.Position
			local rot = r.CFrame.Rotation
			local L = d.liike
			local y = L and L.y or pos.Y
			if L then
				-- pehmeä lähtö ja pysähdys (ease in/out): nopeus kiihtyy 0.25 s ja hidastuu viimeisellä 1.2 nastalla
				local kerroin = 1
				if L.pehmea then
					kerroin = math.min(1, 0.3 + (C.aika() - L.alku) / 0.25)
					if L.i == #L.pisteet then
						local k = L.pisteet[L.i]
						local jaljelle = Vector2.new(k.X - pos.X, k.Z - pos.Z).Magnitude
						kerroin = math.min(kerroin, 0.35 + jaljelle / 1.2)
					end
					kerroin = math.min(1, kerroin)
				end
				local jaljella = L.nop * dts * kerroin
				local aikaTaynna=false
				if L.kesto then
					local osuus=math.clamp((C.aika()-L.alku)/math.max(L.kesto,0.001),0,1)
					aikaTaynna=osuus>=1
					jaljella=math.max(0,L.matka*(L.pehmea and M.matkaOsuus(osuus) or osuus)-L.kuljettu)
				end
				local budjetti=jaljella
				while jaljella > 0 and L.i <= #L.pisteet do
					local kohde = L.pisteet[L.i]
					local v = Vector3.new(kohde.X - pos.X, 0, kohde.Z - pos.Z)
					local dist = v.Magnitude
					if dist > 0.001 then L.suunta = v.Unit end
					if dist <= jaljella then
						pos = Vector3.new(kohde.X, pos.Y, kohde.Z)
						jaljella -= dist
						L.i += 1
					else
						pos += v.Unit * jaljella
						jaljella = 0
					end
				end
				local kulku=budjetti-jaljella
				L.kuljettu+=kulku
				-- Pyöristysjäännös ei saa jättää määräaikaista liikettä ja sen elettä päälle.
				if aikaTaynna then
					local loppu=L.pisteet[#L.pisteet]
					pos=Vector3.new(loppu.X,pos.Y,loppu.Z)
					L.i=#L.pisteet+1
				end
				if L.anim and dts>0 then C.animNopeus(m,L.anim,kulku/dts/L.jako) end
				d.liikeNopeus=dts>0 and kulku/dts or 0
				if L.suunta and dts > 0 then
					rot = rot:Lerp(CFrame.lookAt(Vector3.zero, L.suunta), math.min(1, dts * 14))
				end
				if L.maasto then
					local f = C.lattia(pos, { m })
					local hum = m:FindFirstChildOfClass("Humanoid")
					if f and hum then
						y = f + hum.HipHeight + r.Size.Y / 2
						L.y = y
					end
				end
				if L.i > #L.pisteet then
					d.liikeNopeus=0
					d.liike = nil
					if L.tyyliPoosi and C.Ilmaisu and C.Ilmaisu.poosiNimi(m) == L.tyyliPoosi then C.Ilmaisu.vapauta(m, 0.35) end
					if L.kasiPoosi and C.Ilmaisu and C.Ilmaisu.poosiNimi(m) == L.kasiPoosi then C.Ilmaisu.vapauta(m,0.25) end
					if L.anim then L.anim:Stop(0.25) end
					if d.kavelyAnim == L.anim then d.kavelyAnim = nil end
					if L.valmis then task.spawn(L.valmis) end
				end
			end
			local off = 0
			local H = d.hyppy
			if H then
				local s = math.clamp((C.aika() - H.alku) / H.kesto, 0, 1)
				off = 4 * H.korkeus * s * (1 - s)
				if H.kohde then
					local xz = H.alkuPos:Lerp(H.kohde, s)
					pos = Vector3.new(xz.X, pos.Y, xz.Z)
				end
				if not L then y = H.y0 + ((H.kohdeY or H.y0) - H.y0) * s end
				if s >= 1 then
					d.hyppy = nil
					off = 0
					if H.valmis then task.spawn(H.valmis) end
				end
			end
			r.CFrame = rot + Vector3.new(pos.X, y + off, pos.Z)
		end
	end
end

local function hyppaa(m, ev)
	local r = C.juuri(m)
	local d = C.data(m)
	local omaPoosi = ev.asento ~= false and C.Ilmaisu
	-- ennakointi (laatu 2 tai ennakointi = true): kyykistys ennen ponnistusta ja pieni kyykky alastulossa
	local ennakko = (omaPoosi and ev.ennakointi ~= false and (ev.ennakointi or C.laatu() >= 2)) and 0.12 or 0
	local H = { alku = C.aika() + ennakko, kesto = ev.kesto or 0.6, korkeus = tonumber(ev.hyppaa) or 3, alkuPos = r.Position, y0 = r.Position.Y }
	if ev.kohde then
		local k = haeKohde(ev.kohde)
		if not k then error("hyppaa: kohdetta '" .. tostring(ev.kohde) .. "' ei löydy") end
		H.kohde = Vector3.new(k.X, r.Position.Y, k.Z)
		local hum = m:FindFirstChildOfClass("Humanoid")
		local f = C.lattia(k, { m })
		H.kohdeY = f and hum and (f + hum.HipHeight + r.Size.Y / 2) or r.Position.Y
		if (H.kohde - r.Position).Magnitude > 0.1 then
			r.CFrame = CFrame.lookAt(r.Position, H.kohde)
		end
	end
	if omaPoosi then
		if ennakko > 0 then
			C.Ilmaisu.poosi(m, "kyykky_kevyt", ennakko * 0.8, "Quad")
			C.viive(ennakko, function()
				if d.hyppy == H then C.Ilmaisu.poosi(m, "hyppy_ilmassa", math.min(0.15, H.kesto * 0.3)) end
			end)
		else
			C.Ilmaisu.poosi(m, "hyppy_ilmassa", math.min(0.15, H.kesto * 0.3))
		end
	end
	H.valmis = function()
		if omaPoosi and C.asetukset.jatkoliike ~= false then
			-- laskeutumisjousto (follow through): kevyt kyykistys ja palautus
			C.Ilmaisu.poosi(m, "kyykky_kevyt", 0.07, "Quad")
			C.viive(0.16, function()
				if C.Ilmaisu.poosiNimi(m) == "kyykky_kevyt" then C.Ilmaisu.vapauta(m, 0.25) end
			end)
		elseif omaPoosi then
			C.Ilmaisu.vapauta(m, 0.2)
		end
		if ev.poly and C.Efektit then C.Efektit.aja("poly", C.juuri(m).Position, {}) end
	end
	d.hyppy = H
end

local function kaanny(m, kohde, kesto, tyyli)
	if C.Ilmaisu and C.Ilmaisu.vapautaJahmetys then C.Ilmaisu.vapautaJahmetys(m) end
	local r = C.juuri(m)
	local pos = r.Position
	local rot
	if type(kohde) == "number" then
		rot = r.CFrame.Rotation * CFrame.Angles(0, -math.rad(kohde), 0)
	else
		local p = haeKohde(kohde)
		if not p then error("kaanny: '" .. tostring(kohde) .. "' ei löydy") end
		local tas = Vector3.new(p.X, pos.Y, p.Z)
		if (tas - pos).Magnitude < 0.01 then return end
		rot = CFrame.lookAt(pos, tas).Rotation
	end
	local d = C.data(m)
	C.peru(d.kaannosTw)
	-- pää johtaa: kaulaan lisätään jäljellä olevasta kulmasta osa (max 40°), jolloin katse ehtii ensin
	local johto = C.Ilmaisu and C.Ilmaisu.paaJohto and C.asetukset.jatkoliike ~= false
	local tavoiteLook = rot.LookVector
	d.kaannosAlku, d.kaannosLook = C.aika(), tavoiteLook
	d.kaannosKohde = kohde
	d.kaannosTw = C.tween(function(v)
		local rr = C.juuri(m)
		if rr then rr.CFrame = v + rr.Position end
		if johto then
			local l = v.LookVector
			local ero = math.atan2(-(l.X * tavoiteLook.Z - l.Z * tavoiteLook.X), l.X * tavoiteLook.X + l.Z * tavoiteLook.Z)
			C.Ilmaisu.paaJohto(m, math.clamp(ero * 0.55, -math.rad(40), math.rad(40)))
		end
	end, r.CFrame.Rotation, rot, kesto or 0.3, tyyli or "Sine", Enum.EasingDirection.InOut, {
		valmis = function() if johto then C.Ilmaisu.paaJohto(m, 0) end end })
end

local function siirra(m, kohde, ev)
	local seuraava = C.seuraavaKameranvaihto()
	local varoita = not ev.leikkauksessa and not C.ruutuPeitetty() and seuraava and seuraava > C.aika() and seuraava - C.aika() < 0.3
	local nakyi = varoita and C.Kamera.nakyy(m)
	pysayta(m)
	local r = C.juuri(m)
	local o = typeof(kohde) == "Instance" and kohde or (type(kohde) == "string" and (C.etsi(kohde) or C.etsiOsa(kohde))) or nil
	local p = (typeof(kohde) == "Vector3" and kohde) or (typeof(kohde) == "CFrame" and kohde.Position) or C.paikka(o)
	if not p then error("siirra: '" .. tostring(kohde) .. "' ei löydy") end
	local look = (typeof(kohde) == "CFrame" and kohde.LookVector) or (o and o:IsA("BasePart") and o.CFrame.LookVector) or r.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < 0.01 then look = Vector3.new(0, 0, -1) end
	local y = r.Position.Y
	if o and o:IsA("BasePart") then
		local hum = m:FindFirstChildOfClass("Humanoid")
		local uusiY = (o.Position.Y - o.Size.Y / 2) + (hum and hum.HipHeight or 2) + r.Size.Y / 2
		if math.abs(uusiY - y) > 0.75 or ev.taso then y = uusiY end
	end
	local pos = Vector3.new(p.X, y, p.Z)
	r.CFrame = CFrame.lookAt(pos, pos + look.Unit)
	if varoita and (nakyi or C.Kamera.nakyy(m)) then
		warn(("Elokuva: %.2f s / %s teleporttaa kuvassa alle 0,3 s ennen leikkausta; käytä leikkauksessa = true"):format(C.aika(), m.Name))
	end
end

---------------------------------------------------------------- istuminen ja makaaminen
-- istu = "Paikka"|Vector3|true: kävelee istuimen viereen (lähemmältä puolelta), kääntyy istuimen suuntaan ja laskeutuu
-- istumaan liukuen paikalleen (asento = "istuu_rento" pohjaksi, eleet toimivat päällä). true = istuu siihen missä on.
-- makaa = "Sanky"|Vector3|true: sama sängylle; hahmo nousee patjan korkeudelle ja käy selälleen pää tyynyn puolelle
-- (asento = "makaa_selallaan"|"makaa_vatsallaan"|"makaa_kylki"). Pisteen katse osoittaa sängyn jalkopäähän (valmiit huoneet).
-- nouse = true: pohja pois ja askel istuimen/sängyn viereen. Istuimen suunta = pisteen LookVector.
local TAVAT = {
	istu = { avain = "istu", asento = "istuu_rento", sivu = 1.8, kesto = 0.45 },
	makaa = { avain = "makaa", asento = "makaa_selallaan", sivu = 3.4, kesto = 0.6, sanky = true },
}
-- Istuinosan -Z-reuna on etureuna. Mitat lasketaan hahmon omasta rigistä.
local function istuinPaikka(m, osa, asento, look)
	local rigi = C.Ilmaisu.rigi(m)
	local pose = C.Ilmaisu.laske(m, asento)
	local cf = C.Ilmaisu.fk(rigi, pose.T)
	assert(cf.lantio and cf.oLonkka and cf.vLonkka and rigi.a0.oPolvi and rigi.a0.vPolvi, "istu: R15-jalat puuttuvat")
	local polvet = ((cf.oLonkka * rigi.a0.oPolvi).Position + (cf.vLonkka * rigi.a0.vPolvi).Position) / 2
	local rot = CFrame.lookAt(Vector3.zero, look)
	local reuna = osa.CFrame * Vector3.new(0, 0, -osa.Size.Z / 2)
	local paikka = reuna - rot:VectorToWorldSpace(polvet)
	local lantio = rot * cf.lantio
	local koko = rigi.koko.lantio
	local puolikas = (math.abs(lantio.RightVector.Y) * koko.X + math.abs(lantio.UpVector.Y) * koko.Y
		+ math.abs(lantio.LookVector.Y) * koko.Z) / 2
	local alin = lantio.Position.Y - puolikas -- PR #20:n lantiosovitus on oletus.
	if C.asetukset.istuinsovitus == 2 then
		alin = math.huge
		for _, key in ipairs({ "oLonkka", "vLonkka" }) do
			local reisi, mitta = rot * cf[key], rigi.koko[key]
			local puoli = (math.abs(reisi.RightVector.Y) * mitta.X + math.abs(reisi.UpVector.Y) * mitta.Y
				+ math.abs(reisi.LookVector.Y) * mitta.Z) / 2
			alin = math.min(alin, reisi.Position.Y - puoli)
		end
	end
	local param = RaycastParams.new()
	param.FilterType = Enum.RaycastFilterType.Include
	param.FilterDescendantsInstances = { osa }
	local lantioXZ = paikka + lantio.Position
	local korkeus = osa.Size.Magnitude + 1
	local osuma = workspace:Raycast(Vector3.new(lantioXZ.X, osa.Position.Y + korkeus, lantioXZ.Z),
		Vector3.new(0, -2 * korkeus, 0), param)
	assert(osuma and osuma.Normal.Y > 0.2, "istu: lantion alta ei löydy istuinosan yläpintaa; tarkista osan suunta ja koko")
	return Vector3.new(paikka.X, osuma.Position.Y - alin + 0.03, paikka.Z)
end
M.istuinPaikka = istuinPaikka

local function puoliLeveys(m)
	local torso = m:FindFirstChild("UpperTorso")
	local kasi = m:FindFirstChild("RightUpperArm")
	return (torso and torso.Size.X/2 or 1) + (kasi and kasi.Size.X or 0.5)
end

function M.istuimenVierus(osa, lahto, leveys)
	local oikea = osa.CFrame.RightVector * Vector3.new(1,0,1)
	if oikea.Magnitude < 0.01 then oikea = Vector3.new(1,0,0) end
	oikea = oikea.Unit
	local reuna = (math.abs(oikea:Dot(osa.CFrame.RightVector))*osa.Size.X
		+ math.abs(oikea:Dot(osa.CFrame.UpVector))*osa.Size.Y
		+ math.abs(oikea:Dot(osa.CFrame.LookVector))*osa.Size.Z)/2
	local sivu = (lahto-osa.Position):Dot(oikea) >= 0 and 1 or -1
	return Vector3.new(osa.Position.X,lahto.Y,osa.Position.Z) + oikea*sivu*(reuna+leveys+0.3)
end

function M.istuimenEtaisyys(osa, paikka)
	if not osa:IsA("BasePart") or (osa.Transparency >= 0.95 and not (C.asetukset.istuinsovitus == 2 and osa:GetAttribute("ElokuvaIstuin") == true)) then return nil end
	local nimi = osa.Name:lower()
	if not (osa:IsA("Seat") or osa:IsA("VehicleSeat") or nimi:find("istuin",1,true)
		or osa:GetAttribute("ElokuvaIstuin") == true) then return nil end
	local ero = osa.Position - paikka
	local d = Vector3.new(ero.X,0,ero.Z).Magnitude
	return d < 1.5 and math.abs(ero.Y) < 4 and d or nil
end

-- Pelkkä istumapoosi saa lähellä olevan nimetyn istuimen saman FK-sovituksen kuin istu.
function M.sovitaIstuminen(m, ev, asento, kesto)
	if ev.automaattiIstuin == false or ev.pohja == false or C.asetukset.automaattiIstuin == false then return end
	local r = C.juuri(m)
	if not r then return end
	local osa, paras = nil, math.huge
	local pisteet, kamerat = C.kansio("Pisteet"), C.kansio("Kamerat")
	for _, o in ipairs(workspace:GetDescendants()) do
		if (pisteet and o:IsDescendantOf(pisteet)) or (kamerat and o:IsDescendantOf(kamerat)) then continue end
		local d = M.istuimenEtaisyys(o,r.Position)
		if d and d < paras and not o:IsDescendantOf(m) then osa,paras=o,d end
	end
	if not osa then return end
	local look = osa.CFrame.LookVector * Vector3.new(1,0,1)
	if look.Magnitude < 0.01 then return end
	local ok, paikka = pcall(istuinPaikka,m,osa,asento,look.Unit)
	if not ok then warn("Elokuva VAROITUS: automaattinen istuinsovitus: " .. tostring(paikka)) return end
	pysayta(m)
	local d, alku = C.data(m), r.CFrame
	local aiempi=d.istuin
	d.istuin = {vierus=aiempi and aiempi.vierus or M.istuimenVierus(osa,r.Position,puoliLeveys(m)),
		y=aiempi and aiempi.y or r.Position.Y,osa=osa}
	local loppu = CFrame.lookAt(paikka,paikka+look.Unit)
	d.asentoTw = C.tween(function(e) if r.Parent then r.CFrame=alku:Lerp(loppu,e) end end,
		0,1,kesto or 0.2,"Sine",Enum.EasingDirection.InOut)
	return osa
end

local function asetu(m, ev, i, n, T)
	pysayta(m)
	local r = C.juuri(m)
	local d = C.data(m)
	local arvo = ev[T.avain]
	local asento = ev.asento or T.asento
	local oma = C.ajoId
	if arvo == true then
		d.istuin = { vierus = r.Position, y = r.Position.Y }
		if C.Ilmaisu then C.Ilmaisu.asetaPohja(m, asento, ev.kesto or 0.4) end
		return
	end
	local o = C.etsi(arvo) or C.etsiOsa(arvo)
	local p = (typeof(arvo) == "Vector3" and arvo) or C.paikka(o)
	if not p then error(T.avain .. ": '" .. tostring(arvo) .. "' ei löydy") end
	local look = (o and o:IsA("BasePart")) and o.CFrame.LookVector or r.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < 0.01 then look = Vector3.new(0, 0, -1) end
	look = look.Unit
	local oikea = look:Cross(Vector3.yAxis)
	local y = r.Position.Y
	local paikka = Vector3.new(p.X, y, p.Z)
	local katse = look
	local nousu = 0
	local pisteet = C.kansio("Pisteet")
	local istuinosa = T.avain == "istu" and o and o:IsA("BasePart") and not (pisteet and o:IsDescendantOf(pisteet))
	if istuinosa then paikka = istuinPaikka(m, o, asento, look) end
	if T.sanky then
		-- tyyny = pisteen katsetta vastapäätä; lantio hieman tyynyn puolelle, kasvot asennon mukaan
		local tyyny = -look
		paikka += tyyny * 0.5
		if asento == "makaa_vatsallaan" then
			katse = tyyny
		elseif asento == "makaa_kylki" then
			katse = tyyny:Cross(Vector3.yAxis)
		end
		local _, jalat = C.hahmonMitat(m)
		local pinta = C.lattia(Vector3.new(paikka.X, jalat + 4, paikka.Z), { m })
		if pinta then nousu = math.clamp(pinta - jalat, 0, 4) end
	end
	local sivu = ((r.Position - paikka):Dot(oikea) >= 0) and 1 or -1
	local vierus = Vector3.new(p.X, y, p.Z) + oikea * (sivu * T.sivu)
	if istuinosa then vierus = M.istuimenVierus(o,r.Position,puoliLeveys(m)) end
	local istuin = { vierus = vierus, y = y, osa = istuinosa and o or nil }
	d.istuin = istuin
	local function laskeudu()
		if oma ~= C.ajoId or d.istuin ~= istuin then return end
		local rr = C.juuri(m)
		if not rr then return end
		local alkuPos, alkuRot = rr.Position, rr.CFrame.Rotation
		local loppuRot = CFrame.lookAt(Vector3.zero, katse)
		local loppuPos = Vector3.new(paikka.X, istuinosa and paikka.Y or (alkuPos.Y + nousu), paikka.Z)
		local kesto = ev.kesto or T.kesto
		d.asentoTw = C.tween(function(e)
			local x = C.juuri(m)
			if x then x.CFrame = alkuRot:Lerp(loppuRot, math.min(1, e * 1.5)) + alkuPos:Lerp(loppuPos, e) end
		end, 0, 1, kesto, "Sine", Enum.EasingDirection.InOut)
		if C.Ilmaisu then C.Ilmaisu.asetaPohja(m, asento, kesto) end
	end
	local rv = Vector3.new(r.Position.X - paikka.X, 0, r.Position.Z - paikka.Z)
	if rv.Magnitude > T.sivu + 0.6 then
		-- kesto = istuutumisen kesto, ei kävelyn (kävelyn tahti: nopeus / kavelytyyli)
		local ek = table.clone(ev)
		ek.kesto = nil
		liiku(m, { vierus }, 8, ek, "kavely", i, n, laskeudu)
	else
		laskeudu()
	end
end
local function istu(m, ev, i, n) asetu(m, ev, i, n, TAVAT.istu) end
local function makaa(m, ev, i, n) asetu(m, ev, i, n, TAVAT.makaa) end

local function nouse(m, ev)
	local d = C.data(m)
	pysayta(m)
	local r = C.juuri(m)
	if C.Ilmaisu then C.Ilmaisu.poistaPohja(m, ev.kesto or 0.35) end
	local v = d.istuin and d.istuin.vierus
	local y0 = d.istuin and d.istuin.y
	if v and d.istuin.osa and d.istuin.osa.Parent then
		v = M.istuimenVierus(d.istuin.osa,v,puoliLeveys(m))
	end
	d.istuin = nil
	if r and v and ((Vector3.new(v.X - r.Position.X, 0, v.Z - r.Position.Z)).Magnitude > 0.2 or (y0 and math.abs(y0 - r.Position.Y) > 0.05)) then
		local alku = r.Position
		local loppu = Vector3.new(v.X, y0 or alku.Y, v.Z)
		d.asentoTw = C.tween(function(e)
			local x = C.juuri(m)
			if x then x.CFrame = x.CFrame.Rotation + alku:Lerp(loppu, e) end
		end, 0, 1, (ev.kesto or 0.35) + 0.1, "Sine", Enum.EasingDirection.InOut)
	end
end

---------------------------------------------------------------- vierellä kävely (walk and talk) ja vaeltavat taustahahmot
-- vierella = "Max": hahmo pysyy johtajan vierellä (puoli = "oikea"|"vasen"|"takana"|"takana_oikea"|"takana_vasen",
-- vali = 2.5) ja kävelee kun johtaja kävelee. Ryhmä jakautuu itsestään. Uusi liikerivi tai vierella = false lopettaa.
local PUOLET = { oikea = { 1, 0 }, vasen = { -1, 0 }, takana = { 0, -1 }, takana_oikea = { 0.8, -1 }, takana_vasen = { -0.8, -1 } }
M.PUOLET = PUOLET
local PUOLIJARJESTYS = { "oikea", "vasen", "takana_oikea", "takana_vasen", "takana" }
local function vierella(m, ev, i, n)
	pysayta(m)
	if ev.vierella == false then return end
	local j = C.hahmo(ev.vierella)
	if not (j and C.juuri(j)) then error("vierella: hahmoa '" .. tostring(ev.vierella) .. "' ei löydy") end
	local puoli = ev.puoli or (n and n > 1 and PUOLIJARJESTYS[((i - 1) % #PUOLIJARJESTYS) + 1]) or "oikea"
	local jr = C.juuri(j)
	local lv = Vector3.new(jr.CFrame.LookVector.X, 0, jr.CFrame.LookVector.Z)
	C.data(m).vierella = { johtaja = j, puoli = PUOLET[puoli] or PUOLET.oikea, vali = ev.vali or 2.5, y = C.juuri(m).Position.Y,
		edPos = jr.Position, jv = Vector3.zero, suunta = lv.Magnitude > 0.01 and lv.Unit or Vector3.new(0, 0, -1), paikallaan = 0 }
end

-- paikka johtajan vieressä: sivut suhteessa johtajan kulkusuuntaan (pysähtyessä viimeiseen suuntaan)
function M.vierusPaikka(jp, suunta, puoli, vali)
	local oikea = suunta:Cross(Vector3.yAxis)
	return jp + oikea * (puoli[1] * vali) + suunta * (puoli[2] * vali)
end

-- vierellä kulkijan nopeus: johtajan nopeus + korjaus kohtaan. Johtajan läpi ei kävellä: lähellä johtajaa
-- kohti johtajaa suuntautuva liike käännetään sivulle (kierretään sille puolelle, jossa kohde on).
local VAISTO = 2.0
function M.vierusNopeus(pos, jp, kohde, jv)
	local ero = Vector3.new(kohde.X - pos.X, 0, kohde.Z - pos.Z)
	local vr = ero * 2.5
	local erotus = Vector3.new(pos.X - jp.X, 0, pos.Z - jp.Z)
	local et = erotus.Magnitude
	if et < VAISTO then
		local ulos = et > 0.05 and erotus.Unit or (ero.Magnitude > 0.05 and Vector3.yAxis:Cross(ero.Unit) or Vector3.xAxis)
		local sisaan = -vr:Dot(ulos)
		if sisaan > 0 then
			local sivu = Vector3.yAxis:Cross(ulos)
			if sivu:Dot(ero) < 0 then sivu = -sivu end
			vr += ulos * sisaan + sivu * sisaan
		end
		vr += ulos * (VAISTO - et) * 4
	end
	local v = jv + vr
	if v.Magnitude > 20 then v = v.Unit * 20 end
	return v, ero
end

local function paivitaVierella(dts)
	if dts <= 0 then return end
	for m, d in pairs(C.hahmoData) do
		local V = d.vierella
		local r = V and not d.liike and m.Parent and C.juuri(m)
		local jr = r and V.johtaja.Parent and C.juuri(V.johtaja)
		if jr then
			local jp = jr.Position
			V.jv = V.jv:Lerp((jp - V.edPos) / dts, math.min(1, dts * 8))
			V.edPos = jp
			local jv = Vector3.new(V.jv.X, 0, V.jv.Z)
			if jv.Magnitude > 0.5 then V.suunta = jv.Unit end
			local kohde = M.vierusPaikka(jp, V.suunta, V.puoli, V.vali)
			local pos = r.Position
			-- nopeus = johtajan nopeus + korjaus eroon (väistää johtajaa), katto 20 nastaa/s (juoksu)
			local v, ero = M.vierusNopeus(pos, jp, kohde, jv)
			if ero.Magnitude < 0.15 and jv.Magnitude < 0.3 then v = Vector3.zero end
			local nop = v.Magnitude
			local rot = r.CFrame.Rotation
			if nop > 0.6 then
				rot = rot:Lerp(CFrame.lookAt(Vector3.zero, v.Unit), math.min(1, dts * 10))
				V.paikallaan = 0
				if not V.anim then
					V.anim = C.soita(m, nop > 13 and "juoksu" or "kavely", true, math.clamp(nop / 10, 0.3, 2.5), Enum.AnimationPriority.Movement)
					d.kavelyAnim = V.anim
				elseif math.abs((V.animNop or 0) - nop) > 0.8 then
					C.animNopeus(m, V.anim, math.clamp(nop / 10, 0.3, 2.5))
				end
				V.animNop = nop
			else
				V.paikallaan += dts
				if V.anim and V.paikallaan > 0.2 then
					V.anim:Stop(0.25)
					if d.kavelyAnim == V.anim then d.kavelyAnim = nil end
					V.anim = nil
				end
			end
			pos += v * dts
			r.CFrame = rot + Vector3.new(pos.X, V.y, pos.Z)
		end
	end
end

-- vaella = true | {"P1","P2",...}: taustahahmo kävelee satunnaisiin kohtiin (sade = 10 aloituspaikasta tai listan pisteisiin),
-- pitää taukoja (tauko = {1, 4} s) ja jatkaa, kunnes tulee uusi liikerivi tai vaella = false. Sama siemen = sama reitti.
local function vaella(m, ev, i)
	local d = C.data(m)
	pysayta(m)
	d.vaellus = nil
	if ev.vaella == false then return end
	local r = C.juuri(m)
	local oma, tunnus = C.ajoId, {}
	local siemen = (ev.siemen or 0) * 7919 + #m.Name * 131 + (i or 1) * 17
	for c in m.Name:gmatch(".") do siemen += string.byte(c) end
	local rnd = Random.new(siemen)
	local tauko = type(ev.tauko) == "table" and ev.tauko or { 1, 4 }
	local V = { tunnus = tunnus, keski = r.Position, sade = ev.sade or 10, pisteet = type(ev.vaella) == "table" and ev.vaella or nil }
	d.vaellus = V
	local _, jalat = C.hahmonMitat(m)
	local params = esteParams()
	local askel
	askel = function()
		if oma ~= C.ajoId or d.vaellus ~= V or not m.Parent then return end
		local rr = C.juuri(m)
		local kohde
		for _ = 1, 8 do
			local ehdokas
			if V.pisteet then
				ehdokas = haeKohde(V.pisteet[rnd:NextInteger(1, #V.pisteet)])
			else
				local a, rr2 = rnd:NextNumber(0, math.pi * 2), V.sade * math.sqrt(rnd:NextNumber(0.1, 1))
				ehdokas = V.keski + Vector3.new(math.cos(a) * rr2, 0, math.sin(a) * rr2)
			end
			if ehdokas and (Vector3.new(ehdokas.X - rr.Position.X, 0, ehdokas.Z - rr.Position.Z)).Magnitude > 2 and not este(rr.Position, ehdokas, jalat, params) then
				kohde = ehdokas
				break
			end
		end
		local ek = { nopeus = ev.nopeus or rnd:NextNumber(5, 7.5), kavelytyyli = ev.kavelytyyli, reitinhaku = false }
		if kohde then
			liiku(m, { kohde }, 8, ek, "kavely", nil, nil, function()
				if d.vaellus == V then C.viive(rnd:NextNumber(tauko[1], tauko[2]), askel) end
			end)
			-- liiku pysäyttää vanhan liikkeen; vaellus jatkuu
			d.vaellus = V
		else
			C.viive(rnd:NextNumber(tauko[1], tauko[2]), askel)
		end
	end
	C.viive(rnd:NextNumber(0, tauko[2] * 0.6), askel)
end

---------------------------------------------------------------- koko
local function skaalaa(m, ev)
	local r = C.juuri(m)
	if not skaalat[m] then
		local f = C.lattia(r.Position, { m })
		skaalat[m] = { s = m:GetScale(), korkeus = f and (r.Position.Y - f) or 3.2 }
	end
	local b = skaalat[m]
	local nyt = m:GetScale()
	local lattiaY = r.Position.Y - b.korkeus * (nyt / b.s)
	C.tween(function(s)
		m:ScaleTo(s)
		local rr = C.juuri(m)
		rr.CFrame = rr.CFrame.Rotation + Vector3.new(rr.Position.X, lattiaY + b.korkeus * (s / b.s), rr.Position.Z)
	end, nyt, b.s * ev.skaala, ev.kesto or 0.5, ev.tyyli or "Back", Enum.EasingDirection.Out, {
		valmis = function() if C.Ilmaisu then C.Ilmaisu.nollaa(m) end end,
	})
end

---------------------------------------------------------------- fysiikkakloonit (ragdoll, heitot)
local function kaikkiOsat(o)
	local t = {}
	if o:IsA("BasePart") then table.insert(t, o) end
	for _, d in ipairs(o:GetDescendants()) do
		if d:IsA("BasePart") then table.insert(t, d) end
	end
	return t
end

-- paikallinen kopio, joka putoaa fysiikalla (alkuperäinen piilotetaan)
function M.fysiikkaKlooni(o)
	local vanha = o.Archivable
	o.Archivable = true
	local k = o:Clone()
	o.Archivable = vanha
	for _, x in ipairs(k:GetDescendants()) do
		if x:IsA("LuaSourceContainer") then x:Destroy() end
	end
	local osat = kaikkiOsat(k)
	local juuriOsa = (k:IsA("Model") and k.PrimaryPart) or osat[1]
	for _, p in ipairs(osat) do
		if p ~= juuriOsa then
			local w = Instance.new("WeldConstraint")
			w.Part0 = juuriOsa
			w.Part1 = p
			w.Parent = p
		end
		p.LocalTransparencyModifier = 0
	end
	for _, p in ipairs(osat) do
		p.Anchored = false
		p.CanCollide = true
	end
	k.Parent = tilapaiskansio()
	table.insert(kloonit, k)
	return k, osat
end

local function ragdoll(m, ev)
	if ev.ragdoll == false then
		local k = ragdollit[m]
		if not k then return end
		local lt = k:FindFirstChild("LowerTorso") or k:FindFirstChild("Torso")
		local r = C.juuri(m)
		if lt and ev.paikalleen ~= false then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local f = C.lattia(lt.Position, { k, m })
			local y = (f and hum) and (f + hum.HipHeight + r.Size.Y / 2) or r.Position.Y
			r.CFrame = r.CFrame.Rotation + Vector3.new(lt.Position.X, y, lt.Position.Z)
		end
		k:Destroy()
		ragdollit[m] = nil
		nakyvyys(m, 0)
		return
	end
	if ragdollit[m] then return end
	pysayta(m)
	local vanha = m.Archivable
	m.Archivable = true
	local k = m:Clone()
	m.Archivable = vanha
	k.Name = m.Name .. "_Ragdoll"
	for _, x in ipairs(k:GetDescendants()) do
		if x:IsA("LuaSourceContainer") then x:Destroy() end
	end
	local kh = k:FindFirstChildOfClass("Humanoid")
	if kh then
		pcall(function() kh.EvaluateStateMachine = false end)
		kh.PlatformStand = true
		kh.RequiresNeck = false
		kh.BreakJointsOnDeath = false
	end
	for _, x in ipairs(k:GetDescendants()) do
		if x:IsA("AnimationConstraint") then
			x.Enabled = false
		elseif x:IsA("BallSocketConstraint") then
			x.Enabled = true
		elseif x:IsA("Motor6D") then
			if x.Part0 and x.Part1 and x.Part0.Name ~= "HumanoidRootPart" then
				local a0 = Instance.new("Attachment") a0.CFrame = x.C0 a0.Parent = x.Part0
				local a1 = Instance.new("Attachment") a1.CFrame = x.C1 a1.Parent = x.Part1
				local b = Instance.new("BallSocketConstraint")
				b.Attachment0 = a0 b.Attachment1 = a1 b.LimitsEnabled = true b.UpperAngle = 70
				b.TwistLimitsEnabled = true b.TwistLowerAngle = -45 b.TwistUpperAngle = 45
				b.Parent = x.Part1
			end
			x.Enabled = false
		end
	end
	local hrp = k:FindFirstChild("HumanoidRootPart")
	for _, x in ipairs(k:GetDescendants()) do
		if x:IsA("BasePart") then
			if x == hrp then
				x.Anchored = true
				x.CanCollide = false
				x.Transparency = 1
			else
				x.Anchored = false
				if x:FindFirstAncestorOfClass("Accessory") then
					x.CanCollide = false
					x.Massless = true
				else
					x.CanCollide = true
				end
			end
			x.LocalTransparencyModifier = 0
		elseif x:IsA("Decal") then
			x.LocalTransparencyModifier = 0
		end
	end
	k.Parent = tilapaiskansio()
	local r = C.juuri(m)
	local voima = ev.voima or 14
	local v
	if typeof(ev.isku) == "Vector3" then
		v = ev.isku
	elseif ev.isku ~= nil and ev.isku ~= true then
		local p = haeKohde(ev.isku)
		if not p then error("isku: '" .. tostring(ev.isku) .. "' ei löydy") end
		local dd = r.Position - p
		dd = Vector3.new(dd.X, 0, dd.Z)
		v = (dd.Magnitude > 0.01 and dd.Unit or -r.CFrame.LookVector) * voima + Vector3.new(0, voima * 0.45, 0)
	else
		v = -r.CFrame.LookVector * voima * 0.5 + Vector3.new(0, voima * 0.2, 0)
	end
	for _, x in ipairs(k:GetDescendants()) do
		if x:IsA("BasePart") and not x.Anchored then x.AssemblyLinearVelocity = v end
	end
	local ut = k:FindFirstChild("UpperTorso") or k:FindFirstChild("Torso")
	if ut then
		local rnd = Random.new(#m.Name * 31 + 7)
		ut.AssemblyAngularVelocity = Vector3.new(rnd:NextNumber(-8, 8), rnd:NextNumber(-4, 4), rnd:NextNumber(-8, 8)) * (voima / 14)
	end
	nakyvyys(m, 1)
	ragdollit[m] = k
end

-- pysäytyskuva: fysiikka jäädytetään
local function jaadyta(s)
	if s == 0 and not jaatyneet then
		jaatyneet = {}
		local kaikki = {}
		for _, k in pairs(ragdollit) do table.insert(kaikki, k) end
		for _, k in ipairs(kloonit) do table.insert(kaikki, k) end
		for _, k in ipairs(kaikki) do
			if k.Parent then
				for _, p in ipairs(kaikkiOsat(k)) do
					if not p.Anchored then
						table.insert(jaatyneet, { p = p, v = p.AssemblyLinearVelocity, w = p.AssemblyAngularVelocity })
						p.Anchored = true
					end
				end
			end
		end
	elseif s > 0 and jaatyneet then
		for _, x in ipairs(jaatyneet) do
			if x.p.Parent then x.p.Anchored = false end
		end
		for _, x in ipairs(jaatyneet) do
			if x.p.Parent then
				x.p.AssemblyLinearVelocity = x.v
				x.p.AssemblyAngularVelocity = x.w
			end
		end
		jaatyneet = nil
	end
end

---------------------------------------------------------------- esineet käteen
local function pitele(m, ev)
	local o = C.etsiOsa(ev.pitele)
	if not (o and o:IsA("PVInstance")) then error("pitele: '" .. tostring(ev.pitele) .. "' ei löydy") end
	if C.Lavaste then C.Lavaste.snap(o) C.Lavaste.nakyvyys(o, true) end
	local vasen = ev.kasi == "vasen"
	if ev.kasi == "auto" then
		local r = C.juuri(m)
		vasen = (C.cam.CFrame.Position-r.Position):Dot(r.CFrame.RightVector) >= 0
	end
	local kasi = m:FindFirstChild(vasen and "LeftHand" or "RightHand") or m:FindFirstChild(vasen and "Left Arm" or "Right Arm")
	local grip = kasi and kasi:FindFirstChild(vasen and "LeftGripAttachment" or "RightGripAttachment")
	if not grip then error("pitele: kädestä puuttuu GripAttachment") end
	local offset = CFrame.new()
	local kahva = o:FindFirstChild("Kahva", true)
	if kahva and kahva:IsA("Attachment") then offset = kahva.WorldCFrame:ToObjectSpace(o:GetPivot()) end
	if typeof(ev.siirto) == "CFrame" then offset = ev.siirto * offset end
	local sivu = vasen and -1 or 1
	local asennot = { vyotaro=Vector3.new(sivu*1.3,-0.5,-0.7), kainalo=Vector3.new(sivu*1.5,0.6,0), olka=Vector3.new(sivu*1.3,1.4,0) }
	local asento = ev.asento and asennot[ev.asento]
	if ev.asento and not asento then error("pitele.asento: vyotaro, kainalo tai olka") end
	pitelyt[o] = { grip = grip, offset = offset, m = m, vartalo = asento and CFrame.new(asento) }
	if C.Kuvatarkastus then C.Kuvatarkastus.nostettu(o) end
end

-- ota = "muki": luo Kirjasto.ESINEET-esineen käteen (ota = false poistaa hahmon luodut esineet)
local luodutEsineet = {}
local function ota(m, ev)
	for o, p in pairs(pitelyt) do
		if p.m == m and luodutEsineet[o] and (ev.ota == false or p.kasi == (ev.kasi or "oikea")) then
			pitelyt[o] = nil
			luodutEsineet[o] = nil
			o:Destroy()
		end
	end
	if ev.ota == false then return end
	local spec = C.K.ESINEET[ev.ota]
	if not spec then error("tuntematon esine: " .. tostring(ev.ota)) end
	local vasen = ev.kasi == "vasen"
	local kasi = m:FindFirstChild(vasen and "LeftHand" or "RightHand") or m:FindFirstChild(vasen and "Left Arm" or "Right Arm")
	local grip = kasi and kasi:FindFirstChild(vasen and "LeftGripAttachment" or "RightGripAttachment")
	if not grip then error("ota: kädestä puuttuu GripAttachment") end
	local malli = Instance.new("Model")
	malli.Name = "Esine_" .. m.Name .. "_" .. tostring(ev.ota)
	local sk = (ev.koko or 1) * ((m:FindFirstChild("UpperTorso") and m.UpperTorso.Size.Y / 1.698) or 1)
	for _, x in ipairs(spec) do
		local p = Instance.new("Part")
		p.Name = x[1]
		if x[6] == "sylinteri" then p.Shape = Enum.PartType.Cylinder elseif x[6] == "pallo" then p.Shape = Enum.PartType.Ball
		elseif x[6] == "kiila" then p.Shape = Enum.PartType.Wedge end
		p.Size = Vector3.new(x[2][1], x[2][2], x[2][3]) * sk
		local k = x.kierto or { 0, 0, 0 }
		p.CFrame = CFrame.new(Vector3.new(x[3][1], x[3][2], x[3][3]) * sk) * CFrame.Angles(math.rad(k[1]), math.rad(k[2]), math.rad(k[3]))
		local v = ev.vari and x[1] == spec[1][1] and C.vari(ev.vari) or Color3.fromRGB(x[4][1], x[4][2], x[4][3])
		p.Color = v
		pcall(function() p.Material = Enum.Material[x[5] or "SmoothPlastic"] end)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if x.valo then
			local l = Instance.new("SpotLight")
			l.Face = Enum.NormalId.Front
			l.Brightness, l.Range, l.Angle, l.Shadows = x.valo[1], x.valo[2], 45, true
			l.Color = Color3.fromRGB(x.valo[3][1], x.valo[3][2], x.valo[3][3])
			l.Parent = p
		end
		p.Parent = malli
	end
	malli.WorldPivot = CFrame.new()
	malli.Parent = tilapaiskansio()
	luodutEsineet[malli] = true
	pitelyt[malli] = { grip = grip, offset = typeof(ev.siirto) == "CFrame" and ev.siirto or CFrame.new(), m = m, pysty = spec.pysty, kasi = ev.kasi or "oikea",
		kasiOsa = kasi }
end

local function irrota(m, ev)
	for o, p in pairs(pitelyt) do
		if p.m == m and (ev.irrota == true or o.Name == ev.irrota) then
			if C.Lavaste then
				C.Lavaste.snap(o)
				if ev.piilota then C.Lavaste.nakyvyys(o, false, ev.kesto) end
			end
			if ev.valo == false then
				for _, valo in ipairs(o:GetDescendants()) do
					if valo:IsA("Light") then valo.Enabled = false end
				end
			end
			pitelyt[o] = nil
			if ev.pudota and not ev.piilota then
				local k = M.fysiikkaKlooni(o)
				if C.Lavaste then C.Lavaste.nakyvyys(o,false) end
				if C.Kuvatarkastus then C.Kuvatarkastus.irrotettu(k,ev) end
			else
				if C.Kuvatarkastus then C.Kuvatarkastus.irrotettu(o,ev) end
				if not ev.piilota then
					local cf, koko
					if o:IsA("BasePart") then cf,koko=o.CFrame,o.Size else cf,koko=o:GetBoundingBox() end
					local ala = cf.Position.Y - (math.abs(cf.RightVector.Y)*koko.X+math.abs(cf.UpVector.Y)*koko.Y+math.abs(cf.LookVector.Y)*koko.Z)/2
					local y = C.lattia(cf.Position,{m,o})
					if y and ala-y > 0.5 then warn(("Elokuva VAROITUS t=%.2f: irrotettu %s leijuu %.2f nastaa; käytä pudota=true"):format(C.aika(),o.Name,ala-y)) end
				end
			end
		end
	end
end

local function heita(m, ev)
	local o
	if ev.esine then
		o = C.etsiOsa(ev.esine)
	else
		for x, p in pairs(pitelyt) do
			if p.m == m then o = x break end
		end
	end
	if not o then error("heita: hahmolla ei ole esinettä (pitele ensin tai anna esine=)") end
	pitelyt[o] = nil
	local k, osat = M.fysiikkaKlooni(o)
	if C.Lavaste then C.Lavaste.snap(o) C.Lavaste.nakyvyys(o, false) end
	local alku = o:GetPivot().Position
	local voima = ev.voima or 30
	local v
	if ev.heita == true then
		v = C.juuri(m).CFrame.LookVector * voima + Vector3.new(0, voima * 0.3, 0)
	else
		local p = typeof(ev.heita) == "Vector3" and ev.heita or C.kohdePiste(ev.heita)
		if not p then error("heita: kohdetta '" .. tostring(ev.heita) .. "' ei löydy") end
		local d = p - alku
		local vaaka = Vector3.new(d.X, 0, d.Z)
		local t = math.max(0.3, vaaka.Magnitude / voima)
		local g = workspace.Gravity
		v = vaaka / t + Vector3.new(0, (d.Y + 0.5 * g * t * t) / t, 0)
	end
	for _, p in ipairs(osat) do p.AssemblyLinearVelocity = v end
	if osat[1] then osat[1].AssemblyAngularVelocity = Vector3.new(6, 3, 8) end
end

---------------------------------------------------------------- hehku, muuttuminen, kasvot
local function hohto(m, ev)
	local h = hehkut[m]
	if ev.hohto == false then
		if h then
			hehkut[m] = nil
			C.tween(function(v) h.FillTransparency = v h.OutlineTransparency = v end, h.FillTransparency, 1, ev.kesto or 0.3, "Sine", nil,
				{ valmis = function() h:Destroy() end })
		end
		return
	end
	local vari = C.vari(ev.hohto, C.vari(ev.vari, Color3.fromRGB(255, 60, 60)))
	if not h then
		h = Instance.new("Highlight")
		h.Name = "ElokuvaHehku"
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.FillTransparency = 1
		h.OutlineTransparency = 1
		h.Adornee = m
		h.Parent = m
		hehkut[m] = h
	end
	h.FillColor = vari
	h.OutlineColor = vari:Lerp(Color3.new(1, 1, 1), 0.5)
	local tavoite = ev.lapinakyvyys or 0.55
	C.tween(function(v)
		h.FillTransparency = v
		h.OutlineTransparency = math.max(0, v - 0.45)
	end, h.FillTransparency, tavoite, ev.kesto or 0.3, "Sine")
end

local function muunnu(m, ev)
	local k = C.hahmo(ev.muunnu)
	if not k then error("muunnu: hahmoa '" .. tostring(ev.muunnu) .. "' ei löydy") end
	local r1, r2 = C.juuri(m), C.juuri(k)
	pysayta(k)
	pysayta(m)
	local h1, h2 = m:FindFirstChildOfClass("Humanoid"), k:FindFirstChildOfClass("Humanoid")
	local lattiaY = r1.Position.Y - ((h1 and h1.HipHeight or 2) + r1.Size.Y / 2)
	local y = lattiaY + (h2 and h2.HipHeight or 2) + r2.Size.Y / 2
	r2.CFrame = r1.CFrame.Rotation + Vector3.new(r1.Position.X, y, r1.Position.Z)
	nakyvyys(k, 0)
	nakyvyys(m, 1)
	if ev.efekti ~= false and C.Efektit then C.Efektit.aja(ev.efekti or "savu", r1.Position, { koko = 1.2 }) end
	if ev.valahdys ~= false then C.Ruutu.haivytys("valahdys", 0.25) end
end

local function kasvot(m, ev)
	local head = m:FindFirstChild("Head")
	if not head then return end
	local dec = head:FindFirstChild("face") or head:FindFirstChildOfClass("Decal")
	if ev.kasvot == false then
		if dec and kasvoAlku[dec] then
			if kasvoAlku[dec].luotu then dec:Destroy() else dec.Texture = kasvoAlku[dec].tekstuuri end
			kasvoAlku[dec] = nil
		end
		return
	end
	if not dec then
		dec = Instance.new("Decal")
		dec.Name = "face"
		dec.Face = Enum.NormalId.Front
		dec.Parent = head
		kasvoAlku[dec] = { luotu = true }
	elseif not kasvoAlku[dec] then
		kasvoAlku[dec] = { tekstuuri = dec.Texture }
	end
	local arvo = ev.kasvot
	if type(arvo) == "string" and arvo:match("^[%a_][%w_]*$") then
		arvo = C.K.KASVOT[arvo] or error("kasvot: tuntematon nimi '" .. arvo .. "' (lisaa oma asset-ID Kirjasto.KASVOT-taulukkoon)")
	end
	dec.Texture = tonumber(arvo) and ("rbxassetid://" .. tostring(arvo)) or tostring(arvo)
end

---------------------------------------------------------------- joukot
local function joukko(ev)
	local pohja = C.hahmo(ev.joukko)
	if not (pohja and C.juuri(pohja)) then error("joukko: pohjahahmoa '" .. tostring(ev.joukko) .. "' ei löydy") end
	local n = ev.maara or 8
	local pr = C.juuri(pohja)
	local keski = ev.paikka and haeKohde(ev.paikka) or pr.Position
	if not keski then error("joukko: paikkaa '" .. tostring(ev.paikka) .. "' ei löydy") end
	local sade = ev.sade or 8
	local muoto = ev.muoto or "satunnainen"
	local rnd = Random.new(ev.siemen or 12345)
	local y = pr.Position.Y
	local kohti = ev.kohti and haeKohde(ev.kohti)
	local eteen = Vector3.new(pr.CFrame.LookVector.X, 0, pr.CFrame.LookVector.Z).Unit
	local oikea = eteen:Cross(Vector3.yAxis)
	local vali = ev.vali or 3
	local cols = math.ceil(math.sqrt(n))
	local vanha = pohja.Archivable
	pohja.Archivable = true
	for i = 1, n do
		local p
		if muoto == "ympyra" then
			local a = (i / n) * math.pi * 2
			p = keski + Vector3.new(math.cos(a) * sade, 0, math.sin(a) * sade)
		elseif muoto == "rivi" then
			p = keski + oikea * ((i - (n + 1) / 2) * vali)
		elseif muoto == "ruudukko" then
			local ri, ci = math.floor((i - 1) / cols), (i - 1) % cols
			p = keski + oikea * ((ci - (cols - 1) / 2) * vali) - eteen * (ri * vali)
		else
			local a = rnd:NextNumber(0, math.pi * 2)
			local rr = sade * math.sqrt(rnd:NextNumber())
			p = keski + Vector3.new(math.cos(a) * rr, 0, math.sin(a) * rr)
		end
		p = Vector3.new(p.X, y, p.Z)
		local suunta = eteen
		if kohti then
			suunta = Vector3.new(kohti.X - p.X, 0, kohti.Z - p.Z)
		elseif muoto == "ympyra" then
			suunta = Vector3.new(keski.X - p.X, 0, keski.Z - p.Z)
		end
		if suunta.Magnitude < 0.01 then suunta = eteen end
		if ev.hajontakulma then
			suunta = CFrame.Angles(0, math.rad(rnd:NextNumber(-ev.hajontakulma, ev.hajontakulma)), 0):VectorToWorldSpace(suunta)
		end
		local k = pohja:Clone()
		k.Name = pohja.Name .. "_" .. i
		for _, x in ipairs(k:GetDescendants()) do
			if x:IsA("LuaSourceContainer") then x:Destroy() end
		end
		C.juuri(k).CFrame = CFrame.lookAt(p, p + suunta.Unit)
		k.Parent = C.kansio("Hahmot")
		nakyvyys(k, 0)
		table.insert(joukot, k)
		if C.asetukset.idle ~= false then
			local t = C.soita(k, "idle", true, 1, Enum.AnimationPriority.Idle)
			local alku = rnd:NextNumber(0, 3)
			if t then task.delay(0.1, function() pcall(function() t.TimePosition = alku % math.max(0.1, t.Length) end) end) end
		end
	end
	pohja.Archivable = vanha
	if ev.piilotapohja then nakyvyys(pohja, 1) end
end

---------------------------------------------------------------- sivullisten reaktiot
local SIVULLISREAKTIOT = {
	nauraa = { ele = "nauraa", ilme = "naurava", emoji = "🤣" },
	henkaisee = { ele = "henkaisee", ilme = "shokki", emoji = "😱" },
	taputtaa = { ele = "taputtaa", ilme = "hymy", emoji = "👏" },
	kuvaa = { ele = "selfie", ilme = "keskittynyt", emoji = "📱" },
}

-- Ryhmaksi kelpaa nimilista, yksi hahmo tai hahmoja sisaltava Model/Folder.
-- Hahmon kopiotkin loytyvat, kun ne on jo luotu joukko-toiminnolla.
function M.haeSivulliset(arvo)
	local tulos, nahty, puuttuvat = {}, {}, {}
	local function poimi(o)
		if typeof(o) ~= "Instance" then return false end
		if o:IsA("Model") and C.juuri(o) then
			if not nahty[o] then nahty[o] = true table.insert(tulos, o) end
			return true
		elseif o:IsA("Model") or o:IsA("Folder") then
			local loytyi = false
			for _, lapsi in ipairs(o:GetChildren()) do if poimi(lapsi) then loytyi = true end end
			return loytyi
		end
		return false
	end
	local function lisaa(kohde)
		local loytyi = false
		if type(kohde) == "string" then
			for _, m in ipairs(C.hahmot(kohde)) do if poimi(m) then loytyi = true end end
			if not loytyi then loytyi = poimi(C.etsiMika(kohde)) end
		else
			loytyi = poimi(kohde)
		end
		if not loytyi then table.insert(puuttuvat, tostring(kohde)) end
	end
	if typeof(arvo) == "Instance" then
		lisaa(arvo)
	elseif type(arvo) == "table" then
		if #arvo == 0 then table.insert(puuttuvat, "tyhja lista") end
		for _, kohde in ipairs(arvo) do lisaa(kohde) end
	else
		lisaa(arvo)
	end
	return tulos, puuttuvat
end

local function onPuhelin(m)
	local function puhelin(o)
		local nimi = o.Name:lower()
		return nimi:find("puhelin", 1, true) or nimi:find("phone", 1, true) or nimi:find("kanny", 1, true)
	end
	for o, p in pairs(pitelyt) do
		if p.m == m and o.Parent and puhelin(o) then return true end
	end
	for _, o in ipairs(m:GetDescendants()) do
		if (o:IsA("Tool") or o:IsA("Accessory") or o:IsA("BasePart")) and puhelin(o) then return true end
	end
	return false
end

function M.sivulliset(ev, id)
	local spec = SIVULLISREAKTIOT[ev.reagoi]
	if not spec then error("sivulliset: reagoi on nauraa, henkaisee, taputtaa tai kuvaa") end
	local hahmot, puuttuvat = M.haeSivulliset(ev.sivulliset)
	if #puuttuvat > 0 then error("sivulliset: hahmo tai ryhma puuttuu: " .. table.concat(puuttuvat, ", ")) end
	local kesto = ev.kesto or 1.2
	local rnd = ev.siemen and Random.new(ev.siemen) or Random.new()
	for _, m in ipairs(hahmot) do
		local viive = rnd:NextNumber(0, 0.25)
		C.viive(viive, function()
			if id ~= C.ajoId or not m.Parent then return end
			local kuvaa = ev.reagoi == "kuvaa"
			local puhelin = kuvaa and onPuhelin(m)
			if C.Ilmaisu then
				C.Ilmaisu.ilme(m, spec.ilme, 0.2)
				if not kuvaa or puhelin then C.Ilmaisu.ele(m, spec.ele, { kesto = kesto }) end
			end
			if C.Ruutu then
				-- Kamera=false estaa yksittaisen sivullisen automaattisen reaktiokatkaisun.
				C.Ruutu.reaktio(m, { reaktio = kuvaa and not puhelin and "👀" or spec.emoji,
					kesto = kesto, kamera = false }, false)
			end
		end)
	end
end

---------------------------------------------------------------- init
-- Valinnainen osakohtainen testivahti: PostSimulation käyttää toteutuneita kehonosia.
local tormaysAika, tormaysEdelliset, tormaysRaportti = -math.huge, {}, {}
local alkuOsumat, hahmoRaportti, hahmoParit = {}, {}, {}
local function osumaAvain(h)
	local a,b=Tormaykset.nimi(h.a),Tormaykset.nimi(h.b)
	return a<b and a.."|"..b or b.."|"..a
end
local function kirjaaOsuma(h, nyt, parit, raportti, otsikko)
	local avain=osumaAvain(h)
	local r=parit[avain]
	if not r then
		if #raportti>=500 then return end
		r={alku=nyt,n=0,i=#raportti+1}
		parit[avain]=r
		if r.i<=10 then warn(otsikko.." t="..string.format("%.2f",nyt).." "..avain) end
	end
	r.n+=1
	raportti[r.i]=("t=%.2f loppu=%.2f näytteitä=%d %s"):format(r.alku,nyt,r.n,avain)
end
local function tallennaAlkuOsumat()
	if C.asetukset.tormaysvahti ~= true and workspace:GetAttribute("ElokuvaTormaysvahti") ~= true then return end
	local f=C.kansio("Hahmot")
	local ohita=ohitettavat()
	if C.cam then table.insert(ohita,C.cam) end
	for _,m in ipairs(f and f:GetChildren() or {}) do
		if m:IsA("Model") and C.juuri(m) then
			for _,h in ipairs(Tormaykset.hahmoLavaste(m,ohita)) do alkuOsumat[osumaAvain(h)]=true end
		end
	end
end
local function tormaysvahti()
	if not C.kaynnissa or C.pysahtynyt then return end
	local lavaste=C.asetukset.tormaysvahti == true or workspace:GetAttribute("ElokuvaTormaysvahti") == true
	local hahmot=C.asetukset.hahmoOsumat == true
	if not lavaste and not hahmot then return end
	local nyt, id = C.aika(), C.ajoId
	if nyt < (C.asetukset.tormaysAlku or 0) then return end
	if nyt - tormaysAika < 0.1 then return end
	tormaysAika = nyt
	local f, ohita = C.kansio("Hahmot"), ohitettavat()
	if C.cam then table.insert(ohita, C.cam) end
	for _, m in ipairs(f and f:GetChildren() or {}) do
		if id ~= C.ajoId then return end
		if not m:IsA("Model") or not C.juuri(m) or ragdollit[m] then continue end
		local d = C.data(m)
		local pohja = C.Ilmaisu and C.Ilmaisu.valvontaTila and C.Ilmaisu.valvontaTila(m)
		local tuki = (d.istuin and d.istuin.osa) or (pohja and d.valvontaIstuin)
		if lavaste then
			for _,h in ipairs(Tormaykset.hahmoLavaste(m,ohita,tuki)) do
				if not alkuOsumat[osumaAvain(h)] then kirjaaOsuma(h,nyt,tormaysEdelliset,tormaysRaportti,"Elokuva-törmäysvahti") end
			end
		end
		if hahmot then
			for _,h in ipairs(Tormaykset.hahmoHahmo(m,f)) do
				-- Molemmat hahmot kysellään, mutta pari mitataan vain kerran.
				if Tormaykset.nimi(h.a)<Tormaykset.nimi(h.b) then kirjaaOsuma(h,nyt,hahmoParit,hahmoRaportti,"Elokuva-hahmo-osuma") end
			end
		end
	end
	workspace:SetAttribute("ElokuvaTormaysraportti", table.concat(tormaysRaportti, "\n"))
	workspace:SetAttribute("ElokuvaHahmoOsumat", table.concat(hahmoRaportti, "\n"))
end
M.tormaysvahti = tormaysvahti

-- ajonaikainen valvonta: hahmo seinän/esineen sisällä, hahmot päällekkäin, kamera seinän sisällä
local valvottu, seurValvonta, testiOsa = {}, 0, nil
local havainnot = {}
local function ilmoita(avain, teksti)
	if valvottu[avain] then return end
	valvottu[avain] = true
	local s = ("t=%.1f: %s"):format(C.aika(), teksti)
	table.insert(havainnot, s)
	warn("Elokuva-tarkistus " .. s)
	workspace:SetAttribute("ElokuvaTarkistus", table.concat(havainnot, "\n"):sub(1, 3000))
end

local function osatSisalla(cf, koko, muoto)
	if not (testiOsa and testiOsa.Parent) then
		testiOsa = Instance.new("Part")
		testiOsa.Name = "ElokuvaValvonta"
		testiOsa.Anchored, testiOsa.CanCollide, testiOsa.CanQuery, testiOsa.CanTouch = true, false, false, false
		testiOsa.Transparency = 1
		testiOsa.Parent = C.cam
	end
	testiOsa.Shape = muoto or Enum.PartType.Block
	testiOsa.Size = koko
	testiOsa.CFrame = cf
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = ohitettavat()
	pcall(function() op.RespectCanCollide = true end)
	local tulos = {}
	for _, p in ipairs(workspace:GetPartsInPart(testiOsa, op)) do
		if p.Transparency < 0.95 and p.LocalTransparencyModifier < 0.95
			and p ~= testiOsa and not p:IsDescendantOf(C.cam) then table.insert(tulos, p) end
	end
	return tulos
end

local function valvo()
	if C.asetukset.valvonta == false or not C.kaynnissa or C.pysahtynyt then return end
	local nyt = os.clock()
	if nyt < seurValvonta then return end
	seurValvonta = nyt + 0.15
	local fo = C.kansio("Hahmot")
	local nakyvat = {}
	for _, m in ipairs(fo and fo:GetChildren() or {}) do
		local r = m:IsA("Model") and C.juuri(m)
		local head = r and m:FindFirstChild("Head")
		local poosi = C.Ilmaisu and C.Ilmaisu.poosiNimi and C.Ilmaisu.poosiNimi(m) or ""
		local pohja, valmis = false, true
		if C.Ilmaisu and C.Ilmaisu.valvontaTila then pohja, valmis = C.Ilmaisu.valvontaTila(m) end
		local d = r and C.data(m)
		local istuin = d and d.istuin
		if head and not ragdollit[m] and head.LocalTransparencyModifier < 0.9 and head.Transparency < 0.9
			and valmis and not (d.asentoTw and not d.asentoTw.ohi) then
			table.insert(nakyvat, { m, r })
			local h, jalat = C.hahmonMitat(m)
			local sk = r.Size.Y / 2
			local korkeus = math.max(0.5, h - 1.1)
			local cf = CFrame.new(r.Position.X, jalat + 0.7 + korkeus / 2, r.Position.Z) * r.CFrame.Rotation
			local osumat = osatSisalla(cf, Vector3.new(1.3 * sk, korkeus, 0.7 * sk))
			local istuva = pohja or poosi:find("istu") or poosi == "lepotuoli"
			if not istuva then
				local op = OverlapParams.new()
				op.FilterType = Enum.RaycastFilterType.Exclude
				op.FilterDescendantsInstances = ohitettavat()
				op.BruteForceAllSlow = true
				for _, nimi in ipairs({ "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }) do
					local osa = m:FindFirstChild(nimi)
					for _, p in ipairs(osa and workspace:GetPartsInPart(osa, op) or {}) do
						if M.istuimenEtaisyys(p, r.Position) then
							ilmoita(m.Name .. "|istuin|" .. p:GetFullName(), m.Name .. " seisoo istuinosan " .. p:GetFullName() .. " sisällä")
						end
					end
				end
			end
			local tuki = istuva and ((istuin and istuin.osa) or d.valvontaIstuin)
			if istuva and not tuki then
				-- Vanha pohja=true / LEPO ei nimeä tuolia. Tunnista vain lantion alla oleva tukiosa.
				local lantio = m:FindFirstChild("LowerTorso")
				if lantio then
					local pinta = workspace:Raycast(lantio.Position + Vector3.new(0, 1, 0), Vector3.new(0, -3, 0), esteParams())
					if pinta and pinta.Normal.Y > 0.5 then tuki = pinta.Instance d.valvontaIstuin = tuki end
				end
			elseif not istuva then d.valvontaIstuin = nil end
			if istuva then
				-- Seisovan hahmon laatikko ulottuisi tuoliin myös täysin kelvollisessa istumapoosissa.
				osumat = {}
				for _, nimi in ipairs({ "LowerTorso", "UpperTorso" }) do
					local osa = m:FindFirstChild(nimi)
					if osa then
						for _, p in ipairs(osatSisalla(osa.CFrame, osa.Size * 0.65)) do table.insert(osumat, p) end
					end
				end
			end
			for _, p in ipairs(osumat) do
				if p == tuki then continue end
				if poosi:find("makaa") or poosi:find("kyykky") or poosi:find("polvi") then continue end
				ilmoita(m.Name .. "|" .. p:GetFullName(), m.Name .. " on osan " .. p:GetFullName() .. " sisällä (menee läpi?)")
			end
		end
	end
	for a = 1, #nakyvat do
		for b = a + 1, #nakyvat do
			local pa, pb = nakyvat[a][2].Position, nakyvat[b][2].Position
			if Vector2.new(pa.X - pb.X, pa.Z - pb.Z).Magnitude < 1.1 and math.abs(pa.Y - pb.Y) < 3 then
				local na, nb = nakyvat[a][1].Name, nakyvat[b][1].Name
				ilmoita(na .. "&" .. nb, na .. " ja " .. nb .. " ovat päällekkäin")
			end
		end
	end
	local p, lasi = C.Kamera.sisalla(C.cam.CFrame.Position)
	if p then
		ilmoita("kamera|" .. p:GetFullName(), "kamera on osan " .. p:GetFullName() .. " sisällä")
	end
	if lasi then ilmoita("kameralasi|" .. lasi:GetFullName(), "kamera leikkaa läpinäkyvää osaa " .. lasi:GetFullName() .. " (lievä huomio)") end
end

function M.init(c)
	C = c
	C.nakyvyys = nakyvyys
	function M.tallennaAlut()
		local f = C.kansio("Hahmot")
		for _, m in ipairs(f and f:GetChildren() or {}) do
			local r = m:IsA("Model") and C.juuri(m)
			if r and not alkuCF[m] then alkuCF[m] = r.CFrame end
		end
	end

	function M.palautaAlut()
		for m, cf in pairs(alkuCF) do
			local r = m.Parent and C.juuri(m)
			if r then r.CFrame = cf end
		end
	end

	C.kun("paivitys", function(dts)
		paivitaLiikkeet(dts)
		paivitaVierella(dts)
		for m, d in pairs(C.hahmoData) do
			local k, r = d.kyyti, C.juuri(m)
			if k and r then
				if k.osa.Parent then r.CFrame = k.osa:GetPivot() * k.suhde else d.kyyti = nil end
			end
		end
	end)
	task.defer(function() C.kun("kamera", valvo) end)
	C.kun("jalkisim", function()
		for o, p in pairs(pitelyt) do
			if o.Parent and p.grip.Parent then
				if p.vartalo then
					local r = C.juuri(p.m)
					if r then o:PivotTo(r.CFrame*p.vartalo*p.offset) end
				elseif p.pysty then
					local r = C.juuri(p.m)
					o:PivotTo(CFrame.new(p.grip.WorldPosition) * (r and r.CFrame.Rotation or CFrame.identity) * p.offset)
				elseif p.kasiOsa then
					o:PivotTo(p.kasiOsa.CFrame * CFrame.new(0, -p.kasiOsa.Size.Y / 2, 0) * p.offset)
				else
					o:PivotTo(p.grip.WorldCFrame * p.offset)
				end
			end
		end
	end)
	C.kun("skaala", jaadyta)
	C.kun("jalkisim", tormaysvahti)
	C.kun("aloita", tallennaAlkuOsumat)

	C.kun("palauta", function()
		tormaysAika, tormaysEdelliset, tormaysRaportti = -math.huge, {}, {}
		alkuOsumat, hahmoRaportti, hahmoParit = {}, {}, {}
		workspace:SetAttribute("ElokuvaHahmoOsumat", nil)
		workspace:SetAttribute("ElokuvaTormaysraportti", nil)
		table.clear(valvottu)
		table.clear(havainnot)
		workspace:SetAttribute("ElokuvaTarkistus", nil)
		jaatyneet = nil
		for _, k in pairs(ragdollit) do k:Destroy() end
		table.clear(ragdollit)
		for _, k in ipairs(kloonit) do k:Destroy() end
		table.clear(kloonit)
		table.clear(pitelyt)
		table.clear(luodutEsineet)
		for _, h in pairs(hehkut) do h:Destroy() end
		table.clear(hehkut)
		for _, k in ipairs(joukot) do
			C.hahmoData[k] = nil
			k:Destroy()
		end
		table.clear(joukot)
		for dec, a in pairs(kasvoAlku) do
			if a.luotu then dec:Destroy() elseif dec.Parent then dec.Texture = a.tekstuuri end
		end
		table.clear(kasvoAlku)
		for m, b in pairs(skaalat) do
			if m.Parent then m:ScaleTo(b.s) end
			if C.Ilmaisu then C.Ilmaisu.nollaa(m) end
		end
		table.clear(skaalat)
		local f = C.kansio("Hahmot")
		for _, m in ipairs(f and f:GetChildren() or {}) do
			local r = m:IsA("Model") and C.juuri(m)
			if r then
				pysayta(m)
				local d = C.data(m)
				d.hyppy = nil
				d.persoona = nil
				C.peru(d.kaannosTw)
				d.istuin = nil
				d.kyyti = nil
				d.valvontaIstuin = nil
				C.lopetaAnim(m, "kaikki", 0)
				nakyvyys(m, 0)
			end
		end
	end)

	C.kun("aloita", function(kohtaus, as)
		if as.idle == false then return end
		local f = C.kansio("Hahmot")
		for _, m in ipairs(f and f:GetChildren() or {}) do
			if m:IsA("Model") and C.juuri(m) and not m:GetAttribute("EiIdle") then -- EiIdle = true: esim. mallinuket pysyvät täysin liikkumatta
				local t = C.soita(m, "idle", true, 1, Enum.AnimationPriority.Idle)
				-- laatu 2: hahmot eivät hengitä samassa tahdissa (eri vaihe ja hieman eri nopeus)
				if t and C.laatu() >= 2 then
					local rnd = Random.new(#m.Name * 97 + (m.Name:byte(1) or 0))
					C.animNopeus(m, t, rnd:NextNumber(0.88, 1.12))
					local alku = rnd:NextNumber(0, 4)
					task.spawn(function()
						for _ = 1, 20 do
							if t.Length > 0 then break end
							task.wait(0.1)
						end
						if t.Length > 0 then pcall(function() t.TimePosition = alku % t.Length end) end
					end)
				end
			end
		end
	end)

	M.hyppaa=hyppaa
	C.parametrit({ "esteet", "kadet", "kaaret", "askelNopeus", "nopeus", "kesto", "looppi", "animnopeus", "animaatio", "lahelle", "hajonta", "maasto", "reitinhaku", "pehmea", "kavelytyyli", "taso", "kohde", "asento",
		"poly", "isku", "voima", "paikalleen", "kasi", "siirto", "esine", "lapinakyvyys", "valahdys", "maara", "sade", "muoto", "vali",
		"kohti", "siemen", "piilotapohja", "hajontakulma", "tyyli", "vari", "paikka", "tauko" })

	C.rekisteroiHahmo("kavele", function(m, ev, id, i, n) poisPohjasta(m) liiku(m, ev.kavele, 8, ev, "kavely", i, n) end)
	C.rekisteroiHahmo("juokse", function(m, ev, id, i, n) poisPohjasta(m) liiku(m, ev.juokse, 16, ev, "juoksu", i, n) end)
	C.rekisteroiHahmo("kaanny", function(m, ev) kaanny(m, ev.kaanny, ev.kesto, ev.tyyli) end)
	C.rekisteroiHahmo("siirra", function(m, ev)
		local pohja = C.asetukset.sailytaIstuminen == true and ev.leikkauksessa and ev.pohja ~= false and C.Ilmaisu.pohjaNimi(m)
		local istuva = pohja and type(pohja) == "string" and pohja:sub(1, 4) == "istu"
		if not istuva then poisPohjasta(m) end
		C.data(m).kyyti = nil
		siirra(m, ev.siirra, ev)
		if istuva then
			-- Uuden istuimen sovitus tehdään siirron jälkeen. Vanha tukiosa ei seuraa mukana.
			C.data(m).istuin = nil
			if not M.sovitaIstuminen(m, ev, pohja, 0) then poisPohjasta(m) end
		end
	end)
	C.rekisteroiHahmo("kyydissa", function(m, ev)
		local d = C.data(m)
		if ev.kyydissa == false then d.kyyti = nil return end
		local o = C.etsiOsa(ev.kyydissa)
		assert(o and o:IsA("PVInstance"), "kyydissa: mallia tai osaa ei löydy")
		pysayta(m)
		d.kyyti = { osa = o, suhde = o:GetPivot():ToObjectSpace(C.juuri(m).CFrame) }
	end, { lisa = true })
	C.rekisteroiHahmo("istu", function(m, ev, id, i, n) istu(m, ev, i, n) end)
	C.rekisteroiHahmo("nouse", function(m, ev) nouse(m, ev) end)
	C.rekisteroiHahmo("makaa", function(m, ev, id, i, n) makaa(m, ev, i, n) end)
	C.rekisteroiHahmo("vierella", function(m, ev, id, i, n) vierella(m, ev, i, n) end)
	C.rekisteroiHahmo("vaella", function(m, ev, id, i) vaella(m, ev, i) end)
	C.rekisteroiHahmo("anim", function(m, ev, id)
		local t = C.soita(m, ev.anim, ev.looppi, ev.animnopeus)
		if t and ev.kesto then C.viive(ev.kesto, function() t:Stop(0.2) end) end
	end)
	C.rekisteroiHahmo("lopeta", function(m, ev) C.lopetaAnim(m, ev.lopeta) end)
	C.rekisteroiHahmo("piilota", function(m, ev) nakyvyys(m, 1, ev.kesto) end)
	C.rekisteroiHahmo("nayta", function(m, ev) nakyvyys(m, 0, ev.kesto) end)
	C.rekisteroiHahmo("hyppaa", function(m, ev, id)
		if ev.ennakko and C.Ilmaisu then
			-- ennakko: kyykistys ennen ponnistusta (hyppy alkaa ennakon verran myöhemmin)
			local ek = type(ev.ennakko) == "number" and ev.ennakko or 0.15
			C.Ilmaisu.poosi(m, "kyykky_kevyt", ek * 0.8, "Sine")
			C.odota(ek)
			if id ~= C.ajoId then return end
		end
		hyppaa(m, ev)
	end)
	C.rekisteroiHahmo("skaala", function(m, ev) skaalaa(m, ev) end)
	C.rekisteroiHahmo("ragdoll", function(m, ev) ragdoll(m, ev) end)
	C.rekisteroiHahmo("pitele", function(m, ev) pitele(m, ev) end)
	C.rekisteroiHahmo("ota", function(m, ev) ota(m, ev) end)
	-- piilota on tällä rivillä esineen parametri, ei hahmon päätoiminto.
	C.rekisteroiHahmo("irrota", function(m, ev) irrota(m, ev) end, { prio = 10 })
	C.parametrit({ "valo", "piilota" })
	C.rekisteroiHahmo("heita", function(m, ev) heita(m, ev) end)
	C.rekisteroiHahmo("hohto", function(m, ev) hohto(m, ev) end)
	C.rekisteroiHahmo("muunnu", function(m, ev) muunnu(m, ev) end)
	C.rekisteroiHahmo("kasvot", function(m, ev) kasvot(m, ev) end)
	C.rekisteroi("joukko", joukko)
	C.parametrit({ "reagoi" })
	C.rekisteroi("sivulliset", function(ev, id) M.sivulliset(ev, id) end)

	C.tarkistaja(function(ev, v)
		if type(ev.kasvot) == "string" and ev.kasvot:match("^[%a_][%w_]*$")
			and not C.K.KASVOT[ev.kasvot] then
			v("kasvot: tuntematon nimi '" .. ev.kasvot .. "' (lisaa oma asset-ID Kirjasto.KASVOT-taulukkoon)")
		end
		if ev.sivulliset ~= nil then
			if not SIVULLISREAKTIOT[ev.reagoi] then v("sivulliset: reagoi on nauraa, henkaisee, taputtaa tai kuvaa") end
			if ev.kesto ~= nil and (type(ev.kesto) ~= "number" or ev.kesto <= 0 or ev.kesto == math.huge) then
				v("sivulliset: kesto on positiivinen sekuntimaara")
			end
			local _, puuttuvat = M.haeSivulliset(ev.sivulliset)
			if #puuttuvat > 0 then v("sivulliset: hahmo tai ryhma puuttuu: " .. table.concat(puuttuvat, ", ")) end
		end
		if ev.kyydissa ~= nil and ev.kyydissa ~= false then
			local o = type(ev.kyydissa) == "string" and C.etsiOsa(ev.kyydissa)
			if not o or not o:IsA("PVInstance") then v("kyydissa: anna mallin tai osan polku") end
		end
		if ev.askelNopeus ~= nil and (type(ev.askelNopeus) ~= "number" or ev.askelNopeus <= 0) then v("askelNopeus: positiivinen luku") end
		if ev.kadet ~= nil and ev.kadet ~= "rauhallinen" then v("kadet: rauhallinen") end
		if ev.pitele and ev.asento and not ({vyotaro=true,kainalo=true,olka=true})[ev.asento] then v("pitele.asento: vyotaro, kainalo tai olka") end
		if ev.hahmo == nil then
			if ev.joukko and not C.hahmo(ev.joukko) then v("joukko: pohjahahmoa '" .. tostring(ev.joukko) .. "' ei löydy") end
			return
		end
		for _, a in ipairs({ "istu", "makaa" }) do
			if type(ev[a]) == "string" and not (C.etsi(ev[a]) or C.etsiOsa(ev[a])) then v(a .. ": '" .. ev[a] .. "' ei löydy") end
			if ev[a] ~= nil and type(ev.asento) == "string" and not C.K.POOSIT[ev.asento] then v(a .. ": tuntematon asento '" .. ev.asento .. "'") end
		end
		if type(ev.vierella) == "string" and not C.hahmo(ev.vierella) then v("vierella: hahmoa '" .. ev.vierella .. "' ei löydy") end
		if ev.vierella ~= nil and ev.puoli ~= nil and not PUOLET[ev.puoli] then
			v("vierella: tuntematon puoli '" .. tostring(ev.puoli) .. "' (oikea, vasen, takana, takana_oikea, takana_vasen)")
		end
		if type(ev.vaella) == "table" then
			for _, x in ipairs(ev.vaella) do
				if type(x) == "string" and not C.etsiMika(x) then v("vaella: pistettä '" .. x .. "' ei löydy") end
			end
		end
		for _, kentta in ipairs({ "kavele", "juokse", "siirra" }) do
			local arvo = ev[kentta]
			if arvo ~= nil then
				for _, n in ipairs(type(arvo) == "table" and arvo or { arvo }) do
					if type(n) == "string" and not (C.etsi(n) or C.etsiOsa(n)) then v(kentta .. ": '" .. n .. "' ei löydy") end
				end
			end
		end
		if type(ev.kaanny) == "string" and ev.kaanny ~= "kamera" and not (C.etsi(ev.kaanny) or C.etsiOsa(ev.kaanny)) then
			v("kaanny: '" .. ev.kaanny .. "' ei löydy")
		end
		if type(ev.kavelytyyli) == "string" and not C.K.KAVELYTYYLIT[ev.kavelytyyli] then v("tuntematon kävelytyyli '" .. ev.kavelytyyli .. "'") end
		if type(ev.ota) == "string" and not C.K.ESINEET[ev.ota] then v("tuntematon esine '" .. ev.ota .. "'") end
		if ev.pitele and not C.etsiOsa(ev.pitele) then v("pitele: '" .. tostring(ev.pitele) .. "' ei löydy") end
		if ev.muunnu and not C.hahmo(ev.muunnu) then v("muunnu: hahmoa '" .. tostring(ev.muunnu) .. "' ei löydy") end
		if type(ev.anim) == "string" and not C.ANIM[ev.anim] and not ev.anim:find("rbxasset") then
			v("tuntematon animaatio '" .. ev.anim .. "' (käytä nimeä tai numeroa)")
		end
	end)
end

return M
