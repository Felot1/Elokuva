-- Testituplat kattavat vain aikajanan käyttämät palvelut; geometria testataan Studiossa.
local function v3(x, y, z) return { X = x or 0, Y = y or 0, Z = z or 0 } end
local Vector3 = { new = v3, zero = v3() }
local Color3 = { new = v3, fromRGB = v3 }
local NumberRange = { new = v3 }
local Enum = { CoreGuiType = { All = 0 }, EasingDirection = { Out = 0, InOut = 1 }, EasingStyle = { Quad = 0 } }
local attrs, signals, calls, pending = {}, {}, {}, {}
local function signal(name)
	return { Connect = function(_, fn) signals[name] = fn return {} end }
end
local services = {
	Players = { LocalPlayer = { FindFirstChildOfClass = function() return nil end } },
	RunService = { RenderStepped = signal("render"), PreAnimation = signal("animaatio"),
		PreSimulation = signal("esisim"), PostSimulation = signal("jalkisim") },
	TweenService = { GetValue = function(_, x) return x end },
	StarterGui = { SetCoreGuiEnabled = function() end, SetCore = function() end },
	UserInputService = {},
}
local game = { GetService = function(_, name) return services[name] or {} end }
local workspace = {
	CurrentCamera = {},
	FindFirstChild = function() return nil end,
	SetAttribute = function(_, k, v) attrs[k] = v end,
	GetAttribute = function(_, k) return attrs[k] end,
}
local task = {
	spawn = function(fn, ...)
		local thread = type(fn) == "thread" and fn or coroutine.create(fn)
		local ok, err = coroutine.resume(thread, ...)
		assert(ok, err)
	end,
	wait = function() coroutine.yield() end,
}
local warnings = {}
local function warn(s) table.insert(warnings, s) end
-- Node-testiajuri korvaa kamerapidikkeen; varaa paikka ennen
-- Kirjaston kameramallit-kommentteja, mutta älä käynnistä Blender/Studio-kameraa.
local ajamatonKamera = function()
-- KAMERA
end
local kirjasto = (function()
-- KIRJASTO
end)()
local ajoitus = (function()
-- AJOITUS
end)()
local modules = { Kirjasto = kirjasto, Ajoitus = ajoitus }
modules.Aanilista=(function()
-- AANILISTA
end)()
modules.Kuvatarkastus = (function()
-- KUVATARKASTUS
end)()
-- Tässä testataan ajastus aidolla ytimellä; projektiomatematiikka katetaan turvarajojen testeissä.
modules.Kuvatarkastus.tarkista = function() return {}, { "Kettu" }, false end
for _, name in ipairs({ "Ruutu", "Kamera", "Keho", "Ilmaisu", "Efektit", "Aani", "Lavaste", "Kansikuva" }) do modules[name] = {} end
modules.Kamera.init = function(C)
	C.rekisteroi("kamera", function(ev)
		local function cut()
			table.insert(calls, "kamera:" .. ev.kamera)
			C.kameraVaihtui(ev)
		end
		if ev.siirtyma then table.insert(pending, cut) else cut() end
	end)
	C.parametrit({ "siirtyma", "kesto", "voimakkuus", "savel" })
	for _, key in ipairs({ "zoomi", "heilunta", "efekti", "haivytys", "emoji", "pysayta" }) do
		C.rekisteroi(key, function(ev) table.insert(calls, key) end)
	end
end
modules.Keho.init = function(C)
	C.hahmot = function() return { { Name = "Kettu" } } end
	C.hahmo = function() return { Name = "Kettu" } end
	for _, key in ipairs({ "siirra", "poosi", "ele" }) do
		C.rekisteroiHahmo(key, function(evM, ev) table.insert(calls, key .. ":" .. tostring(ev[key])) end)
	end
	for _, key in ipairs({ "ilme", "katse", "reaktio", "aani" }) do
		C.rekisteroiHahmo(key, function(evM, ev) table.insert(calls, key .. ":" .. tostring(ev[key])) end, { lisa = true })
	end
end
local script = { FindFirstChild = function(_, name) return modules[name] end }
local function require(module) return module end
local E = (function()
-- YDIN
end)()
local C = E.C
local count = 0
local function eq(a, b, label)
	local sama = type(a) == "number" and type(b) == "number" and math.abs(a-b) < 1e-8 or a == b
	assert(sama, label .. ": " .. tostring(a) .. " ~= " .. tostring(b)) count += 1
end
local function rows(input) return C.laajenna(input) end
local function occurrences(value)
	local n = 0
	for _, s in ipairs(calls) do if s == value then n += 1 end end
	return n
end

