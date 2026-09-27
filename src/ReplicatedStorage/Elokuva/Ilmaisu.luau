-- Elokuva.Ilmaisu – poosit (nivelkulmat + käsien IK), eleet (poosisarjat), katse (pää kääntyy kohti),
-- vapina, ilmeet (FaceControls), silmien räpytys ja puheen suunliike.
-- Poosit kerrostetaan animaatioiden päälle PreSimulation-vaiheessa (AnimationConstraint/Motor6D.Transform).
-- asetukset.laatu = 2: nivelten lomitus, hengitys ja mikroliikkeet, silmien katseenhypyt, silmät johtavat katsetta,
-- räpäytys ilmeen/katseen vaihtuessa ja ison ilmeen pieni ylilyönti.
local M = {}
local C, K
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
local function ik(r, puoli, spec, T0)
	local ol, ky, ra = puoli .. "Olka", puoli .. "Kyynar", puoli .. "Ranne"
	if not (r.a0[ol] and r.a0[ky] and r.a0[ra]) then return nil end
	local ank = Vector3.zero
	if spec.kohde == "paa" and r.a0.paa then
		ank = (r.a0.paa * (T0.paa or I) * r.a1.paa:Inverse()).Position
	elseif spec.kohde == "lantio" and r.a0.vartalo then
		ank = (r.a0.vartalo * (T0.vartalo or I) * r.a1.vartalo:Inverse()):Inverse().Position
	end
	local tavoite = ank + (spec.siirto or Vector3.zero) * r.skaala
	local a0s, a1s = r.a0[ol], r.a1[ol]:Inverse()
	local a0e, a1e = r.a0[ky], r.a1[ky]:Inverse()
	local kasi = r.a0[ra] * r.a1[ra]:Inverse() * r.grip[puoli]
	local r0s, r0e = r.r0[ol], r.r0[ky]
	local sgn = puoli == "o" and 1 or -1
	local ut = r.koko.vartalo or Vector3.new(2, 1.7, 1)
	local hx, hy, hz = ut.X / 2 + 0.05, ut.Y / 2 + 0.05, ut.Z / 2 + 0.05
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
		local pen = (sisalla(g) ^ 2 + sisalla(keski) ^ 2 + sisalla(kyynar.Position) ^ 2) * 8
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

-- laskee poosin nivelmuunnokset hahmolle (välimuistissa)
local function laske(m, nimi)
	laskut[m] = laskut[m] or {}
	if type(nimi) == "string" and laskut[m][nimi] then return laskut[m][nimi] end
	local P = type(nimi) == "table" and nimi or K.POOSIT[nimi]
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
	if type(nimi) == "string" then laskut[m][nimi] = tulos end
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
function M.poosi(m, nimi, kesto, tyyli, voima, suunta, lomitus)
	local r = rigi(m)
	if not r.kelpaa then return end
	local P = laske(m, nimi)
	local s = tila(m)
	local A, wA = nykyinen(s)
	local B, wB = {}, {}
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
	C.peru(s.tw)
	s.tw = C.tween(function(x) s.e = x end, 0, 1, kesto or 0.2, tyyli or "Quad", suunta or Enum.EasingDirection.Out)
	asetaLomitus(s, kesto or 0.2, tyyli or "Quad", suunta, lomitus)
	s.nimi = nimi
	if P.ilme then M.ilme(m, P.ilme, math.max(0.1, kesto or 0.2)) end
end

function M.vapauta(m, kesto)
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
	C.peru(s.tw)
	s.tw = C.tween(function(x) s.e = x end, 0, 1, kesto or 0.25, "Quad", Enum.EasingDirection.Out)
	asetaLomitus(s, kesto or 0.25, "Quad", nil)
	s.nimi = s.pohja and s.pohjaNimi or nil
end

