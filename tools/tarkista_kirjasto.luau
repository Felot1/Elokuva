-- Kirjaston ristiviittausten tarkistus ilman Robloxia: aja `bash tools/tarkista_kirjasto.sh`
-- (skripti liittää Kirjasto.luaun merkin paikalle ja ajaa luau-tulkilla). Tarkistaa eleiden poosit, kombojen nimet, ilmeiden FACS-nimet ja tavutuksen.
local function vec(x, y, z) return { X = x or 0, Y = y or 0, Z = z or 0 } end
Vector3 = { new = vec, zero = vec(), xAxis = vec(1), yAxis = vec(0, 1), zAxis = vec(0, 0, 1) }
Color3 = { fromRGB = function(r, g, b) return { r, g, b } end, new = function(r, g, b) return { r, g, b } end, fromHex = function() return {} end }
NumberSequence = { new = function() return {} end }
NumberSequenceKeypoint = { new = function() return {} end }
ColorSequence = { new = function() return {} end }
NumberRange = { new = function() return {} end }
CFrame = { new = function() return {} end, Angles = function() return {} end, identity = {} }
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, j) return k .. "." .. j end }) end })

local K = (function()
--KIRJASTO--
end)()
local virheet = 0
local function v(s) virheet += 1 print("VIRHE: " .. s) end

local FACS = {}
for _, n in ipairs({ "ChinRaiser", "ChinRaiserUpperLip", "Corrugator", "EyesLookDown", "EyesLookLeft", "EyesLookRight", "EyesLookUp", "FlatPucker",
	"Funneler", "JawDrop", "JawLeft", "JawRight", "LipPresser", "LipsTogether", "LowerLipSuck", "MouthLeft", "MouthRight", "Pucker", "TongueDown",
	"TongueOut", "TongueUp", "UpperLipSuck" }) do FACS[n] = true end
for _, n in ipairs({ "BrowLowerer", "CheekPuff", "CheekRaiser", "Dimpler", "EyeClosed", "EyeUpperLidRaiser", "InnerBrowRaiser", "LipCornerDown",
	"LipCornerPuller", "LipStretcher", "LowerLipDepressor", "NoseWrinkler", "OuterBrowRaiser", "UpperLipRaiser" }) do
	FACS["Left" .. n] = true
	FACS["Right" .. n] = true
end

for nimi, ilme in pairs(K.ILMEET) do
	for p, arvo in pairs(ilme) do
		if not FACS[p] then v("ilme " .. nimi .. ": tuntematon FACS-ominaisuus " .. p) end
		if type(arvo) ~= "number" or arvo < 0 or arvo > 1 then v("ilme " .. nimi .. "." .. p .. " ei ole 0..1") end
	end
end
for nimi, P in pairs(K.POOSIT) do
	if P.ilme and not K.ILMEET[P.ilme] then v("poosi " .. nimi .. ": tuntematon ilme " .. P.ilme) end
end
for nimi, E in pairs(K.ELEET) do
	for i, askel in ipairs(E) do
		if not K.POOSIT[askel[2]] then v("ele " .. nimi .. " askel " .. i .. ": tuntematon poosi " .. tostring(askel[2])) end
		if askel.ilme and not K.ILMEET[askel.ilme] then v("ele " .. nimi .. ": tuntematon ilme " .. askel.ilme) end
	end
