-- Edit-arviot: nimetyt kameraosat ja aikajanan liikevektorit. Ei muuta kohtausta.
local M={}
function M.tarkista(C,lista)
	local out,paikat,liikkeet={}, {}, {}
	lista=table.clone(lista) C.jarjestaRivit(lista)
	local kamera,otos,poosit=nil,0,{}
	local function paikka(k)
		if typeof(k)=="Vector3" then return k end
		if typeof(k)=="CFrame" then return k.Position end
		return C.paikka(C.etsiMika(k))
	end
	local function varoita(t,s) table.insert(out,("VAROITUS t=%.2f: %s"):format(t,s)) end
	for _,x in ipairs(lista) do
		local ev,t=x.ev,x.ev.t
		if x.ohita or type(t)~="number" then continue end
		if C.onKameranvaihto(ev) then
			poosit,otos={},t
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
