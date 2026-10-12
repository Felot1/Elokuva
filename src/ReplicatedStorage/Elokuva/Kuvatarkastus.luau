-- Otoksen tarkistus renderöidystä kamerasta ja attribuuteilla ohjattava kuvasarja.
local M = {}
local C
local nykyinen, raportti, ilmeet, numero = nil, {}, {}, 0
local irrotetut = {}

function M.nostettu(o) irrotetut[o] = nil end
function M.irrotettu(o,ev)
	irrotetut[o] = not ev.piilota and ev.jatkuvuus ~= false
		and {paikka=o:GetPivot().Position,kuva=numero,aika=C.aika()} or nil
end

function M.nakyvaPiste(p,ohita)
	local x,y = M.projisoi(p,C.cam.CFrame,C.cam.FieldOfView)
	return x ~= nil and math.abs(x) <= 1 and math.abs(y) <= 1
		and not C.Kamera.nakyvaOsuma(C.cam.CFrame.Position,p-C.cam.CFrame.Position,ohita or {})
end

function M.jatkuvuus()
	local rivit = {}
	if C.asetukset.jatkuvuus == false then return rivit end
	for o,d in pairs(irrotetut) do
		if not o.Parent then irrotetut[o]=nil continue end
		if numero <= d.kuva then continue end
		local osat = o:IsA("BasePart") and {o} or o:GetDescendants()
		local nakyy, valo = false,false
		for _,p in ipairs(osat) do
			if p:IsA("BasePart") and p.Transparency < 0.95 and p.LocalTransparencyModifier < 0.95
				and M.nakyvaPiste(p.Position,{o}) then nakyy=true end
		end
		for _,p in ipairs(o:GetDescendants()) do if p:IsA("Light") and p.Enabled then valo=true end end
		if nakyy then
			local ero=(o:GetPivot().Position-d.paikka).Magnitude
			table.insert(rivit,("irrotettu %s (%.2f s) näkyy myöhemmässä kuvassa%s%s"):format(o.Name,d.aika,
				ero>0.5 and (" eri paikassa, siirtymä %.2f nastaa"):format(ero) or "",
				valo and "; valo on päällä" or ""))
		end
	end
	local pisteet=C.kansio("Pisteet")
	local hahmot=C.kansio("Hahmot")
	for _,p in ipairs(pisteet and pisteet:GetDescendants() or {}) do
		if not p:IsA("BasePart") or p.Name:sub(1,5)~="Piilo" then continue end
		if M.nakyvaPiste(p.Position,{pisteet}) then table.insert(rivit,"piilopiste " .. p.Name .. " on kameran näkyvyydessä") end
		for _,m in ipairs(hahmot and hahmot:GetChildren() or {}) do
			local r,head=C.juuri(m),m:FindFirstChild("Head")
			if r and head then
				local ero=r.Position-p.Position
				if Vector3.new(ero.X,0,ero.Z).Magnitude < 1.5 and math.abs(ero.Y)<8
					and head.Transparency<0.95 and head.LocalTransparencyModifier<0.95
					and M.nakyvaPiste(head.Position,{m}) then
					table.insert(rivit,m.Name .. " odottaa pisteessä " .. p.Name .. " mutta näkyy kuvassa")
				end
			end
		end
	end
	return rivit
end
local aktiiviset, viimeKohde = {}, nil

function M.projisoi(piste, cf, fov)
	local p = cf:PointToObjectSpace(piste)
	if p.Z >= -0.1 then return nil end
	local h = -p.Z * math.tan(math.rad(fov) / 2)
	return p.X / (h * 9 / 16), p.Y / h
end

function M.paaKuvassa(head, cf, fov)
	local reunassa = false
	for _, x in ipairs({ -0.5, 0.5 }) do
		for _, y in ipairs({ -0.5, 0.5 }) do
			for _, z in ipairs({ -0.5, 0.5 }) do
				local p = head.CFrame * Vector3.new(x * head.Size.X, y * head.Size.Y, z * head.Size.Z)
				local nx, ny = M.projisoi(p, cf, fov)
				if not nx or math.abs(nx) > 1 or math.abs(ny) > 1 then return false, true end
				if math.abs(nx) > 0.9 or math.abs(ny) > 0.9 then reunassa = true end
			end
		end
	end
	return true, reunassa
