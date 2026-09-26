-- Elokuvan logiikkatestit ilman Robloxia: aja `bash tools/testit.sh` (aja tarkista_syntaksi.sh ensin, se lataa luaun).
-- Skripti liittää ytimen ja moduulit merkkien paikalle. Robloxin globaalit korvataan tyngillä, joten testit kattavat vain
-- puhtaan logiikan: aikajanan ajoitus (t = "+0.4", jalkeen), TTS-äänten valinta ja teksti, kestoarviot, avainten tarkistus,
-- kameran laskenta (oikea Vector3/CFrame-matematiikka) ja lavasteapurit (kevyt Instance-malli, oikeat laatikko- ja sädekyselyt).
local Tynka
local function tynka() return Tynka end
Tynka = setmetatable({}, {
	__index = function() return Tynka end, __call = tynka, __unm = tynka, __add = tynka, __sub = tynka, __mul = tynka,
	__div = tynka, __mod = tynka, __pow = tynka, __concat = function() return "Tynka" end, __len = function() return 0 end,
	__lt = function() return false end, __le = function() return false end, __tostring = function() return "Tynka" end,
})
-- Vector3 ja CFrame oikealla matematiikalla (tools/roblox_mat.luau), muut tynkinä
local MAT = (function()
--MAT--
end)()
Vector3, CFrame = MAT.Vector3, MAT.CFrame
local alkupTypeof = typeof
typeof = function(x)
	local mt = getmetatable(x)
	if mt == MAT.V then return "Vector3" end
	if mt == MAT.CF then return "CFrame" end
	return alkupTypeof(x)
end
Vector2, Color3, UDim, UDim2, Enum, NumberRange = Tynka, Tynka, Tynka, Tynka, Tynka, Tynka
NumberSequence, NumberSequenceKeypoint, ColorSequence, ColorSequenceKeypoint = Tynka, Tynka, Tynka, Tynka
TweenInfo, RaycastParams, OverlapParams, Random, BrickColor = Tynka, Tynka, Tynka, Tynka, Tynka
Instance = { new = function() return Tynka end }
task = { spawn = function() end, delay = function() end, defer = function(f, ...) f(...) end, wait = function() return 0 end }
local varoitukset = {}
warn = function(s) table.insert(varoitukset, tostring(s)) end

-- Hahmot-kansio: Max ja Leo kasvotusten (6 nastan päässä), Mom sivussa. R15-mitat: jalat y = 0, pään yläreuna y = 5.1
local function hahmo(n, paikka, katse)
	local juuri = { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.lookAt(paikka, paikka + katse) }
	juuri.Position = paikka
	local osat = {
		HumanoidRootPart = juuri,
		Head = { Name = "Head", Size = Vector3.new(1.2, 1.2, 1.2), Position = paikka + Vector3.new(0, 1.5, 0) },
		UpperTorso = { Name = "UpperTorso", Size = Vector3.new(2, 1.6, 1) },
		RightUpperArm = { Name = "RightUpperArm", Size = Vector3.new(1, 1.2, 1) },
	}
	local hum = { HipHeight = 2 }
	return { Name = n, FindFirstChild = function(_, k) return osat[k] end, FindFirstChildOfClass = function(_, k) return k == "Humanoid" and hum or nil end,
		IsA = function() return true end, GetDescendants = function() return {} end }
end
local HAHMOT = { Max = hahmo("Max", Vector3.new(0, 3, 0), Vector3.new(1, 0, 0)), Leo = hahmo("Leo", Vector3.new(6, 3, 0), Vector3.new(-1, 0, 0)),
	Mom = hahmo("Mom", Vector3.new(0, 3, 20), Vector3.new(0, 0, -1)) }
local hahmoKansio = {
	FindFirstChild = function(_, n) return HAHMOT[n] end,
	GetChildren = function() return { HAHMOT.Max, HAHMOT.Leo, HAHMOT.Mom } end,
}
workspace = setmetatable({ FindFirstChild = function(_, n) return n == "Hahmot" and hahmoKansio or nil end }, { __index = function() return Tynka end })
game = { GetService = function(_, n) return Tynka end }

local MODUULIT = {
	Kirjasto = function()
--Kirjasto--
	end,
	Ruutu = function()
--Ruutu--
	end,
	Kamera = function()
--Kamera--
	end,
	Keho = function()
--Keho--
	end,
	Ilmaisu = function()
--Ilmaisu--
	end,
	Efektit = function()
--Efektit--
	end,
	Aani = function()
--Aani--
	end,
	Lavaste = function()
--Lavaste--
	end,
}
script = { FindFirstChild = function(_, n) return MODUULIT[n] and { Name = n } or nil end }
require = function(ms) return MODUULIT[ms.Name]() end

local E = (function()
--init--
end)()
local C = E.C

