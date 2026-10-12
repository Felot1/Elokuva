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

-- Audacity: alku<TAB>loppu<TAB>teksti tai Puhuja|teksti.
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
		local puhuja, repliikki = label:match("^([^|]+)|(.+)$")
		if puhuja then
			puhuja = puhuja:match("^%s*(.-)%s*$")
			repliikki = repliikki:match("^%s*(.-)%s*$")
			if puhuja == "" or repliikki == "" then puhuja = nil end
		end
		local nimi = label:gsub("[^%w_]", "_"):gsub("_+", "_"):gsub("^_", ""):gsub("_$", "")
		if nimi == "" then nimi = "Merkki" end
		if nimi:match("^%d") then nimi = "M_" .. nimi end
		local kanta, n = nimi, 1
		while merkit[nimi] do n += 1 nimi = kanta .. "_" .. n end
		merkit[nimi] = { alku = alku, loppu = loppu, teksti = puhuja and repliikki or label, puhuja = puhuja }
		table.insert(jarjestys, nimi)
	end
	return merkit, jarjestys
end

-- Suorat repliikkiajat: {{alku=0,loppu=1,teksti="..."}, ...}.
function A.repliikkiMerkit(ajat)
	local merkit = {}
	for i, r in ipairs(ajat) do
		assert(type(r)=="table" and A.alku(r) and r.alku>=0 and A.alku(r.loppu) and r.loppu>=r.alku, "runko: virheellinen repliikkiaika #"..i)
		merkit["Rivi_"..i] = {alku=r.alku,loppu=r.loppu,teksti=r.teksti or "Repliikki "..i,puhuja=r.puhuja}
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

local function normalisoi(s)
	return tostring(s):gsub("Ä", "a"):gsub("Ö", "o"):gsub("Å", "a")
		:gsub("ä", "a"):gsub("ö", "o"):gsub("å", "a"):lower()
end

local function sanatJarjestyksessa(teksti)
	local sanat = {}
	for sana in normalisoi(teksti):gmatch("[%w_]+") do table.insert(sanat, sana) end
	return sanat
end

-- Avainsanojen esiintymisjärjestys tekstissä ratkaisee, ei pairs()-läpikäynnin järjestys.
-- Tukee myös useamman sanan ilmauksia, esim. ["secret door"] = "Ovi".
local function ensimmainenOsuma(teksti, hakemisto)
	if type(hakemisto) ~= "table" then return nil end
	local tekstiSanat = sanatJarjestyksessa(teksti)
	local avaimet = {}
	for avain in pairs(hakemisto) do
		if type(avain) == "string" and #sanatJarjestyksessa(avain) > 0 then
			table.insert(avaimet, avain)
		end
	end
	table.sort(avaimet, function(a, b)
		local sa, sb = #sanatJarjestyksessa(a), #sanatJarjestyksessa(b)
		return sa == sb and a < b or sa > sb
	end)
	for i = 1, #tekstiSanat do
		for _, avain in ipairs(avaimet) do
			local sanat = sanatJarjestyksessa(avain)
			local sopii = true
			for j, sana in ipairs(sanat) do
				if tekstiSanat[i+j-1] ~= sana then sopii = false break end
			end
			if sopii then return hakemisto[avain] end
		end
	end
	return nil
end

local function puhujanHahmo(puhuja, opt)
	if type(puhuja) ~= "string" or puhuja == "" then return nil, false end
	local nimi = normalisoi(puhuja)
	local kertojaNimi = normalisoi(opt.kertoja or "Kettu")
	if nimi == "kertoja" or nimi == "narrator" or nimi == "voiceover" or nimi == "vo" then
		return nil, true
	end
	if type(opt.hahmot) == "table" then
		for avain, arvo in pairs(opt.hahmot) do
			local oikea = type(avain) == "number" and arvo or avain
			if type(oikea) == "string" and normalisoi(oikea) == nimi then
				return type(avain) == "number" and arvo or (type(arvo) == "string" and arvo or avain),
					nimi == kertojaNimi
			end
		end
		return nil, false
	end
	-- Studiossa nykyiset hahmot voi tunnistaa ilman erillistä opt.hahmot-listaa.
	if workspace and workspace.FindFirstChild then
		local kansio = workspace:FindFirstChild("Hahmot")
		if kansio and kansio.GetChildren then
			for _, hahmo in ipairs(kansio:GetChildren()) do
				if normalisoi(hahmo.Name) == nimi then return hahmo.Name, nimi == kertojaNimi end
			end
			return nil, false
		end
	end
	-- Audion PUHUJA:-merkintä tarkoittaa hahmoa, jos sitä ei rajata hahmot-listalla.
	return puhuja:sub(1, 1):upper() .. puhuja:sub(2):lower(), nimi == kertojaNimi
end

local function kohdeNimi(viite)
	if type(viite) == "string" then return viite end
	if type(viite) == "table" and type(viite.nimi or viite.Name) == "string" then
		return viite.nimi or viite.Name
	end
	if typeof(viite) == "Instance" then return viite.Name end
	return nil
end

