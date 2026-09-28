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
	Mom = hahmo("Mom", Vector3.new(0, 3, 20), Vector3.new(0, 0, -1)),
	Jono1 = hahmo("Jono1", Vector3.new(0, 3, 40), Vector3.new(0, 0, -1)), Jono2 = hahmo("Jono2", Vector3.new(0, 3, 44), Vector3.new(0, 0, -1)) }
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
	asetukset = { tts = true, turvaalue = true, tekstitys = "sanoittain", aloitaMustasta = false },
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

-- pois jäävät toiminnot ja musta alku
local njp, vjp = E.tarkista({ asetukset = {}, tapahtumat = {
	{ t = 0, viestit = false, kamera = { kohde = "Max" } },
	{ t = 1, hahmo = "Max", puhu = "hi", kamera = { kohde = "Max" } },
	{ t = 2, kamera = { kohde = "Max" }, vertigo = 1.5, kesto = 1 },
	{ t = 3, hahmo = "Max", poosi = "osoita", ilme = "shokki", reaktio = "!", aani = "ding" },
} }, true)
local teksti = table.concat(vjp, "\n")
odota("pois jäävät toiminnot + musta alku: 3 virhettä", njp, 3)
tosi("toinen päätoiminto huomataan", teksti:find("'kamera' jää pois", 1, true) or teksti:find("'viestit' jää pois", 1, true))
tosi("kamera hahmorivillä huomataan", teksti:find("'kamera' ei toimi hahmorivillä", 1, true))
tosi("musta alku huomataan", teksti:find("Kuva alkaa mustana", 1, true))
local nja = E.tarkista({ asetukset = {}, tapahtumat = {
	{ t = 0, haivytys = "auki", kesto = 0.5 },
	{ t = 0, kamera = { kohde = "Max" } },
} }, true)
odota("häivytys avaa mustan alun", nja, 0)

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
-- leveä ryhmä pystykuvassa (amerikkalainen): kamera silmien korkeudella, ei vyötärön (pöytien) tasolla
K.S.base = CFrame.new(3, 5, 20)
local cfa = K.laske({ kohde = { "Max", "Leo" }, lapi = true })
local paaY = math.max(HAHMOT.Max:FindFirstChild("Head").Position.Y, HAHMOT.Leo:FindFirstChild("Head").Position.Y)
tosi(("ryhmäkuva: kamera silmien korkeudella (y=%.2f, pää %.2f)"):format(cfa.Position.Y, paaY), cfa.Position.Y >= paaY - 0.5)
tosi("ryhmäkuva: kamera katsoo loivasti alas", cfa.LookVector.Y < 0 and cfa.LookVector.Y > -0.6)
tosi("ryhmäkuva (silmien korkeus): molemmat päät kuvassa", kuvassa(cfa, HAHMOT.Max:FindFirstChild("Head").Position) and kuvassa(cfa, HAHMOT.Leo:FindFirstChild("Head").Position))
-- este tuo kameran lähelle: päät pysyvät silti kuvassa
local cfl = K.laske({ kohde = { "Max", "Leo" }, etaisyys = 6, lapi = true })
local function pystyssaKuvassa(cf, p)
	local l = cf:PointToObjectSpace(p)
	return l.Z < 0 and math.abs(l.Y / -l.Z) <= math.tan(math.rad(35))
end
tosi("ryhmäkuva (lähellä): päälaet kuvan korkeudella", pystyssaKuvassa(cfl, HAHMOT.Max:FindFirstChild("Head").Position + Vector3.new(0, 0.5, 0))
	and pystyssaKuvassa(cfl, HAHMOT.Leo:FindFirstChild("Head").Position + Vector3.new(0, 0.5, 0)))
