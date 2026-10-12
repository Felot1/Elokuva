-- Edit-arviot: nimetyt kameraosat ja aikajanan liikevektorit. Ei muuta kohtausta.
local M={}
-- Kuvarytmin mittaus on erillinen vanhoista 1,5 s otosvaroituksista.
local KAMERAN_LIIKKEET = {
	pushIn=true, pullOut=true, kaariajo=true, whipPan=true, dollyZoom=true,
	vertigo=true, ajo=true, liike=true, rata=true, kiertaa=true,
	seuranta=true, pyyhkaisy=true,
}

local function annettu(arvo)
	return arvo ~= nil and arvo ~= false and arvo ~= 0
end

local function hahmonimet(C, kohde)
	local nimet = {}
	if kohde == nil or kohde == false then return nimet end
	if type(kohde) == "table" then
		for _, nimi in ipairs(kohde) do
			for m in pairs(hahmonimet(C, nimi)) do nimet[m] = true end
		end
		return nimet
	end
	local ok, loydot = pcall(C.hahmot, kohde)
	if ok and type(loydot) == "table" then
		for _, m in ipairs(loydot) do nimet[m] = true end
	end
	return nimet
end

local function liittyy(nimet, C, kohde)
	if kohde == nil then return false end
	for m in pairs(hahmonimet(C, kohde)) do
		if nimet[m] then return true end
	end
	return false
end

local function kohteenLiike(C, lista, alku, loppu, kohteet)
	if next(kohteet) == nil then return false end
	for _, r in ipairs(lista) do
		if not r.ohita then
			local ev = r.ev or r
			local t = tonumber(ev.t)
			if t and t < loppu and t + math.max(0, tonumber(ev.kesto) or 0) >= alku
				and (annettu(ev.kavele) or annettu(ev.juokse) or annettu(ev.hyppaa))
				and liittyy(kohteet, C, ev.hahmo) then
				return true
			end
		end
	end
	return false
end

local function kameraLiike(lista, alku, loppu)
	for _, x in ipairs(lista) do
		local ev = x.ev or x
		if not x.ohita and ev.hahmo == nil and type(ev.t) == "number"
			and ev.t >= alku and ev.t < loppu then
			for nimi in pairs(KAMERAN_LIIKKEET) do
				if annettu(ev[nimi]) then return true end
			end
			if type(ev.kamera) == "string" and (tonumber(ev.liuku) or 0) > 0 then return true end
		end
	end
	return false
end

local function tahallinenStaattinen(lista, alku, loppu)
	for _, x in ipairs(lista) do
		local ev = x.ev or x
		if not x.ohita and type(ev.t) == "number" and ev.t >= alku and ev.t < loppu
			and ev.hahmo == nil and ev.drift == false then return true end
	end
	return false
end

local function kameraosanRajaus(C, ev)
	if type(ev.kamera) ~= "string" then return "tuntematon" end
	local ok, osa = pcall(C.etsiMika, ev.kamera)
	if not ok or not osa or not osa:IsA("BasePart") then return "tuntematon" end
	local kohde = ev.katso or ev.seuraa or ev.kuvakohteet
	if type(kohde) == "table" then kohde = kohde[1] end
	if not kohde then return "tuntematon" end
	local okK, kohdeOlio = pcall(C.etsiMika, kohde)
	if not okK or not kohdeOlio then return "tuntematon" end
	local okP, p = pcall(C.paikka, kohdeOlio)
	if not okP or typeof(p) ~= "Vector3" then return "tuntematon" end
	local d = (p - osa.Position).Magnitude
	if d <= 0 then return "tuntematon" end
	local fov = tonumber(ev.fov) or tonumber(C.asetukset and C.asetukset.fov) or 70
	if fov <= 0 or fov >= 180 then return "tuntematon" end
	local korkeus = 2 * d * math.tan(math.rad(fov) / 2) / 5
	local rajaukset = C.Kamera and C.Kamera.RAJAUS or {}
	local paras, ero = nil, math.huge
	for nimi, r in pairs(rajaukset) do
		if type(r.h) == "number" and math.abs(r.h - korkeus) < ero then
			paras, ero = nimi, math.abs(r.h - korkeus)
		end
	end
	return paras or "tuntematon"
end

local function rajaus(C, ev)
	if type(ev.kamera) == "table" then
		if ev.kamera.pov then return "pov" end
		if ev.kamera.yli then return "yli" end
		local nimi = ev.kamera.rajaus
		if type(nimi) == "string" and C.Kamera and C.Kamera.RAJAUS[nimi] then return nimi end
		return "tuntematon"
	end
	return kameraosanRajaus(C, ev)