local function onLavaste(viite, nimi)
	local tyyppi = type(viite) == "table" and (viite.tyyppi or viite.className) or nil
	if tyyppi == "BasePart" or tyyppi == "Model" then return true end
	local olio = typeof(viite) == "Instance" and viite or nil
	if not olio and type(nimi) == "string" and workspace and workspace.FindFirstChild then
		olio = workspace:FindFirstChild(nimi, true)
	end
	return olio and (olio:IsA("BasePart") or olio:IsA("Model") and not olio:FindFirstChildOfClass("Humanoid")) or false
end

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
		table.insert(lista, { nimi = nimi, alku = alku, teksti = tostring(label or nimi), arvo = arvo,
			puhuja = type(arvo) == "table" and arvo.puhuja or nil })
	end
	table.sort(lista, function(a,b) return a.alku == b.alku and a.nimi < b.nimi or a.alku < b.alku end)
	local out = { "-- Äänen kohtausrunko: muuta merkkien aikoja, kamerarivit seuraavat mukana.",
		"return {", "\tasetukset = { aloitaMustasta = false, pystyruutu = true, merkit = {" }
	for _, r in ipairs(lista) do
		local arvo = type(r.arvo) == "table"
			and ("{ alku = %.6f, loppu = %.6f, teksti = %q%s }"):format(r.alku, r.arvo.loppu or r.alku, r.teksti,
				r.puhuja and (", puhuja = %q"):format(r.puhuja) or "")
			or ("%.6f"):format(r.alku)
		table.insert(out, ("\t\t[%q] = %s,"):format(r.nimi, arvo))
	end
	table.insert(out, "\t} },\n\ttapahtumat = {")
	local edellinenRajaus, samaRajaus, tavallisia = nil, 0, 0
	for i, r in ipairs(lista) do
		local puhujaHahmo, kertoja = puhujanHahmo(r.puhuja, opt)
		local aihe = ensimmainenOsuma(r.teksti, opt.kohteet)
		local aiheNimi = kohdeNimi(aihe)
		local kohde = puhujaHahmo or aiheNimi or opt.hahmo or "Kettu"
		local esineKuva = not puhujaHahmo and aiheNimi and onLavaste(aihe, aiheNimi)
		local sanatRivilla = {}
		for sana in r.teksti:lower():gmatch("[%w_]+") do sanatRivilla[sana] = true end
		local rajaus = "puoli"
		for _, sana in ipairs(sanat.toiminta or {}) do if sanatRivilla[sana] then rajaus = "laaja" break end end
		for _, sana in ipairs(sanat.tunne or {}) do if sanatRivilla[sana] then rajaus = "lahi" break end end
		if esineKuva then rajaus = "insertti" end
		table.insert(out, "\t\t-- " .. r.teksti:gsub("[\r\n]", " "))
		local loppu = type(r.arvo)=="table" and r.arvo.loppu or (lista[i+1] and lista[i+1].alku)
		local yhdista = opt.yhdistaLyhyet == true and i>1 and loppu and loppu-r.alku<1.2
		if yhdista then
			table.insert(out, "\t\t-- Jatkuu edellisessä kuvassa: @" .. r.nimi)
		else
			if opt.kameraliike == false then
				-- Täsmälleen vanha tuloste, myös seuraa=true ja rajauksen etusijajärjestys.
					table.insert(out, ("\t\t{ t = %q, kamera = { kohde = %q, rajaus = %q, seuraa = true } },")
						:format("@" .. r.nimi, kohde, rajaus))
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
					if putki >= 3 and rajaus ~= "insertti" then
					if rajaus == "lahi" or rajaus == "laaja" then rajaus = "puoli" else rajaus = "lahi" end
					putki = rajaus == edellinenRajaus and samaRajaus + 1 or 1
				end
				edellinenRajaus, samaRajaus = rajaus, putki
					table.insert(out, ("\t\t{ t = %q, kameramalli = %q, kamera = { kohde = %q, rajaus = %q } },")
						:format("@" .. r.nimi, malli, kohde, rajaus))
			end
		if opt.elava==true and loppu and loppu-r.alku>1.5 then
			table.insert(out,("\t\t{ t = %q, hahmo = %q, ele = \"nyokkaa\" },"):format("@"..r.nimi.."+0.3",opt.hahmo or "Kettu"))
			table.insert(out,("\t\t{ t = %q, hahmo = %q, ele = false },"):format("@"..r.nimi.."+1.2",opt.hahmo or "Kettu"))
			end
		end
		-- Uudet ilmeet ovat opt-in vanhoille puhujattomille kohtausrungoille.
		if opt.ilmeet ~= false and (opt.ilmeet == true or opt.kohteet ~= nil or r.puhuja ~= nil) then
			local ilme = ensimmainenOsuma(r.teksti, sanat.ilmeet)
			if type(ilme) == "string" and ilme ~= "" then
				table.insert(out, ("\t\t{ t = %q, hahmo = %q, ilme = %q },")
					:format("@" .. r.nimi, puhujaHahmo or opt.hahmo or "Kettu", ilme))
			end
		end
		if opt.suu ~= false and ((puhujaHahmo and not kertoja) or (kertoja and opt.kertojaSuu == true))
			and loppu and loppu > r.alku
			and r.teksti:match("%S") then
			table.insert(out, ("\t\t{ t = %q, hahmo = %q, suu = %.3f },")
				:format("@" .. r.nimi, puhujaHahmo or opt.hahmo or "Kettu", loppu-r.alku))
		end
	end
	table.insert(out, "\t},\n}\n")
	return table.concat(out, "\n")
end

return A
