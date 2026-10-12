-- Äänimerkkien tuonti ja kohtausrungon muodostus. Ei Studio-sivuvaikutuksia.
local A = {}

function A.alku(arvo)
	local t = type(arvo) == "table" and arvo.alku or arvo
	return type(t) == "number" and t == t and math.abs(t) < math.huge and t or nil
end

function A.merkki(teksti, merkit)
	local nimi, siirto = teksti:match("^@([%w_]+)([+-]%d*%.?%d+)$")
	if not nimi then nimi = teksti:match("^@([%w_]+)$") end
	if not nimi then return nil, "virheellinen merkkiviite '" .. teksti .. "'" end
	local t = A.alku(type(merkit) == "table" and merkit[nimi])
	if not t then return nil, "ajoitusmerkki '" .. nimi .. "' puuttuu tai sen alku ei ole numero" end
	return t + (tonumber(siirto) or 0)
end

-- Audacity: alku<TAB>loppu<TAB>teksti. Säilyttää myös tekstin ja loppuajan runkoa varten.
function A.tuoMerkit(teksti)
	assert(type(teksti) == "string", "tuoMerkit: anna Label-vienti tekstinä")
	local merkit, jarjestys = {}, {}
	local rivi = 0
	teksti = teksti:gsub("^\239\187\191", "")
	for line in (teksti .. "\n"):gmatch("([^\n]*)\n") do
		rivi += 1
		line = line:gsub("\r$", "")
		if line:match("^%s*$") then continue end
		local a, b, label = line:match("^([^\t]+)\t([^\t]+)\t(.*)$")
		local alku, loppu = a and tonumber(a), b and tonumber(b)
		assert(A.alku(alku) and A.alku(loppu) and alku >= 0 and loppu >= alku,
			("tuoMerkit: rivi %d ei ole alku<TAB>loppu<TAB>teksti"):format(rivi))
		label = (label or ""):match("^%s*(.-)%s*$")
		local nimi = label:gsub("[^%w_]", "_"):gsub("_+", "_"):gsub("^_", ""):gsub("_$", "")
		if nimi == "" then nimi = "Merkki" end
		if nimi:match("^%d") then nimi = "M_" .. nimi end
		local kanta, n = nimi, 1
		while merkit[nimi] do n += 1 nimi = kanta .. "_" .. n end
		merkit[nimi] = { alku = alku, loppu = loppu, teksti = label }
		table.insert(jarjestys, nimi)
	end
	return merkit, jarjestys
end

-- Suorat repliikkiajat: {{alku=0,loppu=1,teksti="..."}, ...}.
function A.repliikkiMerkit(ajat)
	local merkit = {}
	for i, r in ipairs(ajat) do
		assert(type(r)=="table" and A.alku(r) and r.alku>=0 and A.alku(r.loppu) and r.loppu>=r.alku, "runko: virheellinen repliikkiaika #"..i)
		merkit["Rivi_"..i] = {alku=r.alku,loppu=r.loppu,teksti=r.teksti or "Repliikki "..i}
	end
	return merkit
end

-- Korostettujen käännesanojen vertailu myös suomen ääkkösillä.
local function sanatJoukkona(teksti)
	local joukko = {}
	teksti = tostring(teksti):gsub("Ä", "a"):gsub("Ö", "o"):gsub("ä", "a"):gsub("ö", "o"):lower()
	for sana in teksti:gmatch("[%w_]+") do joukko[sana] = true end
	return joukko
end

local function loytyy(joukko, sanat)
	for _, sana in ipairs(sanat or {}) do
		sana = tostring(sana):gsub("Ä", "a"):gsub("Ö", "o"):gsub("ä", "a"):gsub("ö", "o"):lower()
		if joukko[sana] then return true end
	end
	return false
end

local OLETUS_KAANNE = { "but", "suddenly", "actually", "until", "mutta", "yhtakkia", "kunnes" }

