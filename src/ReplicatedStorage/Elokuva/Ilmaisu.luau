-- Elokuva.Ilmaisu – poosit (nivelkulmat + käsien IK), eleet (poosisarjat), katse (pää kääntyy kohti),
-- vapina, ilmeet (FaceControls), silmien räpytys ja puheen suunliike.
-- Poosit kerrostetaan animaatioiden päälle PreSimulation-vaiheessa (AnimationConstraint/Motor6D.Transform).
-- asetukset.laatu = 2: nivelten lomitus, hengitys ja mikroliikkeet, silmien katseenhypyt, silmät johtavat katsetta,
-- räpäytys ilmeen/katseen vaihtuessa ja ison ilmeen pieni ylilyönti.
local M = {}
local C, K
local decalAlut, decalVaroitukset = {}, {}
local lasiAlut={}

function M.vaihe(nimi)
	local h=7
	for i=1,#nimi do h=(h*31+string.byte(nimi,i))%100003 end
	return h/100003*math.pi*2
end

function M.onLasit(o)
	local n=o.Name:lower()
	return o:IsA("Accessory") and (o:GetAttribute("ElokuvaLasit")==true or n:find("lasit",1,true)~=nil
		or n:find("glasses",1,true)~=nil or n:find("shades",1,true)~=nil)
end

function M.vahvistaIlme(arvot,lasit)
	local out=table.clone(arvot)
	if lasit then for n,v in pairs(out) do
		if n:find("Brow",1,true) or n:find("Lip",1,true) or n=="JawDrop" or n=="Funneler" then
			out[n]=math.clamp(v*1.4,0,1)
		end
	end end
	return out
end
local TweenService = game:GetService("TweenService")

local NIVELET = { lantio = "Root", vartalo = "Waist", paa = "Neck", vOlka = "LeftShoulder", vKyynar = "LeftElbow", vRanne = "LeftWrist",
	oOlka = "RightShoulder", oKyynar = "RightElbow", oRanne = "RightWrist", vLonkka = "LeftHip", vPolvi = "LeftKnee", vNilkka = "LeftAnkle",
	oLonkka = "RightHip", oPolvi = "RightKnee", oNilkka = "RightAnkle" }
local OSAT = { lantio = "LowerTorso", vartalo = "UpperTorso", paa = "Head", vOlka = "LeftUpperArm", vKyynar = "LeftLowerArm", vRanne = "LeftHand",
	oOlka = "RightUpperArm", oKyynar = "RightLowerArm", oRanne = "RightHand", vLonkka = "LeftUpperLeg", vPolvi = "LeftLowerLeg", vNilkka = "LeftFoot",
	oLonkka = "RightUpperLeg", oPolvi = "RightLowerLeg", oNilkka = "RightFoot" }
local JARJ = { "lantio", "vartalo", "paa", "oOlka", "oKyynar", "oRanne", "vOlka", "vKyynar", "vRanne", "oLonkka", "oPolvi", "oNilkka", "vLonkka", "vPolvi", "vNilkka" }
local VANHEMPI = { lantio = "HRP", vartalo = "lantio", paa = "vartalo", oOlka = "vartalo", oKyynar = "oOlka", oRanne = "oKyynar",
	vOlka = "vartalo", vKyynar = "vOlka", vRanne = "vKyynar", oLonkka = "lantio", oPolvi = "oLonkka", oNilkka = "oPolvi",
	vLonkka = "lantio", vPolvi = "vLonkka", vNilkka = "vPolvi" }
M.NIVELET, M.OSAT, M.JARJ, M.VANHEMPI = NIVELET, OSAT, JARJ, VANHEMPI
local I = CFrame.identity
local rad = math.rad

local rigit, laskut, tilat, kasvot = {}, {}, {}, {}
local puheet = {} -- m -> { tavut, alku, kesto, huuto } (tavutettu puhe)
local kerrokset, nivelVaroitukset, katseVaroitukset = {}, {}, {}

function M.rajaaKierto(cf, raja)
	local akseli, kulma = cf:ToAxisAngle()
	if math.abs(kulma) <= raja then return cf, false end
	return CFrame.new(cf.Position) * CFrame.fromAxisAngle(akseli, math.sign(kulma) * raja), true
end

-- Puretaan kaikki omat kerrokset yhdessä ennen Animatorin seuraavaa laskentaa.
local function palautaKerrokset()
	for j, ed in pairs(kerrokset) do
		if j.Parent and j.Transform == ed.tulos then j.Transform = ed.pohja end
	end
	table.clear(kerrokset)
end

---------------------------------------------------------------- rigi ja laskenta
local function rigi(m)
	local r = rigit[m]
	if r then return r end
	r = { nivel = {}, a0 = {}, a1 = {}, koko = {}, r0 = {} }
	for key, osa in pairs(OSAT) do
		local p = m:FindFirstChild(osa)
		local j = p and p:FindFirstChild(NIVELET[key])
		if j and (j:IsA("AnimationConstraint") or j:IsA("Motor6D")) then
			r.nivel[key] = j
			if j:IsA("AnimationConstraint") then
				r.a0[key] = j.Attachment0.CFrame
				r.a1[key] = j.Attachment1.CFrame
			else
				r.a0[key] = j.C0
				r.a1[key] = j.C1
			end
			r.r0[key] = r.a0[key].Rotation
			r.koko[key] = p.Size
		end
	end
	local function grip(nimi, osa)
		local h = m:FindFirstChild(osa)
		local g = h and h:FindFirstChild(nimi)
		return g and g.CFrame or CFrame.new(0, -(h and h.Size.Y / 2 or 0.15), 0)
	end
	r.grip = { o = grip("RightGripAttachment", "RightHand"), v = grip("LeftGripAttachment", "LeftHand") }
	local ut = m:FindFirstChild("UpperTorso")
	r.skaala = ut and (ut.Size.Y / 1.698) or 1
	r.kelpaa = r.nivel.vartalo ~= nil and r.nivel.lantio ~= nil
	rigit[m] = r
	return r
end
M.rigi = rigi

local function muunna(r, key, q)
	local r0 = r.r0[key]
	if not r0 then return q end
	return r0:Inverse() * q * r0
end

local function euler(v, sk)
	sk = sk or 1
	return CFrame.new((v.dx or 0) * sk, (v.dy or 0) * sk, (v.dz or 0) * sk) * CFrame.Angles(rad(v[1] or 0), rad(v[2] or 0), rad(v[3] or 0))
end

-- osien CFramet suhteessa HumanoidRootPartiin, kun nivelillä on muunnokset T
local function fk(r, T)
	local cf = { HRP = I }
	for _, key in ipairs(JARJ) do
		local p0 = cf[VANHEMPI[key]]
		if p0 and r.a0[key] then cf[key] = p0 * r.a0[key] * (T[key] or I) * r.a1[key]:Inverse() end
	end
	return cf
end
M.fk = fk

-- käden IK (UpperTorso-kehyksessä), palauttaa olka- ja kyynärkulmat
function M.ikKohde(r, spec, T0)
	local ank = Vector3.zero
	if spec.kohde == "paa" and r.a0.paa then
		-- Pään keskipiste, mutta siirron akselit AINA UpperTorson suunnassa.
		ank = (r.a0.paa * (T0.paa or I) * r.a1.paa:Inverse()).Position
	elseif spec.kohde == "lantio" and r.a0.vartalo then
		ank = (r.a0.vartalo * (T0.vartalo or I) * r.a1.vartalo:Inverse()):Inverse().Position
	end
	return ank + (spec.siirto or Vector3.zero) * r.skaala
end

local function ik(r, puoli, spec, T0)
	local ol, ky, ra = puoli .. "Olka", puoli .. "Kyynar", puoli .. "Ranne"
	if not (r.a0[ol] and r.a0[ky] and r.a0[ra]) then return nil end
	local tavoite = M.ikKohde(r, spec, T0)
	local a0s, a1s = r.a0[ol], r.a1[ol]:Inverse()
	local a0e, a1e = r.a0[ky], r.a1[ky]:Inverse()
	local kasi = r.a0[ra] * r.a1[ra]:Inverse() * r.grip[puoli]
	local r0s, r0e = r.r0[ol], r.r0[ky]
	local sgn = puoli == "o" and 1 or -1
	local ut = r.koko.vartalo or Vector3.new(2, 1.7, 1)
	local hand = r.koko[ra] or Vector3.new(0.5, 0.5, 0.5)
	local turva = C.asetukset.ikTurva == true
	local vara = turva and (math.max(hand.X, hand.Z) / 2 + 0.08 * r.skaala) or 0.05
	local hx, hy, hz = ut.X / 2 + vara, ut.Y / 2 + vara, ut.Z / 2 + vara
	local headCF = r.a0.paa and (r.a0.paa * (T0.paa or I) * r.a1.paa:Inverse())
	local function paanSisalla(p)
		if not turva or not headCF or not r.koko.paa then return 0 end
		local q, h = headCF:PointToObjectSpace(p), r.koko.paa / 2
		return math.max(0, math.min(h.X + vara - math.abs(q.X), h.Y + vara - math.abs(q.Y), h.Z + vara - math.abs(q.Z)))
	end
	local function sisalla(p)
		local dx, dy, dz = hx - math.abs(p.X), hy - math.abs(p.Y), hz - math.abs(p.Z)
		if dx > 0 and dy > 0 and dz > 0 then return math.min(dx, dy, dz) end
		return 0
	end
	local function arvio(x)
		local S = r0s:Inverse() * CFrame.Angles(rad(x[1]), rad(x[2]), rad(x[3])) * r0s
		local E = r0e:Inverse() * CFrame.Angles(rad(x[4]), 0, rad(x[5])) * r0e
		local kyynar = a0s * S * a1s * a0e
		local g = (kyynar * E * a1e * kasi).Position
		local d = (g - tavoite).Magnitude
		local keski = (kyynar.Position + g) / 2
		local pen = (sisalla(g) ^ 2 + sisalla(keski) ^ 2 + sisalla(kyynar.Position) ^ 2
			+ paanSisalla(g) ^ 2 + paanSisalla(keski) ^ 2) * (turva and 24 or 8)
		-- Rinnan edessä kyynärpää pysyy alhaalla; ulos on tietoinen vaihtoehto.
		local alas = spec.kyynarpaa == "alas" or (turva and spec.kyynarpaa == nil and tavoite.Z < -hz)
		if alas then
			pen += math.max(0, math.abs(kyynar.Position.X) - (ut.X / 2 + 0.45 * r.skaala)) ^ 2 * 0.3
			pen += math.max(0, kyynar.Position.Y - tavoite.Y) ^ 2 * 0.3
		elseif spec.kyynarpaa == "ulos" then
			pen += math.max(0, ut.X / 2 + 0.6 * r.skaala - sgn * kyynar.Position.X) ^ 2 * 0.3
		end
		local reg = (x[1] ^ 2 + x[2] ^ 2 + x[3] ^ 2 + x[5] ^ 2) * 2e-6
		return d * d + pen + reg
	end
	local rajat = { { -80, 190 }, { -80, 80 }, { -40, 175 }, { 0, 160 }, { -80, 80 } }
	if sgn < 0 then rajat[3] = { -175, 40 } end
	local siemenet = { { 30, 0, 20, 90, 0 }, { 70, 0, 10, 30, 0 }, { 0, 0, 70, 110, 0 }, { 110, 0, 10, 60, 0 }, { 60, 30, 40, 120, -30 }, { 20, -30, 30, 130, 30 } }
	local paras, parasArvo
	for _, s in ipairs(siemenet) do
		local x = { s[1], s[2] * sgn, s[3] * sgn, s[4], s[5] * sgn }
		local f = arvio(x)
		for _, askel in ipairs({ 24, 12, 6, 3, 1.5, 0.75 }) do
			local parani, kierros = true, 0
			while parani and kierros < 25 do
				parani = false
				kierros += 1
				for i = 1, 5 do
					for _, suunta in ipairs({ 1, -1 }) do
						local vanha = x[i]
						local uusi = math.clamp(vanha + askel * suunta, rajat[i][1], rajat[i][2])
						if uusi ~= vanha then
							x[i] = uusi
							local f2 = arvio(x)
							if f2 < f - 1e-7 then
								f = f2
								parani = true
							else
								x[i] = vanha
							end
						end
					end
				end
			end
		end
		if not parasArvo or f < parasArvo then
			parasArvo = f
			paras = x
		end
	end
	return { paras[1], paras[2], paras[3] }, { paras[4], 0, paras[5] }, math.sqrt(parasArvo)