function M.ele(m, nimi, ev)
	local E = K.ELEET[nimi]
	if not E then error("tuntematon ele: " .. tostring(nimi)) end
	local s = tila(m)
	s.eleId = (s.eleId or 0) + 1
	local oma = s.eleId
	local pituus = E.pituus or (((E[#E] and E[#E][1]) or 0) + 0.3)
	local kerrat = ev.kerrat or (ev.kesto and math.max(1, math.floor(ev.kesto / pituus + 0.5))) or E.kerrat or 1
	if ev.looppi then kerrat = math.huge end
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
function M.katse(m, kohde, kesto)
	local s = tila(m)
	C.peru(s.kwTw)
	if kohde == false or kohde == nil then
		s.kwTw = C.tween(function(v) s.kw = v end, s.kw, 0, kesto or 0.3, "Sine")
	else
		s.katse = kohde
		s.kwTw = C.tween(function(v) s.kw = v end, s.kw, 1, kesto or 0.25, "Sine")
	end
end

local function sovellaKatse(m, s, r, dts)
	local target = s.katse and C.kohdePiste(s.katse)
	local lt = m:FindFirstChild("LowerTorso")
	local head = m:FindFirstChild("Head")
	if not (lt and head) then return end
	if target then
		local d = lt.CFrame:VectorToObjectSpace(target - head.Position)
		s.tyaw = math.atan2(-d.X, -d.Z)
		s.tpitch = math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))
	end
	local k = math.min(1, dts * 12)
	s.yaw += ((s.tyaw or 0) - s.yaw) * k
	s.pitch += ((s.tpitch or 0) - s.pitch) * k
	local yaw, vyaw = s.yaw, 0
	local raja = rad(70)
	if math.abs(yaw) > raja then
		vyaw = math.clamp(yaw - raja * math.sign(yaw), -rad(50), rad(50))
		yaw -= vyaw
	end
	local pitch = math.clamp(s.pitch, -rad(45), rad(45))
	local neck = r.nivel.paa
	neck.Transform = neck.Transform:Lerp(muunna(r, "paa", CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)), s.kw)
	if vyaw ~= 0 and r.nivel.vartalo then
		local w = r.nivel.vartalo
		w.Transform = muunna(r, "vartalo", CFrame.Angles(0, vyaw * s.kw, 0)) * w.Transform
	end
end

-- elävyys (laatu 2): lisäkierto nivelen päälle niin, ettei se kasaannu, vaikka animaatio ei kirjoittaisi niveltä
local viimeksi = setmetatable({}, { __mode = "k" })
local function lisaaNiveleen(r, key, q)
	local j = r.nivel[key]
	if not j then return end
	local v = viimeksi[j]
	if not v then
		v = {}
		viimeksi[j] = v
	end
	local pohja = j.Transform
	if v.cf and pohja == v.cf then pohja = pohja * v.lisa:Inverse() end
	local lisa = muunna(r, key, q)
	v.cf, v.lisa = pohja * lisa, lisa
	j.Transform = v.cf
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

function M.ilme(m, nimi, kesto)
	local f = kasvo(m)
	if not f then return end
	local arvot = type(nimi) == "table" and nimi or K.ILMEET[nimi]
	if not arvot then error("tuntematon ilme: " .. tostring(nimi)) end
	local uusi = {}
	for p in pairs(f.from) do uusi[p] = kasvoArvo(f, p) end
	for p in pairs(f.to) do uusi[p] = kasvoArvo(f, p) end
	f.from = uusi
	f.to = table.clone(arvot)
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
	if f then f.puheLoppu = C.aika() + kesto end
end

-- suu kiinni heti (kansikuva)
function M.lopetaPuhe(m)
	local f = kasvo(m)
	if f then f.puheLoppu, f.leuka, f.leukaKohde = 0, 0, 0 end
end

-- (laatu 2) silmät: pienet katseenhypyt, silmät johtavat katsetta (pää kääntyy perässä), kulmat elävät puhuessa
local function silmat(m, f, arvot, nyt, dts)
	if nyt >= (f.sakSeur or 0) then
		f.sakSeur = nyt + 0.5 + math.random() * 1.8
		if math.random() < 0.35 then
			f.sakX, f.sakY = 0, 0
		else
			f.sakX, f.sakY = (math.random() - 0.5) * 0.36, (math.random() - 0.5) * 0.2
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
	if nyt < f.puheLoppu then
		local b = math.max(0, math.noise(nyt * 2.2, f.siemen)) * 0.5
		for _, p in ipairs({ "LeftInnerBrowRaiser", "RightInnerBrowRaiser", "LeftOuterBrowRaiser", "RightOuterBrowRaiser" }) do
			arvot[p] = (arvot[p] or 0) + b
		end
	end
end

local function paivitaKasvot(dts)
	local nyt = C.aika()
	local rap = C.asetukset.rapytys ~= false and not C.rapytysPois
	local laatu2 = C.laatu() >= 2
	for m, f in pairs(kasvot) do
		if f and f.fc.Parent then
			local arvot = {}
			for p in pairs(f.from) do arvot[p] = kasvoArvo(f, p) end
			for p in pairs(f.to) do arvot[p] = kasvoArvo(f, p) end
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
			if nyt < f.puheLoppu then
				if nyt >= f.leukaSeur then
					f.leukaKohde = 0.08 + math.random() * 0.42
					f.leukaSeur = nyt + 0.06 + math.random() * 0.08
					f.suuMuoto = math.random()
				end
			else
				f.leukaKohde = 0
			end
			f.leuka += (f.leukaKohde - f.leuka) * math.min(1, dts * 28)
			if f.leuka > 0.005 then
				arvot.JawDrop = math.clamp((arvot.JawDrop or 0) + f.leuka, 0, 1)
				if (f.suuMuoto or 0) > 0.6 then arvot.Funneler = math.clamp((arvot.Funneler or 0) + f.leuka * 0.6, 0, 1) end
			end
			if laatu2 then silmat(m, f, arvot, nyt, dts) end
			for p, v in pairs(arvot) do
				v = math.clamp(v, 0, 1)
				if math.abs((f.viim[p] or -1) - v) > 0.003 then
					pcall(function() f.fc[p] = v end)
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

	C.kun("esisim", function(dts) sovella(dts) end)
	C.kun("paivitys", function(dts) paivitaKasvot(dts) end)

	C.kun("palauta", function()
		for m, s in pairs(tilat) do
			C.peru(s.tw)
			C.peru(s.kwTw)
			local r = rigit[m]
			if r and m.Parent then
				for _, j in pairs(r.nivel) do j.Transform = I end
			end
		end
		table.clear(tilat)
		for m, f in pairs(kasvot) do
			if f then C.peru(f.tw) end
		end
		table.clear(kasvot)
		local fo = C.kansio("Hahmot")
		for _, m in ipairs(fo and fo:GetChildren() or {}) do
			local head = m:FindFirstChild("Head")
			local fc = head and head:FindFirstChildOfClass("FaceControls")
			if fc then
				for _, p in ipairs({ "JawDrop", "LeftEyeClosed", "RightEyeClosed", "Funneler", "TongueOut", "Pucker",
					"EyesLookLeft", "EyesLookRight", "EyesLookUp", "EyesLookDown" }) do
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

	C.parametrit({ "kerrat", "pida", "napakka", "dy", "voima", "tempo", "looppi", "kesto", "tyyli", "pohja", "ennakointi", "lomitus" })

	C.rekisteroiHahmo("poosi", function(m, ev)
		local s = tila(m)
		s.eleId = (s.eleId or 0) + 1
		if ev.pohja == false then s.pohja, s.pohjaNimi = nil, nil end
		if ev.poosi == false or ev.poosi == "pois" then
			M.vapauta(m, ev.kesto)
			return
		end
		local nimi = ev.poosi
		if ev.dy and type(nimi) == "string" then
			local P = table.clone(K.POOSIT[nimi] or {})
			local l = P.lantio and table.clone(P.lantio) or { 0, 0, 0 }
			l.dy = (l.dy or 0) + ev.dy
			P.lantio = l
			nimi = P
		end
		-- ennakointi = true: pieni vastaliike ennen poosia ja ylilyönti perään (Back InOut)
		local kesto = ev.kesto or (ev.ennakointi and 0.35) or 0.2
		if ev.pohja then s.pohja, s.pohjaNimi = nil, nil end
		M.poosi(m, nimi, kesto, ev.tyyli or ((ev.napakka or ev.ennakointi) and "Back") or "Quad", ev.voima,
			ev.ennakointi and Enum.EasingDirection.InOut or nil, ev.lomitus)
		if ev.pohja then s.pohja, s.pohjaNimi = laske(m, nimi), nimi end
		if type(ev.pida) == "number" then
			local oma = s.eleId
			C.viive(kesto + ev.pida, function() if s.eleId == oma then M.vapauta(m, 0.25) end end)
		end
	end)
	C.rekisteroiHahmo("ele", function(m, ev)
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
	C.rekisteroiHahmo("suu", function(m, ev) M.puhe(m, tonumber(ev.suu) or ev.kesto or 1.5) end)
	C.rekisteroiHahmo("katse", function(m, ev, id, i, n, onLisa)
		M.katse(m, ev.katse, not onLisa and ev.kesto or nil)
	end, { lisa = true })
	C.rekisteroiHahmo("ilme", function(m, ev, id, i, n, onLisa)
		M.ilme(m, ev.ilme, (not onLisa and ev.kesto) or 0.15)
	end, { lisa = true })

	C.tarkistaja(function(ev, v)
		if ev.hahmo == nil then return end
		if type(ev.poosi) == "string" and ev.poosi ~= "pois" and not K.POOSIT[ev.poosi] then v("tuntematon poosi '" .. ev.poosi .. "'") end
		if type(ev.ele) == "string" and not K.ELEET[ev.ele] then v("tuntematon ele '" .. ev.ele .. "'") end
		if type(ev.ilme) == "string" and not K.ILMEET[ev.ilme] then v("tuntematon ilme '" .. ev.ilme .. "'") end
		if type(ev.katse) == "string" and ev.katse ~= "kamera" and not C.etsiMika(ev.katse) then v("katse: '" .. ev.katse .. "' ei löydy") end
	end)
end

return M