local original = { t = 3.5, hahmo = "Kettu", kombo = "vineboom", ilme = "shokki", katse = false, reaktio = "!", aani = "ding" }
local expanded = rows({ original })
local own = expanded[#expanded].ev
eq(own.ilme, "shokki", "kombo säilyttää ilmeen")
eq(own.katse, false, "kombo säilyttää false-katseen")
eq(own.reaktio, "!", "kombo säilyttää reaktion")
eq(own.aani, "ding", "kombo säilyttää äänen")
eq(own.kombo, nil, "lisärivi ei laajennu uudelleen")
eq(original.kombo, "vineboom", "alkuperäinen kohtaus säilyy")
for _, x in ipairs(expanded) do if x.ev.hahmo then C.suoritaRivi(x.ev) end end
eq(occurrences("ilme:shokki"), 1, "ilme suoritetaan kerran")
eq(occurrences("aani:ding"), 1, "ääni suoritetaan kerran")
table.clear(calls)

local duplicate = rows({ { t = 1, kombo = "kameraan", hahmo = "Kettu", ilme = "shokki" } })
local n = 0
for _, x in ipairs(duplicate) do if x.ev.ilme == "shokki" then n += 1 end end
eq(n, 1, "kombon parametrina välittyvää ilmettä ei monisteta")
local explicit = rows({ { t = 1, kombo = "vineboom", hahmo = "Kettu", poosi = "voitto", ilme = "hymy" } })
eq(explicit[#explicit].ev.poosi, "voitto", "kombon oma päätoiminto säilyy")
local bad = rows({ { t = 1, kombo = "ei_ole" } })
eq(#bad, 1, "tuntematon kombo säilyy tarkistettavana")
local badN = E.tarkista({ asetukset = { aloitaMustasta = false }, tapahtumat = { { t = 1, kombo = "ei_ole" } } }, true)
assert(badN > 0, "tuntematon kombo huomataan")
local missingActor = E.tarkista({ asetukset = { aloitaMustasta = false },
	tapahtumat = { { t = 1, kombo = "vineboom", ilme = "shokki" } } }, true)
assert(missingActor > 0, "kombon lisä ilman hahmoa huomataan")
count += 1

local input = { { t = 1, hahmo = "Kettu", siirra = "P1", leikkauksessa = true }, { t = 1.2, kamera = "K1" } }
local timed = C.ajoitaSiirrot(rows(input))
eq(timed[1].ev.kamera, "K1", "kamera ennen siirtoa")
eq(timed[2].ev.t, 1.2, "siirto leikkauksen ajalle")
eq(timed[2].odotaKamera, timed[1].ev, "siirto odottaa oikeaa kamerariviä")
eq(input[1].t, 1, "alkuperäinen siirtoaika säilyy")
local noCut = C.ajoitaSiirrot(rows({ input[1] }))
eq(noCut[1].ohita, true, "siirto ilman leikkausta ohitetaan")
local sameTime = C.ajoitaSiirrot(rows({ { t = 0, hahmo = "Kettu", siirra = "P1" }, { t = 0, kamera = "K1" } }))
eq(sameTime[1].ev.kamera, "K1", "saman t:n kamera ensin")

local function run(events)
	table.clear(calls)
	table.clear(pending)
	E.aja({ asetukset = { aloitaMustasta = false }, tapahtumat = events })
end
run({ { t = 0, hahmo = "Kettu", siirra = "P1", leikkauksessa = true }, { t = 0.1, kamera = "K1", siirtyma = "musta" } })
signals.render(0.11)
eq(#calls, 0, "teleportti odottaa siirtymän todellista leikkausta")
pending[1]()
eq(calls[1], "kamera:K1", "todellinen kamera ensin")
eq(calls[2], "siirra:P1", "siirto samalla leikkauksella")
run(input)
signals.render(1.3)
eq(calls[1], "kamera:K1", "välitön leikkaus ensin")
eq(calls[2], "siirra:P1", "välitön leikkaus vapauttaa siirron")
run({ { t = 0, hahmo = "Kettu", siirra = "Vanha", leikkauksessa = true }, { t = 0, kamera = "K1", siirtyma = "musta" } })
signals.render(0.1)
local stale = pending[1]
run({})
stale()
eq(occurrences("siirra:Vanha"), 0, "uudelleenkäynnistys peruu odottavan siirron")

local relative = rows({ { t = 2, kamera = "K1" }, { t = "+0.1", hahmo = "Kettu", kombo = "vineboom", ilme = "shokki" } })
eq(relative[#relative].ev.t, 2.1, "suhteellinen aika säilyy kombolla")

local function check(events)
	return E.tarkista({ asetukset = { aloitaMustasta = false }, tapahtumat = events }, true)
end
local move = { t = 1, hahmo = "Kettu", siirra = "P1" }
local cut = { t = 1.2, kamera = "K1" }
local errors, messages, warns = check({ move, cut })
eq(errors, 0, "siirron heuristiikka ei ole virhe")
eq(warns, 1, "näkyvän ajan siirrosta varoitus")
eq(messages[1]:sub(1, 8), "VAROITUS", "varoituksen luokka")
for _, fade in ipairs({ "mustaan", "valkoiseen", "valahdys" }) do
	local _, _, n = check({ { t = 0.9, haivytys = fade, kesto = 0.3 }, move, cut })
	eq(n, 0, "häivytys poistaa siirtovaroituksen: " .. fade)
end
for _, transition in ipairs({ "musta", "valahdys" }) do
	local _, _, n = check({ { t = 0.9, kamera = "K0", siirtyma = transition }, move, cut })
	eq(n, 0, "käynnissä oleva siirtymä: " .. transition)
end
local _, _, future = check({ move, { t = 1.2, kamera = "K1", siirtyma = "musta" } })
eq(future, 1, "tuleva siirtymä ei peitä nykyhetken siirtoa")
local _, _, opened = check({ { t = 0, haivytys = "mustaan", kesto = 0.1 },
	{ t = 0.2, haivytys = "auki", kesto = 0.1 }, move, cut })
eq(opened, 1, "avattu kuva ei jää peitetyksi tarkistuksessa")
run({ { t = 0, kamera = "Virhe", kirjoitusvirhe = true }, { kamera = "AikaPuuttuu" }, { t = 0, kamera = "Hyva" } })
signals.render(0.1)
eq(occurrences("kamera:Virhe"), 0, "tuntematon avain ohittaa rivin")
eq(occurrences("kamera:AikaPuuttuu"), 0, "puuttuva t ohittaa rivin")
eq(occurrences("kamera:Hyva"), 1, "kelvollinen rivi suoritetaan")
run({ move, cut })
signals.render(1.3)
eq(occurrences("siirra:P1"), 1, "varoitus ei ohita siirtoriviä")

local oldFind = workspace.FindFirstChild
local seatA, seatB = {}, {}
local chairs = {
	Tuoli_A = { FindFirstChild = function(_, n) return n == "Istuin" and seatA or nil end },
	Tuoli_B = { FindFirstChild = function(_, n) return n == "Istuin" and seatB or nil end },
}
workspace.FindFirstChild = function(_, n) return chairs[n] end
eq(C.etsiOsa("Tuoli_A/Istuin"), seatA, "polku erottaa samannimiset istuimet A")
eq(C.etsiOsa("workspace/Tuoli_B/Istuin"), seatB, "workspace-polku erottaa istuimen B")
eq(C.etsiOsa("Tuoli_B/Puuttuu"), nil, "puuttuva polku ei osu toisen mallin osaan")
workspace.FindFirstChild = oldFind

local marks = { Locked = 14.53, End = { alku = 20, loppu = 22, teksti = "I ran" } }
eq(C.Ajoitus.merkki("@Locked", marks), 14.53, "nimetty merkki")
eq(C.Ajoitus.merkki("@Locked+0.1", marks), 14.63, "merkin positiivinen siirto")
eq(C.Ajoitus.merkki("@End-0.5", marks), 19.5, "merkin negatiivinen siirto")
eq(C.Ajoitus.merkki("@Puuttuu", marks), nil, "puuttuva merkki ei muutu nollaksi")
local events = { { osio = "Takauma", t = 4, tapahtumat = {
	{ t = 0, kamera = "K1" }, { t = "+0.5", hahmo = "Kettu", ilme = "hymy" },
	{ osio = "Sisa", t = 2, tapahtumat = { { t = 0.2, kamera = "K2" } } },
} }, { t = "+1", kamera = "K3" }, { t = "@Locked+0.1", kamera = "K4" } }
local flat = C.ratkaiseAjat(events, marks)
eq(flat[1].t, 4, "osio alkaa ankkuristaan")
eq(flat[2].t, 4.5, "osion suhteellinen aika")
eq(flat[3].t, 6.2, "sisäkkäinen osio")
eq(flat[4].t, 7.2, "osion jälkeen suhteellinen aika jatkuu viimeisestä lapsesta")
eq(flat[5].t, 14.63, "merkki käyttää äänen absoluuttista aikaa")
eq(events[1].tapahtumat[1].t, 0, "osion alkuperäistä taulukkoa ei muuteta")
events[1].t = 5
eq(C.ratkaiseAjat(events, marks)[3].t, 7.2, "koko osio siirtyy yhdellä luvulla")
local inside = C.ratkaiseAjat({{osio="X",t=4,tapahtumat={{t="@End",kamera="K1"}}}}, marks)
eq(inside[1].t, 20, "merkit ovat absoluuttisia myös osiossa")
local invalidMarks = E.tarkista({asetukset={aloitaMustasta=false,merkit={}},tapahtumat={{t="@Puuttuu",kamera="K1"}}},true)
assert(invalidMarks>0,"tuntematon merkki on virhe") count+=1
local imported, order = C.Ajoitus.tuoMerkit("0\t1.2\tLocked\r\n1.4\t2\tI ran\n2\t2\tLocked\n")
eq(imported.Locked.alku, 0, "Audacityn nolla-aika säilyy")
eq(imported.I_ran.loppu, 2, "Audacityn loppuaika säilyy")
eq(imported.I_ran.teksti, "I ran", "Audacityn repliikki säilyy")
eq(order[3], "Locked_2", "samannimiset merkit erotetaan")
eq(pcall(C.Ajoitus.tuoMerkit, "2\t1\tVirhe"), false, "käänteinen aikaväli hylätään")
local source = C.Ajoitus.runko(imported, nil, kirjasto.AJOITUSSANAT)
local generated = assert(loadstring(source))()
eq(generated.tapahtumat[1].kamera.rajaus, "puoli", "uusi koukku ei rajaa tunnetta liian tiukasti")
eq(generated.tapahtumat[2].kamera.rajaus, "laaja", "toiminta saa laajan kuvan")
eq(generated.tapahtumat[2].t, "@I_ran", "runko seuraa merkkiä")
eq(generated.tapahtumat[1].kamera.kohde, "Kettu", "runko käyttää Kettua")
eq(generated.tapahtumat[1].kameramalli, "koukku", "ensimmäinen otos saa koukun")
eq(generated.tapahtumat[2].kameramalli, "vauhti", "toimintasana saa vauhtimallin")
eq(generated.tapahtumat[1].kamera.seuraa, nil, "kameramalli ei pakota suhteutetun kameran jatkuvaa seurantaa")
eq(generated.tapahtumat[2].kamera.seuraa, nil, "mallin liike saa liikuttaa kameraa")
local kolme = {
	{alku=0,loppu=1,teksti="I was scared"},
	{alku=2,loppu=3,teksti="But then"},
	{alku=4,loppu=5,teksti="I ran"},
}
local kolmeUusi = assert(loadstring(C.Ajoitus.runko(kolme, {}, kirjasto.AJOITUSSANAT)))()
eq(#kolmeUusi.tapahtumat,3,"I was scared / But then / I ran tuottaa vain kolme kamerariviä")
for i,malli in ipairs({"koukku","paljastus","vauhti"}) do
	eq(kolmeUusi.tapahtumat[i].kameramalli,malli,"kolmen repliikin kameramalli #"..i)
end
eq(kolmeUusi.tapahtumat[1].kamera.rajaus,"puoli","ensimmäinen tunnesana avarretaan koukussa")
local kolmeVanha = assert(loadstring(C.Ajoitus.runko(kolme,{kameraliike=false}, kirjasto.AJOITUSSANAT)))()
eq(#kolmeVanha.tapahtumat,3,"kameraliike=false ei lisää edes piiloriviä")
for i,rajaus in ipairs({"lahi","puoli","laaja"}) do
	eq(kolmeVanha.tapahtumat[i].kamera.rajaus,rajaus,"kolmen repliikin vanha rajaus #"..i)
	eq(kolmeVanha.tapahtumat[i].kameramalli,nil,"kameraliike=false ei anna mallia #"..i)
	eq(kolmeVanha.tapahtumat[i].kamera.seuraa,true,"kameraliike=false säilyttää seuraa=true #"..i)
end
local kameraSanat = { tunne={"afraid"}, toiminta={"ran"}, kaanne={"but","suddenly","actually","until","mutta","yhtakkia","kunnes"} }
local kamerakohtaus = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,teksti="I ran"},
	{alku=2,loppu=3,teksti="but I ran afraid"},
	{alku=4,loppu=5,teksti="I was afraid"},
	{alku=6,loppu=7,teksti="I ran home"},
	{alku=8,loppu=9,teksti="Just waiting"},
	{alku=10,loppu=11,teksti="Still waiting"},
}, {hahmo="Kissa"}, kameraSanat)))()
local kamerat = kamerakohtaus.tapahtumat
eq(#kamerat,6,"kameramallit eivät lisää kamera- tai apurivejä")
for i,malli in ipairs({"koukku","paljastus","tajuaa","vauhti","kaari","rauhallinen"}) do
	eq(kamerat[i].kameramalli,malli,"kamerarytmin oikea kameramalli #"..i)
	eq(kamerat[i].kamera.seuraa,nil,"liikemalli ei pakota seuraa #"..i)
	eq(kamerat[i].kamera.kohde,"Kissa","oma hahmo jokaiselle mallille")
end
eq(kamerat[1].kamera.rajaus,"laaja","koukun valmiiksi laaja toimintakuva säilyy")
local avatut = C.laajenna(kamerat, kamerakohtaus.asetukset.merkit)
eq(#avatut,6,"kameramalli avautuu ennen ajoa muuttamatta rivimäärää")
eq(avatut[1].ev.pushIn,0.25,"koukku avautuu oikeaksi pushIn-liikkeeksi")
eq(avatut[2].ev.pullOut,0.4,"paljastus avautuu oikeaksi pullOut-liikkeeksi")
eq(avatut[3].ev.pushIn,0.2,"tajuaa avautuu oikeaksi pushIn-liikkeeksi")
eq(avatut[4].ev.liike,"sivuliuku","vauhti avautuu sivuliikkeeksi")
eq(avatut[5].ev.kaariajo,25,"kaari avautuu kameraliikkeeksi")
eq(avatut[6].ev.drift,0.3,"rauhallinen avautuu hallittuna driftinä")
for _, a in ipairs(avatut) do
	eq(a.ev.kamera.seuraa,nil,"myös avattu kameramalli sallii liikkeen")
end
local samanRaja = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,teksti="afraid"}, {alku=2,loppu=3,teksti="afraid"},
	{alku=4,loppu=5,teksti="afraid"}, {alku=6,loppu=7,teksti="afraid"},
}, {}, kameraSanat)))().tapahtumat
eq(samanRaja[1].kamera.rajaus,"puoli","ensimmäinen liian tiukka lähikoukku avarretaan puolikuvaksi")
eq(samanRaja[2].kamera.rajaus,"lahi","toinen otos voi olla lähikuva")
eq(samanRaja[3].kamera.rajaus,"lahi","kaksi samaa lähikuvaa sallitaan")
eq(samanRaja[4].kamera.rajaus,"puoli","kolmas sama lähikuva muuttuu puolikuvaksi")
local laajat = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,teksti="a word"}, {alku=2,loppu=3,teksti="ran"},
	{alku=4,loppu=5,teksti="ran"}, {alku=6,loppu=7,teksti="ran"}
}, {}, kameraSanat)))().tapahtumat
eq(laajat[2].kamera.rajaus,"laaja","toiminta säilyttää laajan rajauksen")
eq(laajat[3].kamera.rajaus,"laaja","toiminnan toinen laaja on sallittu")
eq(laajat[4].kamera.rajaus,"puoli","kolmas laaja muuttuu puoleksi")
local kaanteet = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,teksti="wait"}, {alku=2,loppu=3,teksti="suddenly"},
	{alku=4,loppu=5,teksti="actually"}, {alku=6,loppu=7,teksti="until"},
	{alku=8,loppu=9,teksti="mutta"}, {alku=10,loppu=11,teksti="yhtäkkiä"},
	{alku=12,loppu=13,teksti="kunnes"}
}, {}, {tunne={}, toiminta={}})))().tapahtumat
for i=2,#kaanteet do eq(kaanteet[i].kameramalli,"paljastus","käänne (myös ääkköset) #"..i) end
local vanhaRunko = C.Ajoitus.runko(imported, {kameraliike=false}, kirjasto.AJOITUSSANAT)
local vanhaKohtaus = assert(loadstring(vanhaRunko))()
eq(vanhaKohtaus.tapahtumat[1].kameramalli,nil,"kameraliike=false ei lisää mallia")
eq(vanhaKohtaus.tapahtumat[1].kamera.seuraa,true,"kameraliike=false säilyttää vanhan seurannan")
eq(vanhaKohtaus.tapahtumat[2].kamera.rajaus,"laaja","kameraliike=false säilyttää rajauksen")
local vanhaYksi = C.Ajoitus.runko({{alku=0,loppu=1,teksti="run"}}, {kameraliike=false}, {toiminta={"run"}})
local vanhaOdotettu = table.concat({
	"-- Äänen kohtausrunko: muuta merkkien aikoja, kamerarivit seuraavat mukana.",
	"return {",
	"\tasetukset = { aloitaMustasta = false, pystyruutu = true, merkit = {",
	'\t\t["Rivi_1"] = { alku = 0.000000, loppu = 1.000000, teksti = "run" },',
	"\t} },\n\ttapahtumat = {",
	"\t\t-- run",
	'\t\t{ t = "@Rivi_1", kamera = { kohde = "Kettu", rajaus = "laaja", seuraa = true } },',
	"\t},\n}\n",
}, "\n")
eq(vanhaYksi,vanhaOdotettu,"kameraliike=false on vanhan koodin täsmällinen lähdetuloste")
eq(C.Ajoitus.runko({{alku=0,loppu=1,teksti="run"}}, {kameraliike=false},
	{toiminta={"run"},ilmeet={run="shokki"}}), vanhaOdotettu,
	"vanha lähdetuloste ei muutu vaikka Kirjastossa on uudet ilmesanat")
