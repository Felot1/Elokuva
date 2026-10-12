-- Puhdas kuvarytmi ei vaadi Roblox Studion peliajoa.
-- Ajo: korvaa alla oleva -- OHJAUS tiedoston Ohjaustarkistus.luau sisallolla
-- tilapaiseen Luau-testikopioon (ks. projektin tools/testaa_ajoitus.mjs -malli).
local vektorinMetataulu = {}
local function vek(x,y,z)
	return setmetatable({X=x,Y=y,Z=z},vektorinMetataulu)
end
vektorinMetataulu.__sub = function(a,b) return vek(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vektorinMetataulu.__index = function(a,nimi)
	if nimi == "Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
	return nil
end
-- Robloxin typeof(Vector3) tarvitsee offline-testiymparistossa oman tuplan.
local vanhaTypeof = typeof
local typeof = function(x)
	if type(x) == "table" and getmetatable(x) == vektorinMetataulu then return "Vector3" end
	return vanhaTypeof(x)
end
local Ohjaus = (function()
-- OHJAUS
end)()
local ajettu = 0
local A, B = {Name="A"}, {Name="B"}
local RAJAUS = {
	erlahi={h=.2}, lahi={h=.36}, puoli={h=.62}, amerikkalainen={h=.85},
	koko={h=1.3}, laaja={h=2.6}, erlaaja={h=5.5},
}
local C = {
	Kamera={RAJAUS=RAJAUS},
	K={TYYLIPOHJAT={foxblox={
		liikeOsuus=.5, samaRajausMax=2, staattinenMax=3, koukku=2, lyhytMediaani=1,
	}}},
	asetukset={fov=70},
	onKameranvaihto=function(e)
		return e.hahmo == nil and (e.kamera ~= nil or e.seuraa ~= nil or e.seuranta ~= nil
			or e.kiertaa ~= nil or e.rata ~= nil or e.whipPan ~= nil or e.katso ~= nil)
	end,
	hahmot=function(nimi)
		if nimi == "A" then return {A} elseif nimi == "B" then return {B} end
		return {}
	end,
}
local function rivit(...)
	local out={}
	for _, ev in ipairs({...}) do table.insert(out, {ev=ev}) end
	return out
end
local function viestit(lista, kesto, pohja)
	return Ohjaus.kuvarytmi(C, lista, kesto, pohja)
end
local function sisaltaa(out, sana)
	for _, viesti in ipairs(out) do
		if string.find(viesti,sana,1,true) then return true end
	end
	return false
end
local function testi(nimi, funktio)
	local ok, virhe=pcall(funktio)
	assert(ok, nimi..": "..tostring(virhe))
	ajettu+=1
end

testi("mediaani_ja_liikeosuus", function()
	local o=viestit(rivit(
		{t=0,kamera={kohde="A",rajaus="puoli"},pushIn=.2},
		{t=1,kamera={kohde="A",rajaus="lahi"}},
		{t=3,kamera={kohde="B",rajaus="koko"},kaariajo=20}
	),5)
	assert(string.find(o[1],"KUVARYTMI:",1,true)==1)
	assert(sisaltaa({o[1]},"3 otosta"))
	assert(sisaltaa({o[1]},"mediaani 2.00 s"))
	assert(sisaltaa({o[1]},"liike 2/3 (67 %"))
end)

testi("drift_elo_kasivara_zoomi_eivat_ole_liiketta", function()
	local o=viestit(rivit(
		{t=0,kamera={kohde="A",rajaus="puoli"},drift=.5},
		{t=4,kamera={kohde="A",rajaus="lahi"},kameraElo=.7,kasivara=.3,heilunta=3,zoomi=1.4}
	),8)
	assert(sisaltaa({o[1]},"liike 0/2 (0 %"))
	assert(sisaltaa(o,"liikeosuus"))
	assert(sisaltaa(o,"otos 4.00 s ilman tarkoituksellista"))
end)

testi("drift_false_vapauttaa_staattisen_estoa", function()
	local o=viestit(rivit(
		{t=0,kamera={kohde="A",rajaus="puoli"},drift=false},
		{t=4,kamera={kohde="A",rajaus="lahi"},drift=false}
	),9)
	assert(sisaltaa({o[1]},"liike 0/2 (0 %"))
	assert(not sisaltaa(o,"otos 4.00 s ilman tarkoituksellista"))
	assert(not sisaltaa(o,"ylittaa tyylipohjan"))
end)

testi("seuraa_vaatii_liikkuvan_nakyman_kohdehahmon", function()
	local o=viestit(rivit(
		{t=0,kamera={kohde="A",rajaus="puoli",seuraa=true}},
		{t=1,hahmo="B",juokse="P1"},
		{t=2,kamera={kohde="A",rajaus="lahi",seuraa=true}},
		{t=3,hahmo="A",kavele="P2"}
	),4)
	assert(sisaltaa({o[1]},"liike 1/2 (50 %"))
end)

testi("vain_kohdehahmon_hyppy_kelpuuttaa", function()
	local o=viestit(rivit({t=0,kamera={kohde="A",rajaus="puoli",seuraa=true}},
		{t=.2,hahmo="A",hyppaa=3}),2)
	assert(sisaltaa({o[1]},"liike 1/1 (100 %"))
end)

testi("ilman_seurantaa_kuvattu_kavely_ei_ole_kameraliiketta", function()
	local o=viestit(rivit({t=0,kamera={kohde="A",rajaus="puoli"}},
		{t=.2,hahmo="A",kavele="P1"}),2)
	assert(sisaltaa({o[1]},"liike 0/1 (0 %"))
end)

testi("myohempi_kamera_liikerivi_lasketaan_samaan_otokseen", function()
	local o=viestit(rivit({t=0,kamera={rajaus="puoli"}},
		{t=.4,pushIn=.2},
		{t=2,kamera={rajaus="lahi"},drift=false}),4)
	assert(sisaltaa({o[1]},"liike 1/2 (50 %"))
end)

testi("kolmas_sama_rajaus_varoittaa", function()
	local o=viestit(rivit(
		{t=0,kamera={rajaus="puoli"},pushIn=.2},
		{t=1,kamera={rajaus="puoli"},kaariajo=20},
		{t=2,kamera={rajaus="puoli"},pullOut=.3}
	),3)
	assert(sisaltaa(o,"sama rajaus 'puoli' 3 kertaa"))
end)

testi("tuntematon_katkaisee_rajausputken", function()
	local o=viestit(rivit(
		{t=0,kamera={rajaus="puoli"},pushIn=.2},
		{t=1,kamera={rajaus="puoli"},pushIn=.2},
		{t=2,kamera={rajaus="ei_ole"},pushIn=.2},
		{t=3,kamera={rajaus="puoli"},pushIn=.2}
	),4)
	assert(not sisaltaa(o,"sama rajaus"))
end)

testi("kameraosan_h_laskenta_ja_kuvakohteet_lista", function()
	local d = 5 * .62 / (2 * math.tan(math.rad(70)/2))
	local osat = {
		K1 = {Position=vek(0,0,0), IsA=function(_,laji) return laji == "BasePart" end},
		A = {Position=vek(0,0,d)},
	}
	C.etsiMika = function(nimi) return osat[nimi] end
	C.paikka = function(olio) return olio.Position end
	local o = viestit(rivit(
		{t=0,kamera="K1",kuvakohteet={"A"},pushIn=.2},
		{t=1,kamera="K1",kuvakohteet={"A"},pullOut=.2},
		{t=2,kamera="K1",kuvakohteet={"A"},kaariajo=10}
	),3)
	assert(sisaltaa(o,"sama rajaus 'puoli' 3 kertaa"))
	-- Tuntematon kameraosa rajaa myos saman putken keskella.
	local eiKohdetta = viestit(rivit(
		{t=0,kamera="K1",kuvakohteet={"A"},pushIn=.2},
		{t=1,kamera="EiKameraa",kuvakohteet={"A"},pullOut=.2},
		{t=2,kamera="K1",kuvakohteet={"A"},kaariajo=10}
	),3)
	assert(not sisaltaa(eiKohdetta,"sama rajaus"))
end)

testi("pov_ja_yli_ovat_oma_rajaus", function()
	local o=viestit(rivit(
		{t=0,kamera={pov="A",kohde="B"},pushIn=.2},
		{t=1,kamera={yli="B",kohde="A"},pullOut=.3},
		{t=2,kamera={pov="A",kohde="B"},pushIn=.2}
	),3)
	assert(not sisaltaa(o,"sama rajaus"))
end)

testi("huippu_ja_koukku_varoittavat", function()
	local o=viestit(rivit(
		{t=0,kamera={rajaus="puoli"},drift=false},
		{t=2,kamera={rajaus="puoli"},huippu=true,drift=false}
	),4)
	assert(sisaltaa(o,"huippuhetken rajaus"))
	assert(sisaltaa(o,"huippuhetkesta puuttuu"))
	assert(sisaltaa(o,"koukku 0-2"))
end)

testi("hahmon_ele_riittaa_koukkuun_ei_liikeosuuteen", function()
	local o=viestit(rivit(
		{t=0,kamera={rajaus="puoli"}},
		{t=.2,hahmo="A",ele="osoita"}
	),3)
	assert(not sisaltaa(o,"koukku 0-2"))
	assert(sisaltaa({o[1]},"liike 0/1 (0 %"))
end)

testi("ensikosketus_erlahi_ja_ei_huippua_info", function()
	local o=viestit(rivit({t=0,kamera={rajaus="erlahi"},pushIn=.2},
		{t=.2,kamera={rajaus="puoli"},pullOut=.2}),1)
	assert(sisaltaa(o,"INFO: ensikosketus"))
	assert(sisaltaa(o,"INFO: huippuhetkea"))
	assert(sisaltaa(o,"INFO: otosten mediaani"))
end)

testi("tyylipohjan_rajoja_kaytetaan", function()
	local o=viestit(rivit(
		{t=0,kamera={rajaus="puoli"},pushIn=.2},
		{t=2,kamera={rajaus="lahi"}}
	),4,{liikeOsuus=.6,staattinenMax=1,samaRajausMax=2,koukku=2,lyhytMediaani=3})
	assert(sisaltaa(o,"alle tyylipohjan 60%"))
	assert(sisaltaa(o,"otos 2.00 s ilman tarkoituksellista"))
	assert(sisaltaa(o,"INFO: otosten mediaani"))
end)

testi("huippu_hahmorivilla_saa_saman_rajauksen_varoituksen", function()
	local o=viestit(rivit({t=0,kamera={rajaus="lahi"},pushIn=.2},
		{t=1,kamera={rajaus="lahi"}},
		{t=1.5,hahmo="A",ilme="suru",huippu=true}),3)
	assert(sisaltaa(o,"huippuhetken rajaus"))
	assert(sisaltaa(o,"huippuhetkesta puuttuu"))
	assert(not sisaltaa(o,"INFO: huippuhetkea"))
end)

print("KUVARYTMI TESTIT OK ("..ajettu.." tapausta)")