end

local function poosikuvaus(nimi)
	if type(nimi) == "table" then return nimi end
	return (C.asetukset.poosiversio == 2 and K.POOSIT2 and K.POOSIT2[nimi]) or K.POOSIT[nimi]
end

-- laskee poosin nivelmuunnokset hahmolle (välimuistissa)
local function laske(m, nimi)
	laskut[m] = laskut[m] or {}
	local avain = type(nimi) == "string" and (tostring(C.asetukset.poosiversio or 1) .. ":" .. tostring(C.asetukset.ikTurva == true) .. ":" .. nimi)
	if avain and laskut[m][avain] then return laskut[m][avain] end
	local P = poosikuvaus(nimi)
	if not P then error("tuntematon poosi: " .. tostring(nimi)) end
	local r = rigi(m)
	local q, w = {}, {}
	if P.koko then
		for _, key in ipairs(JARJ) do q[key] = I w[key] = 1 end
	end
	for key, v in pairs(P) do
		if NIVELET[key] and type(v) == "table" then
			q[key] = euler(v, r.skaala)
			w[key] = 1
		end
	end
	local T0 = {}
	for key, cf in pairs(q) do T0[key] = muunna(r, key, cf) end
	for _, puoli in ipairs({ "o", "v" }) do
		local spec = P[puoli .. "Kasi"]
		if spec then
			local s, e = ik(r, puoli, spec, T0)
			if s then
				if not P[puoli .. "Olka"] then q[puoli .. "Olka"] = euler(s) w[puoli .. "Olka"] = 1 end
				if not P[puoli .. "Kyynar"] then q[puoli .. "Kyynar"] = euler(e) w[puoli .. "Kyynar"] = 1 end
				if spec.ranne then q[puoli .. "Ranne"] = euler(spec.ranne) w[puoli .. "Ranne"] = 1 end
			end
		end
	end
	local T = {}
	for key, cf in pairs(q) do T[key] = muunna(r, key, cf) end
	if P.maahan and r.a0.lantio then
		local function alin(TT)
			local min = math.huge
			for key, cf in pairs(fk(r, TT)) do
				local s = r.koko[key]
				if s then
					for _, x in ipairs({ -0.5, 0.5 }) do
						for _, y in ipairs({ -0.5, 0.5 }) do
							for _, z in ipairs({ -0.5, 0.5 }) do
								local p = cf * Vector3.new(s.X * x, s.Y * y, s.Z * z)
								if p.Y < min then min = p.Y end
							end
						end
					end
				end
			end
			return min
		end
		local ero = alin({}) - alin(T)
		q.lantio = CFrame.new(0, ero, 0) * (q.lantio or I)
		w.lantio = 1
		T.lantio = muunna(r, "lantio", q.lantio)
	end
	local tulos = { T = T, w = w, ilme = P.ilme }
	if avain then laskut[m][avain] = tulos end
	return tulos
end
M.laske = laske

function M.nollaa(m)
	rigit[m] = nil
	laskut[m] = nil
end

---------------------------------------------------------------- poosit ajossa
local function tila(m)
	local s = tilat[m]
	if not s then
		s = { A = {}, B = {}, wA = {}, wB = {}, e = 1, kw = 0, vapina = 0, yaw = 0, pitch = 0,
			vaihe = math.random() * 100, jakso = 3.6 + math.random() * 1.2 }
		tilat[m] = s
	end
	return s
end

-- jatkoliike (overlapping action): raajan päät seuraavat vartaloa pienellä viiveellä (osuus siirtymästä)
local VIIVE = { lantio = 0, vartalo = 0, oOlka = 0.06, vOlka = 0.06, paa = 0.1, oKyynar = 0.15, vKyynar = 0.15, oRanne = 0.24, vRanne = 0.24,
	oLonkka = 0.03, vLonkka = 0.03, oPolvi = 0.08, vPolvi = 0.08, oNilkka = 0.12, vNilkka = 0.12 }

-- lomitus (laatu 2): liike alkaa lantiosta ja etenee raajoihin; osuus poosin viiveestä
local LOMITUS = { lantio = 0, vartalo = 0.2, paa = 0.75, oOlka = 0.4, vOlka = 0.4, oKyynar = 0.65, vKyynar = 0.65, oRanne = 0.9, vRanne = 0.9,
	oLonkka = 0.1, vLonkka = 0.1, oPolvi = 0.25, vPolvi = 0.25, oNilkka = 0.4, vNilkka = 0.4 }

local function asetaLomitus(s, kesto, tyyli, suunta, sallittu)
	if sallittu == false or C.laatu() < 2 or kesto < 0.05 then
		s.lomitus = nil
		return
	end
	s.lomitus = { alku = C.aika(), kesto = kesto, viive = math.min(0.12, kesto * 0.35),
		tyyli = C.tyyli(tyyli), suunta = C.suunta(suunta, Enum.EasingDirection.Out) }
end

local function edistyma(s, key)
	local l = s.lomitus
	if not l then return s.e end
	local a = math.clamp((C.aika() - l.alku - (LOMITUS[key] or 0) * l.viive) / l.kesto, 0, 1)
	return TweenService:GetValue(a, l.tyyli, l.suunta)
end

local function arvo(s, key)
	local b = s.B[key]
	local a = s.A[key] or b
	b = b or a
	if not a then return nil, 0 end
	local e = edistyma(s, key)
	local wa, wb = s.wA[key] or 0, s.wB[key] or 0
	-- jatkoliike (HEAD) vain kun laatu 2:n lomitus ei ole käytössä
	local d = (s.jatko and not s.lomitus) and VIIVE[key] or 0
	if d > 0 and e < 1 then e = math.max(0, (e - d) / (1 - d)) end
	return C.lerpCF(a, b, e), wa + (wb - wa) * math.clamp(e, 0, 1)
end

local function nykyinen(s)
	local A, wA = {}, {}
	for _, key in ipairs(JARJ) do
		local cf, w = arvo(s, key)
		if cf and w > 0.001 then
			A[key] = cf
			wA[key] = w
		end
	end
	return A, wA
end

-- lomitus = false: nivelet liikkuvat yhtä aikaa (esim. tarkka käsi kasvoille laatu 2:ssa)
function M.poosi(m, nimi, kesto, tyyli, voima, suunta, lomitus, pohjaksi, sailyta)
	M.vapautaJahmetys(m)
	local r = rigi(m)
	if not r.kelpaa then return end
	local P = laske(m, nimi)
	local s = tila(m)
	local kuvaus = poosikuvaus(nimi)
	if pohjaksi == nil then
		pohjaksi = (type(nimi) == "string" and nimi:sub(1, 4) == "istu")
			or (kuvaus.koko and kuvaus.lantio and (kuvaus.lantio.dy or 0) < 0)
	end
	if pohjaksi then s.pohja, s.pohjaNimi = P, nimi end
	local A, wA = nykyinen(s)
	-- PR #20:n vapautus on oletus; uusi säilytys vaatii riville sailyta=true.
	local jatka = sailyta == true and not kuvaus.koko
	local B, wB = jatka and table.clone(s.B) or {}, jatka and table.clone(s.wB) or {}
	for key, T in pairs(P.T) do
		B[key] = T
		wB[key] = (P.w[key] or 1) * (voima or 1)
	end
	-- pohja-asento (esim. istuu, pohja = true): nivelet joita uusi poosi ei määrää pysyvät pohjassa
	local pohja = s.pohja
	if pohja and pohja ~= P then
		for key, T in pairs(pohja.T) do
			if B[key] == nil then
				B[key] = T
				wB[key] = pohja.w[key] or 1
			end
		end
	end
	s.A, s.wA, s.B, s.wB, s.e = A, wA, B, wB, 0
	s.valmisAika = C.aika() + (kesto or 0.2) + 0.35
	s.jatko = C.asetukset.jatkoliike ~= false and (kesto or 0.2) >= 0.08
	C.peru(s.tw)
	s.tw = C.tween(function(x) s.e = x end, 0, 1, kesto or 0.2, tyyli or "Quad", suunta or Enum.EasingDirection.Out)
	asetaLomitus(s, kesto or 0.2, tyyli or "Quad", suunta, lomitus)
	s.nimi = nimi
	if P.ilme then M.ilme(m, P.ilme, math.max(0.1, kesto or 0.2)) end