local puhutut, puheJarjestys = C.Ajoitus.tuoMerkit(
	"0\t1.5\tKettu|I was SCARED of the DOOR\n2\t3\tNarrator|The door opened\n4\t5\tNo speaker\n")
eq(puhutut.Kettu_I_was_SCARED_of_the_DOOR.puhuja,"Kettu","Audacityn puhujanimi tallettuu")
eq(puhutut.Kettu_I_was_SCARED_of_the_DOOR.teksti,"I was SCARED of the DOOR",
	"puhujan nimi erotetaan repliikin tekstistä")
eq(puhutut.Narrator_The_door_opened.puhuja,"Narrator","kertojan merkki säilyy")
eq(puhutut.No_speaker.puhuja,nil,"vanhassa Audacity-labelissa ei ole puhujaa")
eq(puheJarjestys[1],"Kettu_I_was_SCARED_of_the_DOOR","puhuja kuuluu uniikkiin avaimen nimeen")
local vanhaEka = C.Ajoitus.runko({{alku=0,loppu=1,teksti="run"}}, {kameraliike=false},
	{toiminta={"run"},ilmeet={run="shokki"}})
eq(vanhaEka,vanhaYksi,"uusien ilmeiden oletus ei riko vanhaa tulostetta")
eq(C.Ajoitus.runko(kolme, {}, kameraSanat),
	C.Ajoitus.runko(kolme, {}, {tunne=kameraSanat.tunne,toiminta=kameraSanat.toiminta,
	kaanne=kameraSanat.kaanne,ilmeet={scared="pelko"}}),
	"puhujattoman uuden kameramallin byte-identtinen tuloste ilman uusia valintoja")
