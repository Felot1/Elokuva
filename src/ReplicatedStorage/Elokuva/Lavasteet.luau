-- Elokuva.Lavasteet – valmiit, yksityiskohtaiset lavasteet yhdellä kutsulla (Edit-tila; Tyokalut käyttää, ei ladata pelissä):
-- huone, kalusteet, esineet, valot, näyttöjen ja ikkunoiden kuvat, pisteet, kamerat ja valaistus.
-- Vain Robloxin omia osia (lisenssiturvallinen). T.valmisLavaste(nimi, { paikka = Vector3, valaistus = "yo" | false })
-- Mitat R15-hahmolle (n. 5.3 nastaa): istuin 1.1 (sopii poosiin istuu), pöytä 2.3, keittiötaso 2.7, ovi 7.4 x 4.4, katto 11.
local Lighting = game:GetService("Lighting")
local M = {}
local V3 = Vector3.new

local KIRJAVARIT = { { 180, 40, 40 }, { 40, 80, 160 }, { 230, 180, 40 }, { 40, 130, 70 }, { 110, 60, 140 }, { 220, 220, 210 }, { 30, 30, 30 }, { 200, 100, 40 } }

---------------------------------------------------------------- pintakuvat (näytöt, ikkunanäkymät, julisteet)
-- kerros = { x, y, leveys, korkeus, vari, lapi =, pyorea =, liuku = vari2 (ylhäältä alas), kierto =, teksti =, tv = tekstin väri, fontti = }
local KUVAT = {}
KUVAT.peli = {
	{ 0.5, 0.5, 1, 1, { 60, 130, 255 }, liuku = { 170, 220, 255 } },
	{ 0.5, 0.9, 1, 0.22, { 70, 200, 90 } }, { 0.5, 0.79, 1, 0.03, { 50, 150, 70 } },
	{ 0.72, 0.62, 0.05, 0.2, { 120, 80, 50 } }, { 0.72, 0.45, 0.24, 0.26, { 40, 170, 70 }, pyorea = 0.5 },
	{ 0.3, 0.3, 0.2, 0.1, { 255, 255, 255 }, pyorea = 0.5 }, { 0.4, 0.26, 0.14, 0.09, { 255, 255, 255 }, pyorea = 0.5 },
	{ 0.36, 0.7, 0.08, 0.14, { 255, 200, 40 } }, { 0.36, 0.58, 0.07, 0.09, { 255, 220, 170 } },
	{ 0.5, 0.5, 0.012, 0.06, { 255, 255, 255 } }, { 0.5, 0.5, 0.035, 0.012, { 255, 255, 255 } },
	{ 0.17, 0.07, 0.26, 0.05, { 230, 40, 40 } }, { 0.84, 0.08, 0.26, 0.09, nil, teksti = "WINS 99", fontti = "Arcade" },
}
KUVAT.striimi = {
	{ 0.5, 0.5, 1, 1, { 32, 34, 44 } }, { 0.12, 0.5, 0.24, 1, { 44, 46, 58 } },
	{ 0.62, 0.36, 0.7, 0.56, { 70, 120, 230 }, liuku = { 150, 90, 230 } },
	{ 0.36, 0.13, 0.16, 0.08, { 230, 40, 40 }, teksti = "LIVE", pyorea = 0.3 },
	{ 0.62, 0.74, 0.7, 0.04, { 90, 95, 115 } }, { 0.55, 0.81, 0.56, 0.04, { 90, 95, 115 } }, { 0.6, 0.88, 0.66, 0.04, { 90, 95, 115 } },
	{ 0.12, 0.2, 0.14, 0.08, { 88, 101, 242 }, pyorea = 0.5 }, { 0.12, 0.34, 0.14, 0.08, { 60, 200, 120 }, pyorea = 0.5 },
	{ 0.12, 0.48, 0.14, 0.08, { 240, 180, 40 }, pyorea = 0.5 },
}
KUVAT.tv = {
	{ 0.5, 0.5, 1, 1, { 255, 205, 80 }, liuku = { 255, 120, 60 } },
	{ 0.5, 0.56, 0.36, 0.64, { 255, 230, 60 }, pyorea = 0.5 },
	{ 0.43, 0.47, 0.06, 0.12, { 30, 30, 30 }, pyorea = 0.5 }, { 0.57, 0.47, 0.06, 0.12, { 30, 30, 30 }, pyorea = 0.5 },
	{ 0.5, 0.67, 0.18, 0.08, { 200, 40, 60 }, pyorea = 0.5 },
	{ 0.5, 0.12, 0.56, 0.15, nil, teksti = "TOON TIME", fontti = "LuckiestGuy" },
}
KUVAT.yo = {
	{ 0.5, 0.5, 1, 1, { 6, 8, 28 }, liuku = { 30, 40, 92 } },
	{ 0.74, 0.24, 0.17, 0.21, { 250, 244, 220 }, pyorea = 0.5 }, { 0.7, 0.21, 0.04, 0.05, { 222, 216, 196 }, pyorea = 0.5 },
	{ 0.15, 0.9, 0.3, 0.3, { 10, 12, 26 } }, { 0.46, 0.87, 0.22, 0.38, { 12, 14, 30 } }, { 0.82, 0.93, 0.36, 0.24, { 10, 12, 26 } },
}
for i, p in ipairs({ { 0.1, 0.1 }, { 0.3, 0.18 }, { 0.46, 0.08 }, { 0.55, 0.3 }, { 0.9, 0.12 }, { 0.2, 0.38 }, { 0.62, 0.52 },
	{ 0.88, 0.42 }, { 0.36, 0.5 }, { 0.05, 0.55 } }) do
	table.insert(KUVAT.yo, { p[1], p[2], 0.012 + (i % 3) * 0.004, 0.015 + (i % 3) * 0.005, { 255, 255, 240 } })
end
for _, p in ipairs({ { 0.1, 0.84 }, { 0.2, 0.9 }, { 0.42, 0.76 }, { 0.5, 0.84 }, { 0.77, 0.88 }, { 0.88, 0.9 } }) do
	table.insert(KUVAT.yo, { p[1], p[2], 0.03, 0.035, { 255, 214, 120 } })
end
KUVAT.ilta = {
	{ 0.5, 0.5, 1, 1, { 70, 60, 140 }, liuku = { 255, 150, 80 } },
	{ 0.3, 0.72, 0.26, 0.32, { 255, 222, 130 }, pyorea = 0.5 },
	{ 0.62, 0.28, 0.3, 0.07, { 255, 170, 190 }, lapi = 0.3, pyorea = 0.5 }, { 0.25, 0.2, 0.22, 0.05, { 255, 170, 190 }, lapi = 0.4, pyorea = 0.5 },
	{ 0.12, 0.92, 0.26, 0.24, { 40, 25, 60 } }, { 0.4, 0.9, 0.2, 0.3, { 46, 28, 66 } }, { 0.78, 0.9, 0.44, 0.26, { 40, 25, 60 } },
}
KUVAT.paiva = {
	{ 0.5, 0.5, 1, 1, { 80, 160, 255 }, liuku = { 190, 230, 255 } },
	{ 0.82, 0.16, 0.16, 0.2, { 255, 244, 170 }, pyorea = 0.5 },
	{ 0.3, 0.28, 0.3, 0.12, { 255, 255, 255 }, pyorea = 0.5 }, { 0.4, 0.24, 0.18, 0.1, { 255, 255, 255 }, pyorea = 0.5 },
	{ 0.2, 0.95, 0.5, 0.2, { 60, 150, 70 }, pyorea = 0.5 }, { 0.75, 0.96, 0.6, 0.18, { 70, 165, 80 }, pyorea = 0.5 },
}
KUVAT.levelup = {
	{ 0.5, 0.5, 1, 1, { 110, 40, 200 }, liuku = { 255, 120, 60 } },
	{ 0.5, 0.45, 0.9, 0.42, nil, teksti = "LEVEL\nUP!", fontti = "LuckiestGuy" },
	{ 0.2, 0.15, 0.1, 0.07, { 255, 240, 120 }, kierto = 45 }, { 0.82, 0.8, 0.12, 0.08, { 255, 240, 120 }, kierto = 45 },
}
KUVAT.bloxwars = {
	{ 0.5, 0.5, 1, 1, { 15, 25, 60 }, liuku = { 50, 20, 80 } },
	{ 0.68, 0.32, 0.5, 0.36, { 255, 150, 60 }, pyorea = 0.5 },
	{ 0.35, 0.66, 0.16, 0.24, { 200, 200, 210 } }, { 0.35, 0.5, 0.12, 0.09, { 230, 230, 235 } },
	{ 0.5, 0.88, 0.9, 0.16, nil, teksti = "BLOX WARS", fontti = "Bangers", tv = { 255, 214, 60 } },
}
KUVAT.taide1 = {
	{ 0.5, 0.5, 1, 1, { 245, 240, 230 } }, { 0.38, 0.45, 0.4, 0.52, { 230, 110, 80 }, pyorea = 0.5 },
	{ 0.66, 0.6, 0.34, 0.44, { 60, 110, 160 } }, { 0.5, 0.82, 0.8, 0.02, { 40, 40, 40 } },
}
KUVAT.taide2 = {
	{ 0.5, 0.5, 1, 1, { 235, 232, 222 } }, { 0.25, 0.5, 0.18, 0.8, { 220, 180, 60 } },
	{ 0.5, 0.5, 0.18, 0.8, { 120, 160, 120 } }, { 0.75, 0.5, 0.18, 0.8, { 200, 90, 70 } },
}
KUVAT.kartta = {
	{ 0.5, 0.5, 1, 1, { 245, 245, 240 } }, { 0.5, 0.12, 0.5, 0.14, nil, teksti = "METRO", tv = { 30, 30, 30 } },
	{ 0.5, 0.5, 0.85, 0.035, { 220, 40, 40 } }, { 0.5, 0.58, 0.035, 0.66, { 40, 100, 220 } },
	{ 0.55, 0.6, 0.8, 0.03, { 40, 170, 80 }, kierto = 28 },
	{ 0.2, 0.5, 0.05, 0.08, { 40, 40, 40 }, pyorea = 0.5 }, { 0.5, 0.5, 0.05, 0.08, { 40, 40, 40 }, pyorea = 0.5 },
	{ 0.8, 0.5, 0.05, 0.08, { 40, 40, 40 }, pyorea = 0.5 }, { 0.5, 0.82, 0.05, 0.08, { 40, 40, 40 }, pyorea = 0.5 },
	{ 0.35, 0.5, 0.045, 0.075, { 255, 0, 0 }, pyorea = 0.5 },
}
KUVAT.automaatti = { { 0.5, 0.5, 1, 1, { 25, 25, 35 } } }
for r = 0, 3 do
	for c = 0, 2 do
		table.insert(KUVAT.automaatti, { 0.22 + c * 0.28, 0.14 + r * 0.22, 0.14, 0.16, KIRJAVARIT[(r * 3 + c) % 5 + 1], pyorea = 0.3 })
	end
end
table.insert(KUVAT.automaatti, { 0.3, 0.5, 0.08, 1.2, { 255, 255, 255 }, lapi = 0.85, kierto = 12 })
KUVAT.testikuva = { { 0.5, 0.9, 1, 0.2, { 16, 16, 20 } } }
for i, c in ipairs({ { 192, 192, 192 }, { 192, 192, 0 }, { 0, 192, 192 }, { 0, 192, 0 }, { 192, 0, 192 }, { 192, 0, 0 }, { 0, 0, 192 } }) do
	table.insert(KUVAT.testikuva, { (i - 0.5) / 7, 0.4, 0.145, 0.8, c })
end
table.insert(KUVAT.testikuva, { 0.5, 0.9, 0.6, 0.14, nil, teksti = "NO SIGNAL", fontti = "Arcade" })
KUVAT.kassa = {
	{ 0.5, 0.5, 1, 1, { 14, 22, 40 } }, { 0.5, 0.12, 1, 0.24, { 40, 110, 220 }, teksti = "24/7 MART" },
	{ 0.5, 0.42, 0.9, 0.14, nil, teksti = "HOT DOG   1.99", fontti = "Code", tv = { 190, 215, 255 } },
	{ 0.5, 0.58, 0.9, 0.14, nil, teksti = "COLA      2.49", fontti = "Code", tv = { 190, 215, 255 } },
	{ 0.5, 0.84, 0.9, 0.2, nil, teksti = "TOTAL 4.48", fontti = "Arcade", tv = { 90, 255, 120 } },
}

local function kerros(parent, k, vari)
	local f
	if k.teksti then
		f = Instance.new("TextLabel")
		f.Text = k.teksti
		f.TextScaled = true
		f.RichText = true
		f.Font = Enum.Font[k.fontti or "GothamBlack"]
		f.TextColor3 = vari(k.tv or { 255, 255, 255 })
		f.BackgroundTransparency = k[5] and (k.lapi or 0) or 1
	else
		f = Instance.new("Frame")
		f.BackgroundTransparency = k.lapi or 0
	end
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(k[1], k[2])
	f.Size = UDim2.fromScale(k[3], k[4])
	f.Rotation = k.kierto or 0
	if k[5] then f.BackgroundColor3 = vari(k[5]) end
	if k.pyorea then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(k.pyorea, 0)
		c.Parent = f
	end
	if k.liuku then
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(vari(k[5] or { 255, 255, 255 }), vari(k.liuku))
		g.Rotation = 90
		g.Parent = f
		f.BackgroundColor3 = Color3.new(1, 1, 1)
	end
	f.Parent = parent
end