end

-- pohja-asento (istuminen ym.): poosi jää pohjaksi, eleet ja puhe-eleet kerrostuvat päälle; poistaPohja palauttaa seisomaan
function M.asetaPohja(m, nimi, kesto)
	local s = tila(m)
	s.eleId = (s.eleId or 0) + 1
	s.pohja, s.pohjaNimi = nil, nil
	M.poosi(m, nimi, kesto or 0.4, "Quad")
	s.pohja, s.pohjaNimi = laske(m, nimi), nimi
end

function M.poistaPohja(m, kesto, vainPohja)
	local s = tila(m)
	if vainPohja and not s.pohja then return end
	s.eleId = (s.eleId or 0) + 1
	s.pohja, s.pohjaNimi = nil, nil
	M.vapauta(m, kesto or 0.35)
end

-- nykyisen poosin nimi (tai nil)
function M.poosiNimi(m)
	local s = tilat[m]
	return s and type(s.nimi) == "string" and s.nimi or nil
end

function M.pohjaNimi(m)
	return tilat[m] and tilat[m].pohjaNimi
end

-- Esiaseta vain niveliä. Osien CFrame-kirjoitukset siirtävät koko kytkettyä rigiä.
function M.alkukuva()
	for m, s in pairs(tilat) do
		local r = rigi(m)
		local T = {}
		for _, key in ipairs(JARJ) do
			local cf, w = arvo(s, key)
			T[key] = cf and I:Lerp(cf, w) or I
			if r.nivel[key] then r.nivel[key].Transform = T[key] end
		end
	end
end

-- Valvonta odottaa poosin lomituksen/jatkoliikkeen asettumista ja tunnistaa myös nimettömän pohjan.
function M.valvontaTila(m)
	local s = tilat[m]
	if not s then return false, true end
	return s.pohja ~= nil, (s.e or 0) >= 1 and C.aika() >= (s.valmisAika or 0)
end

function M.vapauta(m, kesto)
	M.vapautaJahmetys(m)
	local s = tilat[m]
	if not s then return end
	local A, wA = nykyinen(s)
	local B, wB = {}, {}
	if s.pohja then
		for key, T in pairs(s.pohja.T) do
			B[key] = T
			wB[key] = s.pohja.w[key] or 1
		end
	end
	s.A, s.wA, s.B, s.wB, s.e = A, wA, B, wB, 0
	s.valmisAika = C.aika() + (kesto or 0.25) + 0.35
	s.jatko = C.asetukset.jatkoliike ~= false
	C.peru(s.tw)
	s.tw = C.tween(function(x) s.e = x end, 0, 1, kesto or 0.25, "Quad", Enum.EasingDirection.Out)
	asetaLomitus(s, kesto or 0.25, "Quad", nil)
	s.nimi = s.pohja and s.pohjaNimi or nil
end

function M.vapautaJahmetys(m)
	local s=tilat[m]
	if not s or not s.jahmetys then return end
	-- Animatorin soiva AnimationTrack voi olla Parent=nil. Se ei tarkoita poistettua raitaa.
	for t,n in pairs(s.jahmetys.nopeudet) do
		if t.IsPlaying then C.animNopeus(m,t,n) else C.data(m).nopeudet[t]=n end
	end
	s.jahmetys=nil
end

local function jahmeta(m)
	local s=tila(m)
	M.vapautaJahmetys(m)
	s.eleId=(s.eleId or 0)+1
	C.Keho.pysayta(m)
	local d=C.data(m)
	C.peru(d.kaannosTw)
	d.hyppy=nil
	local j={nivelet={},nopeudet={}}
	for key,nivel in pairs(rigi(m).nivel) do j.nivelet[key]=nivel.Transform end
	for t,n in pairs(d.nopeudet) do if t.IsPlaying then j.nopeudet[t]=n C.animNopeus(m,t,0) end end
	s.jahmetys=j
end

function M.lasitAlas(m,kesto)
	local loytyi=false
	for _,o in ipairs(m:GetChildren()) do
		if not M.onLasit(o) then continue end
		local handle=o:FindFirstChild("Handle")
		local w=handle and handle:FindFirstChild("AccessoryWeld")
		local kohde, ominaisuus, siirto
		if w and w:IsA("Weld") then
			kohde,ominaisuus,siirto=w,"C1",Vector3.new(0,-0.22,-0.08)
		elseif handle then
			local rc=handle:FindFirstChild("AccessoryRigidConstraint") or handle:FindFirstChildOfClass("RigidConstraint")
			if rc and rc:IsA("RigidConstraint") then
				for i=0,1 do
					local a=i==0 and rc.Attachment0 or rc.Attachment1
					if a and a.Parent==handle then kohde,ominaisuus=a,"CFrame" break end
				end
				if kohde then
					local head=m:FindFirstChild("Head")
					local alas=Vector3.new(0,-0.22,-0.08)
					-- Handlen liike on oman kiinnityspisteen siirtymälle vastakkainen.
					siirto=-(head and handle.CFrame:VectorToObjectSpace(head.CFrame:VectorToWorldSpace(alas)) or alas)
				end
			end
		end
		if not kohde then continue end
		loytyi=true
		local tilaL=lasiAlut[kohde]
		if not tilaL then
			tilaL={alku=kohde[ominaisuus],ominaisuus=ominaisuus,loppu=CFrame.new(siirto)*kohde[ominaisuus]}
			lasiAlut[kohde]=tilaL
		end
		C.peru(tilaL.tw)
		local alku=kohde[ominaisuus]
		tilaL.tw=C.tween(function(e)
			if kohde.Parent then kohde[ominaisuus]=alku:Lerp(tilaL.loppu,e) end
		end,0,1,kesto or 0.35,"Sine")
	end
	if not loytyi then warn("Elokuva VAROITUS: lasit_alas: "..m.Name.." tarvitsee lasi-Accessoryn ja Weld- tai RigidConstraint-kiinnityksen") end
end

