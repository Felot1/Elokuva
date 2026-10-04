-- Edit-arviot: nimetyt kameraosat ja aikajanan liikevektorit. Ei muuta kohtausta.
local M={}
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