local virheet = 0
local function odota(nimi, saatu, odotettu)
	local ok = (type(saatu) == "number" and type(odotettu) == "number") and math.abs(saatu - odotettu) < 1e-6 or saatu == odotettu
	if not ok then
		virheet += 1
		print(("VIRHE %s: saatiin %s, odotettiin %s"):format(nimi, tostring(saatu), tostring(odotettu)))
	end
end
local function tosi(nimi, ehto) if not ehto then virheet += 1 print("VIRHE " .. nimi) end end

for _, v in ipairs(varoitukset) do print("latausvaroitus: " .. v) end
tosi("moduulit latautuivat", C.K and C.Aani and C.Ilmaisu and C.Ruutu and C.Kamera)

---------------------------------------------------------------- 1. ajoitus (kesto = 0.1 s/merkki)
local oikeaKesto = C.puheKesto
C.puheKesto = function(ev) return #tostring(ev.puhu or ev.kertoja) * 0.1 end
local rivit = {
	{ t = 0, kamera = { kohde = "Max" } }, -- 1
	{ jalkeen = 0.3, hahmo = "Max", puhu = "0123456789" }, -- 2: ei repliikkejä ennen -> 0 + 0.3, loppuu 1.3
	{ jalkeen = 0.2, hahmo = "Leo", puhu = "01234" }, -- 3: 1.3 + 0.2 = 1.5, loppuu 2.0
	{ t = "+0", hahmo = "Leo", ilme = "shokki" }, -- 4: 1.5
	{ t = "+0.4", kombo = "vineboom" }, -- 5: 1.9
	{ jalkeen = true, kertoja = "0123456789" }, -- 6: 2.0 + 0.25 = 2.25, loppuu 3.25
	{ t = 10, teksti = "abs" }, -- 7
	{ t = "-1", teksti = "rel" }, -- 8: 9
	{ jalkeen = 0.1, hahmo = "Max", puhu = "xx" }, -- 9: max(3.25, 9) + 0.1 = 9.1
	{ t = "abc", teksti = "virhe" }, -- 10: ei kelpaa
	{ teksti = "ei aikaa" }, -- 11: t puuttuu
	{ t = " +0.5", teksti = "välilyönti" }, -- 12: 9.6
}
local ratk = C.ratkaiseAjat(rivit)
for i, odotettu in pairs({ [2] = 0.3, [3] = 1.5, [4] = 1.5, [5] = 1.9, [6] = 2.25, [7] = 10, [8] = 9, [9] = 9.1, [10] = "abc", [12] = 9.6 }) do
	odota("ajoitus rivi " .. i, ratk[i].t, odotettu)
