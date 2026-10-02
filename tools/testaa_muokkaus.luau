local M=(function()
-- MUOKKAUS
end)()
local A=(function()
-- AJOITUS
end)()
local n=0
local function ok(v) n+=1 assert(v,"Tarkistus "..n) end
local s=[==[return { tapahtumat = {
-- { ei rivi
{t=0,teksti="}, {", kamera={kohde="Kettu"}},
{t=1,teksti=[=[ }, { ]=]} -- viimeinen ilman pilkkua
} }]==]
local r=M.rivit(s) ok(#r==2)
local uusi,k=M.korvaa(s,"}, {","%1.*") ok(k==2) ok(uusi:find("%1.*",1,true)~=nil)
local poistettu=M.poista(s,{[1]=true}) ok(#M.rivit(poistettu)==1)
local kaikki=M.poista(s,{true,true}) ok(#M.rivit(kaikki)==0)
local lisatty=M.lisaa(s,3,'{t=2,teksti="lisä"},\n') ok(#M.rivit(lisatty)==3)
ok(lisatty:find(']=]},',1,true)~=nil)
ok(#M.rivit(M.lisaa(kaikki,1,'{t=0},'))==1)
ok(not pcall(M.rivit,'return { tapahtumat = teeRivit() }'))
ok(not pcall(M.rivit,'return { tapahtumat = { rivi() } }'))
ok(not pcall(M.lisaa,s,5,'{}'))
local ajat={{alku=0,loppu=2,teksti="Pitkä"},{alku=2,loppu=2.5,teksti="Joo"},{alku=2.5,loppu=5,teksti="Pitkä taas"}}
local perus=A.runko(ajat)
local yhdistetty=A.runko(ajat,{yhdistaLyhyet=true})
local function laske(x) local _,c=x:gsub('kamera =','') return c end
ok(laske(perus)==3) ok(laske(yhdistetty)==2)
ok(yhdistetty:find('Joo',1,true)~=nil)
ok(not pcall(A.repliikkiMerkit,{{alku=2,loppu=1}}))
local elava=A.runko(ajat,{elava=true})
ok(elava:find('ele = "nyokkaa"',1,true)~=nil)
ok(not perus:find('ele = "nyokkaa"',1,true))
print("Muokkaus ja suorat repliikkiajat OK ("..n.." tarkistusta)")