end

local function pohjanRajat(C, pohja)
	local rajat = { liikeOsuus=0.5, staattinenMax=3, samaRajausMax=2, koukku=2, lyhytMediaani=1 }
	local tyylit = C.K and C.K.TYYLIPOHJAT or {}
	local spec = pohja
	if type(spec) == "string" then spec = tyylit[spec] end
	if spec == nil then spec = tyylit.foxblox end
	if type(spec) == "table" then
		for nimi in pairs(rajat) do
			if type(spec[nimi]) == "number" then rajat[nimi] = spec[nimi] end
		end
	end
	if rajat.liikeOsuus > 1 then rajat.liikeOsuus /= 100 end
	return rajat
end

function M.kuvarytmi(C, lista, pituus, pohja)
	local out, otokset, raja = {}, {}, pohjanRajat(C, pohja)
	-- Ei muuteta alkuperaista kaikkien rivien listaa.
	for i, x in ipairs(lista or {}) do
		local ev = x.ev or x
		if not x.ohita and type(ev.t) == "number" and C.onKameranvaihto(ev) then
			table.insert(otokset, { alku=ev.t, jarjestys=i, ev=ev, rajaus=rajaus(C, ev) })
		end
	end
	table.sort(otokset, function(a,b)
		return a.alku == b.alku and a.jarjestys < b.jarjestys or a.alku < b.alku
	end)
	local loppuaika = tonumber(pituus) or 0
	for _, x in ipairs(lista or {}) do
		local ev = x.ev or x
		if not x.ohita and type(ev.t) == "number" then
			loppuaika = math.max(loppuaika, ev.t + math.max(0, tonumber(ev.kesto) or 0))
		end
	end
	-- Perakkaiset saman aikaleiman kamerat: viimeinen korvaa edellisen.
	local erotellut = {}
	for _, o in ipairs(otokset) do
		if #erotellut > 0 and o.alku == erotellut[#erotellut].alku then
			erotellut[#erotellut] = o
		else
			table.insert(erotellut, o)
		end
	end
	otokset = erotellut
	local kestot, liikkuuN, liikeAlussa = {}, 0, false
	local liikkumattomat = {}
	local samanMaara, edellinenRajaus = 0, nil
	local huippuja = 0
	local function varo(t, s) table.insert(out, ("VAROITUS t=%.2f: %s"):format(t, s)) end
	for i, o in ipairs(otokset) do
		local ev = o.ev
		o.loppu = math.max(o.alku, i < #otokset and otokset[i+1].alku or loppuaika)
		o.kesto = o.loppu - o.alku
		table.insert(kestot, o.kesto)
		local kameraLiikkuu = kameraLiike(lista, o.alku, o.loppu)
		local k = type(ev.kamera) == "table" and ev.kamera or {}
		local seuraa = annettu(ev.seuraa) or k.seuraa == true or (k.pov and k.seuraa ~= false)
		local kohteet = hahmonimet(C, ev.kuvakohteet or k.kohde or k.yli or k.pov or ev.seuraa)
		local kohdeLiikkuu = seuraa and kohteenLiike(C, lista, o.alku, o.loppu, kohteet) or false
		-- Kamera.seuraa / ev.seuraa on liiketta vain, jos seurattava hahmo todella liikkuu.
		o.liikkuu = kameraLiikkuu or kohdeLiikkuu
		if o.liikkuu then liikkuuN += 1 end
		if o.alku < 2 and o.loppu > 0 and o.liikkuu then liikeAlussa = true end
		local tarkoituksellaPaikallaan = tahallinenStaattinen(lista, o.alku, o.loppu)
		if not o.liikkuu then table.insert(liikkumattomat, o.alku) end
		if not o.liikkuu and not tarkoituksellaPaikallaan and o.kesto > raja.staattinenMax then
			varo(o.alku, ("otos %.2f s ilman tarkoituksellista liiketta ylittaa tyylipohjan %.2f s"):format(
				o.kesto, raja.staattinenMax))
		end
		-- Tuntematon rajaus katkaisee saman rajauksen putken.
		if o.rajaus == "tuntematon" then
			samanMaara, edellinenRajaus = 0, nil
		else
			samanMaara = o.rajaus == edellinenRajaus and samanMaara+1 or 1
			edellinenRajaus = o.rajaus
			if samanMaara == raja.samaRajausMax+1 then
				varo(o.alku, ("sama rajaus '%s' %d kertaa perakkain"):format(o.rajaus, samanMaara))
			end
		end
	end
	-- Huippu voidaan merkitä myös hahmo-/ääniriville kesken kameraotoksen.
	for _, x in ipairs(lista or {}) do
		local ev = x.ev or x
		if not x.ohita and ev.huippu == true and type(ev.t) == "number" then
			huippuja += 1
			local indeksi = nil
			for i, o in ipairs(otokset) do
				if o.alku <= ev.t and ev.t < o.loppu then indeksi = i break end
			end
			if indeksi then
				local o = otokset[indeksi]
				local ed = indeksi > 1 and otokset[indeksi-1].rajaus or nil
				local seuraava = indeksi < #otokset and otokset[indeksi+1].rajaus or nil
				if o.rajaus ~= "tuntematon" and (o.rajaus == ed or o.rajaus == seuraava) then
					varo(ev.t, "huippuhetken rajaus on sama kuin naapurikuvassa")
				end
				if not o.liikkuu then varo(ev.t, "huippuhetkesta puuttuu tarkoituksellinen kameran tai kohdehahmon liike") end
			else
				varo(ev.t, "huippuhetkea ei voi verrata kameraotokseen")
			end
		end
	end
	table.sort(kestot)
	local mediaani = 0
	if #kestot > 0 then
		if #kestot % 2 == 1 then
			mediaani = kestot[math.ceil(#kestot/2)]
		else
			mediaani = (kestot[#kestot/2] + kestot[#kestot/2+1])/2
		end
	end
	local osuus = #otokset > 0 and liikkuuN/#otokset or 0
	table.insert(out, 1, ("KUVARYTMI: %d otosta, mediaani %.2f s, tarkoituksellinen liike %d/%d (%.0f %%, tavoite ≥ %.0f %%)"):format(
		#otokset, mediaani, liikkuuN, #otokset, osuus*100, raja.liikeOsuus*100))
	if #otokset > 0 and osuus < raja.liikeOsuus then
		local ajat = {}
		for i = 1, math.min(6,#liikkumattomat) do
			table.insert(ajat, ("%.2f"):format(liikkumattomat[i]))
		end
		varo(0, ("tarkoituksellinen liikeosuus %.0f%% alle tyylipohjan %.0f%%; liikkumattomat otokset t=%s"):format(
			osuus*100, raja.liikeOsuus*100, table.concat(ajat, ", ")))
	end
	local koukkuLiikkuu = liikeAlussa
	for _, x in ipairs(lista or {}) do
		local ev = x.ev or x
		if not x.ohita and type(ev.t) == "number" and ev.t < raja.koukku and ev.t + math.max(0, tonumber(ev.kesto) or 0) >= 0
			and ev.hahmo and (annettu(ev.kavele) or annettu(ev.juokse) or annettu(ev.hyppaa)
				or annettu(ev.ele) or annettu(ev.poosi)) then
			koukkuLiikkuu = true
		end
	end
	if loppuaika > 0 and not koukkuLiikkuu then
		varo(0, ("koukku 0-%.1f s ilman kameran tai hahmon liiketta"):format(raja.koukku))
	end
	if #otokset > 0 and otokset[1].rajaus == "erlahi" then
		table.insert(out, "INFO: ensikosketus on erlahi; nayta katsojalle heti tarinan tilanne")
	end
	if huippuja == 0 then table.insert(out, "INFO: huippuhetkea ei ole merkitty (huippu=true)") end
	if #otokset > 0 and mediaani < raja.lyhytMediaani then
		table.insert(out, ("INFO: otosten mediaani %.2f s on lyhyt; varmista luettavuus"):format(mediaani))
	end
	return out
end

function M.tarkista(C,lista)
	local out,paikat,liikkeet={}, {}, {}
	local kopiot = {} for _, x in ipairs(lista) do table.insert(kopiot,table.clone(x)) end
	lista=kopiot C.ajoitaSiirrot(lista)
	local kamera,otos,poosit=nil,0,{}
	local kuvassa = {}
	local function paikka(k)
		if typeof(k)=="Vector3" then return k end
		if typeof(k)=="CFrame" then return k.Position end
		return C.paikka(C.etsiMika(k))
	end
	local function varoita(t,s) table.insert(out,("VAROITUS t=%.2f: %s"):format(t,s)) end
	-- Aikajanan ennakkoarvio: vain kuvan kohteen liike lasketaan, taustahahmo ei hiljennä varoitusta.
	for i, x in ipairs(lista) do
		local ev=x.ev
		if x.ohita or not C.onKameranvaihto(ev) then continue end
		local loppu=ev.t+(tonumber(ev.kesto) or 0)
		for j=i+1,#lista do
			local e=lista[j].ev
			loppu=math.max(loppu,e.t+(tonumber(e.kesto) or 0))
			if C.onKameranvaihto(e) and e.t>ev.t then loppu=e.t break end
		end
		local k=type(ev.kamera)=="table" and ev.kamera or {}
		local nimet=ev.kuvakohteet or k.kohde or ev.seuraa or ev.seuranta or ev.kiertaa
		local kohteet={} for _,m in ipairs(nimet and C.hahmot(nimet) or {}) do kohteet[m]=true end
		local liikkuu=(C.Kamera.elo(C.asetukset,ev)>0) or ev.liike or ev.ajo or ev.kaariajo or ev.pushIn or ev.pullOut or ev.dollyZoom or ev.vertigo or ev.rata or ev.kiertaa or ev.whipPan or (ev.liuku or 0)>0
		for _, y in ipairs(lista) do
			local e=y.ev
			if e.t>=loppu or e.t+(tonumber(e.kesto) or 0)<ev.t then continue end
			if e.hahmo and (e.kavele or e.juokse or e.hyppaa or e.ele or e.kyydissa or (e.poosi and e.t>ev.t)) then
				for _,m in ipairs(C.hahmot(e.hahmo)) do if kohteet[m] then liikkuu=true end end
			elseif not e.hahmo and (e.ajo or e.liike or e.pushIn or e.pullOut or e.whipPan) then liikkuu=true end
		end
		if loppu-ev.t>1.5 and not liikkuu then varoita(ev.t,("otos %.2f s ilman kameran tai nimetyn kohteen liikettä; lisää kameraElo/liike (Edit-arvio)"):format(loppu-ev.t)) end
	end
	for _,x in ipairs(lista) do
		local ev,t=x.ev,x.ev.t
		if x.ohita or type(t)~="number" then continue end
		if C.onKameranvaihto(ev) then
			poosit,otos={},t
			kuvassa = {}
			local k=type(ev.kamera)=="table" and ev.kamera or {}
			local nimet=ev.kuvakohteet or k.kohde or ev.seuraa or ev.seuranta
			for _,m in ipairs(nimet and C.hahmot(nimet) or {}) do kuvassa[m]=true end
			local o=type(ev.kamera)=="string" and C.etsiMika(ev.kamera)
			kamera=o and o:IsA("BasePart") and o.CFrame or nil
			for nimi,d in pairs(liikkeet) do
				if kamera and t<d.loppu then
					local merkki=d.suunta:Dot(kamera.RightVector)
					if d.ruutu and math.abs(merkki)>0.15 and math.abs(d.ruutu)>0.15 and merkki*d.ruutu<0 then
						varoita(t,nimi..": liikkeen ruutusuunta vaihtuu leikkauksessa (180°-sääntö, Edit-arvio kameraosista)")
					end
					d.ruutu=merkki
				else d.ruutu=nil end
			end
		end
		for _,m in ipairs(ev.hahmo and C.hahmot(ev.hahmo) or {}) do
			local nimi=m.Name
			if ev.katse and kuvassa[m] then
				local suunta=C.juuri(m) and C.juuri(m).CFrame.LookVector
				local kohde=paikka(ev.katse)
				local p=paikat[nimi] or C.paikka(m)
				if suunta and kohde and p and (kohde-p):Dot(suunta)<0 then
					varoita(t,nimi..": katseen kohde on yli 90 astetta takana; käytä raja=45, vartalo=false ja tarkista kasvot kuvasta (Edit-arvio)")
				end
			end
			if ev.poosi and ev.poosi~=false then
				poosit[nimi]=(poosit[nimi] or 0)+1
				-- Myös viimeinen otos, jolle ei tule seuraavaa leikkausta.
				if poosit[nimi]==2 and t-otos<2 then varoita(t,nimi..": toinen poosinvaihto kahden sekunnin sisällä leikkauksesta; harkitse yhtä käsipoosia") end
			end
			local kohde=ev.siirra or ev.kavele or ev.juokse
			if kohde then
				local r=C.juuri(m)
				local alku=paikat[nimi] or (r and r.Position)
				local pisteet=type(kohde)=="table" and kohde or {kohde}
				local loppu=paikka(pisteet[#pisteet])
				if alku and loppu then
					local d=Vector3.new(loppu.X-alku.X,0,loppu.Z-alku.Z)
					if not ev.siirra and d.Magnitude>0.1 then
						liikkeet[nimi]={suunta=d.Unit,loppu=t+(ev.kesto or d.Magnitude/(ev.nopeus or (ev.juokse and 16 or 8))),ruutu=kamera and d.Unit:Dot(kamera.RightVector)}
					else liikkeet[nimi]=nil end
					paikat[nimi]=loppu
				end
			end
		end
	end
	return out
end
return M