end
for nimi, rivit in pairs(K.KOMBOT) do
	for i, r in ipairs(rivit) do
		if type(r.poosi) == "string" and not K.POOSIT[r.poosi] then v("kombo " .. nimi .. " #" .. i .. ": tuntematon poosi " .. r.poosi) end
		if type(r.ilme) == "string" and r.ilme:sub(1, 1) ~= "$" and not K.ILMEET[r.ilme] then v("kombo " .. nimi .. ": tuntematon ilme " .. r.ilme) end
		if type(r.ele) == "string" and not K.ELEET[r.ele] then v("kombo " .. nimi .. ": tuntematon ele " .. r.ele) end
		if type(r.filtteri) == "string" and r.filtteri:sub(1, 1) ~= "$" and not K.FILTTERIT[r.filtteri] then v("kombo " .. nimi .. ": tuntematon filtteri " .. r.filtteri) end
		if type(r.reaktio) == "string" and r.reaktio:sub(1, 1) ~= "$" and not K.REAKTIOT[r.reaktio] then v("kombo " .. nimi .. ": tuntematon reaktio " .. r.reaktio) end
		if type(r.aani) == "string" and r.aani:sub(1, 1) ~= "$" and not K.AANET[r.aani] then v("kombo " .. nimi .. ": tuntematon ääni " .. r.aani) end
		if type(r.efekti) == "string" and r.efekti:sub(1, 1) ~= "$" and not (K.PARTIKKELIT[r.efekti] or K.KELLUJAT[r.efekti]
			or ({ vinjetti = 1, vinjetti_pois = 1, iskuruutu = 1, rajahdys = 1, shokkiaalto = 1, salama = 1, kyyneleet = 1, valahdys = 1, rewind = 1, glitch = 1 })[r.efekti]) then
			v("kombo " .. nimi .. ": tuntematon efekti " .. r.efekti)
		end
	end
end
for nimi, spec in pairs(K.PUHEAANET or {}) do
	if type(spec.aani) == "string" and not K.AANET[spec.aani] then v("puheääni " .. nimi .. ": tuntematon ääni " .. spec.aani) end
end
for nimi, spec in pairs(K.TTS_AANET or {}) do
	if not tonumber(spec.id) then v("TTS-ääni " .. nimi .. ": id ei ole VoiceId-numero") end
	if spec.savel and math.abs(spec.savel) > 12 then v("TTS-ääni " .. nimi .. ": savel yli ±12") end
	if spec.nopeus and (spec.nopeus < 0.5 or spec.nopeus > 2) then v("TTS-ääni " .. nimi .. ": nopeus ei ole 0.5..2") end
end
for _, n in ipairs(K.TTS_OLETUS or {}) do
	if not K.TTS_AANET[n] then v("TTS_OLETUS: tuntematon ääni " .. n) end
end
if K.TTS_KERTOJA and not K.TTS_AANET[K.TTS_KERTOJA] then v("TTS_KERTOJA: tuntematon ääni " .. K.TTS_KERTOJA) end
local AUDIOLUOKAT = { AudioEqualizer = 1, AudioDistortion = 1, AudioEcho = 1, AudioReverb = 1, AudioFlanger = 1, AudioChorus = 1, AudioPitchShifter = 1, AudioCompressor = 1, AudioFader = 1 }
for nimi, ketju in pairs(K.AANISUOTIMET or {}) do
	for _, osa in ipairs(ketju) do
		if not AUDIOLUOKAT[osa[1]] then v("suodin " .. nimi .. ": tuntematon luokka " .. tostring(osa[1])) end
	end
end
for nimi, spec in pairs(K.ESINEET or {}) do
	if #spec == 0 then v("esine " .. nimi .. " on tyhjä") end
	for _, x in ipairs(spec) do
		if x[6] ~= nil and x[6] ~= "sylinteri" and x[6] ~= "pallo" and x[6] ~= "kiila" then v("esine " .. nimi .. "." .. tostring(x[1]) .. ": tuntematon muoto " .. tostring(x[6])) end
	end
end
for _, n in ipairs(K.PEILAA) do
	if not K.POOSIT[n] then v("PEILAA: tuntematon poosi " .. n) end
end

print(("Kirjasto: %d poosia, %d elettä, %d ilmettä, %d komboa, %d esinettä – virheitä %d"):format(
	(function() local n = 0 for _ in pairs(K.POOSIT) do n += 1 end return n end)(),
	(function() local n = 0 for _ in pairs(K.ELEET) do n += 1 end return n end)(),
	(function() local n = 0 for _ in pairs(K.ILMEET) do n += 1 end return n end)(),
	(function() local n = 0 for _ in pairs(K.KOMBOT) do n += 1 end return n end)(),
	(function() local n = 0 for _ in pairs(K.ESINEET or {}) do n += 1 end return n end)(), virheet))
if virheet > 0 then os.exit(1) end
