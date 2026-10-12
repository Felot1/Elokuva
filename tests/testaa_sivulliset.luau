-- Testaa oikean Kirjasto-, Keho- ja Aanilista-lahteen rajapinnat.
-- MJS-ajuri sijoittaa moduulilahteet merkattuihin kohtiin.
local Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end }
local Color3 = { new = function(...) return {...} end, fromRGB = function(...) return {...} end }
local NumberRange = { new = function(...) return {...} end }
local Enum = { NormalId = { Front = 0 } }
local task = { defer = function() end }
local game = { GetService = function() return {} end }
local function warn() end
local function typeof(v)
	if type(v) == "table" and v.__instance then return "Instance" end
	return type(v)
end
local Random = {
	new = function(siemen)
		local tila = siemen or 123456
		return { NextNumber = function(_, a, b)
			tila = (tila * 16807 + 17) % 2147483647
			return a + tila / 2147483647 * (b - a)
		end }
	end,
}

local K = (function()
-- KIRJASTO
end)()

local function tee(nimi, luokka)
	local o = { Name = nimi, ClassName = luokka or "Model", Parent = true, __instance = true, lapset = {} }
	function o:IsA(k) return self.ClassName == k end
	function o:GetChildren() return self.lapset end
	function o:GetDescendants()
		local out = {}
		local function kay(l)
			for _, a in ipairs(l.lapset) do table.insert(out, a) kay(a) end
		end
		kay(self)
		return out
	end
	function o:FindFirstChild(n)
		for _, x in ipairs(self.lapset) do if x.Name == n then return x end end
		return nil
	end
	function o:FindFirstChildOfClass(n)
		for _, x in ipairs(self.lapset) do if x.ClassName == n then return x end end
		return nil
	end
	return o
end
local function lapsi(alle, uusi)
	table.insert(alle.lapset, uusi)
	uusi.Parent = alle
	return uusi
end
local function hahmo(nimi)
	local m = tee(nimi)
	lapsi(m, tee("HumanoidRootPart", "BasePart"))
	local paa = lapsi(m, tee("Head", "BasePart"))
	lapsi(paa, tee("face", "Decal")).Texture = "rbxassetid://999"
	return m
end
local s1, s2, s3 = hahmo("S1"), hahmo("S2"), hahmo("S3")
local ryhma = tee("Katsomo", "Folder")
lapsi(ryhma, s1)
lapsi(ryhma, s2)
local nimet = { S1 = s1, S2 = s2, S3 = s3 }
local toiminnot, hahmotoiminnot, tarkistajat = {}, {}, {}
local viiveet, eleet, ilmeet, emojit = {}, {}, {}, {}
local C = {
	K = K, ajoId = 1, asetukset = {},
	rekisteroi = function(n, fn) toiminnot[n] = fn end,
	rekisteroiHahmo = function(n, fn) hahmotoiminnot[n] = fn end,
	parametrit = function() end,
	tarkistaja = function(fn) table.insert(tarkistajat, fn) end,
	kun = function() end,
	viive = function(aika, fn) table.insert(viiveet, { aika = aika, fn = fn }) end,
	juuri = function(m) return m:FindFirstChild("HumanoidRootPart") end,
	hahmot = function(n)
		if nimet[n] then return { nimet[n] } end
		if n == "S*" then return { s1, s2, s3 } end
		return {}
	end,
	etsiMika = function(n) return n == "Katsomo" and ryhma or nil end,
	Ilmaisu = {
		ele = function(m, n) table.insert(eleet, m.Name .. ":" .. n) end,
		ilme = function(m, n) table.insert(ilmeet, m.Name .. ":" .. n) end,
	},
	Ruutu = { reaktio = function(m, e) table.insert(emojit, { nimi = m.Name, emoji = e.reaktio, kesto = e.kesto, kamera = e.kamera }) end },
	kaikkiRivit = function(kohtaus)
		local out = {}
		for i, ev in ipairs(kohtaus.tapahtumat) do table.insert(out, { ev = ev, n = i }) end
		return out
	end,
}
local Keho = (function()
-- KEHO
end)()
Keho.init(C)
C.Keho = Keho
local Aanilista = (function()
-- AANILISTA
end)()
Aanilista.init(C)
local testit = 0
local function testi(nimi, fn)
	local ok, err = pcall(fn)
	assert(ok, nimi .. ": " .. tostring(err))
	testit += 1
end
local function tyhjenna()
	table.clear(viiveet)
	table.clear(eleet)
	table.clear(ilmeet)
	table.clear(emojit)
end
local function tarkista(ev)
	local virheet = {}
	for _, fn in ipairs(tarkistajat) do fn(ev, function(msg) table.insert(virheet, msg) end) end
	return table.concat(virheet, "\n")
end

testi("kahdeksan_tasmallista_ilmesanaa", function()
	local odotetut = { angrily = "raivo", angry = "vihainen", confidently = "omahyvainen", shocked = "shokki",
		scared = "pelko", laughed = "naurava", confused = "hammentynyt", smiled = "virne" }
	local maara = 0
	for k, v in pairs(K.AJOITUSSANAT.ilmeet) do
		assert(odotetut[k] == v, k .. " muuttui")
		maara += 1
	end
	assert(maara == 8 and next(K.KASVOT) == nil)
	for nimi, pohja in pairs({ vastapuoli = "Vastapuoli", poliisi = "Poliisi", lapsi = "Lapsi", sivullinen = "Sivullinen" }) do
		assert(K.ROOLIT[nimi].pohja == pohja)
	end
end)