end

local function kohteet(ev)
	local k = type(ev.kamera) == "table" and ev.kamera or {}
	local nimet = ev.kuvakohteet or k.kohde or ev.seuraa or ev.kiertaa or ev.katso
	local lista = {}
	for _, ehdokas in ipairs(nimet and C.hahmot(nimet) or {}) do
		-- C.hahmo hyväksyy myös suoran Instance-viitteen. Rajataan
		-- oikeisiin hahmoihin, jotta BasePart ei joudu Head-tarkastukseen.
		if ehdokas:IsA("Model") and ehdokas:FindFirstChildOfClass("Humanoid") then
			table.insert(lista, ehdokas)
		end
	end
	local esineet = {}
	-- Kuvakohteet voivat nyt olla myos yksittaisia todellisia BasePart/Model-
	-- esineita. Ne eivat ole "puuttuvia paahahmoja" eika niille ole paata.
	for _, nimi in ipairs(type(nimet) == "table" and nimet or (nimet ~= nil and { nimet } or {})) do
		local osuma = C.etsiMika(nimi)
		if typeof(osuma) == "Instance" and (osuma:IsA("BasePart") or osuma:IsA("Model"))
			and not (osuma:IsA("Model") and osuma:FindFirstChildOfClass("Humanoid")) then
			table.insert(esineet, osuma)
		end
	end
	if #lista > 0 or #esineet > 0 then
		if #lista > 0 then viimeKohde=lista[1] end
		return lista, false, esineet
	end
	-- Suosi viimeisen 2 s aktiivista keskushahmoa. Varavalinnan havainnot ovat INFO-tasoa.
	local ehdokkaat = {}
	local fo = C.kansio("Hahmot")
	for _, m in ipairs(fo and fo:GetChildren() or {}) do
		local head = m:FindFirstChild("Head")
		if aktiiviset[m] and C.aika() - aktiiviset[m] <= 2
			and head and head.Transparency < 0.5 and head.LocalTransparencyModifier < 0.5 then
			local p = C.cam.CFrame:PointToObjectSpace(head.Position)
			if p.Z < -0.1 and p.Magnitude < 60 then
				table.insert(ehdokkaat, { m=m, pisteet=math.abs(p.X/-p.Z) + math.abs(p.Y/-p.Z) + p.Magnitude*0.01 })
			end
		end
	end
	table.sort(ehdokkaat, function(a,b) return a.pisteet < b.pisteet end)
	if #ehdokkaat>0 then
		viimeKohde=ehdokkaat[1].m
	elseif not (viimeKohde and viimeKohde.Parent and viimeKohde:FindFirstChild("Head") and viimeKohde.Head.Transparency<0.5 and viimeKohde.Head.LocalTransparencyModifier<0.5 and M.nakyvaPiste(viimeKohde.Head.Position,{viimeKohde})) then
		viimeKohde=nil
		local paras=math.huge
		for _,m in ipairs(fo and fo:GetChildren() or {}) do
			local h=m:FindFirstChild("Head")
			if h and h.Transparency<0.5 and h.LocalTransparencyModifier<0.5 and M.nakyvaPiste(h.Position,{m}) then
				local d=(h.Position-C.cam.CFrame.Position).Magnitude
				if d<paras then viimeKohde,paras=m,d end
			end
		end
	end
	if viimeKohde then table.insert(lista,viimeKohde) end
	return lista, true, esineet
end

local function esineenKehys(o)
	if o:IsA("BasePart") then return o.CFrame, o.Size end
	if o:IsA("Model") then
		local ok, cf, koko = pcall(function() return o:GetBoundingBox() end)
		if ok then return cf, koko end
	end
	return nil, nil
end