local kasin = {ilmeet={scared="pelko"},toiminta={"opened"}}
local uusiTulkinta = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1.5,puhuja="NAINEN",teksti="I was scared at the door"},
	{alku=2,loppu=3,puhuja="NARRATOR",teksti="The door opened"},
	{alku=4,loppu=5,teksti="The doorway opened"},
	{alku=6,loppu=7,teksti="The DOOR opened"},
}, {hahmo="Kettu",hahmot={"Kettu","Kissa","Nainen"},kohteet={
	door={nimi="Ovi",tyyppi="BasePart"}, scared="Kissa",
}}, kasin)))()
local tulkinnat = uusiTulkinta.tapahtumat
eq(tulkinnat[1].kamera.kohde,"Nainen","puhuja voittaa aiheen kamera-kohteena")
eq(tulkinnat[1].kamera.rajaus,"puoli","puhuja kuvataan hahmona")
eq(tulkinnat[2].hahmo,"Nainen","ilme kohdistuu puhujaan")
eq(tulkinnat[2].ilme,"pelko","tunnesana aiheuttaa nimetyn ilmeen")
eq(tulkinnat[3].hahmo,"Nainen","puhujan suu kohdistuu samaan hahmoon")
eq(tulkinnat[3].suu,1.5,"puhujan suu liikkuu repliikin loppuun")
eq(tulkinnat[4].kamera.kohde,"Ovi","kertoja valitsee puheen aiheen")
eq(tulkinnat[4].kamera.rajaus,"insertti","BasePart-aihe saa inserttikuvan")
eq(tulkinnat[5].kamera.kohde,"Kettu","doorway ei osu kokonaisen door-sanan sääntöön")
eq(tulkinnat[6].kamera.kohde,"Ovi","isot ja pienet kirjaimet osuvat samaan aiheeseen")
eq(tulkinnat[6].kamera.rajaus,"insertti","aihetta vastaava lavaste tuottaa insertin")
eq(#tulkinnat,6,"vain hahmo-puhujalle lisätään suun rivi; kertojalle ei")
eq(uusiTulkinta.asetukset.merkit.Rivi_1.puhuja,"NAINEN","puhuja säilyy generoituun merkkiin")
local kettuKertoja = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,puhuja="KETTU",teksti="I ran"}}, {},
	{toiminta={"ran"}})))().tapahtumat
