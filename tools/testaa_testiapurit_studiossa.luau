-- Edit Command Bar; luo vain Era4_Koe-kohtauksen ja poistaa sen lopuksi.
local RS=game.ReplicatedStorage
local T=require(RS.Elokuva.Tyokalut)
assert(not RS.Kohtaukset:FindFirstChild("Era4_Koe"),"Testinimi on varattu")
local m=T.kohtaus("Era4_Koe",'return {tapahtumat={{t=0,teksti="a.*"},{t=1,teksti="b"}}}')
local _,n=T.korvaa(m,"a.*","c%1") assert(n==1)
local ennen=m.Source
assert(not pcall(T.korvaa,m,'"c%1"','} virhe {'),"Rikkinäinen lähde hyväksyttiin")
assert(m.Source==ennen,"Virhe muutti alkuperäistä")
T.poistaRivit(m,function(ev) return ev.t==0 end)
T.lisaaRivit(m,2,{{t=2,teksti="lisä"},{t=3,osa="Laatikko",paikkaan=Vector3.new(1,2,3)}})
local k=m:Clone() local data=require(k) k:Destroy()
assert(#data.tapahtumat==3 and data.tapahtumat[1].t==1 and data.tapahtumat[3].paikkaan==Vector3.new(1,2,3))
T.runko("Era4_Koe",{{alku=0,loppu=2,teksti="Yksi"},{alku=2,loppu=2.5,teksti="Kaksi"}},{yhdistaLyhyet=true})
k=m:Clone() data=require(k) k:Destroy()
assert(#data.tapahtumat==1 and data.asetukset.merkit.Rivi_2.alku==2)
assert(type(T.pisteet())=="string" and type(T.nimet(data))=="string")
m:Destroy()
print("ERÄ 4 EDIT OK: tekstikorvaus, virheen esto, poisto, lisäys, suorat ajat, lyhyiden yhdistely ja raporttiapurit")