testi("nimilista_ryhma_ja_moniste_eivat_kahdennu", function()
	local list, virheet = Keho.haeSivulliset({ "S1", "S2", "S1" })
	assert(#list == 2 and #virheet == 0)
	list, virheet = Keho.haeSivulliset("Katsomo")
	assert(#list == 2 and #virheet == 0)
	list, virheet = Keho.haeSivulliset(ryhma)
	assert(#list == 2 and #virheet == 0, "malli: " .. #list .. " / " .. #virheet)
	list, virheet = Keho.haeSivulliset({ "S1", "kadonnut" })
	assert(#list == 1 and #virheet == 1 and virheet[1] == "kadonnut")
end)

testi("nelja_reaktiota_0_025s_ja_oikea_ele", function()
	for _, yhdistelma in ipairs({
		{ "nauraa", "nauraa", "naurava", "🤣" },
		{ "henkaisee", "henkaisee", "shokki", "😱" },
		{ "taputtaa", "taputtaa", "hymy", "👏" },
	}) do
		tyhjenna()
		toiminnot.sivulliset({ sivulliset = { "S1", "S2" }, reagoi = yhdistelma[1], kesto = 1, siemen = 1 }, C.ajoId)
		assert(#viiveet == 2)
		for _, r in ipairs(viiveet) do assert(r.aika >= 0 and r.aika <= 0.25) r.fn() end
		assert(eleet[1] == "S1:" .. yhdistelma[2] and eleet[2] == "S2:" .. yhdistelma[2])
		assert(ilmeet[1] == "S1:" .. yhdistelma[3] and emojit[2].emoji == yhdistelma[4])
		assert(emojit[1].kamera == false and emojit[1].kesto == 1)
	end
end)

testi("kuvaa_ilman_puhelinta_ei_nosta_katta", function()
	tyhjenna()
	toiminnot.sivulliset({ sivulliset = { "S1", "S2" }, reagoi = "kuvaa", siemen = 2 }, C.ajoId)
	for _, r in ipairs(viiveet) do r.fn() end
	assert(#eleet == 0 and emojit[1].emoji == "👀")
	lapsi(s2, tee("Puhelin", "Tool"))
	tyhjenna()
	toiminnot.sivulliset({ sivulliset = { "S1", "S2" }, reagoi = "kuvaa", siemen = 2 }, C.ajoId)
	for _, r in ipairs(viiveet) do r.fn() end
	assert(#eleet == 1 and eleet[1] == "S2:selfie" and emojit[2].emoji == "📱")
end)

testi("uudelleenkaynnistys_peruu_viivastetyn", function()
	tyhjenna()
	toiminnot.sivulliset({ sivulliset = { "S1" }, reagoi = "nauraa" }, C.ajoId)
	C.ajoId += 1
	viiveet[1].fn()
	assert(#eleet == 0 and #emojit == 0)
end)

testi("tarkistus_torjuu_huonoja_avaimia", function()
	assert(tarkista({ sivulliset = { "S1" }, reagoi = "tuntematon" }):find("reagoi on", 1, true))
	assert(tarkista({ sivulliset = { "puuttuva" }, reagoi = "nauraa" }):find("puuttuu", 1, true))
	assert(tarkista({ sivulliset = { "S1" }, reagoi = "nauraa", kesto = -1 }):find("positiivinen", 1, true))
	assert(tarkista({ kasvot = "shokki" }):find("kasvot: tuntematon nimi", 1, true))
	assert(not tarkista({ kasvot = "123456" }):find("kasvot:", 1, true))
	assert(not tarkista({ kasvot = "rbxassetid://123456" }):find("kasvot:", 1, true))
end)

testi("kasvojen_id_kartta_ja_vanhan_sailyminen", function()
	local dec = s1:FindFirstChild("Head"):FindFirstChild("face")
	K.KASVOT.shokki = 123456
	hahmotoiminnot.kasvot(s1, { kasvot = "shokki" })
	assert(dec.Texture == "rbxassetid://123456")
	hahmotoiminnot.kasvot(s1, { kasvot = "7890" })
	assert(dec.Texture == "rbxassetid://7890")
	hahmotoiminnot.kasvot(s1, { kasvot = "rbxassetid://55" })
	assert(dec.Texture == "rbxassetid://55")
	hahmotoiminnot.kasvot(s1, { kasvot = false })
	assert(dec.Texture == "rbxassetid://999")
	K.KASVOT.shokki = nil
end)

testi("aanilista_uudet_ja_vanhat_vihjeet", function()
	local csv = Aanilista.luo({ tapahtumat = {
		{ t = 1, sivulliset = { "S1", "S2" }, reagoi = "nauraa", kesto = 1.4 },
		{ t = 2, sivulliset = "Katsomo", reagoi = "henkaisee" },
		{ t = 3, sivulliset = ryhma, reagoi = "taputtaa" },
		{ t = 4, sivulliset = { "S2" }, reagoi = "kuvaa" },
		{ t = 5, aani = "ding", pituus = 0.5 },
	} })
	assert(csv:find("crowd laughing", 1, true) and csv:find("audience gasp", 1, true))
	assert(csv:find("crowd clapping", 1, true) and csv:find("phone camera shutter", 1, true))
	assert(csv:find("notification ding", 1, true) and csv:find("2 sivullista", 1, true))
end)

print(("SIVULLISET TESTIT OK (%d)"):format(testit))
