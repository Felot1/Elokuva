-- Edit-ennakkotarkistuksen numeerinen lavastetila. Alkuperäisiin osiin ei kirjoiteta.
local M = {}
local Tormaykset = require(script.Parent.Tormaykset)
local tarkistaa = false

function M.aja(C, lista, kasittele, varoita)
	-- PFS käyttää oikeaa workspacea. Muuttuneen lavasteen reittiä ei väitetä tarkistetuksi.
	if C.kaynnissa or tarkistaa then
		varoita("aikajanan lavastetarkistus ohitettiin kesken ajon; aja tarkistus Edit-tilassa")
		return
	end
	tarkistaa = true
	local id = C.ajoId
	local osat, kohteet, liikkeet, nakyvyydet = {}, {}, {}, {}
	local kaannot = {}
	local ilmoitettu = false
	local function muuttunut()
		for _, s in pairs(kohteet) do if s.nyt ~= s.pivot then return true end end
		for _, s in pairs(osat) do if s.nakyvyys ~= s.ltm then return true end end
		return next(liikkeet) ~= nil or next(nakyvyydet) ~= nil
	end
	local function muista(p)
		if not osat[p] then
			osat[p] = { ltm = p.LocalTransparencyModifier, nakyvyys = p.LocalTransparencyModifier }
		end
	end
	local function hae(o)
		if not kohteet[o] then
			local listaOsat = Tormaykset.osat({ o })
			for _, p in ipairs(listaOsat) do muista(p) end
			local pivot = o:IsA("PVInstance") and o:GetPivot()
			kohteet[o] = { pivot = pivot, nyt = pivot, osat = listaOsat }
		end
		return kohteet[o]
	end
	local function asetaNakyvyys(o, arvo)
		for _, p in ipairs(hae(o).osat) do
			local s = osat[p]
			s.nakyvyys = arvo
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
			hae(o).nyt = a.alku:Lerp(a.loppu, s) + Vector3.new(0,4*(a.kaari or 0)*s*(1-s),0)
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
		for _, x in ipairs(lista) do
			if id ~= C.ajoId then return end
			local ev = x.ev
			if x.ohita or type(ev.t) ~= "number" then continue end
			paivita(ev.t)
			local o = ev.osa and C.etsiOsa(ev.osa)
			if o then
				local s = hae(o)
				if ev.nayta or ev.piilota then
					local a = s.osat[1] and osat[s.osat[1]].nakyvyys or 0
					nakyvyydet[o] = { t = ev.t, kesto = ev.kesto or 0, alku = a, loppu = ev.nayta and 0 or 1 }
					if not ev.kesto or ev.kesto <= 0 then
						asetaNakyvyys(o, ev.nayta and 0 or 1)
						nakyvyydet[o] = nil
					end
				elseif ev.palauta and s.pivot then
					liikkeet[o] = nil
					s.nyt = s.pivot
				elseif (ev.kaanna or ev.liiku or ev.paikkaan) and s.pivot then
					local alku = s.nyt
					local kesto = ev.kesto or (ev.kaanna and 0.3 or ev.paikkaan and 0.5 or 0)
					local loppu
					if ev.paikkaan then
						local p = C.Lavaste.kohdePaikka(ev.paikkaan)
						if not p then error("paikkaan: kohdetta ei löydy") end
						loppu = alku.Rotation+p
						if type(ev.paikkaan) == "string" then varoita("paikkaan: ennakkotarkistus käyttää kohteen Edit-sijaintia; tarkista liikkuva kohde ajossa") end
					else loppu = ev.kaanna and (alku * CFrame.Angles(0, math.rad(ev.kaanna), 0)) or (alku + ev.liiku) end
					if ev.kaanna and not muuttunut() then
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
					if kesto <= 0 then s.nyt = loppu
					else liikkeet[o] = { t = ev.t, kesto = kesto, alku = alku, loppu = loppu, tyyli = tyyli, suunta=ev.liiku and ev.suunta, kaari = ev.paikkaan and ev.kaari } end
				end
			end
			local epavarma = muuttunut()
			if epavarma and not ilmoitettu and (ev.kavele or ev.juokse or ev.kaanna) then
				ilmoitettu = true
				varoita("lavasteaikajana muuttaa geometriaa/näkyvyyttä: myöhempää reittiä tai kaanna-pyyhkäisyä ei tarkisteta Editissä; varmista Playssa törmäysvahdilla")
			end
			kasittele(x, {muuttunut=epavarma, kohteet=kohteet, osat=osat})
		end
	end, debug.traceback)
	tarkistaa = false
	for o, r in pairs(kaannot) do
		varoita(("kaanna: %s, %d havaintoa t=%.2f–%.2f; esim. %s (lähtökontaktit ohitettu)"):format(Tormaykset.nimi(o),r.n,r.alku,r.loppu,r.esimerkki))
	end
	if not ok then error(virhe, 0) end
end

return M
