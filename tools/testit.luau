-- Elokuvan logiikkatestit ilman Robloxia: aja `bash tools/testit.sh` (aja tarkista_syntaksi.sh ensin, se lataa luaun).
-- Skripti liittää ytimen ja moduulit merkkien paikalle. Robloxin globaalit korvataan tyngillä, joten testit kattavat vain
-- puhtaan logiikan: aikajanan ajoitus (t = "+0.4", jalkeen), TTS-äänten valinta ja teksti, kestoarviot ja avainten tarkistus.
local Tynka
local function tynka() return Tynka end
Tynka = setmetatable({}, {
	__index = function() return Tynka end, __call = tynka, __unm = tynka, __add = tynka, __sub = tynka, __mul = tynka,
	__div = tynka, __mod = tynka, __pow = tynka, __concat = function() return "Tynka" end, __len = function() return 0 end,
	__lt = function() return false end, __le = function() return false end, __tostring = function() return "Tynka" end,
})
Vector3, Vector2, CFrame, Color3, UDim, UDim2, Enum, NumberRange = Tynka, Tynka, Tynka, Tynka, Tynka, Tynka, Tynka, Tynka
NumberSequence, NumberSequenceKeypoint, ColorSequence, ColorSequenceKeypoint = Tynka, Tynka, Tynka, Tynka
TweenInfo, RaycastParams, OverlapParams, Random, BrickColor = Tynka, Tynka, Tynka, Tynka, Tynka
Instance = { new = function() return Tynka end }
task = { spawn = function() end, delay = function() end, defer = function(f, ...) f(...) end, wait = function() return 0 end }
local varoitukset = {}
warn = function(s) table.insert(varoitukset, tostring(s)) end

-- Hahmot-kansio: Max, Leo, Mom
local function hahmo(n) return { Name = n, FindFirstChild = function() return nil end, IsA = function() return true end } end
local HAHMOT = { Max = hahmo("Max"), Leo = hahmo("Leo"), Mom = hahmo("Mom") }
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

print(("Testit: virheitä %d"):format(virheet))
if virheet > 0 then error("testit epäonnistuivat", 0) end