eq(#kettuKertoja,1,"oletuskertoja Kettu ei automaattisesti liikuttele suuta")
eq(kettuKertoja[1].kamera.kohde,"Kettu","kertoja-Ketun kamera kohdistuu edelleen Kettuun")
local kettuPuhuu = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,puhuja="KETTU",teksti="I ran"}}, {kertojaSuu=true},
	{toiminta={"ran"}})))().tapahtumat
eq(#kettuPuhuu,2,"kertojaSuu=true sallii myös KETTU-puhujan huulisynkan")
eq(kettuPuhuu[2].hahmo,"Kettu","KETTU-niminen kertojahahmo saa suun")
eq(kettuPuhuu[2].suu,1,"KETTU-nimisen kertojan puhekesto")
local kertojaSuu = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,puhuja="NARRATOR",teksti="Door"}}, {kertojaSuu=true,hahmo="Kettu"},
	{ilmeet={scared="shokki"}})))().tapahtumat
eq(#kertojaSuu,2,"kertojaSuu=true lisää huulisynkan ilman automaatti-ilmettä")
eq(kertojaSuu[2].hahmo,"Kettu","kertojaSuu ohjaa opt.hahmo-hahmoa")
eq(kertojaSuu[2].suu,1,"kertojan huulisynkan kesto tulee äänimerkistä")
local tunnistamaton = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,puhuja="OTHER",teksti="This door"}}, {hahmot={"Kettu"},
	kohteet={door="Ovi"},hahmo="Kettu",ilmeet=false}, kasin)))().tapahtumat
eq(tunnistamaton[1].kamera.kohde,"Ovi","vain tunnettu puhuja voittaa tekstin aiheen")
eq(#tunnistamaton,1,"tuntemattoman puhujan suu ja opt-out-ilme jätetään pois")
local aiheJarjestys = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,teksti="An APPLE and the door"},
	{alku=2,loppu=3,teksti="A secret DOOR suddenly appeared"},
}, {kohteet={door="Ovi",apple="Omena",["secret door"]="Salaovi"}}, {})))().tapahtumat
eq(aiheJarjestys[1].kamera.kohde,"Omena","ensimmäinen tekstissä esiintyvä aihe ratkaisee")
eq(aiheJarjestys[2].kamera.kohde,"Salaovi","pisin osuva monisanainen aihe voittaa samassa kohdassa")
local vanhaEtsi = workspace.FindFirstChild
workspace.FindFirstChild = function(_, nimi) if nimi == "Ovi" then
	return {IsA=function(_, luokka) return luokka=="BasePart" end} end end
local oikeaOsa = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,teksti="The DOOR"},
}, {kohteet={door="Ovi"}}, {})))().tapahtumat
eq(oikeaOsa[1].kamera.rajaus,"insertti","Studion oikea BasePart tunnistetaan myös tekstinimellä")
workspace.FindFirstChild = function(_, nimi)
	if nimi == "Hahmot" then return {GetChildren=function() return {{Name="Nainen"}} end} end
	return nil
