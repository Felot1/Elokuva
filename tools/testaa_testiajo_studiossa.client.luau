-- Play, oikea Kettu testilavasteessa. Ohjaaja pois tämän kokeen ajaksi.
local T=require(game.ReplicatedStorage.Elokuva.Tyokalut)
local E=require(game.ReplicatedStorage.Elokuva)
local data={asetukset={aloitaMustasta=false,kuvatarkastus=false},tapahtumat={
	{t=0,kamera={kohde="Kettu",rajaus="puoli",kehys=true}},
	{t=1,hahmo="Kettu",poosi="osoita_ylos"},
	{t=3,hahmo="Kettu",poosi=false},
}}
local raportti=T.testiajo(data,{0.3,1.3,3.3})
assert(raportti:find("t=0.300",1,true) and raportti:find("t=3.300",1,true),raportti)
assert(raportti:find("paa9:16=",1,true) and raportti:find("korkeus=",1,true),raportti)
assert(math.abs(E.C.aika()-3.3)<0.01,"Viimeinen kuva ei jäänyt oikeaan aikaan")
print(T.tormaysvahti(data,0,3.5))
assert(math.abs(E.C.aika()-3.5)<0.05,"Vahti ei päättynyt oikeaan aikaan")
print("ERÄ 4 PLAY OK; R-uudelleenlatauksen lähdemuutos testataan erikseen Ohjaajalla")