function M.ele(m, nimi, ev)
	local E = K.ELEET[nimi]
	if not E then error("tuntematon ele: " .. tostring(nimi)) end
	if E.erikois=="jahmettyy" then jahmeta(m) return end
	M.vapautaJahmetys(m)
	if E.erikois=="lasit_alas" then M.lasitAlas(m,ev.kesto) return end
	if nimi=="kompastuu" then C.Keho.pysayta(m) end
	if E.hyppy then C.Keho.hyppaa(m,{hyppaa=E.hyppy,kesto=E.pituus,ennakointi=false,asento=false}) end
	local s = tila(m)
	s.eleId = (s.eleId or 0) + 1
	local oma = s.eleId
	s.liikeEle = E.liikkeessa and oma or nil
	local pituus = E.pituus or (((E[#E] and E[#E][1]) or 0) + 0.3)
	local kerrat = ev.kerrat or (ev.kesto and math.max(1, math.floor(ev.kesto / pituus + 0.5))) or E.kerrat or 1
	if ev.looppi or (E.looppi and ev.looppi~=false and not ev.kesto and not ev.kerrat) then kerrat = math.huge end
	local tempo = ev.tempo or 1
	local function kierros(k)
		if s.eleId ~= oma then return end
		for _, askel in ipairs(E) do
			C.viive(askel[1] / tempo, function()
				if s.eleId ~= oma then return end
				M.poosi(m, askel[2], (askel[3] or 0.15) / tempo, askel[4], ev.voima)
				if askel.ilme then M.ilme(m, askel.ilme, 0.12) end
			end)
		end
		C.viive(pituus / tempo, function()
			if s.eleId ~= oma then return end
			if k + 1 <= kerrat then
				kierros(k + 1)
			elseif not (E.pida or ev.pida) then
				C.viive((E.loppu or 0.2) / tempo, function()
					if s.eleId == oma then M.vapauta(m, 0.25) end
				end)
			end
		end)
	end
	kierros(1)
end

---------------------------------------------------------------- katse
function M.katseKulma(m, kohde)
	local juuri = C.juuri(m)
	local target = kohde and C.kohdePiste(kohde)
	if not (juuri and target) then return nil end
	local d = juuri.CFrame:VectorToObjectSpace(target - C.paa(m))
	return math.atan2(-d.X, -d.Z), math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))
end

function M.katse(m, kohde, kesto, opt)
	local s = tila(m)
	opt = opt or {}
	s.katseRaja = opt.raja ~= nil and math.clamp(tonumber(opt.raja) or 110, 0, 110) or nil
	s.katseVartalo = opt.vartalo ~= false
	C.peru(s.kwTw)
	if kohde == false or kohde == nil then
		s.kwTw = C.tween(function(v) s.kw = v end, s.kw, 0, kesto or 0.3, "Sine")
	else
		if s.kw <= 0.001 then s.katseJuuri = nil end
		s.katse = kohde
		s.kwTw = C.tween(function(v) s.kw = v end, s.kw, 1, kesto or 0.25, "Sine")
	end
	-- ihmiset räpäyttävät usein kääntäessään katsetta
	local f = kasvot[m]
	if f and C.asetukset.elavoitys ~= false and math.random() < 0.7 then f.rapSeur = C.aika() + 0.03 end
end

local function sovellaKatse(m, s, r, dts)
	local juuri = C.juuri(m)
	local tw = C.data(m).kaannosTw
	local kaantyy = tw and not tw.ohi
	local katseraja = rad(math.min(s.katseRaja or 110, kaantyy and 60 or 110))
	if juuri and s.katseJuuri then
		-- Säilytä katseen maailmansuunta vartalon kääntyessä; siloitus jatkuu uudessa juurikehyksessä.
		local suunta = Vector3.new(-math.sin(s.yaw), 0, -math.cos(s.yaw))
		local uusi = juuri.CFrame:VectorToObjectSpace(s.katseJuuri:VectorToWorldSpace(suunta))
		s.yaw = math.clamp(math.atan2(-uusi.X, -uusi.Z), -rad(110), rad(110))
	end
	s.katseJuuri = juuri and juuri.CFrame.Rotation
	local tavoiteYaw, tavoitePitch = M.katseKulma(m, s.katse)
	if tavoiteYaw then
		if math.abs(tavoiteYaw) > rad(120) and not (kaantyy and s.katseKaanto and C.data(m).kaannosKohde==s.katse) and not katseVaroitukset[m] then
			katseVaroitukset[m] = true
			warn("Elokuva: " .. m.Name .. " katsoo yli 120 astetta taakse; katse rajataan 110 asteeseen (käytä tarvittaessa kaanny)")
		end
		s.tyaw = math.clamp(tavoiteYaw, -katseraja, katseraja)
		s.tpitch = tavoitePitch
	end
	local k = math.min(1, dts * 12)
	s.yaw += ((s.tyaw or 0) - s.yaw) * k
	s.pitch += ((s.tpitch or 0) - s.pitch) * k
	local uusiRaja = s.katseRaja and katseraja or rad(110)
	local yaw, vyaw = math.clamp(s.yaw, -uusiRaja, uusiRaja), 0
	local raja = rad(kaantyy and 60 or 70)
	if s.katseVartalo ~= false and math.abs(yaw) > raja then
		vyaw = math.clamp(yaw - raja * math.sign(yaw), -rad(40), rad(40))
		yaw -= vyaw
	end
	-- Vartalon aiempi poosikierto sisältyy kokonaisrajaan.
	if s.katseVartalo ~= false and r.nivel.vartalo then
		local w = r.nivel.vartalo
		local r0 = r.r0.vartalo or I
		local keho = r0 * w.Transform * r0:Inverse()
		local x, y, z = keho:ToEulerAnglesYXZ()
		local uusiY = math.clamp(y + vyaw, -rad(40), rad(40))
		local tavoite = CFrame.new(keho.Position) * CFrame.fromEulerAnglesYXZ(x, uusiY, z)
		w.Transform = w.Transform:Lerp(muunna(r, "vartalo", tavoite), s.kw)
		yaw = math.clamp(math.clamp(s.yaw, -rad(110), rad(110)) - uusiY, -raja, raja)
	end
	if s.katseRaja then yaw = math.clamp(yaw, -katseraja, katseraja) end
	local pitch = math.clamp(s.pitch, -rad(45), rad(45))
	local neck = r.nivel.paa
	neck.Transform = neck.Transform:Lerp(muunna(r, "paa", CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)), s.kw)
end

-- Kaikki lisät käyttävät saman ruudun pohjaa; purku tehdään PreAnimation-vaiheessa.
local function lisaaNiveleen(r, key, q)
	local j = r.nivel[key]
	if not j then return end
	j.Transform *= muunna(r, key, q)
end

-- hengitys (vartalo, olat, pää vastaliikkeenä) ja hitaat pienet pään/vartalon liikkeet; pysähtyy pysäytyksessä
local function elavoita(s, r, aika, el)
	local t = aika + s.vaihe
	local h = math.sin(t * math.pi * 2 / s.jakso)
	lisaaNiveleen(r, "vartalo", CFrame.Angles(rad(1.1 * el * h), rad(math.noise(t * 0.23, s.vaihe) * 2 * el), 0))
	lisaaNiveleen(r, "paa", CFrame.Angles(rad(-0.6 * el * h + math.noise(t * 0.4, s.vaihe + 3.3) * 2.2 * el),
		rad(math.noise(t * 0.33, s.vaihe + 7.7) * 3 * el), rad(math.noise(t * 0.28, s.vaihe + 11.1) * 1.4 * el)))
	local olat = CFrame.new(0, 0.018 * el * h * r.skaala, 0)
	lisaaNiveleen(r, "oOlka", olat)
	lisaaNiveleen(r, "vOlka", olat)
end

local function sovella(dts)
	local aika = C.aika()
	local el = C.laatu() >= 2 and C.elavyys() or 0
	for m, s in pairs(tilat) do
		if m.Parent then
			local r = rigi(m)
			for _, key in ipairs(JARJ) do
				local j = r.nivel[key]
				if j then
					local cf, w = arvo(s, key)
					if cf and w > 0.001 then
						if w >= 0.999 then j.Transform = cf else j.Transform = j.Transform:Lerp(cf, w) end
					end
				end
			end
			if s.vapina > 0.001 then
				local t = aika * 22
				local a = rad(s.vapina * 4)
				for i, key in ipairs({ "vartalo", "paa", "oOlka", "vOlka" }) do
					local j = r.nivel[key]
					if j then
						j.Transform = CFrame.Angles(math.noise(t, i * 3.1) * a, math.noise(t, i * 5.7 + 1) * a, math.noise(t, i * 7.3 + 2) * a) * j.Transform
					end
				end
			end
			if s.kw > 0.001 and r.nivel.paa then sovellaKatse(m, s, r, dts) end
			if el > 0 then elavoita(s, r, aika, el) end
		else
			tilat[m] = nil
		end
	end
end

-- kosketus: käsi (IK) maailman pisteeseen, esim. toisen hahmon olalle. kohde = hahmo/osa/Vector3,
-- kohta = "olka"|"paa"|"kasi"|"keski"|"yla"|"selka" (hahmokohteelle), kasi = "oikea"|"vasen"|"molemmat"
local function kosketusPiste(m, kohde, kohta, puoli)
	if typeof(kohde) == "Vector3" then return kohde end
	local o = type(kohde) == "string" and C.etsiMika(kohde) or kohde
	if typeof(o) ~= "Instance" then return nil end
	if o:IsA("Model") and o:FindFirstChild("UpperTorso") then
		local ut, oma = o.UpperTorso, m:FindFirstChild("UpperTorso")
		local keski = oma and (oma.Position + ut.Position) / 2 or ut.Position
		if kohta == "paa" and o:FindFirstChild("Head") then return o.Head.Position end
		if kohta == "kasi" then
			local k = o:FindFirstChild(puoli == "v" and "LeftHand" or "RightHand") or o:FindFirstChild("RightHand")
			return k and k.Position or keski
		end
		if kohta == "keski" then return keski - Vector3.new(0, 0.2, 0) end
		if kohta == "yla" then return keski + Vector3.new(0, 1.9 * ut.Size.Y / 1.698, 0) end
		if kohta == "selka" then return (ut.CFrame * CFrame.new(puoli == "v" and 0.5 or -0.5, 0.2, 0.55)).Position end
		-- olka: lähempi olka
		local vo, oo = (ut.CFrame * CFrame.new(-0.8, 0.55, 0)).Position, (ut.CFrame * CFrame.new(0.8, 0.55, 0)).Position
		local p = C.paikka(m) or keski
		return ((vo - p).Magnitude < (oo - p).Magnitude) and vo or oo
	end
	return C.paikka(o)
end

function M.kosketa(m, ev)
	local r = rigi(m)
	local ut = m:FindFirstChild("UpperTorso")
	if not (r.kelpaa and ut) then return end
	local kasi = ev.kasi or "oikea"
	local P = { paa = { -6, 0, 0 } }
	for _, puoli in ipairs(kasi == "molemmat" and { "o", "v" } or { kasi == "vasen" and "v" or "o" }) do
		local piste = kosketusPiste(m, ev.kosketa, ev.kohta, puoli)
		if not piste then error("kosketa: kohdetta '" .. tostring(ev.kosketa) .. "' ei löydy") end
		-- IK:n tavoite UpperTorson (lepo-)koordinaatistossa; kaksi kättä hieman erilleen
		local l = ut.CFrame:PointToObjectSpace(piste)
		if kasi == "molemmat" then l += Vector3.new(puoli == "o" and 0.28 or -0.28, 0, 0) end
		P[puoli .. "Kasi"] = { siirto = l / r.skaala }
	end
	local s = tila(m)
	s.eleId = (s.eleId or 0) + 1
	local oma = s.eleId
	M.poosi(m, P, ev.kesto or 0.3, ev.tyyli or "Sine")
	if ev.pida then
		C.viive((ev.kesto or 0.3) + ev.pida, function() if s.eleId == oma then M.vapauta(m, 0.3) end end)
	end
end

-- puhe-eleet (asetukset.puhe_eleet = true): pitkän repliikin aikana kädet elehtivät, jos hahmolla ei ole omaa poosia/elettä
function M.puheEle(m, kesto)
	if kesto < 1.3 then return end
	local s = tila(m)
	if s.nimi ~= nil and s.nimi ~= s.pohjaNimi then return end
	local vuoro = (s.puheEleVuoro or 0) + 1
	s.puheEleVuoro = vuoro
	local E = ({ "selittaa", "puhuu_kasilla" })[vuoro % 2 + 1]
	M.ele(m, E, { kesto = kesto - 0.3, voima = 0.75 })
end

-- kuuntelijat: lähellä olevat hahmot, joiden katse on vapaa, katsovat puhujaa puheen ajan
function M.kuuntele(puhuja, kesto, huuto)
	local fo = C.kansio("Hahmot")
	local pp = C.paikka(puhuja)
	if not (fo and pp) then return end
	for _, m in ipairs(fo:GetChildren()) do
		if m ~= puhuja and m:IsA("Model") and m:FindFirstChild("Head") then
			local s = tila(m)
			local p = C.paikka(m)
			if p and (p - pp).Magnitude < 22 and (s.kw < 0.05 or s.kuuntelee) then
				s.kuuntelee = (s.kuuntelee or 0) + 1
				local oma = s.kuuntelee
				-- huutoon kuulija säpsähtää: yllättynyt ilme hetkeksi, sitten entinen ilme takaisin
				local f = huuto and kasvot[m]
				if f then
					local ennen = table.clone(f.to)
					C.viive(0.12, function()
						M.ilme(m, "yllattynyt", 0.08)
						C.viive(0.7, function() M.ilme(m, ennen, 0.3) end)
					end)
				end
				C.viive(0.1 + math.random() * 0.25, function()
					if s.kuuntelee == oma then M.katse(m, puhuja, 0.35) end
				end)
				C.viive(kesto + 0.5, function()
					if s.kuuntelee == oma and s.katse == puhuja then
						s.kuuntelee = nil
						M.katse(m, false, 0.5)
					end
				end)
			end
		end
	end
end

---------------------------------------------------------------- elävöitys: hengitys ja puheen pään liike (additiivinen)
local puheTila
local function elavoita(dts)
	local aika = C.aika()
	local fo = C.kansio("Hahmot")
	if C.asetukset.elavoitys ~= false and fo then
		for _, m in ipairs(fo:GetChildren()) do
			if m:IsA("Model") then
				local r = rigi(m)
				if r.kelpaa then
					-- hengitys: rintakehä ja olat nousevat hitaasti, pieni painonsiirto ylävartalossa
					local vaihe=M.vaihe(m.Name)
					local persoona=K.PERSOONAT[C.data(m).persoona] or {tahti=1,liike=1}
					local h = math.sin(aika * 1.75 * persoona.tahti + vaihe)*persoona.liike
					local s=tilat[m]
					if not C.data(m).liike and not C.data(m).istuin and not (s and s.pohja) then
						lisaaNiveleen(r,"lantio",CFrame.new(math.sin(aika*0.65*persoona.tahti+vaihe)*0.045*persoona.liike,0,0))
					end
					lisaaNiveleen(r, "vartalo", CFrame.Angles(rad(0.9) * h, rad(1.2) * math.noise(aika * 0.35, vaihe), rad(0.8) * math.noise(aika * 0.3, vaihe + 5)))
					lisaaNiveleen(r, "oOlka", CFrame.Angles(0, 0, rad(0.9) * h))
					lisaaNiveleen(r, "vOlka", CFrame.Angles(0, 0, rad(-0.9) * h))
				end
			end
		end
	end
	-- pään lisäliikkeet kootaan yhdeksi muunnokseksi per hahmo (puhe + kääntymisen johto)
	local paat = {}
	for m, p in pairs(puheet) do
		local _, tv, env = puheTila(m, aika)
		local x = aika - p.alku
		local verho = math.clamp(math.min(x / 0.25, (p.kesto - x) / 0.3), 0, 1)
		local nyokkays = tv and env * rad(tv.p and 5 or 2) * (p.huuto and 1.6 or 1) or 0
		local kallistus = (tv and tv.kys) and env * rad(7) or 0
		local ya = math.noise(aika * 1.1, p.siemen) * rad(5) * verho
		local ro = math.noise(aika * 0.9, p.siemen + 7) * rad(3) * verho
		paat[m] = CFrame.Angles(-nyokkays, ya, ro + kallistus)
	end
	for m, s in pairs(tilat) do
		if s.johto and math.abs(s.johto) > 0.001 then
			-- Katse johtaa jo liikettä; älä lisää sen päälle toista täyttä päänjohtoa.
			paat[m] = CFrame.Angles(0, s.johto * (1 - s.kw), 0) * (paat[m] or I)
		end
	end
	-- vapaa katse: paikallaan oleva hahmo, jolla ei ole katsetta eikä puhetta, vilkuilee välillä hieman sivuille
	if C.asetukset.elavoitys ~= false and fo then
		for _, m in ipairs(fo:GetChildren()) do
			local s = tilat[m]
			if m:IsA("Model") and not paat[m] and not (s and s.kw > 0.05) then
				local vaihe = (#m.Name * 2.71) % 10
				local ya = math.noise(aika * 0.22, vaihe) * rad(14)
				local pi = math.noise(aika * 0.18, vaihe + 3) * rad(5)
				paat[m] = CFrame.Angles(pi, ya, 0)
			end
		end
	end
	for m, cf in pairs(paat) do
		local r = m.Parent and rigi(m)
		if r and r.nivel.paa then lisaaNiveleen(r, "paa", cf) end
	end
end

-- kääntymisen johto: pää kääntyy ensin kohti uutta suuntaa (radiaaneina, + = vasemmalle), vartalo seuraa
function M.paaJohto(m, kulma)
	tila(m).johto = kulma
end

---------------------------------------------------------------- ilmeet, räpytys, puhe
local function kasvo(m)
	local f = kasvot[m]
	if f == nil then
		local head = m:FindFirstChild("Head")
		local fc = head and head:FindFirstChildOfClass("FaceControls")
		f = fc and { fc = fc, from = {}, to = {}, e = 1, viim = {}, rapSeur = C.aika() + 0.8 + math.random() * 3, rap = -1,
			puheLoppu = 0, leuka = 0, leukaKohde = 0, leukaSeur = 0, siemen = math.random() * 50 + 0.5 } or false
		kasvot[m] = f
	end
	return f or nil
end

local function kasvoArvo(f, p)
	local a, b = f.from[p] or 0, f.to[p] or 0
	return math.clamp(a + (b - a) * f.e, 0, 1)
end

-- (laatu 2) räpäytys ilmeen tai katseen vaihtuessa: luonnollinen ja peittää siirtymän
local function rapayta(f, todennakoisyys)
	if C.laatu() >= 2 and math.random() < todennakoisyys then f.rapSeur = math.min(f.rapSeur, C.aika() + 0.02) end
end

function M.klassinenIlme(m,nimi)
	local head=m:FindFirstChild("Head")
	local face=head and head:FindFirstChildOfClass("Decal")
	local kartta=m:FindFirstChild("ElokuvaIlmeet")
	local arvo=type(nimi)=="string" and kartta and kartta:FindFirstChild(nimi)
	local uri=arvo and (arvo:IsA("StringValue") and arvo.Value or arvo:IsA("Decal") and arvo.Texture)
	-- KASVOT on omistajan tayttama vapaaehtoinen nimetty kuvakirjasto.
	-- Jos nimea ei ole kirjastossa, vanha hahmokohtainen ElokuvaIlmeet toimii.
	local omaId = type(nimi) == "string" and K.KASVOT and K.KASVOT[nimi]
	if type(omaId) == "number" and omaId > 0 then uri="rbxassetid://"..tostring(math.floor(omaId)) end
	if not face and head and uri then
		face=Instance.new("Decal")
		face.Name="face"
		face.Face=Enum.NormalId.Front
		face.Texture=uri
		face.Parent=head
		decalAlut[face]=false -- luotu tarra poistetaan palauta-koukussa
	end
	if face and uri then
		if decalAlut[face]==nil then decalAlut[face]=face.Texture end
		face.Texture=uri
		return true
	end
	local avain=m.Name..":"..tostring(nimi)
	if not decalVaroitukset[avain] then
		decalVaroitukset[avain]=true
		warn("Elokuva VAROITUS: "..m.Name.." ei näytä ilmettä "..tostring(nimi).."; tarvitaan dynaaminen pää tai ElokuvaIlmeet-kartan decal")
	end
	return false
end

function M.palautaKlassiset()
	for face,uri in pairs(decalAlut) do
		if face.Parent then
			if uri == false then face:Destroy() else face.Texture=uri end
		end
	end
	decalAlut,decalVaroitukset={},{}
end

-- Kasvojen punastus ja paidan teksti ovat opt-in-ominaisuuksia, eivat
-- muuta klassisten/dynaamisten vanhojen kohtauksien ulkonakoa.
local punastukset, paitatekstit = {}, {}
local PUNAINEN = Color3.fromRGB(255, 70, 60)

function M.punastu(m, voimakkuus, kesto)
	local head = m and m:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return end
	local vanha = punastukset[m]
	if vanha then
		C.peru(vanha.sisaan)
		C.peru(vanha.ulos)
		vanha.token += 1
	end
	if voimakkuus == false then
		if vanha then
			head.Color = vanha.alku
			punastukset[m] = nil
		end
		return
	end
	local voima = voimakkuus == true and 1 or tonumber(voimakkuus) or 1
	voima = math.clamp(voima, 0, 1)
	local tieto = vanha or { alku = head.Color, token = 0 }
	tieto.token += 1
	punastukset[m] = tieto
	local token, id = tieto.token, C.ajoId
	local kohde = tieto.alku:Lerp(PUNAINEN, voima)
	tieto.sisaan = C.tween(function(arvo)
		if head.Parent and punastukset[m] == tieto and tieto.token == token then head.Color = arvo end
	end, head.Color, kohde, 0.16, "Quad")
	C.viive(math.max(0, tonumber(kesto) or 0.8), function()
		if id ~= C.ajoId or not head.Parent or punastukset[m] ~= tieto or tieto.token ~= token then return end
		tieto.ulos = C.tween(function(arvo)
			if head.Parent and punastukset[m] == tieto and tieto.token == token then head.Color = arvo end
		end, head.Color, tieto.alku, 0.24, "Sine", nil, {
			valmis = function()
				if punastukset[m] == tieto and tieto.token == token then
					head.Color = tieto.alku
					punastukset[m] = nil
				end
			end,
		})
	end)
end

function M.paita(m, teksti, vari, koko)
	local vartalo = m and (m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso"))
	if not (vartalo and vartalo:IsA("BasePart")) then return end
	local nykyinen = paitatekstit[m] or vartalo:FindFirstChild("ElokuvaPaitateksti")
	if nykyinen then
		nykyinen:Destroy()
		paitatekstit[m] = nil
	end
	if teksti == false then return end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "ElokuvaPaitateksti"
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.AlwaysOnTop = false
	gui.PixelsPerStud = 200
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.Adornee = vartalo
	local lappu = Instance.new("TextLabel")
	lappu.Name = "Teksti"
	lappu.BackgroundTransparency = 1
	lappu.Size = UDim2.fromScale(1, 1)
	lappu.Font = Enum.Font.GothamBold
	lappu.Text = tostring(teksti)
	lappu.TextColor3 = C.vari(vari, Color3.new(1, 1, 1))
	lappu.TextScaled = true
	lappu.TextWrapped = true
	lappu.TextStrokeColor3 = Color3.new(0, 0, 0)
	lappu.TextStrokeTransparency = 0.2
	lappu.Parent = gui
	local kirjasinkoko = Instance.new("UITextSizeConstraint")
	kirjasinkoko.MinTextSize = 8
	kirjasinkoko.MaxTextSize = math.max(8, math.floor(tonumber(koko) or 56))
	kirjasinkoko.Parent = lappu
	gui.Parent = vartalo
	paitatekstit[m] = gui
end

function M.ilme(m, nimi, kesto)
	local f = kasvo(m)
	if not f then M.klassinenIlme(m,nimi) return end
	local arvot = type(nimi) == "table" and nimi or K.ILMEET[nimi]
	if not arvot then error("tuntematon ilme: " .. tostring(nimi)) end
	local uusi = {}
	for p in pairs(f.from) do uusi[p] = kasvoArvo(f, p) end
	for p in pairs(f.to) do uusi[p] = kasvoArvo(f, p) end
	f.from = uusi
	local lasit=false
	for _,o in ipairs(m:GetChildren()) do if M.onLasit(o) then lasit=true break end end
	f.to = M.vahvistaIlme(arvot,lasit)
	f.e = 0
	C.peru(f.tw)
	kesto = kesto or 0.15
	-- laatu 2: iso ilme ponnahtaa hieman yli ja asettuu
	local tyyli = "Quad"
	if C.laatu() >= 2 and kesto > 0 then
		for _, v in pairs(arvot) do
			if v >= 0.7 then tyyli = "Back" break end
		end
		rapayta(f, 0.5)
	end
	f.tw = C.tween(function(x) f.e = x end, 0, 1, kesto, tyyli, Enum.EasingDirection.Out)
end

function M.puhe(m, kesto)
	local f = kasvo(m)
	if f then f.puheLoppu = C.aika() + kesto f.vainSuu = true end
end

-- tavutus: teksti -> { {t, d, v = "a"|"o"|"e", auki, p = painotus, kys = kysymys} }, kokonaiskesto
local VOK = { a = "a", ["ä"] = "a", o = "o", u = "o", ["ö"] = "o", ["å"] = "o", ["Ä"] = "a", ["Ö"] = "o", ["Å"] = "o", e = "e", i = "e", y = "e" }
function M.tavuta(teksti, tempo)
	tempo = tempo or 1
	local puhdas = (tostring(teksti):gsub("<[^>]*>", ""))
	local tavut, t = {}, 0
	for sana in puhdas:gmatch("%S+") do
		local pieni = sana:lower()
		local ryhmat, edel, kirjaimia = {}, false, 0
		if not utf8.len(pieni) then pieni = pieni:gsub("[\128-\255]", "") end
		for _, c in utf8.codes(pieni) do
			local ch = utf8.char(c)
			local v = VOK[ch]
			if v and not edel then table.insert(ryhmat, v) end
			edel = v ~= nil
			if ch:match("%w") then kirjaimia += 1 end
		end
		if #ryhmat == 0 and kirjaimia > 0 then ryhmat = { "e" } end
		local painotus = sana:find("!", 1, true) ~= nil or (kirjaimia > 1 and sana:upper() == sana and sana:lower() ~= sana)
		local kys = sana:find("?", 1, true) ~= nil
		for i, v in ipairs(ryhmat) do
			local d = 0.12 * (0.85 + math.random() * 0.3) * (painotus and 1.15 or 1) / tempo
			table.insert(tavut, { t = t, d = d, v = v, auki = (painotus and 1 or 0.72) * (0.85 + math.random() * 0.3),
				p = painotus and i == 1, kys = kys and i == #ryhmat })
			t += d
		end
		local tauko = 0.035
		if sana:find("%.%.%.$") or sana:find("…$") then tauko = 0.38
		elseif sana:find("[%.!%?]$") then tauko = 0.26
		elseif sana:find("[,;:%-]$") then tauko = 0.13 end
		if kirjaimia > 0 or tauko > 0.035 then t += tauko / tempo end
	end
	return tavut, t
end

-- puheen kesto ilman satunnaisuutta (aikajanan jalkeen-ajoitus ja tarkistus): tavu = s/tavu (oletus 0.12), tauot kuten tavutuksessa
function M.arvioiKesto(teksti, tempo, tavu)
	tempo = tempo or 1
	local k = (tavu or 0.12) / 0.12
	local puhdas = (tostring(teksti):gsub("<[^>]*>", ""))
	local t = 0
	for sana in puhdas:gmatch("%S+") do
		local pieni = sana:lower()
		if not utf8.len(pieni) then pieni = pieni:gsub("[\128-\255]", "") end
		local tavuja, edel, kirjaimia = 0, false, 0
		for _, c in utf8.codes(pieni) do
			local ch = utf8.char(c)
			local v = VOK[ch]
			if v and not edel then tavuja += 1 end
			edel = v ~= nil
			if ch:match("%w") then kirjaimia += 1 end
		end
		if tavuja == 0 and kirjaimia > 0 then tavuja = 1 end
		local painotus = sana:find("!", 1, true) ~= nil or (kirjaimia > 1 and sana:upper() == sana and sana:lower() ~= sana)
		t += tavuja * 0.12 * (painotus and 1.15 or 1) * k / tempo
		local tauko = 0.035
		if sana:find("%.%.%.$") or sana:find("…$") then tauko = 0.38
		elseif sana:find("[%.!%?]$") then tauko = 0.26
		elseif sana:find("[,;:%-]$") then tauko = 0.13 end
		if kirjaimia > 0 or tauko > 0.035 then t += tauko / tempo end
	end
	return t
end

-- tavutettu puhe: suu liikkuu tavujen tahdissa, pää nyökkii painotuksille. Palauttaa puheen keston.
-- o: tempo, maxKesto (puhe tiivistetään mahtumaan), huuto, tavut (valmiiksi lasketut),
--    verho = { 0..1, ... } (TTS-äänen voimakkuus verhoHz:n välein: suu aukeaa äänen mukaan)
function M.puheTeksti(m, teksti, o)
	o = o or {}
	local tavut, kesto = o.tavut, nil
	if not tavut then tavut, kesto = M.tavuta(teksti, o.tempo) end
	kesto = kesto or ((#tavut > 0) and (tavut[#tavut].t + tavut[#tavut].d) or 0)
	if o.maxKesto and kesto > o.maxKesto and kesto > 0 then
		local k = o.maxKesto / kesto
		for _, tv in ipairs(tavut) do tv.t *= k tv.d *= k end
		kesto = o.maxKesto
	end
	puheet[m] = { tavut = tavut, alku = C.aika(), kesto = kesto, huuto = o.huuto, i = 1, siemen = math.random() * 100,
		verho = o.verho, verhoHz = o.verhoHz or 30 }
	local f = kasvo(m)
	if f then f.puheLoppu = 0 f.vainSuu = false end
	return kesto, tavut
end

-- nykyinen tavu ja sen verho (0..1) puheelle
function puheTila(m, nyt)
	local p = puheet[m]
	if not p then return nil end
	local x = nyt - p.alku
	if x > p.kesto + 0.2 or x < 0 then
		if x > p.kesto + 0.2 then puheet[m] = nil end
		return nil
	end
	while p.i <= #p.tavut and x > p.tavut[p.i].t + p.tavut[p.i].d do p.i += 1 end
	local tv = p.tavut[p.i]
	if not tv or x < tv.t then return p, nil, 0 end
	local u = (x - tv.t) / tv.d
	local env = u < 0.35 and (u / 0.35) or (u > 0.7 and math.max(0, (1 - u) / 0.3) or 1)
	return p, tv, env
end

-- suu kiinni heti (kansikuva)
function M.lopetaPuhe(m)
	local f = kasvo(m)
	puheet[m] = nil
	if f then f.puheLoppu, f.leuka, f.leukaKohde = 0, 0, 0 end
end

-- (laatu 2) silmät: pienet katseenhypyt, silmät johtavat katsetta (pää kääntyy perässä), kulmat elävät puhuessa
local function silmat(m, f, arvot, nyt, dts)
	local persoona=K.PERSOONAT[C.data(m).persoona] or {tahti=1,katse=1}
	if nyt >= (f.sakSeur or 0) then
		f.sakSeur = nyt + (0.5 + math.random() * 1.8)/persoona.tahti
		if math.random() < 0.35 then
			f.sakX, f.sakY = 0, 0
		else
			f.sakX, f.sakY = (math.random() - 0.5) * 0.36*persoona.katse, (math.random() - 0.5) * 0.2*persoona.katse
		end
	end
	local tx, ty = f.sakX or 0, f.sakY or 0
	local s = tilat[m]
	local head = m:FindFirstChild("Head")
	if s and s.katse ~= f.katseKohde then
		f.katseKohde = s.katse
		if s.katse then rapayta(f, 0.7) end
	end
	if s and s.katse and s.kw > 0.01 and head then
		local p = C.kohdePiste(s.katse)
		if p then
			local d = head.CFrame:VectorToObjectSpace(p - head.Position)
			local yaw = math.atan2(-d.X, -d.Z)
			local pitch = math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))
			tx = tx * (1 - s.kw) + math.clamp(yaw / rad(35), -1, 1) * 0.75 * s.kw
			ty = ty * (1 - s.kw) + math.clamp(pitch / rad(30), -1, 1) * 0.6 * s.kw
		end
	end
	local k = math.min(1, dts * 30)
	f.silmaX = (f.silmaX or 0) + (tx - (f.silmaX or 0)) * k
	f.silmaY = (f.silmaY or 0) + (ty - (f.silmaY or 0)) * k
	local x, y = f.silmaX, f.silmaY
	if x > 0.005 then
		arvot.EyesLookLeft = (arvot.EyesLookLeft or 0) + x
	elseif x < -0.005 then
		arvot.EyesLookRight = (arvot.EyesLookRight or 0) - x
	end
	if y > 0.005 then
		arvot.EyesLookUp = (arvot.EyesLookUp or 0) + y
	elseif y < -0.005 then
		arvot.EyesLookDown = (arvot.EyesLookDown or 0) - y
	end
	if nyt < f.puheLoppu and not f.vainSuu then
		local b = math.max(0, math.noise(nyt * 2.2, f.siemen)) * 0.5
		for _, p in ipairs({ "LeftInnerBrowRaiser", "RightInnerBrowRaiser", "LeftOuterBrowRaiser", "RightOuterBrowRaiser" }) do
			arvot[p] = (arvot[p] or 0) + b
		end
	end
end

local function asetaKasvo(fc, p, v) fc[p] = v end

local function paivitaKasvot(dts)
	local nyt = C.aika()
	local rap = C.asetukset.rapytys ~= false and not C.rapytysPois
	local laatu2 = C.laatu() >= 2
	for m, f in pairs(kasvot) do
		if tilat[m] and tilat[m].jahmetys then continue end
		if f and f.fc.Parent then
			if f.vainSuu and nyt >= f.puheLoppu + 0.3 then f.vainSuu = false end
			local arvot = {}
			for p in pairs(f.from) do arvot[p] = kasvoArvo(f, p) end
			for p in pairs(f.to) do arvot[p] = kasvoArvo(f, p) end
			-- Pelkkä suu ei ota silmiä puheen ohjaukseen. Nollakanava kirjoitetaan
			-- myös räpäytyksen jälkeen: oletus-idle voi muuten jättää silmät kiinni.
			if f.vainSuu then
				arvot.LeftEyeClosed = arvot.LeftEyeClosed or 0
				arvot.RightEyeClosed = arvot.RightEyeClosed or 0
			end
			if rap then
				if nyt >= f.rapSeur then
					f.rap = 0
					f.rapSeur = nyt + 2.2 + math.random() * 3.5
				end
				if f.rap >= 0 then
					f.rap += dts
					local t = f.rap / 0.14
					local v = t < 0.45 and (t / 0.45) or math.max(0, 1 - (t - 0.45) / 0.55)
					if t >= 1 then f.rap = -1 v = 0 end
					arvot.LeftEyeClosed = math.max(arvot.LeftEyeClosed or 0, v)
					arvot.RightEyeClosed = math.max(arvot.RightEyeClosed or 0, v)
				end
			end
			-- sakkadit: silmät tekevät pieniä satunnaisia hyppyjä (elävöitys); laatu 2:ssa silmat() hoitaa ne
			if C.asetukset.elavoitys ~= false and not laatu2 then
				local persoona=K.PERSOONAT[C.data(m).persoona] or {tahti=1,katse=1}
				if nyt >= (f.sakSeur or 0) then
					f.sakSeur = nyt + (0.6 + math.random() * 2.2)/persoona.tahti
					f.sakX, f.sakY = (math.random() * 2 - 1) * 0.18*persoona.katse, (math.random() * 2 - 1) * 0.1*persoona.katse
				end
				local sx, sy = f.sakX or 0, f.sakY or 0
				if sx > 0 then arvot.EyesLookRight = math.clamp((arvot.EyesLookRight or 0) + sx, 0, 1) else arvot.EyesLookLeft = math.clamp((arvot.EyesLookLeft or 0) - sx, 0, 1) end
				if sy > 0 then arvot.EyesLookUp = math.clamp((arvot.EyesLookUp or 0) + sy, 0, 1) else arvot.EyesLookDown = math.clamp((arvot.EyesLookDown or 0) - sy, 0, 1) end
			end
			local p, tv, env = puheTila(m, nyt)
			local verho = p and p.verho
			-- TTS-puhe: suu aukeaa äänen voimakkuuden mukaan, suun muoto tulee tavujen vokaaleista
			if verho then env = verho[math.floor((nyt - p.alku) * p.verhoHz) + 1] or 0 end
			if tv or (verho and env > 0) then
				f.leukaKohde = env * (tv and tv.auki or 0.8) * (p.huuto and 1.25 or 1)
				f.suuVokaali = tv and tv.v or f.suuVokaali or "a"
				if tv and (tv.p or tv.kys) then
					local b = env * 0.55
					for _, n in ipairs({ "LeftInnerBrowRaiser", "RightInnerBrowRaiser", "LeftOuterBrowRaiser", "RightOuterBrowRaiser" }) do
						arvot[n] = math.clamp((arvot[n] or 0) + b, 0, 1)
					end
				end
			elseif p then
				f.leukaKohde = 0
			elseif nyt < f.puheLoppu then
				if nyt >= f.leukaSeur then
					f.leukaKohde = 0.08 + math.random() * 0.42
					f.leukaSeur = nyt + 0.06 + math.random() * 0.08
					f.suuMuoto = math.random()
				end
			else
				f.leukaKohde = 0
			end
			f.leuka += (f.leukaKohde - f.leuka) * math.min(1, dts * (p and 34 or 28))
			if f.leuka > 0.005 then
				local L = f.leuka
				local function lisaa(n, v) arvot[n] = math.clamp((arvot[n] or 0) + v, 0, 1) end
				if p and f.suuVokaali then
					-- vokaalin mukainen suun muoto: a = auki, o = pyöreä, e = leveä
					if f.suuVokaali == "a" then
						lisaa("JawDrop", L * 0.6) lisaa("LeftLipStretcher", L * 0.12) lisaa("RightLipStretcher", L * 0.12)
					elseif f.suuVokaali == "o" then
						lisaa("JawDrop", L * 0.38) lisaa("Funneler", L * 0.7) lisaa("Pucker", L * 0.22)
					else
						lisaa("JawDrop", L * 0.26) lisaa("LeftLipStretcher", L * 0.55) lisaa("RightLipStretcher", L * 0.55)
						lisaa("LeftUpperLipRaiser", L * 0.2) lisaa("RightUpperLipRaiser", L * 0.2)
					end
				else
					lisaa("JawDrop", L)
					if (f.suuMuoto or 0) > 0.6 then lisaa("Funneler", L * 0.6) end
				end
			end
			if laatu2 then silmat(m, f, arvot, nyt, dts) end
			for p, v in pairs(arvot) do
				v = math.clamp(v, 0, 1)
				-- laatu 2: kirjoitetaan joka ruutu, koska hahmon animaatio (dynaamisen pään oletus-idle räpyttää)
				-- ohjaa samoja kanavia ja ylikirjoittaisi ilmeen (esim. silmat_kiinni ei muuten pysy kiinni)
				if laatu2 or f.vainSuu or math.abs((f.viim[p] or -1) - v) > 0.003 then
					pcall(asetaKasvo, f.fc, p, v)
					f.viim[p] = v
				end
			end
			for p, v in pairs(f.viim) do
				if arvot[p] == nil and v ~= 0 then
					pcall(function() f.fc[p] = 0 end)
					f.viim[p] = 0
				end
			end
		elseif f then
			kasvot[m] = nil
		end
	end
end

---------------------------------------------------------------- esilaskenta (ettei ensimmäinen käyttö nyki)
local function esilaske(kohtaus)
	local lista = C.laajenna((kohtaus and kohtaus.tapahtumat) or {})
	local tehty = {}
	for _, x in ipairs(lista) do
		local ev = x.ev
		if ev.hahmo ~= nil and (type(ev.poosi) == "string" or type(ev.ele) == "string") then
			local nimet = {}
			if type(ev.poosi) == "string" then table.insert(nimet, ev.poosi) end
			local E = type(ev.ele) == "string" and K.ELEET[ev.ele]
			if E then for _, a in ipairs(E) do table.insert(nimet, a[2]) end end
			for _, m in ipairs(C.hahmot(ev.hahmo)) do
				for _, n in ipairs(nimet) do
					local key = m.Name .. "|" .. n
					if not tehty[key] and K.POOSIT[n] then
						tehty[key] = true
						pcall(laske, m, n)
					end
				end
			end
		end
	end
end

---------------------------------------------------------------- init
function M.init(c)
	C = c
	K = C.K

	C.kun("ennenAnimaatiota", palautaKerrokset)
	C.kun("esisim", function(dts)
		local fo = C.kansio("Hahmot")
		for _, m in ipairs(fo and fo:GetChildren() or {}) do
			if m:IsA("Model") then rigi(m) end
		end
		for m, r in pairs(rigit) do
			if m.Parent then
				for _, j in pairs(r.nivel) do kerrokset[j] = { pohja = j.Transform } end
			end
		end
		sovella(dts)
		elavoita(dts)
		for m, r in pairs(rigit) do
			if not m.Parent then continue end
			local s=tilat[m]
			if s and s.jahmetys then
				for key,cf in pairs(s.jahmetys.nivelet) do if r.nivel[key] then r.nivel[key].Transform=cf end end
			end
			for key, j in pairs(r.nivel) do
				local ed = kerrokset[j]
				if not ed then continue end
				if key == "vartalo" or key == "paa" then
					local s = tilat[m]
					local katse = key == "paa" and s and s.kw > 0.001
					local tw = key == "paa" and C.data(m).kaannosTw
					local kaantyy = tw and not tw.ohi
					local raja = kaantyy and 60 or katse and (s.katseRaja or 110) or 100
					local rajattu, yli = M.rajaaKierto(j.Transform, rad(raja))
					if yli then
						j.Transform = rajattu
						if not katse and not kaantyy and not nivelVaroitukset[j] then
							nivelVaroitukset[j] = true
							warn(("Elokuva VAROITUS: %s / %s ylitti 100 astetta; kulma rajattiin suunta säilyttäen"):format(m.Name, NIVELET[key]))
						end
					end
				end
				-- Valinnainen lopullisen kaulamuunnoksen nopeusraja, myös johto/idle mukana.
				if key=="paa" and type(C.asetukset.katseNopeus)=="number" and C.asetukset.katseNopeus>0 then
					local d=C.data(m)
					local edellinen=d.kaulaEdellinen or ed.pohja
					local _,kulma=(edellinen.Rotation:Inverse()*j.Transform.Rotation):ToAxisAngle()
					local askel=rad(C.asetukset.katseNopeus)*math.max(0,dts)
					if math.abs(kulma)>askel and math.abs(kulma)>0.00001 then
						j.Transform=edellinen.Rotation:Lerp(j.Transform.Rotation,askel/math.abs(kulma))+j.Transform.Position
					end
					d.kaulaEdellinen=j.Transform
				end
				ed.tulos = j.Transform
			end
		end
	end)
	C.kun("paivitys", function(dts)
		for m,s in pairs(tilat) do
			if s.liikeEle and s.liikeEle ~= s.eleId then s.liikeEle=nil end
			if s.liikeEle and not C.data(m).liike then
				s.liikeEle=nil
				s.eleId+=1 -- Myös jo jonossa olevat paniikkipoosit peruuntuvat.
				M.vapauta(m,0.2)
				s.lomitus,s.jatko=nil,false
			end
		end
		paivitaKasvot(dts)
	end)

	C.kun("palauta", function()
		palautaKerrokset()
		table.clear(nivelVaroitukset)
		table.clear(katseVaroitukset)
		for m in pairs(rigit) do if m.Parent then C.data(m).kaulaEdellinen=nil end end
		for m, s in pairs(tilat) do
			M.vapautaJahmetys(m)
			C.peru(s.tw)
			C.peru(s.kwTw)
			local r = rigit[m]
			if r and m.Parent then
				for _, j in pairs(r.nivel) do j.Transform = I end
			end
		end
		table.clear(tilat)
		table.clear(puheet)
		for m, f in pairs(kasvot) do
			if f then C.peru(f.tw) end
		end
		table.clear(kasvot)
		M.palautaKlassiset()
		for m, tieto in pairs(punastukset) do
			C.peru(tieto.sisaan)
			C.peru(tieto.ulos)
			local head = m:FindFirstChild("Head")
			if head and head:IsA("BasePart") then head.Color = tieto.alku end
		end
		table.clear(punastukset)
		for _, gui in pairs(paitatekstit) do if gui.Parent then gui:Destroy() end end
		table.clear(paitatekstit)
		for o,d in pairs(lasiAlut) do C.peru(d.tw) if o.Parent then o[d.ominaisuus]=d.alku end end
		lasiAlut={}
		local fo = C.kansio("Hahmot")
		for _, m in ipairs(fo and fo:GetChildren() or {}) do
			local head = m:FindFirstChild("Head")
			local fc = head and head:FindFirstChildOfClass("FaceControls")
			if fc then
				for _, p in ipairs({ "JawDrop", "LeftEyeClosed", "RightEyeClosed", "Funneler", "TongueOut", "Pucker", "EyesLookLeft", "EyesLookRight", "EyesLookUp", "EyesLookDown", "LeftLipStretcher", "RightLipStretcher" }) do
					pcall(function() fc[p] = 0 end)
				end
				for p in pairs(K.ILMEET.shokki) do pcall(function() fc[p] = 0 end) end
				for _, nimi in ipairs({ "virne", "suru", "raivo", "inho", "epaily", "hammentynyt", "miettii", "kieli", "posket", "omahyvainen", "nolo" }) do
					for p in pairs(K.ILMEET[nimi]) do pcall(function() fc[p] = 0 end) end
				end
			end
		end
	end)

	C.kun("aloita", function(kohtaus, as)
		local fo = C.kansio("Hahmot")
		for _, m in ipairs(fo and fo:GetChildren() or {}) do
			if m:IsA("Model") then
				kasvo(m)
				-- laatu 2: kaikki hahmot hengittävät (myös ne, joilla ei ole poosia)
				if C.laatu() >= 2 and m:FindFirstChildOfClass("Humanoid") then tila(m) end
			end
		end
		esilaske(kohtaus)
	end)

	C.parametrit({ "sailyta", "raja", "vartalo", "kerrat", "pida", "napakka", "dy", "voima", "tempo", "looppi", "kesto", "tyyli", "pohja", "ennakko", "kohta", "toinen", "ennakointi", "lomitus" })
	C.rekisteroiHahmo("pohja", function(m, ev)
		if ev.pohja == false and ev.poosi == nil and ev.ele == nil then M.poistaPohja(m, ev.kesto, true) end
	end, { lisa = true })
	C.rekisteroiHahmo("persoona",function(m,ev) C.data(m).persoona=ev.persoona or nil end,{lisa=true})
	C.tarkistaja(function(ev,v)
		if ev.persoona and not K.PERSOONAT[ev.persoona] then v("tuntematon persoona: "..tostring(ev.persoona)) end
		if ev.askelNopeus~=nil and (type(ev.askelNopeus)~="number" or ev.askelNopeus<=0) then v("askelNopeus: tarvitaan positiivinen numero") end
		if type(ev.kaaret)=="number" and ev.kaaret<0 then v("kaaret: säde ei saa olla negatiivinen") end
	end)

	C.rekisteroiHahmo("poosi", function(m, ev, id)
		local s = tila(m)
		s.eleId = (s.eleId or 0) + 1
		if ev.pohja == false then s.pohja, s.pohjaNimi = nil, nil end
		if ev.poosi == false or ev.poosi == "pois" then
			M.vapauta(m, ev.kesto)
			return
		end
		local nimi = ev.poosi
		if ev.dy and type(nimi) == "string" then
			local P = table.clone(poosikuvaus(nimi) or {})
			local l = P.lantio and table.clone(P.lantio) or { 0, 0, 0 }
			l.dy = (l.dy or 0) + ev.dy
			P.lantio = l
			nimi = P
		end
		-- ennakointi = true: pieni vastaliike ennen poosia ja ylilyönti perään (Back InOut)
		local kesto = ev.kesto or (ev.ennakointi and 0.35) or 0.2
		if type(ev.poosi)=="string" and ev.poosi:sub(1,5)=="istuu" and C.Keho then
			C.Keho.sovitaIstuminen(m,ev,nimi,kesto)
		end
		if ev.pohja then s.pohja, s.pohjaNimi = nil, nil end
		if ev.ennakko then
			-- anticipation: lyhyt vastaliike (painuu ja kerää voimaa) ennen varsinaista poosia
			local ek = type(ev.ennakko) == "number" and ev.ennakko or 0.12
			local oma = s.eleId
			M.poosi(m, "ennakko", ek * 0.8, "Sine", 1)
			C.odota(ek)
			if s.eleId ~= oma or id ~= C.ajoId then return end
		end
		M.poosi(m, nimi, kesto, ev.tyyli or ((ev.napakka or ev.ennakointi) and "Back") or "Quad", ev.voima,
			ev.ennakointi and Enum.EasingDirection.InOut or nil, ev.lomitus, ev.pohja, ev.sailyta)
		if ev.pohja then s.pohja, s.pohjaNimi = laske(m, nimi), nimi end
		if type(ev.pida) == "number" then
			local oma = s.eleId
			C.viive(kesto + ev.pida, function() if s.eleId == oma then M.vapauta(m, 0.25) end end)
		end
	end)
	C.rekisteroiHahmo("ele", function(m, ev)
		if ev.pohja == false then M.poistaPohja(m, ev.kesto, true) end
		if ev.ele == false then
			local s = tila(m)
			s.eleId = (s.eleId or 0) + 1
			M.vapauta(m, 0.25)
			return
		end
		M.ele(m, ev.ele, ev)
	end)
	C.rekisteroiHahmo("vapina", function(m, ev)
		local s = tila(m)
		C.peru(s.vapTw)
		s.vapTw = C.tween(function(v) s.vapina = v end, s.vapina, ev.vapina or 0, 0.2, "Sine")
		if ev.kesto and (ev.vapina or 0) > 0 then
			C.viive(ev.kesto, function()
				C.peru(s.vapTw)
				s.vapTw = C.tween(function(v) s.vapina = v end, s.vapina, 0, 0.3, "Sine")
			end)
		end
	end)
	C.rekisteroiHahmo("kosketa", function(m, ev) M.kosketa(m, ev) end)
	C.rekisteroiHahmo("suu", function(m, ev) M.puhe(m, tonumber(ev.suu) or ev.kesto or 1.5) end, { lisa = true })
	C.rekisteroiHahmo("katse", function(m, ev, id, i, n, onLisa)
		tila(m).kuuntelee = nil
		tila(m).katseKaanto = ev.kaanny ~= nil and ev.kaanny == ev.katse
		M.katse(m, ev.katse, not onLisa and ev.kesto or nil, ev)
	end, { lisa = true })
		C.rekisteroiHahmo("ilme", function(m, ev, id, i, n, onLisa)
			M.ilme(m, ev.ilme, (not onLisa and ev.kesto) or 0.15)
		end, { lisa = true })
		C.parametrit({ "vari", "koko" })
		C.rekisteroiHahmo("punastu", function(m, ev)
			M.punastu(m, ev.punastu, ev.kesto)
		end, { lisa = true })
		C.rekisteroiHahmo("paita", function(m, ev)
			M.paita(m, ev.paita, ev.vari, ev.koko)
		end, { lisa = true })

		C.tarkistaja(function(ev, v, w)
			if w and type(ev.ilme)=="string" then
				for _,m in ipairs(C.hahmot(ev.hahmo)) do
					local h=m:FindFirstChild("Head")
					local kartta=m:FindFirstChild("ElokuvaIlmeet")
					local id = K.KASVOT and K.KASVOT[ev.ilme]
					if h and not h:FindFirstChildOfClass("FaceControls")
						and not (kartta and kartta:FindFirstChild(ev.ilme))
						and not (type(id) == "number" and id > 0) then
						w(m.Name..": klassinen pää ei tue ilmettä "..ev.ilme.."; lisää T.ilmekartta/decal (kasvot) tai dynaaminen pää")
					end
				end
			end
			if ev.hahmo == nil then return end
			if ev.punastu ~= nil and ev.punastu ~= false and ev.punastu ~= true and
				(type(ev.punastu) ~= "number" or ev.punastu < 0 or ev.punastu > 1) then
				v("punastu: käytä numeroa 0..1 tai false")
			end
			if ev.paita ~= nil and ev.paita ~= false and (type(ev.paita) ~= "string" or ev.paita == "") then
				v("paita: anna näkyvä teksti tai false")
			end
			if ev.paita ~= nil and ev.koko ~= nil and (type(ev.koko) ~= "number" or ev.koko < 8 or ev.koko > 200) then
				v("paita.koko: fonttikoon yläräjä on 8..200")
			end
		if ev.raja ~= nil and (type(ev.raja) ~= "number" or ev.raja ~= ev.raja or ev.raja < 0 or ev.raja > 110) then v("katse.raja: luku 0…110 astetta") end
		if ev.vartalo ~= nil and type(ev.vartalo) ~= "boolean" then v("katse.vartalo: true tai false") end
		if type(ev.poosi) == "string" and ev.poosi ~= "pois" and not K.POOSIT[ev.poosi] then v("tuntematon poosi '" .. ev.poosi .. "'") end
		if type(ev.ele) == "string" and not K.ELEET[ev.ele] then v("tuntematon ele '" .. ev.ele .. "'") end
		if type(ev.ilme) == "string" and not K.ILMEET[ev.ilme] then v("tuntematon ilme '" .. ev.ilme .. "'") end
		if type(ev.katse) == "string" and ev.katse ~= "kamera" and not C.etsiMika(ev.katse) then v("katse: '" .. ev.katse .. "' ei löydy") end
	end)
end

return M