function A.runko(merkit, opt, sanat)
	assert(type(merkit) == "table", "runko: anna merkkitaulukko")
	opt, sanat = opt or {}, sanat or {}
	if #merkit > 0 then merkit = A.repliikkiMerkit(merkit) end
	local lista = {}
	for nimi, arvo in pairs(merkit) do
		assert(type(nimi) == "string" and nimi:match("^[%w_]+$"), "runko: merkin nimessä saa olla kirjaimia, numeroita ja alaviivoja")
		local alku = A.alku(arvo)
		assert(alku and alku >= 0, "runko: virheellinen alku: " .. nimi)
		local label = type(arvo) == "table" and arvo.teksti or nimi:gsub("_", " ")
		table.insert(lista, { nimi = nimi, alku = alku, teksti = tostring(label or nimi), arvo = arvo })
	end
	table.sort(lista, function(a,b) return a.alku == b.alku and a.nimi < b.nimi or a.alku < b.alku end)
	local out = { "-- Äänen kohtausrunko: muuta merkkien aikoja, kamerarivit seuraavat mukana.",
		"return {", "\tasetukset = { aloitaMustasta = false, pystyruutu = true, merkit = {" }
	for _, r in ipairs(lista) do
		local arvo = type(r.arvo) == "table"
			and ("{ alku = %.6f, loppu = %.6f, teksti = %q }"):format(r.alku, r.arvo.loppu or r.alku, r.teksti)
			or ("%.6f"):format(r.alku)
		table.insert(out, ("\t\t[%q] = %s,"):format(r.nimi, arvo))
	end
	table.insert(out, "\t} },\n\ttapahtumat = {")
	local edellinenRajaus, samaRajaus, tavallisia = nil, 0, 0
	for i, r in ipairs(lista) do
		local sanatRivilla = {}
		for sana in r.teksti:lower():gmatch("[%w_]+") do sanatRivilla[sana] = true end
		local rajaus = "puoli"
		for _, sana in ipairs(sanat.toiminta or {}) do if sanatRivilla[sana] then rajaus = "laaja" break end end
		for _, sana in ipairs(sanat.tunne or {}) do if sanatRivilla[sana] then rajaus = "lahi" break end end
		table.insert(out, "\t\t-- " .. r.teksti:gsub("[\r\n]", " "))
		local loppu = type(r.arvo)=="table" and r.arvo.loppu or (lista[i+1] and lista[i+1].alku)
		local yhdista = opt.yhdistaLyhyet == true and i>1 and loppu and loppu-r.alku<1.2
		if yhdista then
			table.insert(out, "\t\t-- Jatkuu edellisessä kuvassa: @" .. r.nimi)
		else
			if opt.kameraliike == false then
				-- Täsmälleen vanha tuloste, myös seuraa=true ja rajauksen etusijajärjestys.
				table.insert(out, ("\t\t{ t = %q, kamera = { kohde = %q, rajaus = %q, seuraa = true } },")
					:format("@" .. r.nimi, opt.hahmo or "Kettu", rajaus))
			else
				local sanatNyt = sanatJoukkona(r.teksti)
				local malli
				if i == 1 then
					malli = "koukku"
					if rajaus == "lahi" or rajaus == "erlahi" then rajaus = "puoli" end
				elseif loytyy(sanatNyt, sanat.kaanne or OLETUS_KAANNE) then
					malli = "paljastus"
				elseif loytyy(sanatNyt, sanat.tunne) then
					malli = "tajuaa"
				elseif loytyy(sanatNyt, sanat.toiminta) then
					malli = "vauhti"
				else
					tavallisia += 1
					malli = tavallisia % 2 == 1 and "kaari" or "rauhallinen"
				end
				local putki = rajaus == edellinenRajaus and samaRajaus + 1 or 1
				if putki >= 3 then
					if rajaus == "lahi" or rajaus == "laaja" then rajaus = "puoli" else rajaus = "lahi" end
					putki = rajaus == edellinenRajaus and samaRajaus + 1 or 1
				end
				edellinenRajaus, samaRajaus = rajaus, putki
				table.insert(out, ("\t\t{ t = %q, kameramalli = %q, kamera = { kohde = %q, rajaus = %q } },")
					:format("@" .. r.nimi, malli, opt.hahmo or "Kettu", rajaus))
			end
		if opt.elava==true and loppu and loppu-r.alku>1.5 then
			table.insert(out,("\t\t{ t = %q, hahmo = %q, ele = \"nyokkaa\" },"):format("@"..r.nimi.."+0.3",opt.hahmo or "Kettu"))
			table.insert(out,("\t\t{ t = %q, hahmo = %q, ele = false },"):format("@"..r.nimi.."+1.2",opt.hahmo or "Kettu"))
		end
		end
	end
	table.insert(out, "\t},\n}\n")
	return table.concat(out, "\n")
end

return A
