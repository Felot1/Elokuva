-- Äänisuunnitelma kohtausajassa. CSV ei lataa ääniä eikä koske lavasteeseen.
local M={}
local C

function M.kentta(s)
	s=tostring(s or ""):gsub("[\r\n]"," ")
	if s:find('[;\"]') then return '"'..s:gsub('"','""')..'"' end
	return s
end

function M.luo(kohtaus, opt)
	opt=opt or {}
	local whooshEnnen = opt.whooshEnnen == nil and 0.02 or tonumber(opt.whooshEnnen)
	assert(whooshEnnen and whooshEnnen == whooshEnnen and math.abs(whooshEnnen) < math.huge,
		"äänilista: whooshEnnen pitää olla äärellinen luku")
	whooshEnnen = math.max(0, whooshEnnen)
	local vanha=C.asetukset
	C.asetukset=kohtaus.asetukset or {}
	local ok,lista=pcall(C.kaikkiRivit,kohtaus)
	C.asetukset=vanha
	if not ok then error(lista) end
	table.sort(lista,function(a,b) if a.ev.t==b.ev.t then return a.n<b.n end return (tonumber(a.ev.t) or math.huge)<(tonumber(b.ev.t) or math.huge) end)
	local out,nahty,paikat,liikkeet={}, {}, {}, {}
	local function lisaa(t,d,n,h,huomio)
		if type(t)~="number" or t~=t or math.abs(t)==math.huge then error("äänilista: ratkaisematon tai virheellinen t") end
		d=math.max(0,tonumber(d) or 0)
		if d~=d or d==math.huge then error("äänilista: virheellinen kesto") end
		local r={t=t,d=d,n=n,h=h,huomio=huomio or "",jarj=#out+1}
		local key=table.concat({t,d,n,h,r.huomio},"|")
		if not nahty[key] then nahty[key]=true table.insert(out,r) end
		return r
	end
	local V=C.K.AANIVIHJEET
	for _,x in ipairs(lista) do
		local ev=x.ev
		if x.ohita then continue end
		local t=ev.t
		if type(t)~="number" then error("äänilista: tarkista rivin "..tostring(x.n).." ajoitus") end
		local h=type(ev.hahmo)=="table" and table.concat(ev.hahmo,", ") or tostring(ev.hahmo or ev.osa or "kuva")
		local function cue(n,search,d,note) return lisaa(t,d,n,ev.aaniHaku or search,h..(note and "; "..note or "")) end
		local function whoosh(n,search,d,note)
			local alku = math.max(0, t - whooshEnnen)
			return lisaa(alku,d,n,ev.aaniHaku or search,
				h.."; todellinen kuvanmuutosaika "..("%.3f"):format(t).." s"..
				(note and "; "..note or ""))
		end
		if ev.aani~=nil and ev.aani~=false and ev.aani~="pois" then
			cue("aani: "..tostring(ev.aani),V.aani[ev.aani] or "sound effect",ev.pituus,
				ev.pituus and "kohtauksen äänirivi" or "kohtauksen äänirivi; kesto ei määritelty")
		end
		for _,kentta in ipairs({"reaktio","ilme","ele","efekti"}) do
			local s=type(ev[kentta])=="string" and V[kentta][ev[kentta]]
			if s and not (kentta=="ilme" and (ev.aani or ev.aaniVihje)) then cue(kentta..": "..ev[kentta],s,ev.kesto) end
		end
		if ev.sivulliset and V.sivulliset and V.sivulliset[ev.reagoi] then
			local hahmot = C.Keho and C.Keho.haeSivulliset(ev.sivulliset) or {}
			cue("sivulliset: "..ev.reagoi, V.sivulliset[ev.reagoi], ev.kesto or 1.2,
				#hahmot.." sivullista; reaktiot alkavat satunnaisesti 0–0.25 s sisalla"
					..(ev.reagoi=="kuvaa" and "; puhelimen nosto vain jos puhelin on hahmolla" or ""))
		end
		if ev.ravista then cue("ovi / ravistus","door rattle, handle shake",tonumber(ev.ravista) or ev.kesto) end
		if ev.sammuta then cue("valo pois","light switch off, electrical click",0) end
		if ev.sytyta then cue("valo päälle","light switch on, fluorescent buzz",0) end
		if ev.pudota or ev.ragdoll==true or ev.heita then cue("putoaminen","object drop, body fall, thud",0,"alku; sovita osuma kuvaan") end
		if ev.hyppaa then cue("hyppy","cartoon jump, boing",ev.kesto) end
		if ev.whipPan then
			local kesto=ev.kesto or 0.25
			whoosh("whipPan", "whoosh, fast swish", kesto,
				"huippu "..("%.3f"):format(t+kesto/2).." s (t+kesto/2)")
		elseif ev.siirtyma or ev.pyyhkaisy then
			whoosh("siirtymä: "..tostring(ev.siirtyma or ev.pyyhkaisy),"whoosh transition",ev.kesto)
		end
		if ev.dollyZoom or ev.vertigo then
			cue(ev.dollyZoom and "dollyZoom" or "vertigo", "riser, tension swell", ev.kesto or 1.2)
		end
		if ev.pullOut then cue("pullOut", "reveal sting", 0.25, "paljastuksen alku") end
		if ev.zoomi and ev.zoomi~=1 then cue("kamera-isku","camera zoom impact, bass hit",ev.kesto or 0.12) end
		if ev.heilunta then cue("kameran tärähdys","camera shake, rumble impact",ev.kesto) end
		if ev.rajahdys then cue("räjähdys","explosion",ev.kesto) end
		if ev.valikortti then cue("välikortti","time skip transition",0,tostring(ev.valikortti)) end
		if ev.teksti and ev.pop then cue("teksti","text pop",0) end
		if ev.viesti then cue("viesti","message notification",0,tostring(ev.viesti)) end
		if ev.ota then cue("esine käteen","item pickup, cloth foley",0) end
		if ev.aaniVihje then cue("äänivihje","foley sound effect",ev.kesto,ev.aaniVihje) end
		local nimet=type(ev.hahmo)=="table" and ev.hahmo or ev.hahmo and {ev.hahmo} or {}
		for _,nimi in ipairs(nimet) do
			local kohde=ev.siirra or ev.kavele or ev.juokse
			local liike=liikkeet[nimi]
			if liike and (kohde or ev.istu or ev.makaa or ev.ele=="jahmettyy" or ev.ele=="kompastuu") then
				liike.d=math.min(liike.d,math.max(0,t-liike.t))
				liikkeet[nimi]=nil
			end
			if not kohde then continue end
			local m=C.hahmo(nimi)
			local prev=paikat[nimi] or (m and C.juuri(m) and C.juuri(m).Position)
			local pisteet=type(kohde)=="table" and kohde or {kohde}
			local matka,arvio=0,false
			for _,k in ipairs(pisteet) do
				local p=typeof(k)=="Vector3" and k or typeof(k)=="CFrame" and k.Position or C.paikka(C.etsi(k) or C.etsiOsa(k))
				if prev and p then matka+=Vector3.new(p.X-prev.X,0,p.Z-prev.Z).Magnitude else arvio=true end
				prev=p or prev
			end
			paikat[nimi]=prev
			if not ev.siirra then
				local tyyli=ev.kavelytyyli and C.K.KAVELYTYYLIT[ev.kavelytyyli]
				local nopeus=ev.nopeus or (ev.juokse and 16 or 8)*(tyyli and tyyli[2] or 1)
				local d=ev.kesto or (nopeus>0 and matka/nopeus or 0)
				local huomio=nimi..(ev.kesto and "; kesto riviltä" or "; kestoarvio, varmista liikkeestä")
				if arvio then huomio=huomio.."; kaikkia reittipisteitä ei löytynyt" end
				liikkeet[nimi]=lisaa(t,d,ev.juokse and "juoksuaskeleet" or "kävelyaskeleet",
					ev.aaniHaku or (ev.juokse and "running footsteps" or "walking footsteps"),huomio)
			end
		end
	end
	table.sort(out,function(a,b) return a.t==b.t and a.jarj<b.jarj or a.t<b.t end)
	if opt.yhdista ~= false then
		local kooste={}
		for _,r in ipairs(out) do
			local ed=kooste[#kooste]
			if ed and r.t-ed.t<=0.100001 then
				ed.d=math.max(ed.d,r.t+r.d-ed.t)
				ed.n=ed.n.." + "..r.n
				if not ed.h:find(r.h,1,true) then ed.h=ed.h..", "..r.h end
				if not ed.huomio:find(r.huomio,1,true) then ed.huomio=ed.huomio.." / "..r.huomio end
			else table.insert(kooste,table.clone(r)) end
		end
		out=kooste
	end
	local rivit={"aika_s;kesto_s;nimi;hakusana_en;huomio"}
	for _,r in ipairs(out) do table.insert(rivit,("%.3f;%.3f;%s;%s;%s"):format(r.t,r.d,M.kentta(r.n),M.kentta(r.h),M.kentta(r.huomio))) end
	return table.concat(rivit,"\n"),out
end

function M.init(c)
	C=c
	C.parametrit({"aaniHaku"})
	local function vihje() end
	C.rekisteroi("aaniVihje",vihje,{lisa=true})
	C.rekisteroiHahmo("aaniVihje",vihje,{lisa=true})
	C.tarkistaja(function(ev,v)
		for _,k in ipairs({"aaniVihje","aaniHaku"}) do if ev[k]~=nil and type(ev[k])~="string" then v(k..": tarvitaan teksti") end end
	end)
end

return M
