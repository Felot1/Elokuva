-- Edit: erillinen testiplace, ei tarvitse oikeaa rigiä.
local RS=game.ReplicatedStorage
local T=require(RS.Elokuva.Tyokalut)
assert(not workspace:FindFirstChild("Lavaste_Era5"),"Testinimi on varattu")
local L=T.rakentaja("Lavaste_Era5")
local p=L:osa("Naytto",Vector3.new(3,2,0.2),CFrame.new(0,1004,0),{10,10,10})
local teksti=L:teksti(p,"12:34",{hehku=true,fontti="GothamBold"})
assert(teksti.TextColor3==Color3.new(1,1,1) and teksti.Parent.PixelsPerStud==150 and teksti.Parent.LightInfluence==0)
p:SetAttribute("Tausta",true)
T.taustat(false,L.malli) assert(p.Transparency==1 and not p.CanQuery)
T.taustat(true,L.malli) assert(p.Transparency==0 and p.CanQuery)
local ulko=L:julkisivu("Ulko",Vector3.new(40,1000,0))
assert(ulko:FindFirstChild("Katto") and not ulko:FindFirstChild("Runko"),"Julkisivu on umpinainen tai katto puuttuu")
for i,n in ipairs({"tietokone","kuulokkeet","laukku","puhelin","laatikko","pelikonsoli"}) do
	local osat,ryhma=T.rekvisiitta(n,CFrame.new(i*8,1000,20),{nimi="Era5_"..n})
	for _,m in pairs(osat) do assert(m:IsA("Model") and m:FindFirstChild("Kahva",true)) end
	assert(not pcall(T.rekvisiitta,n,CFrame.new(),{nimi=ryhma.Name}),"Nimiristiriita korvasi esineen")
end
local osat=T.rekvisiitta("laatikko",CFrame.new(0,1000,10),{nimi="Era5_Jako"})
local ennen=osat.Laatikko.Runko.CFrame
local jaettu=T.jaaMalli(osat.Laatikko,{"Runko"})
assert(jaettu.Runko.PrimaryPart.CFrame==ennen,"Mallin jakaminen muutti maailman paikkaa")

local sidottu=Instance.new("Model") sidottu.Name="Sidottu" sidottu.Parent=L.malli
local a=Instance.new("Part") a.Name="A" a.Parent=sidottu
local b=Instance.new("Part") b.Name="B" b.Parent=sidottu
local w=Instance.new("WeldConstraint") w.Part0=a w.Part1=b w.Parent=a
assert(not pcall(T.jaaMalli,sidottu,{"A"}),"Rajat ylittävä weld hyväksyttiin")
assert(a.Parent==sidottu and b.Parent==sidottu and w.Parent==a,"Hylätty jako muutti mallia")
local lahde=T.runko({{alku=0,loppu=2,teksti="Hello"}},{elava=true})
assert(lahde:find('ele = "nyokkaa"',1,true) and lahde:find('ele = false',1,true))
local csv,vihjeet=T.elokuva().C.Aanilista.luo({tapahtumat={
	{t=0,aani="ding",pituus=0.5,ilme="shokki"}, {t=0.02,zoomi=1.4,kesto=0.2},
	{t=0.09,heilunta=1,kesto=0.8},{t=0.11,aaniVihje="seuraava"},
}})
assert(#vihjeet==2 and csv:find("0.000;0.890",1,true),csv)

local E=T.elokuva()
local C=E.C
local f=workspace:FindFirstChild("Hahmot") or Instance.new("Folder") f.Name="Hahmot" f.Parent=workspace
assert(not f:FindFirstChild("Era5_Klassinen"))
local m=Instance.new("Model") m.Name="Era5_Klassinen" m.Parent=f
local h=Instance.new("Part") h.Name="Head" h.Parent=m
local r=Instance.new("Part") r.Name="HumanoidRootPart" r.Position=Vector3.new(0,1003,0) r.Parent=m
local n,viestit=E.tarkista({asetukset={aloitaMustasta=false},tapahtumat={{t=0,hahmo=m.Name,ilme="shokki"}}},true)
assert(n==0 and table.concat(viestit):find("klassinen pää",1,true),"Klassisen pään varoitus puuttuu")
assert(T.ilmetuki(m.Name):find("EI TUKEA",1,true))
local K1=L:osa("K1",Vector3.one,CFrame.new(0,1005,10),{0,0,0})
local K2=L:osa("K2",Vector3.one,CFrame.new(0,1005,-10)*CFrame.Angles(0,math.pi,0),{0,0,0})
local rivit={ {ev={t=0,kamera=K1.Name}}, {ev={t=0,hahmo=m.Name,juokse=Vector3.new(10,1003,0),kesto=2}},
	{ev={t=0.2,hahmo=m.Name,poosi="osoita"}}, {ev={t=0.4,hahmo=m.Name,poosi="osoita_ylos"}}, {ev={t=1,kamera=K2.Name}} }
local ohje=table.concat(require(RS.Elokuva.Ohjaustarkistus).tarkista(C,rivit),"\n")
assert(ohje:find("180°",1,true) and ohje:find("poosin",1,true),ohje)
print("ERÄ 5 EDIT OK: tekstikontrasti, taustat, julkisivu, kuusi rekvisiittaa, jako, klassiset kasvot ja ohjausvaroitukset")
-- Jätetään nimetyt testiosat katsottaviksi. Poista ne tai käytä uutta testiplacea uusintaan.