end
odota("ajoitus rivi 11", ratk[11].t, nil)
odota("alkuperäistä riviä ei muuteta", rivit[3].t, nil)
odota("alkuperäistä riviä ei muuteta (+)", rivit[5].t, "+0.4")
odota("muuttumaton rivi on sama taulukko", ratk[1], rivit[1])
-- kombon osat saavat kombon ajan
local vb = {}
for _, x in ipairs(C.laajenna(rivit)) do if x.n == 5 then table.insert(vb, x.ev.t) end end
tosi("kombo avautuu", #vb > 0)
for _, t in ipairs(vb) do tosi("kombon osa alkaa aikaisintaan 1.9", type(t) == "number" and t >= 1.9 - 1e-9) end
local n, viestit = E.tarkista({ tapahtumat = rivit }, true)
odota("tarkistus: virheellinen ja puuttuva t", n, 2)
if n ~= 2 then for _, v in ipairs(viestit) do print("  " .. v) end end
C.puheKesto = oikeaKesto

---------------------------------------------------------------- 2. TTS: teksti ja äänet
local A = C.Aani
odota("lausuttava: tagit ja emojit pois", A.lausuttava({}, "<b>Hi</b> bro 💀💀"), "Hi bro")
odota("lausuttava: pelkkä emoji", A.lausuttava({}, "💀"), nil)
odota("lausuttava: pelkät pisteet", A.lausuttava({}, "..."), nil)
odota("lausuttava: lausu ohittaa", A.lausuttava({ lausu = "you are" }, "u r"), "you are")
odota("lausuttava: lainausmerkit", A.lausuttava({}, "it’s “ok”…"), "it's \"ok\"...")
odota("lausuttava: max 300 merkkiä", #A.lausuttava({}, string.rep("a", 400)), 300)

C.asetukset = { tts = true }
local s1 = A.ttsAani("Max", {})
local s2 = A.ttsAani("Leo", {})
odota("auto: ensimmäinen puhuja us_mies", s1.id, "3")
odota("auto: toinen puhuja us_nainen", s2.id, "4")
odota("auto: sama hahmo pitää äänensä", A.ttsAani("Max", {}).id, "3")
odota("auto: kertoja", A.ttsAani("kertoja", {}).id, "11")
local sh = A.ttsAani("Max", { huuto = true, tempo = 1.2 })
odota("huuto nostaa säveltä", sh.savel, 1.5)
odota("huuto ja tempo nopeuttavat", math.floor(sh.nopeus * 1000 + 0.5), math.floor(1.2 * 1.06 * 1000 + 0.5))
odota("ajatus saa kaikusuotimen", A.ttsAani("Max", { ajatus = true }).suodin, "ajatus")
odota("rivin suodin voittaa", A.ttsAani("Max", { ajatus = true, suodin = "puhelin" }).suodin, "puhelin")
local so = A.ttsAani("Max", { tts = "orava" })
odota("rivin ääni: orava id", so.id, "6")
odota("rivin ääni: orava sävel", so.savel, 9)

C.asetukset = { tts = { Max = "sigma", Mom = { aani = "us_nainen", savel = 2, suodin = "puhelin" } } }
local ss = A.ttsAani("Max", {})
odota("kartta: sigma id", ss.id, "3")
odota("kartta: sigma sävel", ss.savel, -5)
local sm = A.ttsAani("Mom", {})
odota("kartta: taulukko id", sm.id, "4")
odota("kartta: taulukko sävel", sm.savel, 2)
odota("kartta: taulukko suodin", sm.suodin, "puhelin")
-- Leo ei saa varattuja ääniä (sigma = id 3, us_nainen = id 4)
odota("auto ohittaa varatut äänet", A.ttsAani("Leo", {}).id, "1")
odota("rivin taulukko muuttaa vain säveltä", A.ttsAani("Max", { tts = { savel = 1 } }).id, "3")
tosi("tuntematon ääni antaa virheen", not pcall(A.ttsAani, "Max", { tts = "eiole" }))

C.asetukset = {}
odota("ilman asetusta TTS pois", A.ttsKaytossa({ puhu = "hi" }), false)
odota("rivin tts ottaa käyttöön", A.ttsKaytossa({ puhu = "hi", tts = "sigma" }), true)
C.asetukset = { tts = true }
odota("tts = false rivillä", A.ttsKaytossa({ puhu = "hi", tts = false }), false)
odota("lausu = false rivillä", A.ttsKaytossa({ puhu = "hi", lausu = false }), false)

---------------------------------------------------------------- 3. kestoarviot
local I = C.Ilmaisu
local a1 = I.arvioiKesto("Hello there, my friend!")
odota("arvio on toistettava", I.arvioiKesto("Hello there, my friend!"), a1)
tosi("arvio on järkevä (0.5..3 s)", a1 > 0.5 and a1 < 3)
local a2 = I.arvioiKesto("Hello there, my friend!", 1, 0.24)
tosi("hitaampi tavu pidentää arviota (tauot ennallaan)", a2 > a1 * 1.3 and a2 < a1 * 2)
C.asetukset = {}
odota("puheKesto ilman TTS:ää = tavuarvio", C.puheKesto({ hahmo = "Max", puhu = "Hello there, my friend!" }), a1)
odota("puheKesto: kesto voittaa", C.puheKesto({ hahmo = "Max", puhu = "Hello there, my friend!", kesto = 3 }), 3)
odota("puheKesto: ajatus 2 s", C.puheKesto({ hahmo = "Max", puhu = "Hmm...", ajatus = true }), 2)
C.asetukset = { tts = true }
local tk = C.puheKesto({ hahmo = "Max", puhu = "Hello there, my friend!" })
odota("puheKesto TTS:llä (ei ladattu) = englannin arvio", tk, I.arvioiKesto("Hello there, my friend!", 1, 0.21))
local kk = C.puheKesto({ kertoja = "This is Max. Today he got a real voice." })
tosi("englannin arvio 8 sanan lauseelle 2.5–3.6 s (" .. kk .. ")", kk > 2.5 and kk < 3.6)
odota("puheKesto TTS:llä: pelkkä emoji -> tavuarvio", C.puheKesto({ hahmo = "Max", puhu = "..." }), I.arvioiKesto("..."))
tosi("kertoja ilman TTS:ää saa lukunopeuden arvion", (function()
	C.asetukset = {}
	return C.puheKesto({ kertoja = "Every day he waited" }) > I.arvioiKesto("Every day he waited")
end)())

---------------------------------------------------------------- 4. uudet avaimet ovat tunnettuja
local kohtaus = {
	asetukset = { tts = true, turvaalue = true, tekstitys = "sanoittain" },
	tapahtumat = {
		{ t = 0, kamera = { kohde = "Max", rajaus = "lahi" }, vertigo = 1.8, kesto = 1.2 },
		{ jalkeen = 0.3, hahmo = "Max", puhu = "Hi!", tts = "sigma", lausu = "Hi", suodin = "radio", tekstitys = "sanoittain" },
		{ t = "+0.5", kertoja = "Every day he waited", tts = "juontaja", sanoittain = 3, paikka = "ala" },
		{ t = "+1", vertigo = 0.6, kohde = "Max" },
		{ jalkeen = 0.2, hahmo = "Leo", puhu = "Hello?", tts = { aani = "us_nainen", savel = 2 } },
	},
}
local n2, v2 = E.tarkista(kohtaus, true)
odota("uudet avaimet: ei virheitä", n2, 0)
if n2 ~= 0 then for _, v in ipairs(v2) do print("  " .. v) end end
local n3 = E.tarkista({ tapahtumat = {
	{ t = 0, hahmo = "Max", puhu = "x", tts = "eiole" },
	{ t = 0, hahmo = "Max", puhu = "x", suodin = "eiole" },
	{ t = 0, vertigo = "paljon" },
} }, true)
odota("virheelliset: ääni, suodin, vertigo", n3, 3)

---------------------------------------------------------------- 5. kaikki kohtaukset: ei tuntemattomia avaimia eikä virheellisiä aikoja
local KOHTAUKSET = {
--KOHTAUKSET--
}
local kohtauksia = 0
for nimi, f in pairs(KOHTAUKSET) do
	kohtauksia += 1
	local ok, k = pcall(f)
	tosi("kohtaus " .. nimi .. " latautuu: " .. tostring(k), ok and type(k) == "table")
	if ok and type(k) == "table" then
		local okt, _, viestit = pcall(E.tarkista, k, true)
		tosi("kohtaus " .. nimi .. ": tarkistus ei kaadu", okt)
		for _, v in ipairs(okt and viestit or {}) do
			if v:find("tuntematon avain", 1, true) or v:find("t puuttuu", 1, true) or v:find("ei kelpaa", 1, true) then
				virheet += 1
				print("VIRHE kohtaus " .. nimi .. ": " .. v)
			end
		end
	end
end
tosi("kohtaukset löytyivät", kohtauksia >= 7)

---------------------------------------------------------------- 6. kamera: ryhmäkuva, nimetyt liikkeet, rata
local K = C.Kamera
C.asetukset = { pystyruutu = true }
local function lahella(nimi, a, b, raja)
	local d = type(a) == "number" and math.abs(a - b) or (a - b).Magnitude
	if d > (raja or 1e-3) then
		virheet += 1
		print(("VIRHE %s: %s vs %s (ero %.4f)"):format(nimi, tostring(a), tostring(b), d))
	end
end
-- näkyykö piste kuvassa (9:16, pystysuora FOV 70)
local function kuvassa(cf, p)
	local l = cf:PointToObjectSpace(p)
	if l.Z >= 0 then return false end
	local ty = math.tan(math.rad(35))
	local tx = ty * 9 / 16
	return math.abs(l.X / -l.Z) <= tx * 1.001 and math.abs(l.Y / -l.Z) <= ty * 1.001
end
K.S.base = CFrame.new(3, 5, 20) -- kamera +Z-puolella
local cf, m, _, dist = K.laske({ kohde = { "Max", "Leo" }, rajaus = "puoli", kulma = "edesta", lapi = true })
tosi("ryhmäkuva: palauttaa ensimmäisen hahmon", m == HAHMOT.Max)
tosi("ryhmäkuva: kamera nykyisellä puolella (+Z, 180°-sääntö)", cf.Position.Z > 1)
lahella("ryhmäkuva: kamera keskellä hahmojen välissä (x)", cf.Position.X, 3, 0.01)
tosi("ryhmäkuva: Maxin pää kuvassa", kuvassa(cf, HAHMOT.Max:FindFirstChild("Head").Position))
tosi("ryhmäkuva: Leon pää kuvassa", kuvassa(cf, HAHMOT.Leo:FindFirstChild("Head").Position))
lahella("ryhmäkuva: etäisyys palautetaan", dist, (cf.Position - Vector3.new(3, cf.Position.Y, 0)).Magnitude, 3)
K.S.base = CFrame.new(3, 5, -20) -- kamera toisella puolella: puoli pysyy
local cf2 = K.laske({ kohde = { "Max", "Leo" }, rajaus = "puoli", kulma = "edesta", lapi = true })
tosi("ryhmäkuva: kamera pysyy -Z-puolella", cf2.Position.Z < -1)
local cf3 = K.laske({ kohde = { "Max", "Leo" }, rajaus = "koko", lapi = true })
tosi("ryhmäkuva (vino): molemmat kokonaan kuvassa", kuvassa(cf3, Vector3.new(0, 0.2, 0)) and kuvassa(cf3, Vector3.new(6, 0.2, 0))
	and kuvassa(cf3, Vector3.new(0, 5, 0)) and kuvassa(cf3, Vector3.new(6, 5, 0)))
tosi("yksittäinen kuva toimii edelleen", kuvassa((K.laske({ kohde = "Max", rajaus = "lahi", lapi = true })), HAHMOT.Max:FindFirstChild("Head").Position))

local kam = CFrame.lookAt(Vector3.new(0, 5, 10), Vector3.new(0, 5, 0))
local function liike(tapa, maara, x) return K.liikeCF(kam, { tapa = tapa, alku = 0, kesto = 2, maara = maara, d0 = 10 }, x * 2) end
lahella("kaari 90° oikealle", liike("kaari", 90, 1).Position, Vector3.new(10, 5, 0))
lahella("kaari katsoo kohdetta", liike("kaari", 90, 1).LookVector, Vector3.new(-1, 0, 0))
lahella("kaari_vasen", liike("kaari_vasen", 90, 1).Position, Vector3.new(-10, 5, 0))
lahella("kaari puolivälissä (Sine InOut)", liike("kaari", 90, 0.5).Position, Vector3.new(10 * math.sin(math.rad(45)), 5, 10 * math.cos(math.rad(45))))
lahella("nosto 30°", liike("nosto", 30, 1).Position, Vector3.new(0, 5 + 5, 10 * math.cos(math.rad(30))))
tosi("nosto katsoo alas kohteeseen", liike("nosto", 30, 1).LookVector.Y < -0.4)
lahella("lasku 30°", liike("lasku", 30, 1).Position, Vector3.new(0, 0, 10 * math.cos(math.rad(30))))
lahella("tyonto 0.3", liike("tyonto", 0.3, 1).Position, Vector3.new(0, 5, 7))
lahella("veto 0.3", liike("veto", 0.3, 1).Position, Vector3.new(0, 5, 13))
lahella("sivuliuku 3", liike("sivuliuku", 3, 1).Position, Vector3.new(3, 5, 10))
lahella("sivuliuku_vasen oletus", liike("sivuliuku_vasen", nil, 1).Position, Vector3.new(-3, 5, 10))
lahella("liike alussa ei siirrä", liike("kaari", 90, 0).Position, Vector3.new(0, 5, 10))

local r1, r2, r3 = CFrame.new(0, 5, 0), CFrame.new(10, 5, 0) * CFrame.Angles(0, math.rad(90), 0), CFrame.new(20, 5, 0) * CFrame.Angles(0, math.rad(180), 0)
lahella("rata alku", K.rataCF({ r1, r2, r3 }, 0).Position, Vector3.new(0, 5, 0))
lahella("rata keskikohta", K.rataCF({ r1, r2, r3 }, 0.5).Position, Vector3.new(10, 5, 0))
lahella("rata loppu", K.rataCF({ r1, r2, r3 }, 1).Position, Vector3.new(20, 5, 0))
lahella("rata kääntyy", K.rataCF({ r1, r2, r3 }, 0.5).LookVector, r2.LookVector)
lahella("rata kahdella pisteellä puolivälissä", K.rataCF({ r1, r3 }, 0.5).Position, Vector3.new(10, 5, 0))

local nk = E.tarkista({ tapahtumat = {
	{ t = 0, kamera = { kohde = { "Max", "Leo" }, rajaus = "puoli" }, liike = "kaari", kesto = 3 },
	{ t = 1, tarkennus = "Leo", liuku = 0.6 },
	{ t = 2, liike = "eiole" },
	{ t = 3, kamera = { kohde = { "Max", "Eiole" } } },
	{ t = 4, rata = { "kamera" } },
} }, true)
odota("kameran tarkistus: tuntematon liike, hahmo, lyhyt rata", nk, 3)

---------------------------------------------------------------- 7. kaikki kombot avautuvat tunnetuiksi avaimiksi, uudet avaimet tunnetaan
local kombot = 0
for nimi in pairs(C.K.KOMBOT) do
	kombot += 1
	local _, vv = E.tarkista({ tapahtumat = { { t = 0, kombo = nimi, hahmo = "Max", toinen = "Leo", kohde = "Leo", isku = "Leo" } } }, true)
	for _, v in ipairs(vv) do
		if v:find("tuntematon", 1, true) then
			virheet += 1
			print("VIRHE kombo " .. nimi .. ": " .. v)
		end
	end
end
tosi("kombot löytyivät (" .. kombot .. ")", kombot >= 30)
local nu, vu = E.tarkista({ asetukset = { aariviivat = true }, tapahtumat = {
	{ t = 0, hahmo = "Max", istu = true, asento = "istuu_rento" },
	{ t = 1, hahmo = "Max", nouse = true },
	{ t = 2, hahmo = "Leo", aariviiva = "punainen" },
	{ t = 3, kaistat = true, kesto = 2 },
	{ t = 4, kaistat = false },
	{ t = 5, efekti = "glitch", kesto = 0.4 },
	{ t = 6, valaistus = "sarjakuva", kesto = 1 },
	{ t = 7, hahmo = "Max", istu = "Eiole" },
	{ t = 8, hahmo = "Max", istu = true, asento = "eiole" },
} }, true)
odota("uudet hahmo- ja ruutuavaimet: 2 odotettua virhettä", nu, 2)
if nu ~= 2 then for _, v in ipairs(vu) do print("  " .. v) end end

---------------------------------------------------------------- 8. rakentaja: kaikki tilat, alueet ja kalusteet rakentuvat (kevyt Instance-malli)
local IM = {}
local function inst(luokka)
	return setmetatable({ ClassName = luokka, _lapset = {}, _om = { Name = luokka } }, IM)
end
IM.__index = function(o, k)
	if k == "Parent" then return rawget(o, "_parent") end
	local f = rawget(IM, k)
	if f then return f end
	local v = o._om[k]
	if v ~= nil then return v end
	return IM.FindFirstChild(o, k)
end
IM.__newindex = function(o, k, v)
	if k == "Parent" then
		local vanha = rawget(o, "_parent")
		if vanha then
			for i, c in ipairs(vanha._lapset) do if c == o then table.remove(vanha._lapset, i) break end end
		end
		rawset(o, "_parent", v)
		if v then table.insert(v._lapset, o) end
		return
	end
	o._om[k] = v
	if k == "CFrame" then o._om.Position = v.Position end
end
function IM.FindFirstChild(o, n, rek)
	for _, c in ipairs(o._lapset) do if c._om.Name == n then return c end end
	if rek then
		for _, c in ipairs(o._lapset) do
			local x = IM.FindFirstChild(c, n, true)
			if x then return x end
		end
	end
	return nil
end
function IM.FindFirstChildOfClass(o, cls) for _, c in ipairs(o._lapset) do if c.ClassName == cls then return c end end return nil end
function IM.GetChildren(o) return table.clone(o._lapset) end
function IM.GetDescendants(o)
	local t = {}
	local function k(x) for _, c in ipairs(x._lapset) do table.insert(t, c) k(c) end end
	k(o)
	return t
end
function IM.ClearAllChildren(o) for _, c in ipairs(table.clone(o._lapset)) do c.Parent = nil end end
function IM.Destroy(o) o.Parent = nil end
local OSALUOKAT = { Part = true, WedgePart = true, CornerWedgePart = true }
function IM.IsA(o, cls)
	if cls == o.ClassName or cls == "Instance" then return true end
	if cls == "BasePart" or cls == "PVInstance" then return OSALUOKAT[o.ClassName] or o.ClassName == "Model" and cls == "PVInstance" or false end
	return false
end
function IM.IsDescendantOf(o, x)
	local p = rawget(o, "_parent")
	while p do
		if p == x then return true end
		p = rawget(p, "_parent")
	end
	return false
end
function IM.GetPivot(o) return o._om.CFrame or CFrame.new() end
-- tilakyselyt oikealla geometrialla: osat ovat suunnattuja laatikoita (myös pallot ja sylinterit, konservatiivisesti)
local function laatikko(cf, koko, kutistus)
	local m = cf.m
	return { c = { cf.p.X, cf.p.Y, cf.p.Z }, a = { { m[1], m[4], m[7] }, { m[2], m[5], m[8] }, { m[3], m[6], m[9] } },
		h = { math.max(0, koko.X / 2 - kutistus), math.max(0, koko.Y / 2 - kutistus), math.max(0, koko.Z / 2 - kutistus) } }
end
local function pist(a, b) return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] end
local function risti(a, b) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end
-- erottavan akselin testi (15 akselia)
local function paallekkain(A, B)
	local d = { B.c[1] - A.c[1], B.c[2] - A.c[2], B.c[3] - A.c[3] }
	local rA = math.sqrt(pist(A.h, A.h))
	local rB = math.sqrt(pist(B.h, B.h))
	if pist(d, d) > (rA + rB) ^ 2 then return false end
	local akselit = { A.a[1], A.a[2], A.a[3], B.a[1], B.a[2], B.a[3] }
	for i = 1, 3 do for j = 1, 3 do table.insert(akselit, risti(A.a[i], B.a[j])) end end
	for _, L in ipairs(akselit) do
		local n = pist(L, L)
		if n > 1e-9 then
			local ra = A.h[1] * math.abs(pist(A.a[1], L)) + A.h[2] * math.abs(pist(A.a[2], L)) + A.h[3] * math.abs(pist(A.a[3], L))
			local rb = B.h[1] * math.abs(pist(B.a[1], L)) + B.h[2] * math.abs(pist(B.a[2], L)) + B.h[3] * math.abs(pist(B.a[3], L))
			if math.abs(pist(d, L)) > ra + rb + 1e-6 * math.sqrt(n) then return false end
		end
	end
	return true
end
local function kaikkiOsat(juuri)
	local t = {}
	for _, d in ipairs(IM.GetDescendants(juuri)) do
		if OSALUOKAT[d.ClassName] and d._om.CFrame and d._om.Size then table.insert(t, d) end
	end
	return t
end
-- FilterType on tynkä, joten Include/Exclude erotetaan tässä osassa omalla Enumilla
local function ohitetaan(p, params)
	local mukana = false
	for _, x in ipairs(params and params.FilterDescendantsInstances or {}) do
		if p == x or IM.IsDescendantOf(p, x) then mukana = true break end
	end
	if params and params.FilterType == "Include" then return not mukana end
	return mukana
end
function IM.GetPartBoundsInBox(_, cf, koko, params)
	local Q = laatikko(cf, koko, 0)
	local rQ = math.sqrt(pist(Q.h, Q.h))
	local tulos = {}
	for _, p in ipairs(kaikkiOsat(workspace)) do
		local c, s = p._om.CFrame.p, p._om.Size
		local dx, dy, dz = c.X - Q.c[1], c.Y - Q.c[2], c.Z - Q.c[3]
		local r = rQ + 0.5 * math.sqrt(s.X * s.X + s.Y * s.Y + s.Z * s.Z)
		if dx * dx + dy * dy + dz * dz <= r * r and not ohitetaan(p, params) and paallekkain(Q, laatikko(p._om.CFrame, s, 0)) then
			table.insert(tulos, p)
		end
	end
	return tulos
end
-- säde vs. laatikko (laattamenetelmä), lähin osuma
function IM.Raycast(_, alku, suunta, params)
	local paras, parasT
	for _, p in ipairs(kaikkiOsat(workspace)) do
		if not ohitetaan(p, params) then
			local B = laatikko(p._om.CFrame, p._om.Size, 0)
			local o = { alku.X - B.c[1], alku.Y - B.c[2], alku.Z - B.c[3] }
			local sv = { suunta.X, suunta.Y, suunta.Z }
			local t0, t1, ok = 0, 1, true
			for i = 1, 3 do
				local oo, ss = pist(B.a[i], o), pist(B.a[i], sv)
				if math.abs(ss) < 1e-12 then
					if math.abs(oo) > B.h[i] then ok = false break end
				else
					local ta, tb = (-B.h[i] - oo) / ss, (B.h[i] - oo) / ss
					if ta > tb then ta, tb = tb, ta end
					t0, t1 = math.max(t0, ta), math.min(t1, tb)
					if t0 > t1 then ok = false break end
				end
			end
			if ok and (not parasT or t0 < parasT) then paras, parasT = p, t0 end
		end
	end
	return paras and { Instance = paras, Position = alku + suunta * parasT } or nil
end
local RMT = {}
RMT.__index = RMT
function RMT:NextNumber(a, b)
	self.s = (self.s * 1103515245 + 12345) % 2147483648
	local x = self.s / 2147483648
	if a then return a + (b - a) * x end
	return x
end
function RMT:NextInteger(a, b) return math.min(b, math.floor(self:NextNumber(a, b + 1))) end
local W = inst("Workspace")
local maasto = inst("Terrain")
maasto.Name = "Terrain"
maasto.Parent = W
workspace = W
Instance = { new = inst }
Random = { new = function(s) return setmetatable({ s = (s or 1) % 2147483648 }, RMT) end }
OverlapParams = { new = function() return {} end }
RaycastParams = { new = function() return {} end }
Enum = setmetatable({ RaycastFilterType = { Include = "Include", Exclude = "Exclude" } }, { __index = function() return Tynka end })
local okT, T = pcall(function()
--Tyokalut--
end)
tosi("Tyokalut latautuu: " .. tostring(T), okT and type(T) == "table")
if okT then
	local teemat = {}
	for nimi in pairs(T.TEEMAT) do table.insert(teemat, nimi) end
	table.sort(teemat)
	tosi("teemoja 12", #teemat == 12)
	for i, teema in ipairs(teemat) do
		local L = T.rakentaja("Lavaste")
		local nimi = teema:sub(1, 1):upper() .. teema:sub(2)
		local ok, err = pcall(function() return L:valmisHuone(teema, nimi, Vector3.new(i * 150, 0, 0), { sisusta = true }) end)
		tosi("valmisHuone " .. teema .. ": " .. tostring(err), ok)
		for _, pn in ipairs(T.OLETUSPAIKAT[teema] or {}) do
			tosi("oletuspiste " .. nimi .. "_" .. pn .. " on olemassa", W.Pisteet:FindFirstChild(nimi .. "_" .. pn) ~= nil)
		end
		local sis = L.malli:FindFirstChild(nimi .. "_Sisustus")
		tosi("sisustus " .. teema .. " teki osia", sis ~= nil and #sis:GetDescendants() > 5)
		-- sisustus ei mene päällekkäin itsensä eikä kalusteiden kanssa (0.01 nastan kosketus sallitaan)
		if sis then
			local seina, poyta, kasvit = {}, {}, {}
			for _, p in ipairs(kaikkiOsat(sis)) do
				local n = p._om.Name
				if n:match("^Juliste%d+$") or n:match("^Kehys%d+$") or n:match("^Pistorasia%d+$") then
					table.insert(seina, p)
				elseif n:match("^Kirja%d+$") or n:match("^Paperi%d+$") or n:match("^Muki%d+$") or n:match("^Kyna%d+$") or n:match("^Omena%d+$") then
					table.insert(poyta, p)
				elseif p.Parent and p.Parent._om.Name:match("^Kasvi%d$") then
					table.insert(kasvit, p)
				end
			end
			local kal = L.malli:FindFirstChild(nimi .. "_Kalusteet")
			local muut = kal and kaikkiOsat(kal) or {}
			local tormayksia = 0
			local function vertaa(lista, toinen, sama)
				for a, x in ipairs(lista) do
					for b, y in ipairs(toinen) do
						if (not sama or b > a) and paallekkain(laatikko(x._om.CFrame, x._om.Size, 0.01), laatikko(y._om.CFrame, y._om.Size, 0.01)) then
							tormayksia += 1
							if tormayksia <= 4 then print(("  %s: %s ja %s päällekkäin"):format(teema, x._om.Name, y._om.Name)) end
						end
					end
				end
			end
			vertaa(seina, seina, true)
			vertaa(seina, muut)
			vertaa(poyta, poyta, true)
			vertaa(poyta, muut)
			vertaa(kasvit, muut)
			tosi(("sisustus %s: ei päällekkäisyyksiä (%d seinä, %d pöytä, %d kasvi; %d törmäystä)"):format(teema, #seina, #poyta, #kasvit, tormayksia), tormayksia == 0)
		end
		local ok2, err2 = pcall(function() return L:sisusta(nimi) end)
		tosi("sisusta uudelleen (idempotentti) " .. teema .. ": " .. tostring(err2), ok2)
	end
	for i, alue in ipairs({ "puisto", "koulunpiha", "katu" }) do
		local L = T.rakentaja("Lavaste")
		local ok, err = pcall(function() return L:valmisAlue(alue, alue, Vector3.new(0, 0, i * 300), {}) end)
		tosi("valmisAlue " .. alue .. ": " .. tostring(err), ok)
	end
	tosi("pilvet lisättiin", maasto:FindFirstChildOfClass("Clouds") ~= nil)
	local kalusteita = 0
	for tyyppi in pairs(T.KALUSTEET) do
		kalusteita += 1
		local L = T.rakentaja("Kalustetesti")
		local ok, err = pcall(function() return L:kaluste(tyyppi, tyyppi, Vector3.new(0, 0, 0), {}) end)
		tosi("kaluste " .. tyyppi .. ": " .. tostring(err), ok)
	end
	tosi("kalusteita yli 60 (" .. kalusteita .. ")", kalusteita > 60)
	-- kaikki pohjat kääntyvät ja käyttävät vain tunnettuja avaimia ja nimiä
	for _, pohja in ipairs({ "pov_koulu", "odotus_todellisuus", "dialogi", "sad_story", "reaktio", "haaste", "tyypit", "sarja", "kysymys" }) do
		local okp, lahde = pcall(T.pohja, pohja, "Testi_" .. pohja, { hahmot = { "Max", "Leo", "Mom" }, tts = true })
		tosi("pohja " .. pohja .. " kirjoittuu: " .. tostring(lahde), okp)
		local f = okp and loadstring(lahde)
		tosi("pohja " .. pohja .. " kääntyy", f ~= nil)
		if f then
			local k = f()
			tosi("pohjan asetuksissa tts ja turvaalue", k.asetukset.tts == true and k.asetukset.turvaalue == true)
			local _, vv = E.tarkista(k, true)
			for _, v in ipairs(vv) do
				if v:find("tuntematon", 1, true) or v:find("t puuttuu", 1, true) or v:find("ei kelpaa", 1, true) then
					virheet += 1
					print("VIRHE pohja " .. pohja .. ": " .. v)
				end
			end
		end
	end
end

print(("Testit: virheitä %d"):format(virheet))
if virheet > 0 then error("testit epäonnistuivat", 0) end