---------------------------------------------------------------- apurit (koordinaatit suhteessa lattian keskipisteeseen P)
local function apurit(T, L, P)
	local A = { T = T, L = L, P = P }
	function A.cf(x, y, z, ry, rx, rz)
		return CFrame.new(P + V3(x, y, z)) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
	end
	-- c = CFrame tai { x, y, z, ry, rx, rz }
	function A.osa(nimi, koko, c, vari, mat, ryhma, lisa)
		local o = lisa and table.clone(lisa) or {}
		o.ryhma = ryhma
		if type(c) == "table" then c = A.cf(table.unpack(c)) end
		return L:osa(nimi, koko, c, vari, mat, o)
	end
	-- pystysylinteri (tölkki, jalka, ruukku)
	function A.sylinteri(nimi, korkeus, halk, x, y, z, vari, mat, ryhma, lisa)
		local o = lisa and table.clone(lisa) or {}
		o.muoto = "sylinteri"
		return A.osa(nimi, V3(korkeus, halk, halk), A.cf(x, y, z, 0, 0, 90), vari, mat, ryhma, o)
	end
	function A.kuva(osa, pinta, kerrokset, hehku)
		local sg = osa:FindFirstChild("Kuva") or Instance.new("SurfaceGui")
		sg.Name = "Kuva"
		sg:ClearAllChildren()
		sg.Face = Enum.NormalId[pinta or "Front"]
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.LightInfluence = hehku and 0 or 1
		sg.Brightness = hehku or 1
		sg.Parent = osa
		for _, k in ipairs(kerrokset) do kerros(sg, k, T.vari) end
		return sg
	end
	function A.valo(osa, tyyppi, vari, kirkkaus, kantama, pinta) return L:valo(osa, tyyppi, vari, kirkkaus, kantama, pinta) end
	-- piste tarkalleen lattiatasoon (tai korkeus = pinnan taso), katse kohti (kx, kz)
	function A.piste(nimi, x, z, kx, kz, korkeus)
		local y = P.Y + (korkeus or 0)
		local p = T.piste(nimi, V3(P.X + x, y + 1, P.Z + z), V3(P.X + kx, y, P.Z + kz))
		local pos = V3(P.X + x, y + 0.1, P.Z + z)
		p.CFrame = CFrame.lookAt(pos, V3(P.X + kx, pos.Y, P.Z + kz))
		return p
	end
	function A.kamera(nimi, x, y, z, kx, ky, kz) return T.kamera(nimi, P + V3(x, y, z), P + V3(kx, ky, kz)) end
	-- sarana-ovi: Model, jonka pivot on saranassa -> { osa = "Ovi", kaanna = -100 } avaa sisään; kahvat molemmin puolin, y0 = kynnyksen korkeus
	function A.ovi(nimi, x, z, akseli, leveys, vari, y0)
		local k, y, ax = 7.4, (y0 or 0) + 3.7, akseli == "x"
		A.osa("Levy", ax and V3(leveys, k, 0.35) or V3(0.35, k, leveys), { x, y, z }, vari, "WoodPlanks", nimi)
		for i, sp in ipairs({ 1, -1 }) do
			local kx, kz = (ax and x + leveys / 2 - 0.6 or x - 0.3 * sp), (ax and z + 0.3 * sp or z + leveys / 2 - 0.6)
			A.osa(i == 1 and "Kahva" or "Kahva2", ax and V3(0.5, 0.2, 0.25) or V3(0.25, 0.2, 0.5), { kx, y - 0.1, kz }, { 205, 205, 210 }, "Metal", nimi)
		end
		L:ryhma(nimi).WorldPivot = ax and A.cf(x - leveys / 2, y, z) or A.cf(x, y, z - leveys / 2)
	end
	-- tuoli: ry = 0 -> istuja katsoo -Z-suuntaan, selkänoja takana
	function A.tuoli(nimi, x, z, ry, vari)
		local c = A.cf(x, 0, z, ry)
		A.osa("Istuin", V3(2, 0.25, 2), c * CFrame.new(0, 0.98, 0), vari, "Wood", nimi)
		A.osa("Selka", V3(2, 2.2, 0.25), c * CFrame.new(0, 2.2, 0.9), vari, "Wood", nimi)
		for i, s in ipairs({ { -0.85, -0.85 }, { 0.85, -0.85 }, { -0.85, 0.85 }, { 0.85, 0.85 } }) do
			A.osa("Jalka" .. i, V3(0.2, 0.9, 0.2), c * CFrame.new(s[1], 0.45, s[2]), { 40, 40, 45 }, "Metal", nimi)
		end
	end
	-- ikkuna seinän sisäpintaan: c.LookVector osoittaa huoneeseen; näkymä "yo" | "ilta" | "paiva"; verhot = väri
	function A.ikkuna(nimi, c, leveys, korkeus, nakyma, verhot)
		local function o(n, koko, x, y, z, v, m, lisa) return A.osa(n, koko, c * CFrame.new(x, y, z), v, m, nimi, lisa) end
		local paneeli = o("Nakyma", V3(leveys, korkeus, 0.1), 0, 0, -0.06, { 10, 12, 30 }, "SmoothPlastic")
		A.kuva(paneeli, "Front", KUVAT[nakyma] or KUVAT.yo, 1.2)
		local VALO = { yo = { { 140, 160, 255 }, 0.8 }, ilta = { { 255, 170, 110 }, 1.2 }, paiva = { { 255, 250, 235 }, 1.6 } }
		local v = VALO[nakyma] or VALO.yo
		A.valo(paneeli, "pinta", v[1], v[2], 16, "Front")
		o("Lasi", V3(leveys, korkeus, 0.06), 0, 0, -0.16, { 170, 190, 230 }, "Glass", { lapinakyvyys = 0.6, heijastus = 0.1 })
		local kv = { 238, 238, 242 }
		o("KarmiYla", V3(leveys + 0.6, 0.3, 0.3), 0, korkeus / 2 + 0.15, -0.18, kv, "Wood")
		o("KarmiAla", V3(leveys + 0.6, 0.3, 0.3), 0, -korkeus / 2 - 0.15, -0.18, kv, "Wood")
		o("KarmiV", V3(0.3, korkeus, 0.3), -leveys / 2 - 0.15, 0, -0.18, kv, "Wood")
		o("KarmiO", V3(0.3, korkeus, 0.3), leveys / 2 + 0.15, 0, -0.18, kv, "Wood")
		o("Valikarmi1", V3(0.14, korkeus, 0.16), 0, 0, -0.2, kv, "Wood")
		o("Valikarmi2", V3(leveys, 0.14, 0.16), 0, 0, -0.2, kv, "Wood")
		o("Lauta", V3(leveys + 0.9, 0.2, 0.8), 0, -korkeus / 2 - 0.4, -0.4, kv, "Wood")
		if verhot then
			o("Verho1", V3(1.4, korkeus + 1.4, 0.22), -leveys / 2 - 0.85, -0.2, -0.45, verhot, "Fabric")
			o("Verho2", V3(1.4, korkeus + 1.4, 0.22), leveys / 2 + 0.85, -0.2, -0.45, verhot, "Fabric")
			o("Tanko", V3(leveys + 3.6, 0.12, 0.12), 0, korkeus / 2 + 0.75, -0.45, { 40, 40, 44 }, "Metal", { muoto = "sylinteri" })
		end
	end
	-- juliste/taulu seinään (c.LookVector huoneeseen); tekstikerros toimii kyltti-avaimella
	function A.juliste(nimi, c, leveys, korkeus, kerrokset)
		local p = A.osa(nimi, V3(leveys, korkeus, 0.08), c * CFrame.new(0, 0, -0.05), { 20, 20, 24 }, "SmoothPlastic", "Julisteet")
		A.kuva(p, "Front", kerrokset)
		return p
	end
	-- kirjarivi +Z-suuntaan hyllylle (y = hyllyn yläpinta)
	function A.kirjat(nimi, x, y, z0, maara, ryhma)
		local z = z0
		for i = 1, maara do
			local paksuus = 0.26 + (i * 37 % 5) * 0.035
			local korkeus = 0.9 + (i * 53 % 7) * 0.06
			z += paksuus / 2
			A.osa(nimi .. i, V3(0.8, korkeus, paksuus), { x, y + korkeus / 2, z }, KIRJAVARIT[(i * 5) % #KIRJAVARIT + 1], "SmoothPlastic", ryhma)
			z += paksuus / 2 + 0.03
		end
	end
	-- ruukkukasvi, y0 = alustan taso
	function A.kasvi(nimi, x, z, k, y0)
		y0 = y0 or 0
		A.sylinteri("Ruukku", 1.1 * k, 1.2 * k, x, y0 + 0.55 * k, z, { 176, 92, 60 }, "SmoothPlastic", nimi)
		for i, p in ipairs({ { 0, 1.9, 0, 1.5 }, { 0.45, 1.5, 0.3, 1.1 }, { -0.4, 1.6, -0.35, 1.2 }, { 0.1, 2.5, -0.1, 1 } }) do
			A.osa("Lehvat" .. i, V3(p[4], p[4], p[4]) * k, { x + p[1] * k, y0 + p[2] * k, z + p[3] * k }, { 58, 140 + i * 8, 66 }, "Grass", nimi, { muoto = "pallo" })
		end
	end
	function A.puu(nimi, x, z, k)
		A.sylinteri("Runko", 4.5 * k, 0.9 * k, x, 2.25 * k, z, { 104, 72, 46 }, "Wood", nimi)
		for i, p in ipairs({ { 0, 5.6, 0, 4.6 }, { 1.3, 4.9, 0.6, 3.4 }, { -1.2, 5.0, -0.7, 3.6 }, { 0.3, 6.9, -0.2, 3.2 } }) do
			A.osa("Lehvasto" .. i, V3(p[4], p[4], p[4]) * k, { x + p[1] * k, p[2] * k, z + p[3] * k }, { 64, 130 + i * 10, 62 }, "LeafyGrass", nimi, { muoto = "pallo" })
		end
	end
	-- kuusi: runko + kapenevat oksakerrokset
	function A.kuusi(nimi, x, z, k)
		A.sylinteri("Runko", 3 * k, 0.8 * k, x, 1.5 * k, z, { 84, 60, 42 }, "Wood", nimi)
		for i = 1, 5 do
			A.sylinteri("Oksat" .. i, 1.8 * k, (8 - i * 1.4) * k, x, (1.6 + i * 1.7) * k, z, { 36, 80 + i * 7, 52 }, "Grass", nimi)
		end
	end
	-- hylly tavaroineen: c = lattiatason keskikohta, c.LookVector = etupuoli; kaksi = tavarat molemmin puolin (kaupan hyllyrivi)
	-- tavarat = { { leveys, korkeus, syvyys, vari (nil = kirjava), materiaali, "sylinteri"? } } toistuvat järjestyksessä
	function A.hylly(nimi, c, leveys, korkeus, syvyys, tasot, tavarat, kaksi, runko)
		runko = runko or { 70, 72, 80 }
		local function o(n, koko, x, y, z) return A.osa(n, koko, c * CFrame.new(x, y, z), runko, "Metal", nimi) end
		o("Tausta", V3(leveys, korkeus, 0.12), 0, korkeus / 2, kaksi and 0 or syvyys / 2 - 0.06)
		o("Sivu1", V3(0.12, korkeus, syvyys), -leveys / 2, korkeus / 2, 0)
		o("Sivu2", V3(0.12, korkeus, syvyys), leveys / 2, korkeus / 2, 0)
		local n = 0
		for t = 1, tasot do
			local y = 0.3 + (t - 1) * (korkeus - 1.5) / math.max(tasot - 1, 1)
			o("Taso" .. t, V3(leveys, 0.1, syvyys), 0, y, 0)
			for _, puoli in ipairs(kaksi and { -1, 1 } or { -1 }) do
				local x = -leveys / 2 + 0.15
				while true do
					local tv = tavarat[n % #tavarat + 1]
					if x + tv[1] > leveys / 2 - 0.1 then break end
					n += 1
					local v, p = tv[4] or KIRJAVARIT[n * 3 % #KIRJAVARIT + 1], c * CFrame.new(x + tv[1] / 2, y + 0.05 + tv[2] / 2, kaksi and puoli * syvyys / 4 or 0)
					if tv[6] == "sylinteri" then
						A.osa("Tavara" .. n, V3(tv[2], tv[1], tv[1]), p * CFrame.Angles(0, 0, math.rad(90)), v, tv[5], nimi, { muoto = "sylinteri" })
					else
						A.osa("Tavara" .. n, V3(tv[1], tv[2], tv[3]), p, v, tv[5], nimi)
					end
					x += tv[1] + 0.06
				end
			end
		end
	end
	-- hehkuva kyltti: teksti ei tummu pimeässä
	function A.hohtava(osa, teksti, v, kirkkaus)
		L:teksti(osa, teksti, "Front", v, nil, "GothamBlack")
		local sg = osa:FindFirstChildOfClass("SurfaceGui")
		if sg then sg.LightInfluence, sg.Brightness = 0, kirkkaus or 1.5 end
		return osa
	end
	return A
end

---------------------------------------------------------------- lavasteet: f(A) -> yhteenveto, oletusvalaistus
local LAVASTEET, KUVAUKSET = {}, {}

KUVAUKSET.makuuhuone = "pelihuone yöllä: hehkuva näyttö, RGB-kone, LED, kuu ikkunassa, sänky, eteinen oven takana (12am-videot)"
LAVASTEET.makuuhuone = function(A)
	local L, cf, o, s = A.L, A.cf, A.osa, A.sylinteri
	L:huone("Huone", A.P, V3(26, 11, 22), { katto = true, seinavari = { 52, 58, 88 }, lattiavari = { 122, 86, 58 }, kattovari = { 58, 62, 90 },
		lattiamateriaali = "WoodPlanks", seinamateriaali = "Plaster", ovi = { seina = "oikea", leveys = 4.6, korkeus = 7.6, siirto = -5 } })
	L:huone("Eteinen", A.P + V3(18.5, 0, -5), V3(9, 11, 8), { katto = true, ilmanSeinaa = { "vasen" }, seinavari = { 214, 204, 184 },
		lattiavari = { 150, 118, 88 }, lattiamateriaali = "WoodPlanks" })
	A.valo(o("Eteisvalo", V3(1.6, 0.2, 1.6), { 18.5, 10.9, -5 }, { 255, 236, 200 }, "Neon", "Eteinen"), "piste", { 255, 212, 165 }, 2.2, 16)
	A.ovi("Ovi", 13, -5, "z", 4.4, { 236, 230, 218 })
	o("Kynnys", V3(1.1, 0.06, 4.8), { 13.5, 0.03, -5 }, { 90, 68, 48 }, "Wood", "Eteinen")
	-- pelipöytä, näytöt, näppäimistö
	o("Kansi", V3(7, 0.3, 3), { -1.5, 2.15, 9.45 }, { 28, 28, 34 }, "Wood", "Poyta")
	for i, p in ipairs({ { -4.8, 8.2 }, { 1.8, 8.2 }, { -4.8, 10.7 }, { 1.8, 10.7 } }) do
		o("Jalka" .. i, V3(0.3, 2, 0.3), { p[1], 1, p[2] }, { 20, 20, 24 }, "Metal", "Poyta")
	end
	o("Reunavalo", V3(7, 0.08, 0.08), { -1.5, 2.02, 7.93 }, { 0, 220, 255 }, "Neon", "Poyta")
	local ruutu = o("Ruutu", V3(3.4, 1.95, 0.12), { -1.5, 3.75, 10.1 }, { 8, 8, 12 }, "SmoothPlastic", "Naytto")
	A.kuva(ruutu, "Front", KUVAT.peli, 2)
	A.valo(ruutu, "pinta", { 120, 170, 255 }, 3, 14, "Front")
	o("Kaula", V3(0.25, 0.9, 0.25), { -1.5, 2.75, 10.3 }, { 20, 20, 24 }, "Metal", "Naytto")
	o("Jalusta", V3(1.3, 0.08, 0.8), { -1.5, 2.34, 10.3 }, { 20, 20, 24 }, "Metal", "Naytto")
	A.kuva(o("Ruutu2", V3(2.6, 1.5, 0.12), { -4.3, 3.55, 9.7, -35 }, { 8, 8, 12 }, "SmoothPlastic", "Naytto"), "Front", KUVAT.striimi, 1.6)
	o("Kaula2", V3(0.22, 0.8, 0.22), { -4.4, 2.7, 9.85 }, { 20, 20, 24 }, "Metal", "Naytto")
	o("Nappaimisto", V3(2.6, 0.12, 0.85), { -1.5, 2.36, 8.7 }, { 22, 22, 28 }, "SmoothPlastic", "Poyta")
	o("RGB", V3(2.7, 0.03, 0.95), { -1.5, 2.31, 8.7 }, { 255, 60, 200 }, "Neon", "Poyta")
	o("Hiirimatto", V3(1.6, 0.03, 1.3), { 0.7, 2.315, 8.8 }, { 18, 18, 22 }, "Fabric", "Poyta")
	o("Hiiri", V3(0.32, 0.14, 0.5), { 0.7, 2.39, 8.8 }, { 30, 30, 36 }, "SmoothPlastic", "Poyta")
	for i, p in ipairs({ { 1.5, 10.3, { 40, 220, 90 } }, { 1.1, 10.6, { 40, 120, 255 } }, { -4.6, 8.5, { 40, 220, 90 } } }) do
		s("Tolkki" .. i, 0.5, 0.3, p[1], 2.55, p[2], p[3], "Metal", "Poyta")
	end
	-- RGB-tietokone lasikylkineen
	local kotelo = o("Kotelo", V3(1.2, 2.7, 2.6), { 3.2, 1.35, 9.5 }, { 16, 16, 20 }, "SmoothPlastic", "Tietokone")
	o("Lasi", V3(1, 2.4, 0.06), { 3.2, 1.4, 8.18 }, { 150, 150, 175 }, "Glass", "Tietokone", { lapinakyvyys = 0.35 })
	for i, c in ipairs({ { 255, 60, 200 }, { 0, 220, 255 }, { 170, 70, 255 } }) do
		o("Tuuletin" .. i, V3(0.1, 0.75, 0.75), { 3.2, 2.3 - (i - 1) * 0.85, 8.3, 90 }, c, "Neon", "Tietokone", { muoto = "sylinteri" })
	end
	A.valo(kotelo, "piste", { 170, 70, 255 }, 1.5, 8)
	-- pelituoli (istuin 1.1 -> poosi istuu_rento)
	local tc = cf(-1.5, 0, 6.3)
	local selka = tc * CFrame.new(0, 2.8, -1.05) * CFrame.Angles(math.rad(-8), 0, 0)
	o("Istuin", V3(2.3, 0.4, 2.3), tc * CFrame.new(0, 0.9, 0), { 24, 24, 30 }, "Leather", "Pelituoli")
	o("Selka", V3(2.2, 3.3, 0.45), selka, { 24, 24, 30 }, "Leather", "Pelituoli")
	o("Raita1", V3(0.25, 3, 0.05), selka * CFrame.new(-0.7, 0, -0.25), { 210, 30, 45 }, "Leather", "Pelituoli")
	o("Raita2", V3(0.25, 3, 0.05), selka * CFrame.new(0.7, 0, -0.25), { 210, 30, 45 }, "Leather", "Pelituoli")
	o("Niskatyyny", V3(1.3, 0.55, 0.35), selka * CFrame.new(0, 1.35, 0.32), { 210, 30, 45 }, "Fabric", "Pelituoli")
	for i, x in ipairs({ -1.25, 1.25 }) do
		o("Kasinoja" .. i, V3(0.3, 0.22, 1.6), tc * CFrame.new(x, 1.9, 0.1), { 30, 30, 36 }, "SmoothPlastic", "Pelituoli")
		o("Tuki" .. i, V3(0.2, 0.8, 0.2), tc * CFrame.new(x, 1.45, 0.1), { 30, 30, 36 }, "Metal", "Pelituoli")
	end
	o("Nostin", V3(0.55, 0.3, 0.3), tc * CFrame.new(0, 0.43, 0) * CFrame.Angles(0, 0, math.rad(90)), { 40, 40, 44 }, "Metal", "Pelituoli", { muoto = "sylinteri" })
	o("Rulla1", V3(2.4, 0.15, 0.3), tc * CFrame.new(0, 0.12, 0), { 20, 20, 24 }, "Metal", "Pelituoli")
	o("Rulla2", V3(0.3, 0.15, 2.4), tc * CFrame.new(0, 0.12, 0), { 20, 20, 24 }, "Metal", "Pelituoli")
	-- sänky, yöpöytä, herätyskello, lamppu
	o("Runko", V3(5.6, 1, 9.2), { -10.1, 0.5, 6.2 }, { 70, 50, 40 }, "Wood", "Sanky")
	o("Patja", V3(5.3, 0.6, 8.9), { -10.1, 1.3, 6.25 }, { 236, 236, 242 }, "Fabric", "Sanky")
	o("Peitto", V3(5.45, 0.22, 5.8), { -10.1, 1.71, 4.55 }, { 40, 62, 135 }, "Fabric", "Sanky")
	o("Taite", V3(5.5, 0.32, 0.7), { -10.1, 1.76, 7.55 }, { 58, 84, 165 }, "Fabric", "Sanky")
	o("Tyyny", V3(2.4, 0.55, 1.4), { -10.1, 1.88, 9.65 }, { 246, 246, 250 }, "Fabric", "Sanky")
	o("Paaty", V3(5.8, 3, 0.4), { -10.1, 1.5, 10.8 }, { 60, 44, 36 }, "Wood", "Sanky")
	o("Puhelin", V3(0.45, 0.06, 0.85), { -9.2, 1.85, 5.2, 25 }, { 15, 15, 18 }, "SmoothPlastic", "Sanky")
	o("Puhelinruutu", V3(0.4, 0.02, 0.76), { -9.2, 1.885, 5.2, 25 }, { 120, 170, 255 }, "Neon", "Sanky")
	o("Kaappi", V3(1.6, 1.9, 1.5), { -6.2, 0.95, 10.1 }, { 88, 64, 46 }, "Wood", "Yopoyta")
	o("Vetin", V3(1.1, 0.06, 0.06), { -6.2, 1.3, 9.33 }, { 200, 200, 205 }, "Metal", "Yopoyta")
	L:teksti(o("Heratys", V3(0.9, 0.45, 0.35), { -5.85, 2.13, 10.2 }, { 14, 14, 16 }, "SmoothPlastic", "Yopoyta"), "<b>12:00</b>", "Front",
		{ 255, 40, 40 }, { 10, 10, 10 }, "Arcade")
	s("Jalka", 0.12, 0.45, -6.65, 1.96, 10.1, { 40, 40, 44 }, "Metal", "Lamppu")
	s("Varsi", 0.9, 0.08, -6.65, 2.47, 10.1, { 40, 40, 44 }, "Metal", "Lamppu")
	A.valo(s("Varjostin", 0.8, 0.75, -6.65, 3.3, 10.1, { 255, 222, 175 }, "Fabric", "Lamppu", { lapinakyvyys = 0.15 }), "piste", { 255, 186, 120 }, 1.4, 11)
	-- ikkuna (kuu), LED-nauhat, matto, hylly, julisteet, sotku, kattovalo (pois päältä)
	A.ikkuna("Ikkuna", cf(8, 5.8, 11), 5.2, 4.2, "yo", { 92, 30, 62 })
	A.valo(o("Takaseina", V3(25.6, 0.14, 0.14), { 0, 10.55, 10.88 }, { 170, 70, 255 }, "Neon", "LED"), "piste", { 170, 70, 255 }, 0.8, 16)
	A.valo(o("Vasen", V3(0.14, 0.14, 21.6), { -12.88, 10.55, 0 }, { 170, 70, 255 }, "Neon", "LED"), "piste", { 170, 70, 255 }, 0.8, 16)
	o("Matto", V3(0.08, 9, 9), { -1.5, 0.04, 2.5, 0, 0, 90 }, { 70, 40, 110 }, "Carpet", "Sisustus", { muoto = "sylinteri" })
	for i, y in ipairs({ 5.6, 7.6 }) do o("Taso" .. i, V3(1.2, 0.2, 5), { 12.4, y, 4.5 }, { 92, 66, 46 }, "Wood", "Hylly") end
	A.kirjat("Kirja", 12.4, 5.7, 2.2, 9, "Hylly")
	o("Pokaalijalka", V3(0.6, 0.25, 0.6), { 12.4, 7.83, 3 }, { 255, 200, 60 }, "Foil", "Hylly")
	s("Pokaali", 0.7, 0.55, 12.4, 8.3, 3, { 255, 200, 60 }, "Foil", "Hylly")
	o("Figuuri", V3(0.25, 0.6, 0.4), { 12.4, 8.0, 4.6 }, { 60, 140, 230 }, "SmoothPlastic", "Hylly")
	o("FiguuriPaa", V3(0.35, 0.35, 0.35), { 12.4, 8.48, 4.6 }, { 255, 210, 60 }, "SmoothPlastic", "Hylly")
	A.kasvi("Kaktus", 12.4, 6.2, 0.4, 7.7)
	A.juliste("Juliste1", cf(-13, 6.4, 3.2, -90), 2.6, 3.6, KUVAT.levelup)
	A.juliste("Juliste2", cf(-6, 6.2, -11, 180), 3, 4, KUVAT.bloxwars)
	o("Paita", V3(2, 0.3, 1.4), { 6, 0.15, 3, 20 }, { 60, 90, 160 }, "Fabric", "Sotku")
	o("Huppari", V3(1.6, 0.26, 1.2), { 6.5, 0.4, 3.3, -30 }, { 200, 60, 60 }, "Fabric", "Sotku")
	o("Sukka", V3(1.1, 0.2, 0.5), { 5.6, 0.55, 2.8, 60 }, { 235, 235, 235 }, "Fabric", "Sotku")
	o("Pizzalaatikko", V3(1.8, 0.18, 1.8), { 4.8, 0.09, 6.9, 15 }, { 205, 165, 115 }, "Cardboard", "Sotku")
	s("Roskis", 1.3, 0.95, 5.6, 0.65, 9.6, { 60, 60, 70 }, "Metal", "Sotku")
	o("Paperi1", V3(0.35, 0.35, 0.35), { 5, 0.18, 8.5 }, { 245, 245, 245 }, "SmoothPlastic", "Sotku", { muoto = "pallo" })
	o("Paperi2", V3(0.3, 0.3, 0.3), { 6.5, 0.15, 8.4 }, { 245, 245, 245 }, "SmoothPlastic", "Sotku", { muoto = "pallo" })
	A.valo(s("Kupu", 0.25, 2.4, 0, 10.85, 0, { 235, 235, 240 }, "SmoothPlastic", "Kattovalo"), "piste", { 255, 240, 220 }, 1.8, 24).Enabled = false
	-- pisteet ja kamerat
	A.piste("Tuoli", -1.5, 6.3, -1.5, 10)
	A.piste("Sanky", -10.1, 6.8, -10.1, 1, 1.82)
	A.piste("Sanky_Viere", -6.4, 4, -10, 4)
	A.piste("Ovi_Sisa", 10.5, -5, 0, -5)
	A.piste("Ovi_Ulko", 18.5, -5, 13, -5)
	A.piste("Ikkuna", 8, 8.6, 8, 11)
	A.piste("Keskusta", 1, 1, 1, 8)
	A.kamera("K_Laaja", 10.5, 8.2, -9.5, -3, 2.5, 5)
	A.kamera("K_Naytto", 0.3, 4.7, 3.3, -1.5, 3.75, 10.1)
	A.kamera("K_Kasvot", -1.2, 4.2, 9.1, -1.5, 4, 6.3)
	A.kamera("K_Ovi", -4, 5, 1, 13, 3.8, -5)
	A.kamera("K_Sanky", -6.5, 7.5, 0.5, -10.1, 1.9, 6)
	return "Makuuhuone (" .. KUVAUKSET.makuuhuone .. "). Kohtaukseen kellonaika = 0.\n"
		.. "Pisteet: Tuoli (istu: siirra + poosi istuu_rento, pohja = true), Sanky (sängyn päällä, makaa_selallaan), Sanky_Viere, "
		.. "Ovi_Sisa, Ovi_Ulko (eteinen), Ikkuna, Keskusta.\n"
		.. "Kamerat: K_Laaja, K_Naytto (olan yli näyttöön), K_Kasvot (näytön valossa), K_Ovi, K_Sanky.\n"
		.. "Osat: Ovi (kaanna = -100 avaa, palauta = true), Kattovalo (valot: sytyta = true), Lamppu / LED (valot: sammuta, vari, valkkyy), "
		.. "Heratys (kyltti, teksti = \"3:00\"), Naytto, Tietokone, Ikkuna.", "yo"
end

KUVAUKSET.olohuone = "olohuone + keittiö illalla: sohva, TV, sohvapöytä, kirjahylly, jalkalamppu, keittiö, jääkaappi, ruokapöytä"
LAVASTEET.olohuone = function(A)
	local L, cf, o, s = A.L, A.cf, A.osa, A.sylinteri
	L:huone("Huone", A.P, V3(34, 11, 24), { katto = true, seinavari = { 228, 216, 198 }, lattiavari = { 178, 136, 94 }, kattovari = { 242, 238, 230 },
		lattiamateriaali = "WoodPlanks", seinamateriaali = "Plaster", ovi = { seina = "etu", leveys = 4.6, korkeus = 7.6, siirto = -12 } })
	A.ovi("Ovi", -12, -12.45, "x", 4.4, { 150, 104, 64 })
	o("Laatat", V3(14, 0.06, 24), { 10, 0.03, 0 }, { 222, 222, 216 }, "CeramicTiles", "Keittio")
	-- sohva, sohvapöytä, matto
	o("Pohja", V3(8, 0.8, 3), { -5, 0.4, 6.2 }, { 66, 86, 118 }, "Fabric", "Sohva")
	for i, x in ipairs({ -7.65, -5, -2.35 }) do
		o("Istuin" .. i, V3(2.55, 0.3, 2.5), { x, 0.95, 5.95 }, { 78, 100, 134 }, "Fabric", "Sohva")
		o("Selkatyyny" .. i, V3(2.5, 1.5, 0.55), { x, 1.85, 7 }, { 88, 110, 146 }, "Fabric", "Sohva")
	end
	o("Selka", V3(8, 2.2, 0.7), { -5, 1.9, 7.4 }, { 62, 82, 112 }, "Fabric", "Sohva")
	o("Kasinoja1", V3(0.8, 1.7, 3), { -9.4, 0.85, 6.2 }, { 62, 82, 112 }, "Fabric", "Sohva")
	o("Kasinoja2", V3(0.8, 1.7, 3), { -0.6, 0.85, 6.2 }, { 62, 82, 112 }, "Fabric", "Sohva")
	o("Koristetyyny1", V3(1.1, 1.1, 0.35), { -8.2, 1.65, 6.55, 12, -10 }, { 232, 182, 60 }, "Fabric", "Sohva")
	o("Koristetyyny2", V3(1.1, 1.1, 0.35), { -1.8, 1.65, 6.55, -12, -10 }, { 226, 108, 90 }, "Fabric", "Sohva")
	o("Kansi", V3(4.6, 0.2, 2.3), { -5, 1.35, 1.8 }, { 58, 44, 34 }, "Wood", "Sohvapoyta")
	for i, p in ipairs({ { -7.05, 0.85 }, { -2.95, 0.85 }, { -7.05, 2.75 }, { -2.95, 2.75 } }) do
		o("Jalka" .. i, V3(0.22, 1.25, 0.22), { p[1], 0.625, p[2] }, { 40, 32, 26 }, "Wood", "Sohvapoyta")
	end
	s("Muki1", 0.45, 0.35, -5.9, 1.675, 1.5, { 240, 240, 240 }, "SmoothPlastic", "Sohvapoyta")
	s("Muki2", 0.45, 0.35, -5.4, 1.675, 2.2, { 210, 70, 60 }, "SmoothPlastic", "Sohvapoyta")
	s("Kulho", 0.4, 1, -4.1, 1.65, 1.8, { 235, 235, 240 }, "SmoothPlastic", "Sohvapoyta")
	for i = 1, 5 do
		o("Popcorn" .. i, V3(0.28, 0.28, 0.28), { -4.1 + (i % 3 - 1) * 0.22, 1.9 + (i > 3 and 0.1 or 0), 1.8 + (i % 2 - 0.5) * 0.25 },
			{ 255, 244, 200 }, "SmoothPlastic", "Sohvapoyta", { muoto = "pallo" })
	end
	o("Kaukosaadin", V3(0.3, 0.1, 0.9), { -4.8, 1.5, 1.2, 30 }, { 25, 25, 28 }, "SmoothPlastic", "Sohvapoyta")
	o("Matto", V3(10, 0.06, 7.5), { -5, 0.03, 3 }, { 196, 172, 142 }, "Carpet", "Sisustus")
	-- TV-seinä
	local tv = o("Ruutu", V3(7.2, 4.1, 0.25), { -5, 4.4, -11.8 }, { 8, 8, 10 }, "SmoothPlastic", "Tv")
	A.kuva(tv, "Back", KUVAT.tv, 1.6)
	A.valo(tv, "pinta", { 180, 205, 255 }, 1.6, 16, "Back")
	o("Taso", V3(9, 1.4, 1.8), { -5, 0.7, -11.05 }, { 44, 44, 50 }, "Wood", "Tv")
	o("Kaiutin1", V3(0.7, 1.5, 0.7), { -9, 2.15, -11.2 }, { 30, 30, 34 }, "SmoothPlastic", "Tv")
	o("Kaiutin2", V3(0.7, 1.5, 0.7), { -1, 2.15, -11.2 }, { 30, 30, 34 }, "SmoothPlastic", "Tv")
	o("Konsoli", V3(1.5, 0.35, 1.1), { -5, 1.575, -11.1 }, { 240, 240, 244 }, "SmoothPlastic", "Tv")
	-- jalkalamppu, kasvi, kirjahylly, taulut, ikkuna, kattovalot
	s("Jalka", 0.1, 1.2, -11.5, 0.05, 9, { 40, 40, 44 }, "Metal", "Jalkalamppu")
	s("Varsi", 5.6, 0.14, -11.5, 2.9, 9, { 40, 40, 44 }, "Metal", "Jalkalamppu")
	A.valo(s("Varjostin", 1.2, 1.5, -11.5, 6.2, 9, { 250, 236, 206 }, "Fabric", "Jalkalamppu", { lapinakyvyys = 0.1 }), "piste", { 255, 200, 140 }, 1.6, 16)
	A.kasvi("Kasvi", -15.5, 10.5, 1)
	o("Tausta", V3(0.2, 7, 5.2), { -16.9, 3.5, 2 }, { 118, 84, 54 }, "Wood", "Kirjahylly")
	o("Sivu1", V3(1.3, 7, 0.2), { -16.35, 3.5, -0.5 }, { 118, 84, 54 }, "Wood", "Kirjahylly")
	o("Sivu2", V3(1.3, 7, 0.2), { -16.35, 3.5, 4.5 }, { 118, 84, 54 }, "Wood", "Kirjahylly")
	for i, y in ipairs({ 0.1, 2.4, 4.7, 6.9 }) do o("Taso" .. i, V3(1.3, 0.2, 5), { -16.35, y, 2 }, { 118, 84, 54 }, "Wood", "Kirjahylly") end
	for i, y in ipairs({ 0.2, 2.5, 4.8 }) do A.kirjat("Kirja" .. i .. "_", -16.35, y, -0.3, 11, "Kirjahylly") end
	A.juliste("Taulu1", cf(-7.3, 6.4, 12), 2.8, 2.1, KUVAT.taide1)
	A.juliste("Taulu2", cf(-2.7, 6.4, 12), 2.8, 2.1, KUVAT.taide2)
	A.ikkuna("Ikkuna", cf(-17, 5.8, -5.5, -90), 5.6, 4.4, "ilta", { 196, 150, 90 })
	for i, p in ipairs({ { -5, 3 }, { 10.5, 3 }, { 10.5, -6 } }) do
		A.valo(s("Valo" .. i, 0.2, 1.6, p[1], 10.9, p[2], { 255, 246, 230 }, "Neon", "Kattovalot"), "piste", { 255, 224, 180 }, 1.1, 18)
	end
	-- keittiö: kaapit, taso, allas, liesi, vedenkeitin, yläkaapit, liesikupu, jääkaappi
	o("Kaapit", V3(12, 2.45, 2.4), { 10.5, 1.225, 10.8 }, { 244, 244, 238 }, "WoodPlanks", "Keittio")
	o("Taso", V3(12.2, 0.25, 2.6), { 10.5, 2.575, 10.7 }, { 62, 62, 68 }, "Granite", "Keittio")
	for i = 1, 6 do o("Vetin" .. i, V3(0.9, 0.1, 0.1), { 5.5 + (i - 1) * 2, 2.05, 9.55 }, { 190, 190, 196 }, "Metal", "Keittio") end
	o("Allas", V3(2.2, 0.06, 1.5), { 8, 2.72, 10.6 }, { 176, 178, 184 }, "Metal", "Keittio")
	o("Hana", V3(0.15, 0.9, 0.15), { 8, 3.15, 11.4 }, { 196, 198, 204 }, "Metal", "Keittio")
	o("Nokka", V3(0.15, 0.15, 0.75), { 8, 3.55, 11.1 }, { 196, 198, 204 }, "Metal", "Keittio")
	for i, p in ipairs({ { 12.3, 10.3 }, { 13.4, 10.3 }, { 12.3, 11.2 }, { 13.4, 11.2 } }) do
		s("Levy" .. i, 0.05, 0.75, p[1], 2.725, p[2], { 22, 22, 24 }, "SmoothPlastic", "Keittio")
	end
	s("Vedenkeitin", 0.8, 0.62, 15.2, 3.1, 11, { 200, 40, 44 }, "Metal", "Keittio")
	o("Ylakaapit", V3(12, 2.4, 1.3), { 10.5, 7.3, 11.35 }, { 244, 244, 238 }, "WoodPlanks", "Keittio")
	o("Liesikupu", V3(2.4, 1.1, 1.6), { 12.85, 5.5, 11.2 }, { 188, 190, 196 }, "Metal", "Keittio")
	o("Runko", V3(2.8, 7.2, 2.8), { 15.55, 3.6, 5 }, { 214, 218, 222 }, "Metal", "Jaakaappi")
	o("Vetin1", V3(0.15, 2.2, 0.15), { 14.08, 5.4, 4.1 }, { 150, 152, 158 }, "Metal", "Jaakaappi")
	o("Vetin2", V3(0.15, 1.6, 0.15), { 14.08, 2.2, 4.1 }, { 150, 152, 158 }, "Metal", "Jaakaappi")
	o("Rako", V3(0.02, 0.06, 2.7), { 14.14, 3.6, 5 }, { 120, 122, 128 }, "SmoothPlastic", "Jaakaappi")
	for i, c in ipairs({ { 230, 60, 60 }, { 60, 150, 230 }, { 250, 200, 50 } }) do
		o("Magneetti" .. i, V3(0.04, 0.4, 0.4), { 14.13, 5.3 + (i % 2) * 0.5, 4.8 + i * 0.5, 0, 0, i * 12 - 24 }, c, "SmoothPlastic", "Jaakaappi")
	end
	-- ruokapöytä ja tuolit
	o("Kansi", V3(5, 0.2, 3), { 9, 2.2, -2.5 }, { 150, 104, 70 }, "Wood", "Ruokapoyta")
	for i, p in ipairs({ { 6.8, -3.7 }, { 11.2, -3.7 }, { 6.8, -1.3 }, { 11.2, -1.3 } }) do
		o("Jalka" .. i, V3(0.25, 2.1, 0.25), { p[1], 1.05, p[2] }, { 120, 84, 56 }, "Wood", "Ruokapoyta")
	end
	s("Hedelmakulho", 0.35, 1.2, 9, 2.475, -2.5, { 240, 240, 236 }, "SmoothPlastic", "Ruokapoyta")
	for i, c in ipairs({ { 220, 40, 40 }, { 120, 200, 60 }, { 250, 210, 50 } }) do
		o("Hedelma" .. i, V3(0.45, 0.45, 0.45), { 8.6 + i * 0.2, 2.8, -2.5 + (i - 2) * 0.22 }, c, "SmoothPlastic", "Ruokapoyta", { muoto = "pallo" })
	end
	local puu = { 120, 84, 56 }
	A.tuoli("Tuoli1", 7.8, -5.1, 180, puu)
	A.tuoli("Tuoli2", 10.2, -5.1, 180, puu)
	A.tuoli("Tuoli3", 7.8, 0.1, 0, puu)
	A.tuoli("Tuoli4", 10.2, 0.1, 0, puu)
	-- pisteet ja kamerat
	A.piste("Sohva_1", -7.2, 5.9, -7.2, 0)
	A.piste("Sohva_2", -2.8, 5.9, -2.8, 0)
	A.piste("Tv_Eteen", -5, -7.5, -5, -12)
	A.piste("Keittio", 12.8, 8.3, 12.8, 12)
	A.piste("Jaakaappi", 12.3, 5, 17, 5)
	A.piste("Poyta_1", 7.8, -5.1, 7.8, 0)
	A.piste("Poyta_2", 10.2, -5.1, 10.2, 0)
	A.piste("Poyta_3", 7.8, 0.1, 7.8, -5)
	A.piste("Poyta_4", 10.2, 0.1, 10.2, -5)
	A.piste("Ovi_Sisa", -12, -9.5, -12, 0)
	A.piste("Ovi_Ulko", -12, -15.5, -12, -12)
	A.piste("Keskusta", 2, 0, -5, 0)
	A.kamera("K_Laaja", 15, 8.5, -10, -4, 2.5, 4)
	A.kamera("K_Sohva", -5, 4.2, -9.6, -5, 3.3, 6)
	A.kamera("K_Keittio", 3.5, 6, 1.5, 12, 3, 9.5)
	A.kamera("K_Ovi", -4, 5.5, 4, -12, 4, -12)
	A.kamera("K_Poyta", 14, 5.5, -8, 9, 3, -2.5)
	return "Olohuone (" .. KUVAUKSET.olohuone .. "). Kohtaukseen kellonaika = 17.9.\n"
		.. "Pisteet: Sohva_1, Sohva_2, Poyta_1..4 (istu: siirra + poosi istuu_rento, pohja = true), Tv_Eteen, Keittio, Jaakaappi, "
		.. "Ovi_Sisa, Ovi_Ulko, Keskusta.\n"
		.. "Kamerat: K_Laaja, K_Sohva (TV:n kohdalta sohvaan), K_Keittio, K_Ovi, K_Poyta.\n"
		.. "Osat: Ovi (kaanna = -100 avaa), Tv, Jaakaappi, Jalkalamppu / Kattovalot (valot), Sohvapoyta, Ikkuna.", "ilta"
end

KUVAUKSET.kaytava = "metrokäytävä (Exit 8 -tyyli): loisteputket, julisteet, EXIT-kyltti, ovet, automaatti, penkki, portaat pimeään"
LAVASTEET.kaytava = function(A)
	local L, cf, o, s = A.L, A.cf, A.osa, A.sylinteri
	L:huone("Kaytava", A.P, V3(12, 9, 64), { katto = true, seinavari = { 236, 236, 230 }, seinamateriaali = "CeramicTiles",
		lattiavari = { 148, 150, 148 }, lattiamateriaali = "Slate", kattovari = { 226, 227, 222 } })
	o("Opasteraita", V3(0.8, 0.04, 64), { -2.5, 0.02, 0 }, { 232, 200, 30 }, "SmoothPlastic", "Lattia")
	for i, x in ipairs({ -5.95, 5.95 }) do o("Jalkalista" .. i, V3(0.1, 0.6, 64), { x, 0.3, 0 }, { 70, 72, 76 }, "SmoothPlastic", "Lattia") end
	for i = 1, 11 do
		A.valo(o("Putki" .. i, V3(0.6, 0.1, 4), { 0, 8.94, -30 + (i - 1) * 6 }, { 240, 248, 255 }, "Neon", "Loisteputket"), "pinta", { 235, 245, 255 }, 1.1, 12, "Bottom")
	end
	for i, z in ipairs({ -24, -8, 8, 24 }) do
		o("PilariV" .. i, V3(1, 9, 1.2), { -5.5, 4.5, z }, { 214, 214, 210 }, "CeramicTiles", "Pilarit")
		o("PilariO" .. i, V3(1, 9, 1.2), { 5.5, 4.5, z }, { 214, 214, 210 }, "CeramicTiles", "Pilarit")
	end
	for i, j in ipairs({ { -16, "<b>PURR COLA</b>\nSmile every day!", { 200, 30, 40 } }, { 0, "<b>DR. SMILE</b>\nDentist", { 40, 110, 200 } },
		{ 16, "<b>SALE -50%</b>\nToday only", { 240, 190, 30 } } }) do
		o("Kehys" .. i, V3(3.3, 4.5, 0.12), cf(6, 4.6, j[1], 90) * CFrame.new(0, 0, -0.06), { 40, 40, 46 }, "Metal", "Julisteet")
		L:teksti(o("Juliste_" .. i, V3(2.9, 4.1, 0.06), cf(6, 4.6, j[1], 90) * CFrame.new(0, 0, -0.13), { 255, 255, 255 }, "SmoothPlastic", "Julisteet"),
			j[2], "Front", { 255, 255, 255 }, j[3], "GothamBlack")
	end
	for i, z in ipairs({ -12, 14 }) do
		o("Ovi_" .. i, V3(3.6, 7, 0.2), cf(-6, 3.5, z, -90) * CFrame.new(0, 0, -0.1), { 150, 155, 162 }, "Metal", "Ovet")
		o("Kahva_" .. i, V3(0.5, 0.15, 0.2), cf(-6, 3.4, z, -90) * CFrame.new(1.2, 0, -0.3), { 200, 200, 205 }, "Metal", "Ovet")
		L:teksti(o("Kyltti_" .. i, V3(2, 0.6, 0.06), cf(-6, 7.5, z, -90) * CFrame.new(0, 0, -0.05), { 30, 30, 34 }, "SmoothPlastic", "Ovet"),
			"STAFF ONLY", "Front", { 255, 255, 255 }, { 30, 30, 34 }, "GothamBold")
	end
	local exit = o("Kyltti_Exit", V3(4.2, 1.3, 0.35), { 0, 7.3, 24.5 }, { 250, 208, 30 }, "Neon", "Opasteet")
	L:teksti(exit, "<b>EXIT 1</b>", "Front", { 15, 15, 15 }, nil, "GothamBlack")
	A.valo(exit, "piste", { 255, 210, 60 }, 1, 10)
	for i, x in ipairs({ -1.6, 1.6 }) do o("Ripustin" .. i, V3(0.08, 1.35, 0.08), { x, 8.3, 24.5 }, { 60, 60, 64 }, "Metal", "Opasteet") end
	o("Runko", V3(2.4, 6.5, 2.6), { 4.75, 3.25, -27 }, { 196, 28, 40 }, "SmoothPlastic", "Automaatti")
	local etu = o("Ikkuna", V3(0.06, 4, 2), { 3.52, 4.3, -27 }, { 20, 20, 26 }, "SmoothPlastic", "Automaatti")
	A.kuva(etu, "Left", KUVAT.automaatti, 1.4)
	A.valo(etu, "pinta", { 255, 240, 230 }, 0.8, 8, "Left")
	o("Aukko", V3(0.08, 0.8, 1.6), { 3.52, 1, -27 }, { 15, 15, 18 }, "SmoothPlastic", "Automaatti")
	o("Istuin", V3(1.6, 0.2, 5), { -5, 1, 2 }, { 150, 110, 70 }, "Wood", "Penkki")
	for i, z in ipairs({ 0, 4 }) do o("Jalka" .. i, V3(1.2, 0.9, 0.2), { -5, 0.45, z }, { 70, 72, 78 }, "Metal", "Penkki") end
	o("Runko", V3(0.9, 0.45, 0.5), { 5.2, 8.3, -30.5, -35 }, { 230, 230, 232 }, "SmoothPlastic", "Valvontakamera")
	o("Linssi", V3(0.2, 0.3, 0.3), { 4.8, 8.3, -30.2, -35 }, { 20, 20, 24 }, "Glass", "Valvontakamera", { muoto = "sylinteri" })
	o("Merkkivalo", V3(0.1, 0.1, 0.1), { 5.4, 8.55, -30.3 }, { 255, 30, 30 }, "Neon", "Valvontakamera", { muoto = "pallo" })
	s("Roskis", 1.6, 1, 5.2, 0.8, 5, { 60, 64, 70 }, "Metal", "Kalusteet")
	for i = 1, 5 do
		o("Porras" .. i, V3(12, 0.7 * i, 1), { 0, 0.35 * i, 27.5 + (i - 1) }, { 160, 162, 160 }, "Concrete", "Portaat")
		o("Reuna" .. i, V3(12, 0.05, 0.25), { 0, 0.7 * i + 0.025, 27.12 + (i - 1) }, { 232, 200, 30 }, "SmoothPlastic", "Portaat")
	end
	for i, x in ipairs({ -5.4, 5.4 }) do
		o("Kaide" .. i, V3(0.15, 0.15, 6.1), { x, 4.4, 29.5, 0, -35 }, { 170, 172, 178 }, "Metal", "Portaat")
	end
	o("Pimeys", V3(11.8, 5.5, 0.1), { 0, 6.2, 31.9 }, { 4, 4, 6 }, "SmoothPlastic", "Portaat")
	A.juliste("Kartta", cf(0, 4.6, -32, 180), 5.5, 3.2, KUVAT.kartta)
	A.piste("Alku", 0, -27, 0, 0)
	A.piste("Juliste_Eteen", 3.2, 0, 6, 0)
	A.piste("Keskusta", 0, 0, 0, 10)
	A.piste("Penkki", -5, 2, 0, 2)
	A.piste("Kulma", 0, 21, 0, 30)
	A.piste("Portaat_Ala", 0, 25.8, 0, 32)
	A.piste("Portaat_Yla", 0, 31.4, 0, 40, 3.5)
	A.kamera("K_Kaytava", 0, 5.5, -31, 0, 3, 10)
	A.kamera("K_Takaa", 2.5, 5.5, 21, 0, 3, -20)
	A.kamera("K_Juliste", 1.2, 4.8, -3.5, 5.8, 4.6, 0)
	A.kamera("K_Kyltti", -1, 2.4, 19, 0, 7.3, 24.5)
	A.kamera("K_Portaat", 4, 3.5, 19.5, 0, 4.5, 31)
	return "Kaytava (" .. KUVAUKSET.kaytava .. "). Kohtaukseen kellonaika = 12.\n"
		.. "Pisteet: Alku, Juliste_Eteen, Keskusta, Penkki (istu), Kulma, Portaat_Ala, Portaat_Yla.\n"
		.. "Kamerat: K_Kaytava, K_Takaa, K_Juliste, K_Kyltti, K_Portaat.\n"
		.. "Osat: Loisteputket (valot: valkkyy, sammuta, vari), Kyltti_Exit (kyltti, teksti = \"EXIT 0\"; valot vari = punainen), "
		.. "Juliste_1..3 (kyltti), Ovi_1, Ovi_2, Automaatti, Portaat, Pimeys.", "sisatila"
end

KUVAUKSET.katu = "katu päivällä: talot, puisto, puut, penkki, katuvalot, auto, suojatie, stop-merkki"
LAVASTEET.katu = function(A)
	local L, cf, o, s = A.L, A.cf, A.osa, A.sylinteri
	o("Nurmi", V3(90, 0.5, 70), { 0, -0.25, 0 }, { 88, 142, 72 }, "Grass", "Maa")
	o("Asfaltti", V3(90, 0.2, 13), { 0, 0.05, 0 }, { 45, 45, 50 }, "Asphalt", "Tie")
	for i = -7, 7 do
		local x = i * 6 + 3
		if x < 15 or x > 30 then o("Viiva" .. i, V3(3, 0.02, 0.35), { x, 0.16, 0 }, { 240, 240, 240 }, "SmoothPlastic", "Tie") end
	end
	for i, z in ipairs({ -6.1, 6.1 }) do o("Reunaviiva" .. i, V3(90, 0.02, 0.25), { 0, 0.16, z }, { 240, 240, 240 }, "SmoothPlastic", "Tie") end
	for i = 0, 5 do o("Suojatie" .. i, V3(1.2, 0.02, 12), { 17.5 + i * 2.2, 0.16, 0 }, { 240, 240, 240 }, "SmoothPlastic", "Tie") end
	for i, sp in ipairs({ 1, -1 }) do
		o("Jalkakaytava" .. i, V3(90, 0.45, 6), { 0, 0.225, sp * 9.6 }, { 180, 180, 175 }, "Concrete", "Tie")
		o("Reunakivi" .. i, V3(90, 0.47, 0.3), { 0, 0.235, sp * 6.65 }, { 150, 150, 150 }, "Concrete", "Tie")
	end
	-- talot
	for i, t in ipairs({ { -24, { 214, 96, 70 }, { 70, 60, 60 } }, { 0, { 236, 222, 180 }, { 90, 60, 50 } }, { 24, { 110, 150, 200 }, { 60, 64, 80 } } }) do
		local n, x = "Talo_" .. i, t[1]
		o("Runko", V3(16, 10, 11), { x, 5, 19.5 }, t[2], "Brick", n)
		o("KattoEtu", V3(16.8, 3.5, 5.9), { x, 11.75, 16.55 }, t[3], "RoofShingles", n, { muoto = "kiila" })
		o("KattoTaka", V3(16.8, 3.5, 5.9), { x, 11.75, 22.45, 180 }, t[3], "RoofShingles", n, { muoto = "kiila" })
		o("Savupiippu", V3(1.4, 3, 1.4), { x + 5, 12.5, 21 }, { 120, 70, 60 }, "Brick", n)
		o(n .. "_Ovi", V3(3, 5.6, 0.2), { x, 2.8, 13.9 }, { 110, 70, 42 }, "Wood", n)
		o("Porras", V3(4, 0.3, 1.2), { x, 0.15, 13.3 }, { 170, 170, 168 }, "Concrete", n)
		for j, p in ipairs({ { -5, 3.4 }, { 5, 3.4 }, { -5, 7.4 }, { 5, 7.4 }, { 0, 7.4 } }) do
			o("Ikkuna" .. j, V3(2.8, 2.3, 0.1), { x + p[1], p[2], 13.93 }, { 150, 190, 230 }, "Glass", n, { lapinakyvyys = 0.2, heijastus = 0.15 })
			o("Karmi" .. j, V3(3.2, 2.7, 0.08), { x + p[1], p[2], 13.97 }, { 245, 245, 245 }, "Wood", n)
			o("Puite" .. j, V3(0.14, 2.3, 0.14), { x + p[1], p[2], 13.86 }, { 245, 245, 245 }, "Wood", n)
		end
		for j, dx in ipairs({ -5, 5 }) do o("Pensas" .. j, V3(5.5, 1.6, 1.2), { x + dx, 0.8, 13 }, { 60, 120, 55 }, "LeafyGrass", n) end
	end
	-- puisto: puut, penkki, roskis, paloposti, stop-merkki
	for i, p in ipairs({ { -36, -20, 1.1 }, { -16, -24, 1.3 }, { 4, -19, 1 }, { 26, -23, 1.2 }, { 38, -18, 0.9 } }) do A.puu("Puu_" .. i, p[1], p[2], p[3]) end
	o("Istuin", V3(5, 0.2, 1.6), { -6, 1, -14.5 }, { 150, 105, 64 }, "Wood", "Penkki")
	o("Selka", V3(5, 1.4, 0.2), { -6, 1.9, -15.3 }, { 150, 105, 64 }, "Wood", "Penkki")
	for i, dx in ipairs({ -2, 2 }) do o("Jalka" .. i, V3(0.2, 1.2, 1.5), { -6 + dx, 0.6, -14.6 }, { 40, 40, 44 }, "Metal", "Penkki") end
	s("Roskis", 1.8, 1.1, -12, 1.35, -11.8, { 50, 90, 60 }, "Metal", "Kalusteet")
	s("Paloposti", 1.3, 0.6, 7, 1.1, 11.5, { 210, 30, 30 }, "Metal", "Kalusteet")
	o("PalopostiKansi", V3(0.7, 0.7, 0.7), { 7, 1.85, 11.5 }, { 210, 30, 30 }, "Metal", "Kalusteet", { muoto = "pallo" })
	s("Tolppa", 6.5, 0.2, 16.5, 3.7, -7.5, { 150, 150, 156 }, "Metal", "Liikennemerkki")
	local stop = cf(16.5, 7.2, -7.4, 180)
	L:teksti(o("Stop", V3(1.8, 1.8, 0.1), stop, { 200, 20, 30 }, "SmoothPlastic", "Liikennemerkki"), "<b>STOP</b>", "Front", { 255, 255, 255 }, nil, "GothamBlack")
	o("Stop2", V3(1.8, 1.8, 0.1), stop * CFrame.new(0, 0, 0.03) * CFrame.Angles(0, 0, math.rad(45)), { 200, 20, 30 }, "SmoothPlastic", "Liikennemerkki")
	-- katuvalot
	for i, x in ipairs({ -30, -10, 10, 30 }) do
		for j, sp in ipairs({ 1, -1 }) do
			local n = "Katuvalo" .. i .. "_" .. j
			s(n .. "Tolppa", 9, 0.35, x, 4.95, sp * 7.3, { 50, 54, 60 }, "Metal", "Katuvalot")
			o(n .. "Varsi", V3(0.25, 0.25, 2.4), { x, 9.35, sp * 6.2 }, { 50, 54, 60 }, "Metal", "Katuvalot")
			A.valo(o(n .. "Lamppu", V3(1.1, 0.3, 0.8), { x, 9.2, sp * 5.1 }, { 255, 236, 196 }, "Neon", "Katuvalot"), "spotti", { 255, 224, 170 }, 2, 20, "Bottom")
		end
	end
	-- auto (Model: { osa = "Auto", liiku = Vector3.new(30, 0, 0), kesto = 3 } ajaa)
	o("Kori", V3(7.6, 1.6, 3.4), { -8, 1.35, -3 }, { 200, 28, 38 }, "SmoothPlastic", "Auto", { heijastus = 0.1 })
	o("Ohjaamo", V3(4, 1.4, 3.1), { -8.4, 2.85, -3 }, { 40, 52, 72 }, "Glass", "Auto", { lapinakyvyys = 0.25 })
	o("Katto", V3(3.7, 0.15, 3), { -8.4, 3.6, -3 }, { 200, 28, 38 }, "SmoothPlastic", "Auto")
	for i, p in ipairs({ { -10.5, -1.35 }, { -10.5, -4.65 }, { -5.5, -1.35 }, { -5.5, -4.65 } }) do
		o("Rengas" .. i, V3(0.7, 1.5, 1.5), { p[1], 0.9, p[2], 90 }, { 24, 24, 26 }, "Rubber", "Auto", { muoto = "sylinteri" })
	end
	for i, z in ipairs({ -2, -4 }) do
		o("Ajovalo" .. i, V3(0.1, 0.35, 0.7), { -4.18, 1.55, z }, { 255, 250, 222 }, "Neon", "Auto")
		o("Takavalo" .. i, V3(0.1, 0.35, 0.6), { -11.82, 1.55, z }, { 230, 20, 20 }, "Neon", "Auto")
	end
	A.piste("Katu_Vasen", -30, 9.6, 0, 9.6, 0.45)
	A.piste("Katu_Oikea", 30, 9.6, 0, 9.6, 0.45)
	A.piste("Talo_Ovi", 0, 12.8, 0, 0)
	A.piste("Penkki", -6, -14.5, -6, 0)
	A.piste("Tie", 0, 0, 10, 0, 0.15)
	A.piste("Suojatie", 23, -8.2, 23, 0, 0.45)
	A.piste("Auto_Viere", -8, 0.2, -8, -3, 0.15)
	A.kamera("K_Katu", -20, 4.5, 3, 5, 3, 9)
	A.kamera("K_Talot", 0, 5.5, -4, 0, 5, 15)
	A.kamera("K_Penkki", -6, 3.8, -7.5, -6, 2.4, -14.5)
	A.kamera("K_Ylhaalta", -24, 32, -30, 0, 0, 4)
	A.kamera("K_Auto", -2, 3.2, -8.5, -8, 2, -3)
	return "Katu (" .. KUVAUKSET.katu .. "). Kohtaukseen kellonaika = 14.\n"
		.. "Pisteet: Katu_Vasen, Katu_Oikea (jalkakäytävä), Talo_Ovi, Penkki (istu), Tie, Suojatie, Auto_Viere.\n"
		.. "Kamerat: K_Katu, K_Talot, K_Penkki, K_Ylhaalta (drone), K_Auto.\n"
		.. "Osat: Auto (liiku = Vector3.new(30, 0, 0), kesto = 3), Katuvalot (valot), Talo_1..3, Talo_2_Ovi, Puu_1..5, Penkki, Stop.", "paiva"
end

KUVAUKSET.kellari = "kauhukellari: portaat valoisaan oveen, hehkulamppu, kattila ja putket, hylly, laatikkopiilo, lakanasohva, nukke, vanha TV"
LAVASTEET.kellari = function(A)
	local L, cf, o, s = A.L, A.cf, A.osa, A.sylinteri
	local sv, kv, puu, bet = { 108, 102, 96 }, { 70, 66, 62 }, { 70, 50, 36 }, { 96, 92, 88 }
	L:huone("Kellari", A.P, V3(30, 11, 24), { seinavari = sv, seinamateriaali = "Brick", lattiavari = { 84, 84, 82 }, lattiamateriaali = "Concrete" })
	o("Katto1", V3(27, 1, 26), { 2.5, 11.5, 0 }, kv, "Concrete", "Kellari")
	o("Katto2", V3(5, 1, 15.5), { -13.5, 11.5, 5.25 }, kv, "Concrete", "Kellari")
	-- portaat vasenta seinää ylös (-Z) katon aukkoon, tasanne 11.2, ovi porraskuilun päässä
	for i = 1, 14 do
		o("Askel" .. i, V3(4, 0.8 * i, 1), { -13, 0.4 * i, 4 - i }, bet, "Concrete", "Portaat")
		o("Reuna" .. i, V3(4, 0.06, 0.2), { -13, 0.8 * i + 0.03, 4.4 - i }, puu, "Wood", "Portaat")
	end
	o("Tasanne", V3(4, 11.2, 1.5), { -13, 5.6, -11.25 }, bet, "Concrete", "Portaat")
	o("Kaide", V3(0.22, 0.22, 16.7), { -11.1, 9.2, -3, 0, 38.66 }, puu, "Wood", "Portaat")
	for i, j in ipairs({ 1, 4, 7 }) do o("Tolppa" .. i, V3(0.2, 3.6, 0.2), { -11.1, 0.8 * j + 1.8, 4 - j }, puu, "Wood", "Portaat") end
	o("KuiluV", V3(1, 9, 10.5), { -15.5, 15.5, -7.75 }, sv, "Brick", "Kuilu")
	o("KuiluO", V3(1, 8, 11.5), { -10.5, 16, -7.25 }, sv, "Brick", "Kuilu")
	o("KuiluTaka", V3(4, 8, 1), { -13, 16, -2 }, sv, "Brick", "Kuilu")
	o("KuiluKatto", V3(6, 1, 11.5), { -13, 20.5, -7.25 }, kv, "Concrete", "Kuilu")
	o("EtuV", V3(1.2, 9, 1), { -15.4, 15.5, -12.5 }, sv, "Brick", "Kuilu")
	o("EtuO", V3(1.2, 9, 1), { -10.6, 15.5, -12.5 }, sv, "Brick", "Kuilu")
	o("EtuYla", V3(3.6, 1.15, 1), { -13, 19.425, -12.5 }, sv, "Brick", "Kuilu")
	o("Kynnys", V3(3.6, 0.35, 1), { -13, 11.175, -12.5 }, puu, "Wood", "Kuilu")
	A.valo(s("Porrasvalo", 0.3, 0.9, -13, 19.85, -6, { 235, 235, 230 }, "SmoothPlastic", "Kuilu"), "piste", { 255, 220, 170 }, 1.2, 14).Enabled = false
	A.ovi("Ovi", -13, -12.45, "x", 3.6, { 120, 96, 72 }, 11.45)
	-- oven takana valoisa yläkerta: näkyy ja valaisee portaat, kun ovi avataan
	o("Ylalattia", V3(8, 1, 5), { -13, 10.95, -15.5 }, { 150, 118, 88 }, "WoodPlanks", "Ylakerta")
	A.valo(o("Valo", V3(8, 10, 0.2), { -13, 15.5, -17 }, { 255, 238, 205 }, "Neon", "Ylakerta"), "pinta", { 255, 226, 180 }, 4, 26, "Back")
	o("Valorako", V3(3.4, 0.1, 0.2), { -13, 11.4, -12.7 }, { 255, 238, 205 }, "Neon", "Ylakerta")
	-- hehkulamput johdoissa (valot: valkkyy / sammuta)
	for _, p in ipairs({ { "Hehkulamppu", 1, 1, 1.8, 22 }, { "Tyovalo", -12.6, 8.2, 0.8, 12 } }) do
		s("Johto", 2.4, 0.06, p[2], 9.8, p[3], { 20, 20, 20 }, "SmoothPlastic", p[1])
		A.valo(o("Polttimo", V3(0.55, 0.55, 0.55), { p[2], 8.35, p[3] }, { 255, 214, 150 }, "Neon", p[1], { muoto = "pallo" }), "piste", { 255, 186, 110 }, p[4], p[5])
	end
	-- kattila ja putket
	s("Runko", 6, 4, 10, 3, 9.5, { 70, 76, 72 }, "CorrodedMetal", "Kattila")
	o("Luukku", V3(1.4, 1, 0.2), { 10, 1.9, 7.45 }, { 36, 36, 38 }, "Metal", "Kattila")
	A.valo(o("Liekki", V3(0.9, 0.45, 0.06), { 10, 1.9, 7.32 }, { 255, 110, 30 }, "Neon", "Kattila"), "piste", { 255, 120, 40 }, 1, 9)
	s("Putki1", 5, 0.8, 10, 8.5, 9.5, { 90, 88, 84 }, "Metal", "Putket")
	o("Putki2", V3(24, 0.6, 0.6), { -1, 10.3, 9.5 }, { 90, 88, 84 }, "Metal", "Putket", { muoto = "sylinteri" })
	o("Putki3", V3(20.5, 0.45, 0.45), { 6, 10.4, -0.75, 90 }, { 90, 88, 84 }, "Metal", "Putket", { muoto = "sylinteri" })
	-- hylly purkkeineen, työpöytä, pesukoneet, ikkuna, lammikko
	A.hylly("Hylly", cf(-4, 0, 11.1), 6, 6.5, 1.8, 4, { { 0.6, 0.9, 0.6, { 200, 170, 110 }, "Glass", "sylinteri" },
		{ 1.2, 0.9, 1.1, { 170, 130, 90 }, "Cardboard" }, { 0.7, 0.8, 0.7, { 130, 50, 44 }, "Metal", "sylinteri" },
		{ 0.5, 0.7, 0.5, { 140, 160, 90 }, "Glass", "sylinteri" } }, false, { 90, 90, 94 })
	o("Kansi", V3(2.4, 0.25, 5.4), { -13.8, 3, 8.2 }, { 120, 90, 60 }, "WoodPlanks", "Tyopoyta")
	for i, z in ipairs({ 5.8, 10.6 }) do o("Jalat" .. i, V3(2.2, 2.9, 0.3), { -13.8, 1.45, z }, { 90, 68, 46 }, "Wood", "Tyopoyta") end
	o("Reikalevy", V3(0.1, 3, 5.4), { -14.93, 5.2, 8.2 }, { 170, 140, 100 }, "Cardboard", "Tyopoyta")
	o("Tyokalupakki", V3(0.9, 0.8, 1.6), { -13.9, 3.53, 6.6 }, { 190, 30, 30 }, "Metal", "Tyopoyta")
	o("Taskulamppu", V3(1, 0.3, 0.3), { -13.2, 3.28, 9.2, 30 }, { 30, 30, 34 }, "Metal", "Tyopoyta", { muoto = "sylinteri" })
	o("Vasara", V3(0.12, 1.2, 0.12), { -14.8, 5.4, 9.4 }, { 150, 110, 70 }, "Wood", "Tyopoyta")
	o("Vasarapaa", V3(0.2, 0.25, 0.6), { -14.8, 6.05, 9.4 }, { 90, 90, 96 }, "Metal", "Tyopoyta")
	o("Saha", V3(0.06, 0.7, 2), { -14.84, 5.3, 7.2 }, { 180, 182, 188 }, "Metal", "Tyopoyta")
	for i, z in ipairs({ -3, 0 }) do
		local n = i == 1 and "Pesukone" or "Kuivausrumpu"
		o("Runko", V3(2.8, 3.2, 2.8), { 13.5, 1.6, z }, { 226, 226, 222 }, "SmoothPlastic", n)
		o("Rengas", V3(0.1, 2, 2), { 12.08, 1.5, z }, { 180, 180, 184 }, "Metal", n, { muoto = "sylinteri" })
		o("Luukku", V3(0.12, 1.6, 1.6), { 12.02, 1.5, z }, { 60, 70, 80 }, "Glass", n, { muoto = "sylinteri", heijastus = 0.2 })
		o("Paneeli", V3(0.1, 0.4, 2.4), { 12.08, 2.9, z }, { 60, 60, 66 }, "SmoothPlastic", n)
	end
	A.ikkuna("Ikkuna", cf(5, 9.1, 12), 3.4, 1.4, "yo")
	s("Lammikko", 0.04, 4, 3, 0.02, 3, { 40, 46, 52 }, "Glass", "Sotku", { heijastus = 0.35, lapinakyvyys = 0.2 })
	s("Kaivo", 0.04, 1.2, 4.2, 0.03, 4, { 50, 50, 54 }, "DiamondPlate", "Sotku")
	-- laatikkopino (piilopaikka takana nurkassa), lakanan peittämä sohva, nukke, vanha TV
	for i, b in ipairs({ { 10.5, -10.5, 2.6, 2.4, 2.6, 0, 5 }, { 12.2, -8.2, 2.8, 2.2, 2.4, 0, -6 }, { 13.95, -8, 1.8, 2.6, 2.2, 0, 8 },
		{ 10.6, -10.4, 2.2, 2, 2.2, 2.4, 14 }, { 12.4, -8.1, 2.2, 1.8, 2, 2.2, -12 }, { 8.4, -8, 1.8, 1.4, 1.8, 0, 30 } }) do
		o("Laatikko" .. i, V3(b[3], b[4], b[5]), { b[1], b[6] + b[4] / 2, b[2], b[7] }, { 176, 140, 96 }, "Cardboard", "Laatikot")
		o("Teippi" .. i, V3(0.35, 0.02, b[5] + 0.02), { b[1], b[6] + b[4] + 0.01, b[2], b[7] }, { 205, 180, 130 }, "SmoothPlastic", "Laatikot")
	end
	local lv = { 226, 224, 214 }
	o("Pohja", V3(7, 1.7, 3.2), { -4.5, 0.85, -9.4 }, lv, "Fabric", "Sohva")
	o("Selka", V3(7, 2.4, 1), { -4.5, 2.9, -10.6 }, lv, "Fabric", "Sohva")
	o("Kasinoja1", V3(0.9, 2.4, 3.2), { -8.45, 1.2, -9.4 }, lv, "Fabric", "Sohva")
	o("Kasinoja2", V3(0.9, 2.4, 3.2), { -0.55, 1.2, -9.4 }, lv, "Fabric", "Sohva")
	o("Lakana", V3(7, 0.1, 3.5), { -4.5, 1.75, -9.3 }, { 236, 234, 226 }, "Fabric", "Sohva")
	local nx, ny, nz = -5.2, 1.8, -8.9
	o("Vartalo", V3(0.6, 0.75, 0.42), { nx, ny + 0.375, nz }, { 150, 30, 40 }, "Fabric", "Nukke")
	o("Paa", V3(0.6, 0.6, 0.6), { nx, ny + 1.05, nz }, { 240, 214, 190 }, "SmoothPlastic", "Nukke", { muoto = "pallo" })
	o("Hiukset", V3(0.66, 0.66, 0.66), { nx, ny + 1.12, nz - 0.2 }, { 60, 36, 24 }, "Fabric", "Nukke", { muoto = "pallo" })
	for i, dx in ipairs({ -0.12, 0.12 }) do
		o("Silma" .. i, V3(0.1, 0.1, 0.1), { nx + dx, ny + 1.08, nz + 0.27 }, { 10, 10, 10 }, "SmoothPlastic", "Nukke", { muoto = "pallo" })
		o("Jalka" .. i, V3(0.18, 0.18, 0.6), { nx + dx * 1.2, ny + 0.09, nz + 0.4 }, { 240, 214, 190 }, "SmoothPlastic", "Nukke")
	end
	L:ryhma("Nukke").WorldPivot = cf(nx, ny, nz)
	o("Kaappi", V3(3, 2, 1.6), { 3, 1, -10.8 }, { 92, 70, 50 }, "Wood", "Tv")
	o("Runko", V3(2.6, 2.1, 1.9), { 3, 3.05, -10.7 }, { 58, 54, 50 }, "SmoothPlastic", "Tv")
	local tv = o("Ruutu", V3(2.1, 1.6, 0.1), { 3, 3.05, -9.72, 180 }, { 10, 10, 12 }, "SmoothPlastic", "Tv")
	A.kuva(tv, "Front", KUVAT.testikuva, 1.4)
	A.valo(tv, "pinta", { 170, 190, 255 }, 0.8, 10, "Front")
	for i, r in ipairs({ -24, 24 }) do o("Antenni" .. i, V3(0.06, 1.6, 0.06), { 3 - r / 60, 4.8, -10.8, 0, 0, r }, { 30, 30, 30 }, "Metal", "Tv") end
	-- pisteet ja kamerat
	A.piste("Portaat_Ala", -13, 6, -13, -5)
	A.piste("Portaat_Yla", -13, -11.2, -13, 0, 11.2)
	A.piste("Keskusta", 1, 0, -12, -4)
	A.piste("Nukke_Eteen", -5.2, -5.6, -5.2, -9)
	A.piste("Tv_Eteen", 3, -6.6, 3, -10)
	A.piste("Kattila", 10, 5, 10, 9.5)
	A.piste("Tyopoyta", -11.3, 8.2, -15, 8.2)
	A.piste("Piilo", 13.4, -10.8, 13.4, 0)
	A.kamera("K_Laaja", 12.5, 8.5, 10.5, -6, 2, -5)
	A.kamera("K_Portaat", -12.8, 3.2, 8.5, -13, 15, -12)
	A.kamera("K_Ylhaalta", -13, 16.5, -11.4, -11.5, 1.5, 6)
	A.kamera("K_Nukke", -5.2, 3, -6.2, -5.2, 2.8, -8.9)
	A.kamera("K_Piilo", 9, 6.5, -5.5, 13.4, 1.5, -10.6)
	return "Kellari (" .. KUVAUKSET.kellari .. "). Kohtaukseen kellonaika = 0.\n"
		.. "Pisteet: Portaat_Ala, Portaat_Yla (tasanne ovella, korkeus 11.2), Keskusta, Nukke_Eteen, Tv_Eteen, Kattila, Tyopoyta, "
		.. "Piilo (laatikoiden takana, kyykky).\n"
		.. "Kamerat: K_Laaja, K_Portaat (alhaalta ylös oveen), K_Ylhaalta (portailta alas), K_Nukke, K_Piilo (piiloutuja ylhäältä).\n"
		.. "Osat: Ovi (kaanna = 100 avaa ulos: yläkerran valo tulvii portaisiin), Hehkulamppu / Tyovalo (valot: valkkyy, sammuta), "
		.. "Porrasvalo (valot: sytyta = true), Ylakerta (valot: sammuta = sähkökatko), Nukke (kaanna = 180 kääntää), "
		.. "Tv (kyltti: teksti = \"...\"; valot), Kattila, Laatikot, Sohva.", "kauhu"
end

KUVAUKSET.kauppa = "24/7-lähikauppa yöllä: hyllyrivit tuotteineen, kylmäkaapit, kassa, nakkigrilli, hilekone, liukuovet, varasto, valvontakamera"
LAVASTEET.kauppa = function(A)
	local L, cf, o, s = A.L, A.cf, A.osa, A.sylinteri
	local runko, lasi = { 50, 54, 62 }, { 170, 200, 220 }
	L:huone("Kauppa", A.P, V3(30, 10, 24), { katto = true, ilmanSeinaa = { "etu" }, seinavari = { 236, 236, 230 }, seinamateriaali = "Plaster",
		lattiavari = { 222, 222, 216 }, lattiamateriaali = "CeramicTiles", kattovari = { 228, 228, 226 }, ovi = { seina = "taka", leveys = 4.6, korkeus = 7.6, siirto = 10 } })
	-- julkisivu: ikkunat, liukuovet (x -8..-2), kyltit
	o("Sokkeli1", V3(8, 1, 1), { -12, 0.5, -12.5 }, runko, "Metal", "Julkisivu")
	o("Sokkeli2", V3(18, 1, 1), { 7, 0.5, -12.5 }, runko, "Metal", "Julkisivu")
	o("Ylapalkki", V3(32, 2.5, 1), { 0, 8.75, -12.5 }, runko, "Metal", "Julkisivu")
	o("Lasi1", V3(8, 6.5, 0.2), { -12, 4.25, -12.5 }, lasi, "Glass", "Julkisivu", { lapinakyvyys = 0.7 })
	o("Lasi2", V3(18, 6.5, 0.2), { 7, 4.25, -12.5 }, lasi, "Glass", "Julkisivu", { lapinakyvyys = 0.7 })
	for i, x in ipairs({ -15.7, -11.8, -8.2, -1.8, 2.6, 7, 11.4, 15.7 }) do o("Puite" .. i, V3(0.6, 6.5, 1.1), { x, 4.25, -12.5 }, runko, "Metal", "Julkisivu") end
	for i, dx in ipairs({ -1, 1 }) do
		local n, x = "Liukuovi_" .. i, -5 + dx * 1.5
		o("Lasi", V3(3, 7.2, 0.12), { x, 3.7, -11.8 }, lasi, "Glass", n, { lapinakyvyys = 0.6 })
		o("Pokka", V3(3, 0.45, 0.16), { x, 0.33, -11.8 }, runko, "Metal", n)
		o("Reuna", V3(0.14, 7.2, 0.16), { -5 + dx * 0.07, 3.7, -11.8 }, runko, "Metal", n)
	end
	o("Ovimatto", V3(6, 0.04, 3), { -5, 0.02, -10 }, { 40, 40, 44 }, "Fabric", "Julkisivu")
	A.hohtava(o("Kyltti_Kauppa", V3(12, 2, 0.2), { 4, 8.75, -13.1 }, { 200, 30, 40 }, "SmoothPlastic", "Julkisivu"), "<b>24/7 MART</b>", { 255, 255, 255 })
	A.valo(A.hohtava(o("Kyltti_Auki", V3(3.2, 1.1, 0.1), { 9, 5.6, -12.2, 180 }, { 12, 12, 16 }, "SmoothPlastic", "Julkisivu"), "<b>OPEN</b>",
		{ 255, 50, 60 }, 2.5), "piste", { 255, 60, 70 }, 0.8, 8)
	-- ulkona: parkkipaikka, katuvalo, yönäkymä
	o("Piha", V3(70, 1, 26), { 0, -0.5, -26 }, { 52, 52, 56 }, "Asphalt", "Ulkona")
	for i = 1, 5 do o("Viiva" .. i, V3(0.3, 0.02, 7), { -18 + i * 6, 0.01, -22 }, { 225, 225, 225 }, "SmoothPlastic", "Ulkona") end
	s("Tolppa", 10, 0.4, 9, 5, -19, runko, "Metal", "Ulkona")
	A.valo(o("Lamppu", V3(1.6, 0.4, 1), { 9, 10.2, -18.3 }, { 255, 220, 170 }, "Neon", "Ulkona"), "spotti", { 255, 200, 140 }, 2, 22, "Bottom")
	A.kuva(o("Nakyma", V3(80, 34, 0.4), { 0, 14, -39.5 }, { 10, 12, 30 }, "SmoothPlastic", "Ulkona"), "Back", KUVAT.yo, 1)
	-- kattovalot, hyllyrivit, seinähylly, opasteet
	for i, p in ipairs({ { -9, -6 }, { -2.5, -6 }, { 6, -6 }, { -9, 4 }, { -2.5, 4 }, { 6, 4 } }) do
		A.valo(o("Valo" .. i, V3(1.2, 0.15, 5), { p[1], 9.9, p[2] }, { 245, 250, 255 }, "Neon", "Kattovalot"), "pinta", { 235, 245, 255 }, 1.2, 14, "Bottom")
	end
	local TUOTTEET = { { 0.7, 1, 0.4, nil, "SmoothPlastic" }, { 0.9, 0.95, 0.5, nil, "Cardboard" }, { 0.5, 0.6, 0.5, nil, "SmoothPlastic", "sylinteri" },
		{ 0.8, 0.8, 0.35, nil, "Foil" } }
	A.hylly("Hylly_1", cf(-8.5, 0, 0.5, 90), 9, 5.2, 2.6, 4, TUOTTEET, true)
	A.hylly("Hylly_2", cf(-2, 0, 0.5, 90), 9, 5.2, 2.6, 4, TUOTTEET, true)
	A.hylly("Seinahylly", cf(-14.1, 0, -1, -90), 15, 6.5, 1.8, 5, TUOTTEET)
	for i, t in ipairs({ { -8.5, "SNACKS" }, { -2, "CANDY" } }) do
		o("Ripustin" .. i, V3(0.06, 1, 0.06), { t[1], 9.5, -4.2 }, runko, "Metal", "Opasteet")
		L:teksti(o("Kyltti_" .. i, V3(3.4, 0.9, 0.08), { t[1], 8.55, -4.2 }, { 40, 110, 200 }, "SmoothPlastic", "Opasteet"), "<b>" .. t[2] .. "</b>", "Front", { 255, 255, 255 })
	end
	-- kylmäkaapit takaseinällä
	local JUOMAT = { { 230, 40, 40 }, { 40, 160, 230 }, { 250, 200, 40 }, { 60, 190, 90 }, { 240, 120, 40 }, { 150, 70, 200 } }
	o("Pohja", V3(16, 1, 2.4), { -6.6, 0.5, 10.8 }, runko, "Metal", "Kylmakaapit")
	o("Yla", V3(16, 1.6, 2.4), { -6.6, 7.8, 10.8 }, runko, "Metal", "Kylmakaapit")
	A.hohtava(o("Kyltti_Juomat", V3(10, 1, 0.1), { -6.6, 7.8, 9.55 }, runko, "SmoothPlastic", "Kylmakaapit"), "<b>COLD DRINKS</b>", { 120, 220, 255 })
	for i = 1, 4 do
		local x = -12.6 + (i - 1) * 4
		A.valo(o("Takavalo" .. i, V3(3.8, 6, 0.1), { x, 4, 11.9 }, { 225, 240, 255 }, "Neon", "Kylmakaapit"), "pinta", { 210, 230, 255 }, 1, 10, "Front")
		for t = 1, 3 do
			local y = 1 + t * 1.6
			o("Hylly" .. i .. t, V3(3.8, 0.1, 2.2), { x, y - 0.05, 10.8 }, { 200, 205, 210 }, "Glass", "Kylmakaapit", { lapinakyvyys = 0.3 })
			for b = 1, 5 do s("Pullo" .. i .. t .. b, 1.1, 0.45, x - 1.6 + b * 0.53, y + 0.55, 10.3, JUOMAT[(i + t * 2 + b) % #JUOMAT + 1], "SmoothPlastic", "Juomat") end
		end
		o("Ovi" .. i, V3(3.9, 6, 0.1), { x, 4, 9.55 }, { 190, 215, 235 }, "Glass", "Kylmakaapit", { lapinakyvyys = 0.75 })
		o("Kahva" .. i, V3(0.12, 2.4, 0.12), { x + 1.6, 4.2, 9.42 }, { 205, 205, 210 }, "Metal", "Kylmakaapit")
		o("Puite" .. i, V3(0.3, 6, 2.4), { x - 2, 4, 10.8 }, runko, "Metal", "Kylmakaapit")
	end
	o("Puite5", V3(0.3, 6, 2.4), { 1.4, 4, 10.8 }, runko, "Metal", "Kylmakaapit")
	-- kassa: tiski, kassakone, karkit, nakkigrilli, hilekone; myyjän takana Takahylly
	o("Tiski", V3(2.6, 3, 7.5), { 8.5, 1.5, -6 }, { 50, 90, 160 }, "SmoothPlastic", "Kassa")
	o("Kansi", V3(2.9, 0.2, 7.8), { 8.5, 3.1, -6 }, { 70, 70, 76 }, "Granite", "Kassa")
	o("Kassakone", V3(1.4, 0.5, 1.4), { 9, 3.45, -6.6 }, { 40, 40, 46 }, "SmoothPlastic", "Kassa")
	A.kuva(o("Naytto", V3(0.1, 1, 1.3), { 9.5, 4.2, -6.6, 0, 0, 15 }, { 10, 10, 14 }, "SmoothPlastic", "Kassa"), "Right", KUVAT.kassa, 1.3)
	o("Kortinlukija", V3(0.5, 0.2, 0.35), { 7.8, 3.3, -5.2, 20 }, { 30, 30, 34 }, "SmoothPlastic", "Kassa")
	for r = 1, 3 do
		for c = 1, 5 do
			o("Karkki" .. r .. c, V3(0.3, 0.5, 0.9), { 7.05, 0.4 + r * 0.75, -8.6 + c * 1.1 }, KIRJAVARIT[(r * 5 + c) % #KIRJAVARIT + 1], "SmoothPlastic", "Kassa")
		end
	end
	A.hylly("Takahylly", cf(14.1, 0, -6, 90), 8, 7, 1.8, 5, { { 0.4, 0.7, 0.5, nil, "SmoothPlastic" }, { 0.35, 0.5, 0.4, nil, "Cardboard" },
		{ 0.3, 0.8, 0.3, nil, "SmoothPlastic", "sylinteri" } })
	o("Grilli", V3(1.8, 0.4, 1.6), { 8.4, 3.4, -8.9 }, { 190, 190, 196 }, "Metal", "Nakkigrilli")
	for i = 1, 4 do o("Nakki" .. i, V3(1.4, 0.22, 0.22), { 8.4, 3.71, -9.5 + i * 0.3 }, { 190, 80, 50 }, "SmoothPlastic", "Nakkigrilli", { muoto = "sylinteri" }) end
	L:teksti(o("Kyltti_Nakit", V3(1.8, 0.5, 0.06), { 7.4, 4.3, -8.9, 90 }, { 250, 200, 40 }, "SmoothPlastic", "Nakkigrilli"), "<b>HOT DOGS 1.99</b>", "Front", { 180, 20, 20 })
	o("Jalusta", V3(1.8, 1, 1.6), { 8.5, 3.7, -3.2 }, { 40, 40, 46 }, "SmoothPlastic", "Hilekone")
	for i, c in ipairs({ { 230, 40, 70 }, { 40, 120, 240 } }) do
		s("Sailio" .. i, 1.6, 0.8, 8.5, 5, -4.4 + i * 0.8, c, "Glass", "Hilekone", { lapinakyvyys = 0.2 })
		s("Kansi" .. i, 0.25, 0.85, 8.5, 5.93, -4.4 + i * 0.8, { 235, 235, 240 }, "SmoothPlastic", "Hilekone")
	end
	-- valvontakamera, kupera peili, korit, varoituskyltti, varaston ovi ja pimeä varasto
	o("Valvontakamera", V3(0.9, 0.45, 0.5), { 14.5, 9.6, -11.6, 45 }, { 230, 230, 232 }, "SmoothPlastic", "Kalusteet")
	o("Merkkivalo", V3(0.1, 0.1, 0.1), { 14.3, 9.85, -11.4 }, { 255, 30, 30 }, "Neon", "Kalusteet", { muoto = "pallo" })
	o("Peilipallo", V3(1.4, 1.4, 1.4), { -14.3, 8.8, -11.3 }, { 200, 205, 210 }, "Metal", "Kalusteet", { muoto = "pallo", heijastus = 0.6 })
	for i = 1, 3 do o("Kori" .. i, V3(1.8, 0.5, 1.2), { -12.8, 0.25 + (i - 1) * 0.42, -10, i * 5 }, { 210, 40, 40 }, "SmoothPlastic", "Kalusteet") end
	for i, rx in ipairs({ 14, -14 }) do
		L:teksti(o("Varoitus" .. i, V3(1.2, 2.2, 0.06), { -5.3, 1.07, i == 1 and -2.26 or -1.74, 0, rx }, { 250, 210, 30 }, "SmoothPlastic", "Kalusteet"),
			"<b>CAUTION</b>\nWET FLOOR", i == 1 and "Front" or "Back", { 20, 20, 20 })
	end
	A.ovi("Varasto", 10, 12.45, "x", 4.4, { 150, 155, 162 })
	L:teksti(o("Kyltti_Varasto", V3(2.6, 0.6, 0.06), { 10, 8.3, 11.95 }, { 30, 30, 34 }, "SmoothPlastic", "Takahuone"), "STAFF ONLY", "Front", { 255, 255, 255 })
	o("Pimeys", V3(10, 10, 0.2), { 10, 5, 18.5 }, { 4, 4, 6 }, "SmoothPlastic", "Takahuone")
	o("Lattia", V3(10, 1, 5.5), { 10, -0.5, 15.75 }, { 60, 60, 62 }, "Concrete", "Takahuone")
	-- pisteet ja kamerat
	A.piste("Sisaan", -5, -17, -5, 0)
	A.piste("Ovella", -5, -9.5, -5, 0)
	A.piste("Kassa_Myyja", 11, -6.6, 5, -6.6)
	A.piste("Kassa_Asiakas", 5.8, -6.6, 11, -6.6)
	A.piste("Kaytava_1", -11.5, 0, -11.5, 8)
	A.piste("Kaytava_2", -5.25, 0, -5.25, 8)
	A.piste("Kylmakaappi", -6.6, 7.4, -6.6, 12)
	A.piste("Varasto", 10, 9.6, 10, 0)
	A.piste("Keskusta", 3, 1, -5, -10)
	A.kamera("K_Laaja", 13.5, 8.6, 10.5, -6, 1.5, -8)
	A.kamera("K_Kassa", 4.6, 4.8, -7.2, 11, 4.3, -6.6)
	A.kamera("K_Ovi", 11, 5.6, -8.5, -5, 3.5, -11.5)
	A.kamera("K_Kaytava", -5.25, 4.5, -9, -5.25, 3, 8)
	A.kamera("K_Valvonta", 13.9, 9, -10.9, -2, 0, 3)
	A.kamera("K_Ulkoa", -1, 5, -24, -5, 4, -8)
	return "Kauppa (" .. KUVAUKSET.kauppa .. "). Kohtaukseen kellonaika = 0 (päiväkauppa: valaistus = \"sisatila\", kellonaika = 12).\n"
		.. "Pisteet: Sisaan (ulkona), Ovella, Kassa_Myyja, Kassa_Asiakas, Kaytava_1, Kaytava_2, Kylmakaappi, Varasto, Keskusta.\n"
		.. "Kamerat: K_Laaja, K_Kassa (asiakkaan silmin myyjään), K_Ovi (kassalta ovelle), K_Kaytava, K_Valvonta (valvontakamera), K_Ulkoa.\n"
		.. "Osat: Liukuovi_1 / Liukuovi_2 (liiku = Vector3.new(-2.9, 0, 0) / Vector3.new(2.9, 0, 0), kesto = 0.5 avaa), "
		.. "Varasto (kaanna = 100 aukeaa kauppaan), Kattovalot / Kylmakaapit (valot: valkkyy, sammuta), "
		.. "Kyltti_Auki, Kyltti_Kauppa, Kyltti_1, Kyltti_2 (kyltti), Hylly_1, Hylly_2, Juomat, Nakkigrilli, Hilekone.", "yo"
end

KUVAUKSET.vessa = "koulun vessa: 4 koppia saranaovineen, pöntöt, altaat, peili (piilotettu peiliteksti), käsikuivain, loisteputket, käytävä"
LAVASTEET.vessa = function(A)
	local L, cf, o, s = A.L, A.cf, A.osa, A.sylinteri
	local kv, mv = { 176, 196, 206 }, { 150, 155, 162 }
	L:huone("Vessa", A.P, V3(22, 10, 20), { katto = true, seinavari = { 232, 236, 234 }, seinamateriaali = "CeramicTiles", lattiavari = { 120, 132, 140 },
		lattiamateriaali = "CeramicTiles", kattovari = { 230, 230, 228 }, ovi = { seina = "etu", leveys = 4.6, korkeus = 7.6, siirto = -7 } })
	L:huone("Kaytava", A.P + V3(-7, 0, -15), V3(10, 10, 8), { katto = true, ilmanSeinaa = { "taka" }, seinavari = { 214, 204, 184 },
		lattiavari = { 150, 150, 146 }, lattiamateriaali = "Slate" })
	o("Kynnys", V3(4.6, 0.06, 1.1), { -7, 0.03, -10.5 }, { 90, 92, 96 }, "Slate", "Kaytava")
	A.valo(o("Kaytavavalo", V3(1, 0.15, 3), { -7, 9.9, -15 }, { 240, 248, 255 }, "Neon", "Kaytava"), "pinta", { 235, 240, 250 }, 1, 12, "Bottom")
	A.ovi("Ovi", -7, -10.45, "x", 4.4, { 70, 120, 110 })
	for i, r in ipairs({ { 0, 9.95, 22, 0.1 }, { -10.95, 0, 0.1, 20 }, { 10.95, 0, 0.1, 20 } }) do
		o("Raita" .. i, V3(r[3], 0.5, r[4]), { r[1], 4, r[2] }, { 60, 170, 150 }, "CeramicTiles", "Vessa")
	end
	-- kopit: väliseinät, saranaovet (Kopinovi_1..4, pivot saranassa, 3 varattu), pöntöt (istuin 1.1)
	for i = 1, 4 do
		local x0 = -2.6 + (i - 1) * 3.4
		local xc = x0 + 1.7
		o("Valiseina" .. i, V3(0.15, 6.3, 5.5), { x0, 3.95, 7.25 }, kv, "SmoothPlastic", "Kopit")
		o("Tolppa" .. i, V3(0.25, 7.3, 0.25), { x0, 3.65, 4.5 }, mv, "Metal", "Kopit")
		local n, w = "Kopinovi_" .. i, "Wc_" .. i
		o("Levy", V3(2.9, 6, 0.12), { xc, 3.9, 4.5 }, kv, "SmoothPlastic", n)
		o("Lukko", V3(0.2, 0.4, 0.2), { xc + 1.2, 3.8, 4.4 }, i == 3 and { 220, 40, 40 } or { 60, 190, 90 }, "SmoothPlastic", n)
		L:ryhma(n).WorldPivot = cf(x0 + 0.25, 3.9, 4.5)
		s("Jalka", 0.9, 0.8, xc, 0.45, 8.6, { 245, 245, 245 }, "SmoothPlastic", w)
		s("Kulho", 0.3, 1.5, xc, 0.95, 8.4, { 245, 245, 245 }, "SmoothPlastic", w)
		s("Istuin", 0.08, 1.55, xc, 1.14, 8.4, { 252, 252, 252 }, "SmoothPlastic", w)
		o("Sailio", V3(1.7, 1.6, 0.7), { xc, 1.9, 9.6 }, { 245, 245, 245 }, "SmoothPlastic", w)
		o("Nappi", V3(0.35, 0.06, 0.25), { xc, 2.73, 9.6 }, mv, "Metal", w)
		o("Paperi", V3(0.5, 0.55, 0.55), { x0 + 3.05, 2.6, 7.4 }, { 250, 250, 250 }, "Fabric", w, { muoto = "sylinteri" })
	end
	o("Tolppa5", V3(0.25, 7.3, 0.25), { 10.875, 3.65, 4.5 }, mv, "Metal", "Kopit")
	o("Kisko", V3(13.6, 0.2, 0.2), { 4.2, 7.2, 4.5 }, mv, "Metal", "Kopit")
	L:teksti(o("Kyltti_Rikki", V3(1.6, 0.9, 0.04), { 9.3, 5, 4.42 }, { 255, 255, 255 }, "SmoothPlastic", "Kopinovi_4"), "OUT OF\nORDER", "Front", { 200, 30, 30 })
	-- altaat ja peili (Peiliteksti on tyhjä, kunnes kyltti-avain kirjoittaa siihen)
	o("Taso", V3(2.4, 0.3, 11), { -9.8, 2.6, 0 }, { 70, 74, 80 }, "Granite", "Altaat")
	o("Helma", V3(0.1, 0.8, 11), { -8.65, 2.05, 0 }, { 60, 64, 70 }, "SmoothPlastic", "Altaat")
	for i, z in ipairs({ -3.4, 0, 3.4 }) do
		s("Allas" .. i, 0.06, 1.5, -9.7, 2.76, z, { 240, 240, 240 }, "SmoothPlastic", "Altaat")
		s("Viemari" .. i, 0.07, 0.3, -9.7, 2.78, z, { 120, 120, 124 }, "Metal", "Altaat")
		o("Hana" .. i, V3(0.15, 0.8, 0.15), { -10.6, 3.15, z }, mv, "Metal", "Altaat")
		o("Nokka" .. i, V3(0.6, 0.12, 0.12), { -10.35, 3.5, z }, mv, "Metal", "Altaat")
		o("Saippua" .. i, V3(0.35, 0.6, 0.35), { -10.8, 3.75, z + 1.2 }, { 240, 240, 240 }, "SmoothPlastic", "Altaat")
	end
	o("Peili", V3(0.1, 3.2, 10.4), { -10.9, 5.8, 0 }, { 196, 210, 216 }, "Glass", "Peili", { heijastus = 0.5 })
	o("Kehys", V3(0.08, 3.5, 10.7), { -10.96, 5.8, 0 }, mv, "Metal", "Peili")
	L:teksti(o("Peiliteksti", V3(0.02, 2.4, 8), { -10.83, 5.8, 0 }, { 255, 255, 255 }, "SmoothPlastic", "Peili", { lapinakyvyys = 1, tormays = false, varjo = false }),
		"", "Right", { 150, 0, 0 }, nil, "Creepster")
	-- käsikuivain, paperipyyhkeet, roskis, lattiakaivo, loisteputket, ikkuna
	o("Kasikuivain", V3(1.6, 1.4, 0.9), { -2.8, 4.4, -9.55 }, { 235, 235, 238 }, "SmoothPlastic", "Kalusteet")
	o("Suutin", V3(0.4, 0.3, 0.4), { -2.8, 3.6, -9.4 }, { 60, 60, 66 }, "SmoothPlastic", "Kalusteet")
	o("Pyyhkeet", V3(1.4, 1.8, 0.7), { -0.6, 4.8, -9.65 }, { 70, 72, 78 }, "SmoothPlastic", "Kalusteet")
	s("Roskis", 1.8, 1.2, -9.8, 0.9, 6.6, mv, "Metal", "Kalusteet")
	s("Lattiakaivo", 0.04, 0.9, 2, 0.02, -2, { 110, 112, 118 }, "DiamondPlate", "Kalusteet")
	for i, p in ipairs({ { -6, -4 }, { 3, -4 }, { -6, 4 }, { 4.2, 7.2 } }) do
		A.valo(o("Valo" .. i, V3(1, 0.15, 4), { p[1], 9.9, p[2] }, { 240, 248, 255 }, "Neon", "Kattovalot"), "pinta", { 230, 242, 255 }, 1, 12, "Bottom")
	end
	A.ikkuna("Ikkuna", cf(11, 8.2, -5, 90), 3.4, 1.4, "paiva")
	-- pisteet ja kamerat
	A.piste("Ovi_Sisa", -7, -7.5, -7, 0)
	A.piste("Ovi_Ulko", -7, -14, -7, -10)
	for i, z in ipairs({ -3.4, 0, 3.4 }) do A.piste("Allas_" .. i, -7.4, z, -11, z) end
	for i = 1, 4 do
		local xc = -0.9 + (i - 1) * 3.4
		A.piste("Koppi_" .. i, xc, 8.3, xc, 0)
	end
	A.piste("Kopit_Eteen", 4.2, 2.2, 4.2, 6)
	A.piste("Keskusta", 1, -3, -8, -3)
	A.kamera("K_Laaja", 9.8, 8.6, -9, -2, 2, 4)
	A.kamera("K_Peili", -10.4, 5.4, 0, -7.4, 4.9, 0)
	A.kamera("K_Kopit", -1.5, 4.6, -4, 6, 3.5, 6)
	A.kamera("K_Koppi", 5.9, 9.5, 5.1, 5.9, 0.5, 8.4)
	A.kamera("K_Ovi", 4, 5, 2, -7, 4, -10)
	return "Vessa (" .. KUVAUKSET.vessa .. "). Kohtaukseen kellonaika = 12.\n"
		.. "Pisteet: Ovi_Sisa, Ovi_Ulko (käytävä), Allas_1..3 (peilin edessä), Koppi_1..4 (pöntöllä: siirra + poosi istuu_rento, pohja = true), "
		.. "Kopit_Eteen, Keskusta.\n"
		.. "Kamerat: K_Laaja, K_Peili (peilin näkökulma), K_Kopit, K_Koppi (kopin yli ylhäältä), K_Ovi.\n"
		.. "Osat: Ovi (kaanna = -100), Kopinovi_1..4 (kaanna = -90 avaa koppiin; 3 on varattu), Peiliteksti (kyltti, teksti = \"BEHIND YOU\"), "
		.. "Kyltti_Rikki (kyltti), Kattovalot (valot: valkkyy, sammuta), Kasikuivain.", "sisatila"
end

KUVAUKSET.metsa = "metsä yöllä: nuotio (tuli ja savu), teltta, istumatukit, lyhty, kuuset ja lehtipuut, kivet, polku pimeään, tulikärpäset"
LAVASTEET.metsa = function(A)
	local L, cf, o, s = A.L, A.cf, A.osa, A.sylinteri
	o("Maa", V3(140, 1, 140), { 0, -0.5, 0 }, { 58, 84, 50 }, "Grass", "Maa")
	s("Aukio", 0.06, 26, 0, 0.03, 0, { 96, 78, 56 }, "Ground", "Maa")
	for i, p in ipairs({ { 0.5, -17, 0 }, { -1.5, -30, 12 }, { -5, -43.5, 22 } }) do
		o("Polku" .. i, V3(3.4, 0.04, 15), { p[1], 0.02 + i * 0.005, p[2], p[3] }, { 96, 78, 56 }, "Ground", "Maa")
	end
	-- nuotio (valot: valkkyy), tuli ja savu
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2
		o("Kivi" .. i, V3(0.8, 0.8, 0.8), { math.cos(a) * 1.7, 0.25, math.sin(a) * 1.7 }, { 110, 110, 112 }, "Slate", "Nuotio", { muoto = "pallo" })
	end
	for i = 1, 4 do
		o("Halko" .. i, V3(2.6, 0.45, 0.45), { 0, i > 2 and 0.62 or 0.32, 0, i * 45 + 10 }, { 92, 64, 42 }, "Wood", "Nuotio", { muoto = "sylinteri" })
	end
	local hiillos = s("Hiillos", 0.1, 2, 0, 0.1, 0, { 255, 110, 30 }, "Neon", "Nuotio")
	A.valo(hiillos, "piste", { 255, 150, 70 }, 3, 28)
	local tuli = hiillos:FindFirstChildOfClass("Fire") or Instance.new("Fire")
	tuli.Size, tuli.Heat, tuli.Color, tuli.SecondaryColor = 5, 9, Color3.fromRGB(255, 150, 50), Color3.fromRGB(255, 70, 20)
	tuli.Parent = hiillos
	local savu = hiillos:FindFirstChildOfClass("Smoke") or Instance.new("Smoke")
	savu.Opacity, savu.RiseVelocity, savu.Size, savu.Color = 0.08, 5, 3, Color3.fromRGB(110, 110, 110)
	savu.Parent = hiillos
	-- istumatukit (istuin 1.1) nuotion ympärillä
	for i, a in ipairs({ 200, 270, 340 }) do
		local x, z = math.cos(math.rad(a)) * 5, math.sin(math.rad(a)) * 5
		o("Tukki" .. i, V3(4.4, 1.1, 1.1), { x, 0.55, z, 90 - a }, { 104, 76, 50 }, "Wood", "Tukit", { muoto = "sylinteri" })
		A.piste("Tukki_" .. i, x, z, 0, 0)
	end
	-- teltta (aukko nuotiolle päin), lyhty, reppu, vaahtokarkkitikku, sienet
	local tv = { 226, 108, 40 }
	o("Vasen", V3(6.5, 4.2, 2.8), { -1.4, 2.1, 9, 90 }, tv, "Fabric", "Teltta", { muoto = "kiila" })
	o("Oikea", V3(6.5, 4.2, 2.8), { 1.4, 2.1, 9, -90 }, tv, "Fabric", "Teltta", { muoto = "kiila" })
	o("Aukko1", V3(0.1, 2.8, 1.7), { -0.85, 1.4, 5.7, 90 }, { 34, 30, 30 }, "Fabric", "Teltta", { muoto = "kiila" })
	o("Aukko2", V3(0.1, 2.8, 1.7), { 0.85, 1.4, 5.7, -90 }, { 34, 30, 30 }, "Fabric", "Teltta", { muoto = "kiila" })
	o("Pohja", V3(6, 0.08, 7), { 0, 0.1, 9 }, { 60, 90, 60 }, "Fabric", "Teltta")
	o("Keppi", V3(0.15, 3.4, 0.15), { 3.6, 1.7, 6 }, { 90, 64, 42 }, "Wood", "Lyhty")
	o("Koukku", V3(0.7, 0.1, 0.1), { 3.3, 3.35, 6 }, { 40, 40, 44 }, "Metal", "Lyhty")
	A.valo(o("Lasi", V3(0.45, 0.65, 0.45), { 3.05, 2.9, 6 }, { 255, 214, 140 }, "Neon", "Lyhty"), "piste", { 255, 196, 120 }, 1.2, 14)
	local rc = cf(-3.7, 0.8, 7, 20)
	o("Reppu", V3(1.3, 1.6, 0.8), rc, { 40, 90, 160 }, "Fabric", "Tavarat")
	o("Tasku", V3(1, 0.7, 0.3), rc * CFrame.new(0, -0.25, -0.5), { 30, 70, 130 }, "Fabric", "Tavarat")
	local tikku = cf(-2.1, 1.2, -1, -22, 0, 14)
	o("Tikku", V3(3.4, 0.08, 0.08), tikku, { 150, 120, 80 }, "Wood", "Tavarat")
	o("Vaahtokarkki", V3(0.4, 0.4, 0.4), tikku * CFrame.new(1.75, 0, 0), { 250, 245, 235 }, "SmoothPlastic", "Tavarat")
	for i, p in ipairs({ { 6.3, -3.1, 1 }, { 6.8, -2.5, 0.7 } }) do
		s("Jalka" .. i, 0.5 * p[3], 0.2 * p[3], p[1], 0.25 * p[3], p[2], { 240, 236, 225 }, "SmoothPlastic", "Sienet")
		o("Lakki" .. i, V3(0.6, 0.6, 0.6) * p[3], { p[1], 0.52 * p[3], p[2] }, { 200, 40, 40 }, "SmoothPlastic", "Sienet", { muoto = "pallo" })
	end
	-- metsä: kolme puukehää (kultainen kulma), polku jää vapaaksi; kivet, pensaat, tulikärpäset
	for i = 1, 35 do
		local a = math.rad(i * 137.5)
		local r = 16 + (i * 7 % 5) * 4 + math.floor(i / 12) * 14
		local x, z = math.cos(a) * r, math.sin(a) * r
		if math.abs(x) > 7 or z > 0 then
			if i % 3 == 0 then A.puu("Puu_" .. i, x, z, 0.9 + i % 4 * 0.12) else A.kuusi("Kuusi_" .. i, x, z, 0.9 + i % 5 * 0.1) end
		end
	end
	for i, p in ipairs({ { -11, 6, 3.4 }, { 10.5, 8.5, 2.6 }, { 11, -9, 4.2 }, { -12, -9, 2.2 } }) do
		o("Kallio" .. i, V3(p[3], p[3], p[3]), { p[1], p[3] * 0.25, p[2] }, { 104, 106, 110 }, "Slate", "Kivet", { muoto = "pallo" })
	end
	for i, p in ipairs({ { -8, 12 }, { 6, 13 }, { 14, 2 }, { -14, 0 }, { -8.5, -12.5 }, { 8, -12.5 } }) do
		o("Pensas" .. i, V3(2.6, 2.6, 2.6), { p[1], 0.7, p[2] }, { 46, 96 + i * 6, 50 }, "LeafyGrass", "Pensaat", { muoto = "pallo" })
	end
	local alue = o("Tulikarpaset", V3(36, 5, 36), { 0, 3.5, 0 }, { 255, 255, 255 }, "SmoothPlastic", "Tulikarpaset", { lapinakyvyys = 1, tormays = false, varjo = false })
	local pe = alue:FindFirstChildOfClass("ParticleEmitter") or Instance.new("ParticleEmitter")
	pe.Shape, pe.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	pe.Rate, pe.Lifetime, pe.Speed, pe.SpreadAngle = 5, NumberRange.new(3, 6), NumberRange.new(0.2, 0.8), Vector2.new(180, 180)
	pe.Size, pe.LightEmission, pe.Color = NumberSequence.new(0.14), 1, ColorSequence.new(Color3.fromRGB(210, 255, 110))
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0), NumberSequenceKeypoint.new(0.7, 0), NumberSequenceKeypoint.new(1, 1) })
	pe.Parent = alue
	-- pisteet ja kamerat
	A.piste("Teltta", 0, 4.4, 0, 0)
	A.piste("Teltta_Sisa", 0, 9.5, 0, 0)
	A.piste("Nuotio", 2.6, 1.4, 0, 0)
	A.piste("Polku", -0.5, -26, 0, 0)
	A.piste("Metsa", -15, -13, 0, 0)
	A.piste("Keskusta", 0, -8, 0, 0)
	A.kamera("K_Laaja", 9, 7, -13, 0, 1.5, 2)
	A.kamera("K_Nuotio", 2.5, 2.4, 3.2, -1.5, 2.8, -4.5)
	A.kamera("K_Teltta", 3.5, 4.2, 0.5, 0, 2, 9)
	A.kamera("K_Polku", 1, 4.5, -7, -3, 3.5, -40)
	A.kamera("K_Ylhaalta", 10, 26, -18, 0, 0, 2)
	return "Metsa (" .. KUVAUKSET.metsa .. "). Kohtaukseen kellonaika = 0.\n"
		.. "Pisteet: Tukki_1..3 (istu nuotiolla: siirra + poosi istuu_rento, pohja = true), Teltta, Teltta_Sisa, Nuotio, "
		.. "Polku (pimeästä tulija), Metsa (puiden seasta tuijottaja), Keskusta.\n"
		.. "Kamerat: K_Laaja, K_Nuotio (nuotion takaa istujiin), K_Teltta, K_Polku (polkua pimeään), K_Ylhaalta (drone).\n"
		.. "Osat: Nuotio (valot: valkkyy; tuli ja savu), Lyhty (valot: sammuta), Teltta, Tukit, Tulikarpaset, Kuusi_n / Puu_n.", "yo"
end

-- Kauppakeskuksen keskustassa on vapaa kuvausalue; liikkeet ja istuimet jäävät reunoille.
KUVAUKSET.kauppakeskus = "avara kauppakeskus: liikkeet, ruokapiha, nimetyt tuolit ja sisäänkäynti"
LAVASTEET.kauppakeskus = function(A)
	A.L:huone("Aula",A.P,V3(40,12,32),{katto=true,ilmanSeinaa={"etu"},
		seinavari={230,232,236},lattiavari={198,204,212},lattiamateriaali="Marble"})
	for i,x in ipairs({-16,16}) do
		local o=A.osa("Tiski",V3(6,2.5,5),{x,1.25,5},{110,126,145},"SmoothPlastic","Liike_"..i)
		A.L:teksti(o,i==1 and "PIZZA" or "SHOP","Front")
		A.osa("Kyltti",V3(6,1.4,0.3),{x,7,8},{40,100,165},"Neon","Liike_"..i)
	end
	for i,x in ipairs({-7,7}) do
		A.tuoli("Ruokapiha_Tuoli_"..i,x,9,180,{80,135,180})
		A.piste("Ruokapiha_Istu_"..i,x,9,x,15)
	end
	local valo=A.osa("Kattovalo",V3(12,0.2,3),{0,11.7,0},{255,250,240},"Neon")
	A.valo(valo,"pinta",{255,250,240},2,28,"Bottom")
	A.piste("Keskusta",0,0,0,10)
	A.piste("Sisaan",0,-13,0,0)
	A.kamera("K_Laaja",0,5,-12,0,3,0)
	return "Kauppakeskus: vapaa aula, kaksi liikettä ja Ruokapiha_Tuoli_1/2/Istuin.","sisatila"
end

---------------------------------------------------------------- valaistus
-- aika, kirkkaus, ympäristö/ulkovalo, valotus, värisäätö { kontrasti, kylläisyys, sävy }, bloom { voima, koko, kynnys },
-- ilmakehä { tiheys, väri, usva }, auringonsäteet
local VALOT = {
	paiva = { 14, 2.4, { 95, 95, 105 }, { 130, 130, 140 }, 0, { 0.05, 0.1, { 255, 250, 242 } }, { 0.3, 24, 0.95 }, { 0.3, { 199, 215, 235 }, 0.6 }, 0.08 },
	ilta = { 17.9, 1.6, { 110, 80, 70 }, { 150, 100, 80 }, 0.1, { 0.08, 0.15, { 255, 230, 205 } }, { 0.45, 26, 0.9 }, { 0.35, { 255, 170, 120 }, 1.5 }, 0.15 },
	yo = { 0, 0.4, { 22, 24, 40 }, { 28, 32, 58 }, 0.2, { 0.12, 0.08, { 225, 232, 255 } }, { 0.7, 28, 0.82 }, { 0.3, { 40, 50, 90 }, 0.6 }, 0 },
	kauhu = { 0, 0.15, { 14, 16, 18 }, { 18, 20, 22 }, 0, { 0.3, -0.35, { 220, 245, 225 } }, { 0.5, 30, 0.85 }, { 0.45, { 30, 36, 34 }, 2 }, 0 },
	sisatila = { 12, 1.2, { 128, 128, 132 }, { 128, 128, 132 }, 0, { 0.06, 0.02, { 240, 255, 245 } }, { 0.35, 24, 0.9 }, { 0.2, { 200, 205, 210 }, 0 }, 0 },
}

function M.valaistus(T, nimi)
	local v = VALOT[nimi]
	if not v then error("tuntematon valaistus '" .. tostring(nimi) .. "' (paiva, ilta, yo, kauhu, sisatila)") end
	Lighting.ClockTime = v[1]
	Lighting.Brightness = v[2]
	Lighting.Ambient = T.vari(v[3])
	Lighting.OutdoorAmbient = T.vari(v[4])
	Lighting.ExposureCompensation = v[5]
	Lighting.GlobalShadows = true
	pcall(function()
		Lighting.EnvironmentDiffuseScale = 0.5
		Lighting.EnvironmentSpecularScale = 0.6
	end)
	pcall(function() Lighting.Technology = Enum.Technology.Future end)
	local function efekti(luokka, n)
		local e = Lighting:FindFirstChild(n) or Instance.new(luokka)
		e.Name = n
		e.Parent = Lighting
		return e
	end
	-- paikan omaa Bloomia ja värisäätöä (käyttäjän vakioasetukset) ei kasata eikä muuteta: vain sävy tulee lavasteesta
	local function oma(luokka, n)
		for _, e in ipairs(Lighting:GetChildren()) do
			if e:IsA(luokka) and e.Name ~= n and not e.Name:match("^Elokuva") then return e end
		end
	end
	local omaCC = oma("ColorCorrectionEffect", "LavasteVarit")
	if omaCC then
		local vanha = Lighting:FindFirstChild("LavasteVarit")
		if vanha then vanha:Destroy() end
		omaCC.TintColor = T.vari(v[6][3])
	else
		local cc = efekti("ColorCorrectionEffect", "LavasteVarit")
		cc.Contrast, cc.Saturation, cc.TintColor = v[6][1], v[6][2], T.vari(v[6][3])
	end
	if oma("BloomEffect", "LavasteBloom") then
		local vanha = Lighting:FindFirstChild("LavasteBloom")
		if vanha then vanha:Destroy() end
	else
		local b = efekti("BloomEffect", "LavasteBloom")
		b.Intensity, b.Size, b.Threshold = v[7][1], v[7][2], v[7][3]
	end
	local sr = efekti("SunRaysEffect", "LavasteSateet")
	sr.Intensity = v[9]
	local a = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	a.Density, a.Color, a.Haze = v[8][1], T.vari(v[8][2]), v[8][3]
	a.Parent = Lighting
	return nimi
end

---------------------------------------------------------------- julkiset
function M.luettelo()
	local rivit = {}
	for n, k in pairs(KUVAUKSET) do table.insert(rivit, n .. ": " .. k) end
	table.sort(rivit)
	return table.concat(rivit, "\n")
end

function M.rakenna(T, nimi, opt)
	opt = opt or {}
	local f = LAVASTEET[nimi]
	if not f then error("tuntematon lavaste '" .. tostring(nimi) .. "'. Valmiit:\n" .. M.luettelo()) end
	local P = (opt.paikka and T.v3(opt.paikka) or Vector3.zero) + V3(0, 0.05, 0)
	local L = T.rakentaja("Lavaste_" .. nimi, T.kansio("Lavaste"))
	local yhteenveto, valo = f(apurit(T, L, P))
	if opt.valaistus ~= false then M.valaistus(T, opt.valaistus or valo) end
	return yhteenveto .. "\nValaistus: " .. (opt.valaistus == false and "ennallaan" or (opt.valaistus or valo))
end

return M