function M.tarkista(ev, alku)
	alku = alku or (nykyinen and nykyinen.alku) or C.aika()
	local rivit, nimet = {}, {}
	local lista, arvio, esineet = kohteet(ev)
	for _, o in ipairs(esineet or {}) do
		table.insert(nimet, o.Name)
		local cf, koko = esineenKehys(o)
		if not cf then
			table.insert(rivit, o.Name .. ": esineella ei ole naytettavaa BasePart-kehysta")
		else
			local sisalla, nahty = true, false
			for _, sx in ipairs({ -0.5, 0.5 }) do
				for _, sy in ipairs({ -0.5, 0.5 }) do
					for _, sz in ipairs({ -0.5, 0.5 }) do
						local p = cf * Vector3.new(sx*koko.X, sy*koko.Y, sz*koko.Z)
						local nx, ny = M.projisoi(p, C.cam.CFrame, C.cam.FieldOfView)
						if nx and math.abs(nx) <= 1 and math.abs(ny) <= 1 then nahty = true end
						if not nx or math.abs(nx) > 1 or math.abs(ny) > 1 then sisalla = false end
					end
				end
			end
			if not nahty then table.insert(rivit, o.Name .. ": esine ei nay 9:16-kuvassa")
			elseif not sisalla then table.insert(rivit, o.Name .. ": esine rajautuu osittain 9:16-kuvan ulkopuolelle") end
		end
	end
	for _, m in ipairs(lista) do
		table.insert(nimet,m.Name)
		local head = m:FindFirstChild("Head")
		if not head then table.insert(rivit,m.Name .. ": pää puuttuu") continue end
		local sisalla, reuna = M.paaKuvassa(head,C.cam.CFrame,C.cam.FieldOfView)
		if not sisalla then table.insert(rivit,m.Name .. ": pää rajautuu 9:16-kuvan ulkopuolelle")
		elseif reuna then table.insert(rivit,m.Name .. ": pää on 9:16-kuvan reunassa") end
		local suunta = head.Position-C.cam.CFrame.Position
		local pisteet = { head.Position }
		for _, x in ipairs({ -0.4, 0.4 }) do
			for _, y in ipairs({ -0.4, 0.4 }) do
				table.insert(pisteet, head.CFrame * Vector3.new(x*head.Size.X,y*head.Size.Y,-0.5*head.Size.Z))
			end
		end
		local peitossa, este = 0, nil
		for _, piste in ipairs(pisteet) do
			local osuma = C.Kamera.nakyvaOsuma(C.cam.CFrame.Position,piste-C.cam.CFrame.Position,{m})
			if osuma then peitossa+=1 este=este or osuma.Instance end
		end
		if este then
			table.insert(rivit,m.Name .. (peitossa < #pisteet and ": pää osittain peitossa: " or ": päätä peittää ") .. este:GetFullName())
		end
		if ilmeet[m] and ilmeet[m] >= alku-1 and suunta.Magnitude > 0.01 and head.CFrame.LookVector:Dot(-suunta.Unit) < -0.1 then
			table.insert(rivit,m.Name .. ": ilme ei näy, kasvot ovat poispäin kamerasta")
		end
	end
	if #lista == 0 and #(esineet or {}) == 0 then table.insert(rivit,"päähahmoa ei voitu päätellä; anna kuvakohteet") end
	if arvio then for i,rivi in ipairs(rivit) do rivit[i]="INFO: "..rivi end end
	return rivit, nimet, arvio
end

local function julkaise(otos, lyhyt)
	if otos.tehty then return end
	otos.tehty = true
	local rivit, nimet, arvio = M.tarkista(otos.ev,otos.alku)
	for _,s in ipairs(M.jatkuvuus()) do table.insert(rivit,s) end
	if lyhyt then table.insert(rivit,"seuraava leikkaus tuli ennen 0.3 s tarkistushetkeä") end
	local nimi = type(otos.ev.kamera)=="string" and otos.ev.kamera or "suhteutettu/seuranta"
	local huomio = #rivit > 0 and table.concat(rivit,"; ") or "OK"
	local rivi = ("| %d | %.2f | %.2f | %s | %s%s | %s |"):format(otos.n,otos.alku,C.aika(),nimi,
		table.concat(nimet,", "),arvio and " (päätelty)" or "",huomio):gsub("[\r\n]"," ")
	table.insert(raportti,rivi)
	local txt = "# Kamerakuvaraportti\n\n| Kuva | Leikkaus | Tarkistus | Kamera | Hahmot/kohteet | Tulos |\n|---|---|---|---|---|---|\n"
		.. table.concat(raportti,"\n")
	workspace:SetAttribute("ElokuvaKuvaraportti",txt)
	workspace:SetAttribute("ElokuvaKuvaNumero",otos.n)
	workspace:SetAttribute("ElokuvaKuvaAika",C.aika())
	local varoitus=false
	for _,r in ipairs(rivit) do if r:sub(1,5)~="INFO:" then varoitus=true end end
	if varoitus then warn("Elokuva VAROITUS kuva "..otos.n..": "..huomio)
	elseif #rivit>0 then print("Elokuva INFO kuva "..otos.n..": "..huomio) end
end

function M.estaaRivin(ev)
	return C.kaynnissa and workspace:GetAttribute("ElokuvaKuvasarja") == true and nykyinen and not nykyinen.vapaa and C.onKameranvaihto(ev)
end

function M.tallennaTila()
	return { nykyinen = nykyinen and table.clone(nykyinen), raportti = table.clone(raportti),
		ilmeet = table.clone(ilmeet), numero = numero, irrotetut = table.clone(irrotetut),
		aktiiviset = table.clone(aktiiviset), viimeKohde = viimeKohde }
end
function M.palautaTila(s)
	nykyinen, raportti, ilmeet, numero = s.nykyinen, s.raportti, s.ilmeet, s.numero
	irrotetut, aktiiviset, viimeKohde = s.irrotetut, s.aktiiviset, s.viimeKohde
end

function M.rajaaAskel(dts)
	if C.kaynnissa and workspace:GetAttribute("ElokuvaKuvasarja") == true and nykyinen and not nykyinen.vapaa then
		return math.min(dts,math.max(0,nykyinen.alku+0.3-C.aika()))
	end
	return dts
end

function M.init(c)
	C=c
	C.parametrit({"kuvakohteet","jatkuvuus","automaattiIstuin"})
	C.tarkistaja(function(ev,v)
		if ev.kuvakohteet ~= nil then
			for _,nimi in ipairs(type(ev.kuvakohteet)=="table" and ev.kuvakohteet or {ev.kuvakohteet}) do
					local kohde = C.etsiMika(nimi)
					if not (typeof(kohde) == "Instance"
						and (kohde:IsA("BasePart") or kohde:IsA("Model"))) then
						v("kuvakohteet: hahmoa tai osaa/mallia '" .. tostring(nimi) .. "' ei löydy")
					end
			end
		end
	end)
	C.kun("rivi",function(ev)
		if ev.hahmo then
			for _,m in ipairs(C.hahmot(ev.hahmo)) do
				aktiiviset[m] = C.aika()
				if ev.ilme ~= nil then ilmeet[m] = ev.ilme ~= false and C.aika() or nil end
			end
		end
	end)
	C.kun("leikkaus",function(ev)
		if nykyinen and not nykyinen.tehty and C.asetukset.kuvatarkastus ~= false then julkaise(nykyinen,true) end
		numero+=1
		nykyinen={ev=ev,alku=C.aika(),n=numero}
	end)
	C.kun("kuvanJalkeen",function()
		local sarja = workspace:GetAttribute("ElokuvaKuvasarja") == true
		if workspace:GetAttribute("ElokuvaKuvasarjaSeuraava") then
			workspace:SetAttribute("ElokuvaKuvasarjaSeuraava",nil)
			if nykyinen and nykyinen.odottaa then
				nykyinen.vapaa,nykyinen.odottaa=true,false
				C.sulata()
			end
		end
		if nykyinen and nykyinen.odottaa and not sarja then nykyinen.vapaa,nykyinen.odottaa=true,false C.sulata() end
		if nykyinen and not nykyinen.tehty and C.aika()+1e-6 >= nykyinen.alku+0.3 then
			if C.asetukset.kuvatarkastus ~= false or sarja then julkaise(nykyinen,false) else nykyinen.tehty=true end
			if sarja then
				nykyinen.odottaa=true
				C.jaadyta()
				workspace:SetAttribute("ElokuvaKuvasarjaValmis",C.seuraavaKameranvaihto()==nil)
			end
		end
	end)
	C.kun("palauta",function()
		nykyinen,raportti,ilmeet,numero=nil,{},{},0
		irrotetut={}
		table.clear(aktiiviset)
		viimeKohde=nil
		for _,n in ipairs({"ElokuvaKuvaraportti","ElokuvaKuvaNumero","ElokuvaKuvaAika","ElokuvaKuvasarjaSeuraava","ElokuvaKuvasarjaValmis"}) do
			workspace:SetAttribute(n,nil)
		end
	end)
end

return M