end
local studionPuhujat = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=1,puhuja="NAINEN",teksti="The door"},
	{alku=2,loppu=3,puhuja="OTHER",teksti="The door"},
}, {kohteet={door="Ovi"}}, {})))().tapahtumat
eq(studionPuhujat[1].kamera.kohde,"Nainen","Studion Hahmot-kansio tunnistaa todellisen puhujan")
eq(studionPuhujat[2].hahmo,"Nainen","Studio-hahmolle muodostetaan suun liike")
eq(studionPuhujat[3].kamera.kohde,"Ovi","ei-hahmo-puhuja ei ohita aiheen kameraa")
eq(#studionPuhujat,3,"Studion tuntematon puhuja ei saa suun riviä")
workspace.FindFirstChild = vanhaEtsi
local tiivisRunko = assert(loadstring(C.Ajoitus.runko({
	{alku=0,loppu=2,teksti="ran"},
	{alku=2,loppu=2.1,teksti="afraid"},
}, {yhdistaLyhyet=true}, kameraSanat)))()
eq(#tiivisRunko.tapahtumat,1,"yhdistaLyhyet ei lisää yhtään kamerariviä")
local markerCombo = C.kaikkiRivit({asetukset={merkit=marks},tapahtumat={{t="@Locked",hahmo="Kettu",kombo="vineboom",ilme="shokki"}}})
eq(markerCombo[#markerCombo].ev.t,14.53,"kombo ja nimetty merkki toimivat yhdessä")

attrs.ElokuvaKuvasarja = true
run({ {t=0,kamera="K1"}, {t=0.1,kamera="K2"}, {t=0.1,hahmo="Kettu",ilme="shokki"}, {t=0.4,kamera="K3"} })
signals.render(0.01)
signals.render(0.5)
eq(occurrences("kamera:K1"),1,"kuvasarja näyttää ensimmäisen otoksen")
eq(occurrences("kamera:K2"),0,"lyhyt seuraava otos odottaa kuittausta")
eq(attrs.ElokuvaKuvaAika,0.31,"kuvasarja pysähtyy 0.3 s leikkauksen jälkeen")
eq(attrs.ElokuvaKuvaNumero,1,"kuvan numero")
signals.render(1)
eq(C.aika(),0.31,"odottava kuvasarja ei etene")
attrs.ElokuvaKuvasarjaSeuraava=true
signals.render(0)
signals.render(0.01)
eq(occurrences("kamera:K2"),1,"seuraava-attribuutti vapauttaa yhden otoksen")
eq(occurrences("ilme:shokki"),1,"otoksen hahmorivit suoritetaan")
signals.render(1)
eq(attrs.ElokuvaKuvaNumero,2,"toinen kuva raportoidaan")
eq(occurrences("kamera:K3"),0,"kolmas otos ei karkaa toisen ohi")
attrs.ElokuvaKuvasarja=false
signals.render(0)
signals.render(0.01)
eq(occurrences("kamera:K3"),1,"tilan poisto jatkaa ajoa")
run({})
eq(attrs.ElokuvaKuvaraportti,nil,"R tyhjentää raportin")
C.juuri=function() return nil end
C.etsiOsa=function() return nil end
local savedSettings=C.asetukset
local csv, cues=C.Aanilista.luo({asetukset={merkit={Ding=1.125}},tapahtumat={
	{t="@Ding",aani="ding",pituus=0.5},
	{t=1.126,aani="ding"},
	{t=2,hahmo="Kettu",kavele="Piste",kesto=3},
	{t=4,hahmo="Kettu",siirra="Piste2"},
	{t=4.5,hahmo="Kettu",juokse="Piste",kesto=1},
	{t=6,osa="Ovi",ravista=0.7},
	{t=7,osa="Lamppu",sammuta=true},
	{t=8,osa="Lamppu",sytyta=true},
	{t=9,osa="Lamppu",pudota=true},
	{t=10,kamera="K1",siirtyma="musta"},
	{t=11,zoomi=1.4,kesto=0.15},
	{osio="Vihje",t=12,tapahtumat={{t=0.1,aaniVihje='Kettu; sanoi "ei"',aaniHaku="coin drop"}}},
}}, {yhdista=false})
eq(C.asetukset,savedSettings,"CSV ei muuta asetuksia")
eq(csv:match("^([^\n]*)"),"aika_s;kesto_s;nimi;hakusana_en;huomio","CSV-otsake")
local function cue(n)
	for _,v in ipairs(cues) do if v.n==n then return v end end
	error("puuttuva CSV-vihje "..n)
end
eq(cue("aani: ding").t,1.125,"CSV ratkaisee nimetyn merkin")
eq(cue("aani: ding").d,0.5,"äänirivin pituus")
eq(cue("kävelyaskeleet").d,2,"keskeytys katkaisee kävelyn äänialueen")
eq(cue("juoksuaskeleet").d,1,"juoksuaskeleet mukana")
eq(cue("ovi / ravistus").d,0.7,"oven ravistuksen kesto")
eq(cue("valo pois").h,"light switch off, electrical click","valo pois -hakusana")
eq(cue("valo päälle").t,8,"valo päälle mukana")
eq(cue("putoaminen").t,9,"putoaminen mukana")
eq(cue("siirtymä: musta").t,9.98,"whoosh alkaa 20 ms ennen leikkausta")
eq(cue("siirtymä: musta").huomio:find("todellinen kuvanmuutosaika 10.000 s",1,true)~=nil,true,"whoosh-huomio säilyttää leikkausajan")
eq(cue("kamera-isku").t,11,"kamera-isku mukana")
eq(cue("äänivihje").t,12.1,"äänivihje osion suhteellisessa ajassa")
eq(cue("äänivihje").h,"coin drop","oma englanninkielinen haku")
eq(csv:find('"kuva; Kettu; sanoi ""ei"""',1,true)~=nil,true,"CSV suojaa puolipisteet ja lainaukset")
eq(csv:find("1.126;0.000",1,true)~=nil,true,"millisekunnin päässä oleva ääni ei katoa deduplikoinnissa")
local kameraCsv, kameraCue = C.Aanilista.luo({tapahtumat={
	{t=0.01,whipPan={alku="Kettu",loppu="Isa"}},
	{t=1,siirtyma="pyyhkaisy_oikea",kesto=0.4},
	{t=2,pyyhkaisy="vasen",kesto=0.3},
	{t=3,dollyZoom=1.5,kesto=1.1},
	{t=4,vertigo=1.7},
	{t=5,pullOut=0.35,kesto=1.0},
}}, {yhdista=false})
local function kameraCueNimi(nimi)
	for _,r in ipairs(kameraCue) do if r.n==nimi then return r end end
	error("puuttuva kameran äänivihje "..nimi)
end
eq(kameraCsv:match("^([^\n]*)"),"aika_s;kesto_s;nimi;hakusana_en;huomio","CSV-sarakkeet eivät muutu")
eq(#kameraCue,6,"uusista kameraliikkeistä oikea määrä vihjeitä")
eq(kameraCueNimi("whipPan").t,0,"whoosh ei ala ennen nollaa")
eq(kameraCueNimi("whipPan").d,0.25,"whipPanin oletuskesto")
eq(kameraCueNimi("whipPan").h,"whoosh, fast swish","whipPan hakusana")
eq(kameraCueNimi("whipPan").huomio:find("huippu 0.135 s",1,true)~=nil,true,"whipPan huippu varsinaisesta t+kesto/2")
eq(kameraCueNimi("siirtymä: pyyhkaisy_oikea").t,0.98,"siirtymä aloittaa etuajassa")
eq(kameraCueNimi("siirtymä: vasen").t,1.98,"pyyhkäisy aloittaa etuajassa")
eq(kameraCueNimi("dollyZoom").h,"riser, tension swell","dollyZoom hakusana")
eq(kameraCueNimi("dollyZoom").d,1.1,"dollyZoom oma kesto")
eq(kameraCueNimi("vertigo").h,"riser, tension swell","vertigon hakusana")
eq(kameraCueNimi("vertigo").d,1.2,"vertigon oletuskesto")
eq(kameraCueNimi("pullOut").h,"reveal sting","pullOut hakusana")
local vanhaWhooshCsv, vanhaWhoosh = C.Aanilista.luo({tapahtumat={
	{t=3,siirtyma="musta",kesto=0.4}, {t=4,whipPan={alku="A",loppu="B"},kesto=0.6},
}}, {yhdista=false,whooshEnnen=0})
eq(vanhaWhoosh[1].t,3,"whooshEnnen=0 säilyttää vanhan siirtymäajan")
eq(vanhaWhoosh[2].t,4,"whooshEnnen=0 säilyttää whipPanin leikkausajan")
eq(vanhaWhoosh[2].huomio:find("huippu 4.300 s",1,true)~=nil,true,"huippu tulee rivin alkuajan mukaan")
local _, kielteinenWhoosh = C.Aanilista.luo({tapahtumat={{t=3,pyyhkaisy="oikea"}}},
	{yhdista=false,whooshEnnen=-4})
eq(kielteinenWhoosh[1].t,3,"negatiivinen whooshEnnen rajataan nollaan")
eq(pcall(function() C.Aanilista.luo({tapahtumat={{t=3,pyyhkaisy="oikea"}}}, {whooshEnnen="virhe"}) end),
	false,"virheellinen whoosh-ennakko ei hiljaa muutu ajoitukseksi")
local bad=pcall(function() C.Aanilista.luo({tapahtumat={{t="@Puuttuu",aani="ding"}}}) end)
eq(bad,false,"CSV ei siirrä tuntematonta merkkiä aikaan nolla")
local merged,group=C.Aanilista.luo({tapahtumat={
	{t=0,aani="ding",ilme="shokki",pituus=0.5},
	{t=0.02,zoomi=1.4,kesto=0.2},
	{t=0.09,heilunta=1,kesto=0.8},
	{t=0.11,aaniVihje="seuraava",aaniHaku="door close"},
}})
eq(#group,2,"0.1 s ikkuna ei ketjuunnu loputtomasti")
eq(group[1].t,0,"koosteen alku säilyy")
eq(math.abs(group[1].d-0.89)<0.00001,true,"koosteen kesto kattaa myöhäisimmän lopun")
eq(group[1].h:find("bass hit",1,true)~=nil,true,"kamera-iskun hakusana säilyy")
eq(group[1].h:find("rumble impact",1,true)~=nil,true,"tärähdyksen hakusana säilyy")
eq(group[1].n:find("ilme:",1,true),nil,"ilme ei tuota vihjettä äänirivin päälle")
-- Studio #75: task.spawn jatkaa heti; uusi 20 ms odotus ei saa kuluttaa samaa 100 ms ruutua.
attrs.ElokuvaKuvasarja=nil
for _,t in ipairs({0.3,1.3,3.3}) do
	E.aja({asetukset={aloitaMustasta=false,pysahdy=t},tapahtumat={}}, {alku=t})
	local heratykset,valmis=0,false
	task.spawn(function()
		while C.esikelaus or C.aika()<t do
			heratykset+=1
			assert(heratykset<100,"Saman ruudun viiveketju ei pääty")
			C.odota(0.02,true)
		end
		valmis=true
	end)
	for _=1,20 do signals.render(0.1) end
	eq(valmis,true,"testiajon alku=pysahdy valmistuu")
	eq(C.aika(),t,"testiajon tarkka pysäytys")
	eq(heratykset<20,true,"odotus etenee render-kierroksittain")
end
local heratykset=0
E.aja({asetukset={aloitaMustasta=false},tapahtumat={}})
task.spawn(function() for _=1,10 do C.odota(0.02,true) heratykset+=1 end end)
signals.render(0.1)
eq(heratykset,1,"yksi herätys per ruutu myös dt>odotus")
for _=1,9 do signals.render(0.1) end
eq(heratykset,10,"kaikki odotukset valmistuvat")
E.aja({asetukset={aloitaMustasta=false,pysahdy=0.1},tapahtumat={}}, {alku=1})
for _=1,3002 do signals.render(0.01) end
eq(C.esikelaus,false,"ennen esikelauskohdetta pysäytetty ajo ei jää ikuiseen kelaukseen")
eq(type(C.esikelausVirhe),"string","iteraatioraja ilmoittaa syyn")
-- t=0 näkyy jo ennen ensimmäistä renderiä ja siirto tehdään ennen istumista.
table.clear(calls)
E.aja({asetukset={aloitaMustasta=false,alkukuva=true},tapahtumat={
 {t=0,hahmo="Kettu",poosi="istuu"}, {t=0,hahmo="Kettu",siirra="P1"},
}})
eq(calls[#calls-1],"siirra:P1","alkukuva siirtää ensin")
eq(calls[#calls],"poosi:istuu","alkukuva istuu siirron jälkeen")
local ennen=occurrences("siirra:P1")
signals.render(0.01)
eq(occurrences("siirra:P1"),ennen,"ensimmäinen render ei vapauta istumista siirrolla")
-- #97: aito E.aja, juurivarasto ja sovitus tässä testituplia.
-- Valmistelukaan ei saa saada edellisen ajon lopputilaa eikä kirjoittaa varastoa uudelleen.
local alut, juuri, sovituksia, palautuksia, loppu = nil, 120, 0, 0, false
modules.Keho.tallennaAlut=function() if not alut then alut=juuri end end
modules.Keho.palautaAlut=function() juuri=alut palautuksia+=1 end
C.kun("valmistele",function() if not loppu then eq(juuri,120,"valmistelu näkee absoluuttisen alkujuuren") end end)
C.kun("palauta",function() if not loppu then juuri=-999 end end) -- myös skaalauksen purun jälkeen palautetaan
C.kun("rivi",function(ev)
 if loppu then return end
 if ev.siirra then juuri=juuri+3 end
 if ev.poosi then juuri=juuri-0.49 sovituksia+=1 end
end)
local koe={asetukset={aloitaMustasta=false,alkukuva=true},tapahtumat={
 {t=0,hahmo="Kettu",poosi="istuu"},{t=0,hahmo="Kettu",siirra="P1"},
}}
local vertailu
for _,pysahdy in ipairs({0,0.5,10,22}) do
 if pysahdy>0 then signals.render(pysahdy) C.jaadyta() juuri=1000+pysahdy end
 local ennenSovitus=sovituksia
 E.aja(koe)
 eq(alut,120,"alkuvarasto ei muutu uudelleenkäynnistyksessä")
 eq(sovituksia-ennenSovitus,1,"alkupoosi ja sovitus ajetaan vain kerran")
 signals.render(0.5)
 vertailu=vertailu or juuri
 eq(juuri,vertailu,"0.5 s juuri sama pysäytyskohdasta "..pysahdy)
 eq(sovituksia-ennenSovitus,1,"ensimmäinen render ei sovita uudelleen")
end
eq(palautuksia,4,"jokaisessa ajossa yksi lopullinen absoluuttinen palautus")
koe.asetukset.alkukuva=nil
local ennenSovitus=sovituksia
E.aja(koe)
eq(sovituksia,ennenSovitus,"vanha kohtaus ei aja alkurivejä valmistelussa")
signals.render(0.5)
eq(sovituksia,ennenSovitus+1,"vanha kohtaus ajaa alkurivit alkuperäisellä aikajanalla")
loppu=true
modules.Keho.tallennaAlut=nil modules.Keho.palautaAlut=nil
local talteen=C.kelloTila()
C.asetaSkaala(0.25) C.jaadyta()
C.palautaKello(talteen)
eq(C.aika(),talteen.aika,"mittaus palauttaa kellon")
eq(C.pysahtynyt,talteen.pysahtynyt,"mittaus palauttaa pysäytyksen")
local virheita=E.tarkista({asetukset={kameraElo="vaara"},tapahtumat={}},true)
eq(virheita>0,true,"virheellinen kameraElo ilmoitetaan")
-- #96: vanha render saa vuoron ennen viivästynyttä Ohjaajan attribuuttisignaalia.
local tyhja={asetukset={aloitaMustasta=false},tapahtumat={}}
for _,jarjestys in ipairs({"pysahdy-ensin","uudelleen-ensin"}) do
	for _,viive in ipairs({false,true}) do
		E.aja(tyhja) signals.render(2)
		local tunniste=(attrs.ElokuvaUudelleen or 0)+1
		if jarjestys=="pysahdy-ensin" then attrs.ElokuvaPysahdy=0.7 end
		attrs.ElokuvaUudelleen=tunniste
		if jarjestys=="uudelleen-ensin" then attrs.ElokuvaPysahdy=0.7 end
		signals.render(0.1) -- callback ei ole vielä ehtinyt ajaa
		eq(attrs.ElokuvaPysahdy,0.7,"vanha ajo ei kuluta uuden pysäytystä")
		eq(C.aika(),2,"vanha kello odottaa uudelleenajoa")
		local odottava
		local pidata=viive
		if viive then C.kun("esilataa",function() if pidata then odottava=coroutine.running() coroutine.yield() end end) end
		task.spawn(function() E.aja(tyhja) end)
		if viive then
			signals.render(1)
			eq(attrs.ElokuvaPysahdy,0.7,"esilataus ei kuluta pysäytystä")
			pidata=false task.spawn(odottava)
		end
		for _=1,10 do signals.render(0.1) end
		eq(C.aika(),0.7,"uudelleenajo pysähtyy tarkasti molemmissa järjestyksissä")
		eq(C.kelloTila().skaala,0,"uudelleenajo on jäässä")
		signals.render(1) eq(C.aika(),0.7,"pysäytys säilyy")
		attrs.ElokuvaJatka=true signals.render(0) signals.render(0.1)
		eq(C.aika(),0.8,"jatko vapauttaa uuden ajon")
	end
end
-- Myös välittömästi kutsuttu Ohjaaja ennen toista SetAttributea.
attrs.ElokuvaUudelleen+=1 E.aja(tyhja)
attrs.ElokuvaPysahdy=0.7
signals.render(1) eq(C.aika(),0.7,"pitkä ruutu rajataan pysäytysaikaan")
attrs.ElokuvaPysahdy=nil
-- #95: turvaraja ennen valmistelua ja kaikissa päivitysvaiheissa.
local oldFolder=C.kansio
local komponentit={100000,0,0,1,0,0,0,1,0,0,0,1}
local root={Position=v3(100000,0,0),CFrame={GetComponents=function() return table.unpack(komponentit) end}}
local hahmo={Name="Ilmassa",FindFirstChild=function(_,n) return n=="HumanoidRootPart" and root end}
C.juuri=function(m) return m==hahmo and root or nil end
C.kansio=function(n) return n=="Hahmot" and {GetChildren=function() return {hahmo} end,GetDescendants=function() return {} end} or oldFolder(n) end
eq(C.juuriVirhe(),nil,"100000 nastaa on sallittu raja")
root.Position=v3(60000,80000,0) eq(C.juuriVirhe(),nil,"raja mitataan etäisyytenä")
root.Position=v3(80000,80000,0) eq(type(C.juuriVirhe()),"string","diagonaalin etäisyys hylätään")
for _,arvo in ipairs({100001,-1e12,math.huge,0/0}) do
	root.Position=v3(arvo,0,0) komponentit[1]=arvo
	local ennen=occurrences("siirra:P1")
	eq(E.aja({asetukset={},tapahtumat={{t=0,hahmo="Kettu",siirra="P1"}}}),false,"viallinen juuri estää aloituksen")
	eq(occurrences("siirra:P1"),ennen,"viallinen juuri ei pääse t=0-siirtoon")
	eq(C.kaynnissa,false,"virhe sulkee ajon") eq(C.kelloTila().skaala,0,"virhe pysäyttää kellon")
	eq(C.ajovirhe:find("VIRHE",1,true)~=nil,true,"virhe näkyy")
end
root.Position=v3(0,120,0) komponentit[1]=0 komponentit[2]=120
komponentit[4]=0/0 eq(type(C.juuriVirhe()),"string","NaN myös kiertomatriisissa hylätään") komponentit[4]=1
for _,vaihe in ipairs({"render","animaatio","esisim","jalkisim"}) do
	root.Position=v3(0,120,0) E.aja(tyhja)
	local twAjettiin=false
	C.tween(function() twAjettiin=true end,0,1,2,nil,nil,{reaali=true}) twAjettiin=false
	local viiveAjettiin=false C.viive(0,function() viiveAjettiin=true end,true)
	root.Position=v3(0,1e12,0)
	signals[vaihe](0.1)
	local aika=C.aika()
	signals.render(2)
	eq(C.kaynnissa,false,"juurivirhe pysäyttää vaiheen "..vaihe)
	eq(C.aika(),aika,"virheen jälkeen kello ei etene")
	eq(twAjettiin,false,"myös reaaliaikainen tween perutaan")
	eq(viiveAjettiin,false,"odottava tapahtuma perutaan")
	C.sulata() eq(C.kelloTila().skaala,0,"jatko ei ohita juurivirhettä")
end
C.normaaliAika() eq(C.kelloTila().skaala,0,"normaaliAika ei ohita juurivirhettä")
C.palautaKello(talteen) eq(C.kaynnissa,false,"mittauksen kellopalautus ei ohita juurivirhettä")
eq(C.kelloTila().skaala,0,"kellopalautus ei vapauta virhettä")
root.Position=v3(0,120,0) E.aja(tyhja)
eq(C.kaynnissa,true,"korjattu hahmo sallii uuden ajon")
eq(C.ajovirhe,nil,"uusi ehjä ajo vapauttaa virhetilan")
local kamerakutsut=0
local riko=true
C.kun("paivitys",function() if riko then root.Position=v3(1e12,0,0) end end)
C.kun("kamera",function() kamerakutsut+=1 end)
signals.render(0.1)
eq(C.kaynnissa,false,"päivityksen synnyttämä juurivirhe pysäyttää saman ruudun")
eq(kamerakutsut,0,"viallinen juuri ei pääse kameran päivitykseen")
riko=false root.Position=v3(0,120,0)
E.aja(tyhja) signals.render(0.1)
eq(kamerakutsut,1,"korjatun ajon kamera saa taas päivittyä")
C.kansio=oldFolder
print("Ajoitustestit OK (" .. count .. " tarkistusta)")
