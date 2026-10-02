-- Edit Command Bar, TYHJÄ testiplace (Elokuva-moduulit asennettu).
-- Arkistokoe siirtää kaikki Lavaste*-kansiot, joten älä aja valmiin videon placessa.
assert(not game:GetService("RunService"):IsRunning(), "Aja Editissä")
for _, o in ipairs(workspace:GetChildren()) do
	assert(not o.Name:match("^Lavaste") and o.Name ~= "Hahmot" and o.Name ~= "Rekvisiitta", "Käytä tyhjää testiplacea")
end
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local SS = game.ServerStorage
assert(not SS:FindFirstChild("Video_Era3") and not SS:FindFirstChild("Video_Era3Osat"), "Testiarkisto on jo olemassa")
local L = T.rakentaja("Lavaste_Era3A")
local B = T.rakentaja("Lavaste_Era3B")
local lattia = L:osa("Lattia",Vector3.new(30,1,30),CFrame.new(0,999.5,0))
local piilo = L:osa("Piilotettu",Vector3.new(4,1,4),CFrame.new(0,1002,0))
piilo:SetAttribute("Piilossa",true)
local eiTormaa = L:osa("Koriste",Vector3.new(4,1,4),CFrame.new(0,1003,0),nil,nil,{tormays=false})
local rek = T.kansio("Rekvisiitta")
local roska = Instance.new("Part")
roska.Name,roska.Size,roska.CFrame,roska.Anchored,roska.Parent = "Roska",Vector3.new(4,1,4),CFrame.new(0,1001,0),true,rek
local p = T.piste("Era3Piste",Vector3.new(0,1003,0))
assert(math.abs(p.Position.Y-1000.1) < 0.001,"Piilo/koriste/rekvisiitta nosti pisteen")
local a = L:osa("SamaNimi",Vector3.new(1,1,1),CFrame.new(10,1001,0))
B:osa("SamaNimi",Vector3.new(1,1,1),CFrame.new(15,1001,0))
local E = T.elokuva()
assert(#E.C.nimiosumat("SamaNimi") == 2,"Nimikaksoiskappale puuttuu")
assert(E.C.etsiOsa("Lavaste_Era3A/SamaNimi") == a,"Polku ei valitse oikeaa osaa")
local n,viestit = E.tarkista({tapahtumat={{t=0,osa="SamaNimi",piilota=true}}},true)
assert(n==0 and table.concat(viestit,"\n"):find("löytyy 2 kertaa",1,true),"Kaksoisnimen pitää olla varoitus, ei virhe")
local hahmot = T.kansio("Hahmot")
for _, nimi in ipairs({"Kettu","Aiti"}) do
	local f = Instance.new("Model")
	f.Name,f.Parent=nimi,hahmot
end
local ark = T.arkistoi("Era3")
assert(L.malli.Parent==ark and B.malli.Parent==ark,"Kaikkia Lavaste*-malleja ei arkistoitu")
local muu = Instance.new("Folder")
muu.Name,muu.Parent="Kasintehty",ark
T.palautaArkistosta("Era3")
assert(L.malli.Parent==workspace and B.malli.Parent==workspace and muu.Parent==workspace,"Tuntematon arkistolapsi katosi")
assert(not SS:FindFirstChild("Video_Era3"),"Tyhjä arkisto jäi")
ark = T.arkistoi("Era3Osat")
T.palautaArkistosta("Era3Osat",{lavasteet={"Lavaste_Era3A"},hahmot={"Kettu"}})
assert(L.malli.Parent==workspace and B.malli.Parent==ark,"Valikoiva lavastepalautus")
assert(workspace.Hahmot:FindFirstChild("Kettu") and ark.Hahmot:FindFirstChild("Aiti"),"Valikoiva hahmopalautus")
local ennen = #ark:GetChildren()
local ok = pcall(T.palautaArkistosta,"Era3Osat") -- nykyinen Hahmot ei ole tyhjä
assert(not ok and B.malli.Parent==ark and #ark:GetChildren()==ennen,"Konflikti siirsi vain osan arkistosta")
assert(ark.Parent==SS,"Ei-tyhjä arkisto tuhottiin")
print("ERÄ 3 EDIT OK: pistealusta, nimet/polut, kaikki Lavaste*, tuntematon arkistolapsi, valikoiva palautus ja atominen ristiriitatarkistus")
