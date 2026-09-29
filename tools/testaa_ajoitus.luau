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
print("Ajoitustestit OK (" .. count .. " tarkistusta)")