tosi("ryhmäkuva (lähellä): kamera silmien korkeudella", cfl.Position.Y >= paaY - 0.5)
local cfk = K.laske({ kohde = { "Max", "Leo" }, korkeus = -10, lapi = true })
tosi("ryhmäkuva: annettu korkeus säilyy", cfk.LookVector.Y > 0)
-- jonossa kävely: katseet linjan suuntaisesti -> puoli ei vaihdu (ei hyppyä kuvasta toiseen)
K.S.base = CFrame.new(20, 5, 42)
tosi("jono: kamera pysyy +X-puolella", K.laske({ kohde = { "Jono1", "Jono2" }, rajaus = "koko", kulma = "edesta", lapi = true }).Position.X > 1)
K.S.base = CFrame.new(-20, 5, 42)
tosi("jono: kamera pysyy -X-puolella", K.laske({ kohde = { "Jono1", "Jono2" }, rajaus = "koko", kulma = "edesta", lapi = true }).Position.X < -1)
K.S.base = CFrame.new(3, 5, 20)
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
-- kombon dt voi olla parametri ("$kesto|1.6")
local hitaat = C.laajenna({ { t = 2, kombo = "tajuaa_hitaasti", hahmo = "Max", kesto = 3 } })
local shokki
for _, x in ipairs(hitaat) do if x.ev.ilme == "shokki" then shokki = x.ev.t end end
odota("tajuaa_hitaasti: shokki kesto-parametrin jälkeen", shokki, 5)
local oletus = C.laajenna({ { t = 0, kombo = "tajuaa_hitaasti", hahmo = "Max" } })
local katse
for _, x in ipairs(oletus) do if x.ev.katse then katse = x.ev.katse end end
odota("tajuaa_hitaasti: katse oletuksena kameraan", katse, "kamera")
local nu, vu = E.tarkista({ asetukset = { aariviivat = true, aloitaMustasta = false }, tapahtumat = {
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
-- v4.6: makaa, vierella, vaella + niiden tarkistus
local nh, vh = E.tarkista({ tapahtumat = {
	{ t = 0, hahmo = "Max", makaa = true, asento = "makaa_kylki" },
	{ t = 1, hahmo = "Max", nouse = true },
	{ t = 2, hahmo = "Leo", vierella = "Max", puoli = "vasen", vali = 3 },
	{ t = 3, hahmo = { "Leo", "Mom" }, vierella = "Max" },
	{ t = 4, hahmo = "Leo", vierella = false },
	{ t = 5, hahmo = "Mom", vaella = true, sade = 8, tauko = { 1, 3 }, siemen = 2 },
	{ t = 6, hahmo = "Mom", vaella = false },
	{ t = 7, hahmo = "Leo", vierella = "Eiole" },
	{ t = 8, hahmo = "Leo", vierella = "Max", puoli = "ylla" },
	{ t = 9, hahmo = "Max", makaa = "Eiole" },
} }, true)
odota("makaa/vierella/vaella: 3 odotettua virhettä", nh, 3)
if nh ~= 3 then for _, v in ipairs(vh) do print("  " .. v) end end
-- vierellä kävelyn paikka johtajan kulkusuunnan mukaan
local KH = C.Keho
local jp, eteen = Vector3.new(0, 3, 0), Vector3.new(0, 0, -1)
lahella("vierella oikea", KH.vierusPaikka(jp, eteen, KH.PUOLET.oikea, 2.5), Vector3.new(2.5, 3, 0))
lahella("vierella vasen", KH.vierusPaikka(jp, eteen, KH.PUOLET.vasen, 2.5), Vector3.new(-2.5, 3, 0))
lahella("vierella takana", KH.vierusPaikka(jp, eteen, KH.PUOLET.takana, 2.5), Vector3.new(0, 3, 2.5))
-- vierellä kulkija ei kävele johtajan läpi, vaikka kohta on johtajan toisella puolella
do
	local pos, jpv, kohde = Vector3.new(4, 3, 0.05), Vector3.new(0, 3, 0), Vector3.new(-2.5, 3, 0)
	local lahin = math.huge
	for _ = 1, 360 do
		local v = KH.vierusNopeus(pos, jpv, kohde, Vector3.zero)
		pos += v / 60
		lahin = math.min(lahin, Vector3.new(pos.X - jpv.X, 0, pos.Z - jpv.Z).Magnitude)
	end
	tosi(("vierella: ei kulje johtajan läpi (lähin %.2f)"):format(lahin), lahin > 1.3)
	lahella("vierella: päätyy kohtaansa", pos, kohde, 0.3)
	-- johtaja kävelee: seuraaja pysyy vierellä eikä törmää
	local jv = Vector3.new(0, 0, -8)
	pos, jpv = Vector3.new(3, 3, 0), Vector3.new(0, 3, 0)
	lahin = math.huge
	for _ = 1, 240 do
		jpv += jv / 60
		local k2 = KH.vierusPaikka(jpv, Vector3.new(0, 0, -1), KH.PUOLET.vasen, 2.5)
		pos += KH.vierusNopeus(pos, jpv, k2, jv) / 60
		lahin = math.min(lahin, Vector3.new(pos.X - jpv.X, 0, pos.Z - jpv.Z).Magnitude)
	end
	tosi(("vierella (kävely): ei törmää johtajaan (lähin %.2f)"):format(lahin), lahin > 1.3)
	lahella("vierella (kävely): vasemmalla puolella", pos, KH.vierusPaikka(jpv, Vector3.new(0, 0, -1), KH.PUOLET.vasen, 2.5), 0.5)
end
if nu ~= 2 then for _, v in ipairs(vu) do print("  " .. v) end end

---------------------------------------------------------------- 8. rakentaja: kaikki tilat, alueet ja kalusteet rakentuvat (kevyt Instance-malli)
local IM = {}
local function inst(luokka)
	return setmetatable({ ClassName = luokka, _lapset = {}, _om = { Name = luokka } }, IM)
end
IM.__index = function(o, k)
	if k == "Parent" then return rawget(o, "_parent") end
	if k == "LocalTransparencyModifier" and o._om[k] == nil then return 0 end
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
function IM.FindFirstAncestorOfClass(o, cls)
	local p = rawget(o, "_parent")
	while p do
		if p.ClassName == cls then return p end
		p = rawget(p, "_parent")
	end
	return nil
end
-- akselien suuntainen rajauslaatikko osien suunnatuista laatikoista
function IM.GetBoundingBox(o)
	local lo, hi = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
	for _, d in ipairs(IM.GetDescendants(o)) do
		local cf, s = d._om.CFrame, d._om.Size
		if cf and s then
			local m = cf.m
			local h = { s.X / 2, s.Y / 2, s.Z / 2 }
			local c = { cf.p.X, cf.p.Y, cf.p.Z }
			for i = 1, 3 do
				local e = math.abs(m[(i - 1) * 3 + 1]) * h[1] + math.abs(m[(i - 1) * 3 + 2]) * h[2] + math.abs(m[(i - 1) * 3 + 3]) * h[3]
				lo[i], hi[i] = math.min(lo[i], c[i] - e), math.max(hi[i], c[i] + e)
			end
		end
	end
	return CFrame.new((lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2, (lo[3] + hi[3]) / 2), Vector3.new(hi[1] - lo[1], hi[2] - lo[2], hi[3] - lo[3])
end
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
Vector2 = { new = function(x, y) return { X = x or 0, Y = y or 0 } end } -- alueiden maaosien koot
local okT, T = pcall(function()
--Tyokalut--
end)
tosi("Tyokalut latautuu: " .. tostring(T), okT and type(T) == "table")
if okT then
	local teemat = {}
	for nimi in pairs(T.TEEMAT) do table.insert(teemat, nimi) end
	table.sort(teemat)
	tosi("teemoja 16", #teemat == 16)
	-- seisomapisteet eivät saa olla kalusteen tai seinän sisällä (istumapaikat ovat kalusteen päällä)
	local ISTUIN = { Paikka = 1, Tuoli = 1, Sohva = 1, Penkki = 1, Opettaja = 1, Kuljettaja = 1, Sanky = 1, WC = 1, Nuotio = 1, Poyta = 1 }
	local function pisteetVapaina(nimi)
		local op = { FilterType = "Exclude", FilterDescendantsInstances = { W.Pisteet } }
		for _, pst in ipairs(W.Pisteet:GetChildren()) do
			local n = pst._om.Name
			local perus = n:sub(#nimi + 2):gsub("%d+$", "")
			if n:sub(1, #nimi + 1) == nimi .. "_" and not ISTUIN[perus] then
				local keski = pst._om.CFrame.p + Vector3.new(0, 2.4, 0)
				for _, osa in ipairs(IM.GetPartBoundsInBox(W, CFrame.new(keski.X, keski.Y, keski.Z), Vector3.new(1.2, 4, 1.2), op)) do
					if osa._om.Transparency < 0.95 then
						virheet += 1
						print(("VIRHE piste %s on osan %s sisällä"):format(n, osa._om.Name))
						break
					end
				end
			end
		end
	end
	for i, teema in ipairs(teemat) do
		local L = T.rakentaja("Lavaste")
		local nimi = teema:sub(1, 1):upper() .. teema:sub(2)
		local ok, err = pcall(function() return L:valmisHuone(teema, nimi, Vector3.new(i * 150, 0, 0), { sisusta = true }) end)
		tosi("valmisHuone " .. teema .. ": " .. tostring(err), ok)
		for _, pn in ipairs(T.OLETUSPAIKAT[teema] or {}) do
			tosi("oletuspiste " .. nimi .. "_" .. pn .. " on olemassa", W.Pisteet:FindFirstChild(nimi .. "_" .. pn) ~= nil)
		end
		pisteetVapaina(nimi)
		local sis = L.malli:FindFirstChild(nimi .. "_Sisustus")
		if T.TEEMAT[teema].sisustus == false then
			tosi("sisustus " .. teema .. " ohitetaan", sis == nil)
		else
			tosi("sisustus " .. teema .. " teki osia", sis ~= nil and #sis:GetDescendants() > 5)
		end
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
	-- ikkunanäkymät pysyvät lasin sisällä, sotku ei mene minkään sisään
	local Lv = T.rakentaja("Lavaste")
	for i, nk in ipairs({ "kaupunki", "kaupunki_yo", "puut" }) do
		local okv, errv = pcall(function() return Lv:valmisHuone("olohuone", "Nakyma" .. nk, Vector3.new(-200, 0, i * 150), { ikkunanakyma = nk, sisusta = { sotku = 0.8, siemen = i } }) end)
		tosi("ikkunanäkymä " .. nk .. ": " .. tostring(errv), okv)
		local osia, ulkona = 0, 0
		for _, ik in ipairs(kaikkiOsat(Lv.malli:FindFirstChild("Nakyma" .. nk .. "_Kalusteet"))) do
			if ik._om.Name:match("^Nakyma%d+$") then
				osia += 1
				local lasi = ik.Parent.Lasi
				local l = lasi._om.CFrame:PointToObjectSpace(ik._om.CFrame.p)
				local s2 = ik._om.Size
				-- levyt (sylinterit) ovat kiertyneet: tasossa koko = Y ja Z
				local w, h = s2.X, s2.Y
				if s2.X < 0.05 then w, h = s2.Z, s2.Y end
				if math.abs(l.X) + w / 2 > lasi._om.Size.X / 2 + 0.001 or math.abs(l.Y) + h / 2 > lasi._om.Size.Y / 2 + 0.001 or l.Z > 0 then ulkona += 1 end
			end
		end
		tosi(("ikkunanäkymä %s: osia %d, lasin ulkopuolella %d"):format(nk, osia, ulkona), osia > 6 and ulkona == 0)
		local sis = Lv.malli:FindFirstChild("Nakyma" .. nk .. "_Sisustus")
		local roskat, muut = {}, kaikkiOsat(Lv.malli:FindFirstChild("Nakyma" .. nk .. "_Kalusteet"))
		for _, p in ipairs(sis and kaikkiOsat(sis) or {}) do
			if p._om.Name:match("^Roska%d+$") then table.insert(roskat, p) end
		end
		local tormays = 0
		for a, x in ipairs(roskat) do
			for b2, y in ipairs(roskat) do
				if b2 > a and paallekkain(laatikko(x._om.CFrame, x._om.Size, 0.01), laatikko(y._om.CFrame, y._om.Size, 0.01)) then tormays += 1 end
			end
			for _, y in ipairs(muut) do
				if paallekkain(laatikko(x._om.CFrame, x._om.Size, 0.01), laatikko(y._om.CFrame, y._om.Size, 0.01)) then tormays += 1 end
			end
		end
		tosi(("sotku %s: %d roskaa, %d törmäystä"):format(nk, #roskat, tormays), #roskat >= 5 and tormays == 0)
	end
	for i, alue in ipairs({ "puisto", "koulunpiha", "katu", "metsa" }) do
		local L = T.rakentaja("Lavaste")
		local ok, err = pcall(function() return L:valmisAlue(alue, alue, Vector3.new(0, 0, i * 300), {}) end)
		tosi("valmisAlue " .. alue .. ": " .. tostring(err), ok)
		if alue == "metsa" then
			pisteetVapaina(alue)
			tosi("metsä: nuotiossa on liekki", W.Lavaste.metsa_Alue.Nuotio.Liekki:FindFirstChildOfClass("Fire") ~= nil)
			local puita = 0
			for _, c in ipairs(W.Lavaste.metsa_Alue:GetChildren()) do if c._om.Name:match("^Puu%d+$") then puita += 1 end end
			tosi("metsä: yli 25 puuta (" .. puita .. ")", puita > 25)
		end
	end
	tosi("pilvet lisättiin", maasto:FindFirstChildOfClass("Clouds") ~= nil)
	-- yleiskuva tilasta: kamera huoneen sisällä katon alla, huoneen keskikohta kuvassa; alue ylhäältä
	local KK = C.Kamera
	local lattia = W.Lavaste.Luokka.Lattia
	local sisapaikat = {}
	for nurkka in pairs(KK.NURKAT) do
		local okk, cf = pcall(KK.tilaKuva, { tila = "Luokka", nurkka = nurkka })
		tosi("yleiskuva luokka " .. nurkka .. ": " .. tostring(cf), okk)
		if okk then
			local l = lattia.CFrame:PointToObjectSpace(cf.Position)
			tosi("yleiskuva " .. nurkka .. ": kamera huoneen sisällä", math.abs(l.X) < 16 and math.abs(l.Z) < 18 and l.Y > 1 and l.Y < 12.5)
			local keski = lattia.Position + Vector3.new(0, 1, 0)
			tosi("yleiskuva " .. nurkka .. ": huoneen keskikohta kuvassa", kuvassa(cf, keski))
			tosi("yleiskuva " .. nurkka .. ": katse huoneen keskelle", (keski - cf.Position).Unit:Dot(cf.LookVector) > 0.85)
			table.insert(sisapaikat, cf.Position)
		end
	end
	tosi("yleiskuva: neljä eri nurkkaa", #sisapaikat == 4 and (sisapaikat[1] - sisapaikat[2]).Magnitude > 5 and (sisapaikat[3] - sisapaikat[4]).Magnitude > 5)
	local oka, cfa = pcall(KK.tilaKuva, { tila = "puisto" })
	tosi("yleiskuva alue: " .. tostring(cfa), oka)
	if oka then
		local bb = W.Lavaste.puisto_Alue:GetBoundingBox()
		tosi("yleiskuva alue: kamera ylhäällä", cfa.Position.Y > 15)
		tosi("yleiskuva alue: keskikohta kuvassa", kuvassa(cfa, Vector3.new(bb.Position.X, 1, bb.Position.Z)))
	end
	local _, vt = E.tarkista({ tapahtumat = { { t = 0, kamera = { tila = "Luokka", nurkka = "taka_vasen" } }, { t = 1, kamera = { tila = "Eiole" } },
		{ t = 2, kamera = { tila = "Luokka", nurkka = "keski" } } } }, true)
	odota("yleiskuvan tarkistus: puuttuva tila ja tuntematon nurkka", #vt, 2)
	local kalusteita = 0
	for tyyppi in pairs(T.KALUSTEET) do
		kalusteita += 1
		local L = T.rakentaja("Kalustetesti")
		local ok, err = pcall(function() return L:kaluste(tyyppi, tyyppi, Vector3.new(0, 0, 0), {}) end)
		tosi("kaluste " .. tyyppi .. ": " .. tostring(err), ok)
	end
	tosi("kalusteita yli 60 (" .. kalusteita .. ")", kalusteita > 60)
	-- kaikki pohjat kääntyvät ja käyttävät vain tunnettuja avaimia ja nimiä
	for _, pohja in ipairs({ "pov_koulu", "odotus_todellisuus", "dialogi", "sad_story", "reaktio", "haaste", "tyypit", "sarja", "kysymys", "anomalia", "rikas_koyha" }) do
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

---------------------------------------------------------------- valvontakamera: kellonajan tulkinta, muoto ja tarkistus
do
	local R = C.Ruutu
	local s1, ap1 = R.valvontaAika("04:02 AM")
	odota("valvonta 04:02 AM", s1, 4 * 3600 + 2 * 60)
	tosi("valvonta 04:02 AM on 12 h -muoto", ap1 == true)
	odota("valvonta 12:30 AM = 00:30", (R.valvontaAika("12:30 AM")), 30 * 60)
	odota("valvonta 12:05 pm = 12:05", (R.valvontaAika("12:05 pm")), 12 * 3600 + 5 * 60)
	odota("valvonta 1:05:09 PM", (R.valvontaAika("1:05:09 PM")), 13 * 3600 + 5 * 60 + 9)
	local s24, ap24 = R.valvontaAika("23:59:58")
	odota("valvonta 24 h", s24, 23 * 3600 + 59 * 60 + 58)
	tosi("valvonta 24 h ei ole 12 h -muoto", ap24 == false)
	for _, huono in ipairs({ "eilen", "25:00", "13:00 PM", "04:61 AM", "4:02 XM", "" }) do
		odota("valvonta kelvoton '" .. huono .. "'", R.valvontaAika(huono), nil)
	end
	odota("valvonta true", (R.valvontaAika(true)), 0)
	odota("muoto AM", R.muotoileAika(4 * 3600 + 2 * 60 + 17.9, true), "04:02:17 AM")
	odota("muoto keskiyö", R.muotoileAika(0, true), "12:00:00 AM")
	odota("muoto keskipäivä", R.muotoileAika(12 * 3600, true), "12:00:00 PM")
	odota("muoto vuorokausi kiertää", R.muotoileAika(86399 + 2, false), "00:00:01")
	local nv, vv = E.tarkista({ asetukset = { aloitaMustasta = false }, tapahtumat = {
		{ t = 0, valvonta = "04:02 AM", nimi = "CAM 2" },
		{ t = 1, valvonta = "13:00" },
		{ t = 2, valvonta = false },
		{ t = 3, valvonta = "huomenna" },
	} }, true)
	odota("valvonta: 1 virhe (kelvoton aika)", nv, 1)
	tosi("valvonnan virheilmoitus", table.concat(vv, "\n"):find("huomenna", 1, true) ~= nil)
	tosi("pizzapala on esine ja käyttää kiila-muotoa", C.K.ESINEET.pizzapala and C.K.ESINEET.pizzapala[1][6] == "kiila")
end

print(("Testit: virheitä %d"):format(virheet))
if virheet > 0 then error("testit epäonnistuivat", 0) end
