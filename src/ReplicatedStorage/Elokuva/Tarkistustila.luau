-- Edit-ennakkotarkistuksen tilapäinen lavastetila. Palautetaan myös tarkistuksen virheessä.
local M = {}
local Tormaykset = require(script.Parent.Tormaykset)
local tarkistaa = false

function M.aja(C, lista, kasittele, varoita)
	-- Aikajanan tarkistus muuttaa geometriaa hetkeksi PathfindingServicen kyselyä varten.
	-- Käynnissä olevan kohtauksen geometriatilaa ei saa vaihtaa.
	if C.kaynnissa or tarkistaa then
		varoita("aikajanan lavastetarkistus ohitettiin kesken ajon; aja tarkistus Edit-tilassa")
		return
	end
	tarkistaa = true
	local id = C.ajoId
	local osat, kohteet, liikkeet, nakyvyydet = {}, {}, {}, {}
	local kaannot = {}
	local function muista(p)
		if not osat[p] then
			osat[p] = { cf = p.CFrame, tormays = p.CanCollide, kysely = p.CanQuery, ltm = p.LocalTransparencyModifier }
		end
	end
	local function hae(o)
		if not kohteet[o] then
			local listaOsat = Tormaykset.osat({ o })
			for _, p in ipairs(listaOsat) do muista(p) end
			kohteet[o] = { pivot = o:IsA("PVInstance") and o:GetPivot(), osat = listaOsat }
		end
		return kohteet[o]
	end
	local function asetaNakyvyys(o, arvo)
		for _, p in ipairs(hae(o).osat) do
			local s = osat[p]
			p.LocalTransparencyModifier = arvo
			-- Reitinhaku ei saa nähdä piilotettua törmäysosaa.
			p.CanCollide = arvo < 0.95 and s.tormays
			p.CanQuery = arvo < 0.95 and s.kysely
		end
	end
	local function paivita(t)
		for o, a in pairs(liikkeet) do
			local osuus = math.clamp((t - a.t) / math.max(a.kesto, 1e-6), 0, 1)
			-- Saman ajan rivillä liike ei ole vielä valmis. Varoitetaan epävarmasta välistä.
			local s = osuus
			local function sisaan(x)
				if a.tyyli == "Quad" then return x*x end
				if a.tyyli == "Sine" then return 1-math.cos(x*math.pi/2) end
				return x
			end
			if a.suunta == "In" then s=sisaan(s)
			elseif a.suunta == "InOut" then s=s<0.5 and sisaan(s*2)/2 or 1-sisaan((1-s)*2)/2
			else s=1-sisaan(1-s) end
			o:PivotTo(a.alku:Lerp(a.loppu, s) + Vector3.new(0,4*(a.kaari or 0)*s*(1-s),0))
			if osuus >= 1 then liikkeet[o] = nil end
		end
		for o, a in pairs(nakyvyydet) do
			local s = math.clamp((t - a.t) / math.max(a.kesto, 1e-6), 0, 1)
			asetaNakyvyys(o, a.alku + (a.loppu - a.alku) * math.sin(s * math.pi / 2))
			if s >= 1 then nakyvyydet[o] = nil end
		end
	end
	local ok, virhe = xpcall(function()
		for _, x in ipairs(lista) do
			local ev = x.ev
			if not x.ohita and ev.osa then
				local o = C.etsiOsa(ev.osa)
				if o then hae(o) end
			end
		end
		for _, p in ipairs(workspace:GetDescendants()) do
			if p:IsA("BasePart") and not Tormaykset.nakyva(p, true) then
				muista(p)
				p.CanCollide, p.CanQuery = false, false
				p.LocalTransparencyModifier = 1
			end
		end
		for _, x in ipairs(lista) do
			if id ~= C.ajoId then return end
			local ev = x.ev
			if x.ohita or type(ev.t) ~= "number" then continue end
			paivita(ev.t)
			local o = ev.osa and C.etsiOsa(ev.osa)
			if o then
				local s = hae(o)
				if ev.nayta or ev.piilota then
					local a = s.osat[1] and s.osat[1].LocalTransparencyModifier or 0
					nakyvyydet[o] = { t = ev.t, kesto = ev.kesto or 0, alku = a, loppu = ev.nayta and 0 or 1 }
					if not ev.kesto or ev.kesto <= 0 then
						asetaNakyvyys(o, ev.nayta and 0 or 1)
						nakyvyydet[o] = nil
					end
				elseif ev.palauta and s.pivot then
					liikkeet[o] = nil
					o:PivotTo(s.pivot)
				elseif (ev.kaanna or ev.liiku or ev.paikkaan) and s.pivot then
					local alku = o:GetPivot()
					local kesto = ev.kesto or (ev.kaanna and 0.3 or ev.paikkaan and 0.5 or 0)
					local loppu
					if ev.paikkaan then
						local p = C.Lavaste.kohdePaikka(ev.paikkaan)
						if not p then error("paikkaan: kohdetta ei löydy") end
						loppu = alku.Rotation+p
						if type(ev.paikkaan) == "string" then varoita("paikkaan: ennakkotarkistus käyttää kohteen Edit-sijaintia; tarkista liikkuva kohde ajossa") end
					else loppu = ev.kaanna and (alku * CFrame.Angles(0, math.rad(ev.kaanna), 0)) or (alku + ev.liiku) end
					if ev.kaanna then
						local ryhmaOsa = o:IsA("Model") and o or (o.FindFirstAncestorOfClass and o:FindFirstAncestorOfClass("Model")) or o
						for _, h in ipairs(Tormaykset.ovenKaanto(o, ev.kaanna)) do
							local ryhma = kaannot[ryhmaOsa] or { alku=ev.t, loppu=ev.t, n=0, esimerkki=Tormaykset.nimi(h.este) }
							ryhma.n += 1 ryhma.loppu = ev.t kaannot[ryhmaOsa] = ryhma
						end
					end
					local tyyli = ev.tyyli or (ev.kaanna and "Quad" or "Sine")
					if tyyli ~= "Quad" and tyyli ~= "Sine" and tyyli ~= "Linear" then
						varoita(("t=%.2f %s: ennakkotarkistus arvioi %s-liikkeen lineaarisesti"):format(ev.t, tostring(ev.osa), tyyli))
					end
					if kesto <= 0 then o:PivotTo(loppu)
					else liikkeet[o] = { t = ev.t, kesto = kesto, alku = alku, loppu = loppu, tyyli = tyyli, suunta=ev.liiku and ev.suunta, kaari = ev.paikkaan and ev.kaari } end
				end
			end
			if ev.kavele or ev.juokse then
				if next(liikkeet) or next(nakyvyydet) then
					varoita(("t=%.2f: lavaste liikkuu/häipyy reitin alkaessa; polku tarkistetaan tämän hetken tilassa, varmista törmäysvahdilla"):format(ev.t))
				end
			end
			kasittele(x)
		end
	end, debug.traceback)
	for o, r in pairs(kaannot) do
		varoita(("kaanna: %s, %d havaintoa t=%.2f–%.2f; esim. %s (lähtökontaktit ohitettu)"):format(Tormaykset.nimi(o),r.n,r.alku,r.loppu,r.esimerkki))
	end
	-- Osakohtainen palautus toimii myös päällekkäisille vanhempi/lapsi-kohteille.
	for p, s in pairs(osat) do
		if p.Parent then
			p.CFrame, p.CanCollide, p.CanQuery, p.LocalTransparencyModifier = s.cf, s.tormays, s.kysely, s.ltm
		end
	end
	for o, s in pairs(kohteet) do
		if o.Parent and o:IsA("Model") and not o.PrimaryPart and s.pivot then o.WorldPivot = s.pivot end
	end
	tarkistaa = false
	if not ok then error(virhe, 0) end
end

return M
