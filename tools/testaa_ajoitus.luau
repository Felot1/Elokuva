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
local kirjasto = (function()
-- KIRJASTO
end)()
local modules = { Kirjasto = kirjasto }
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
local function eq(a, b, label) assert(a == b, label .. ": " .. tostring(a) .. " ~= " .. tostring(b)) count += 1 end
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
print("Ajoitustestit OK (" .. count .. " tarkistusta)")
