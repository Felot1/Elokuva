-- Testiplace: oikea Kettu, Ohjaaja pois, tämä LocalScript StarterPlayerScriptsiin.
local E = require(game.ReplicatedStorage.Elokuva)
local C = E.C
local m = assert(workspace:WaitForChild("Hahmot"):FindFirstChild("Kettu"),"Kettu puuttuu")
local r,hum=m.HumanoidRootPart,m:FindFirstChildOfClass("Humanoid")
local f = Instance.new("Folder")
f.Name,f.Parent="Lavaste_Liikekoe",workspace
local function osa(n,k,p)
	local o=Instance.new("Part")
	o.Name,o.Size,o.CFrame,o.Anchored,o.Parent=n,k,CFrame.new(p),true,f
	return o
end
osa("Lattia",Vector3.new(50,1,50),Vector3.new(0,999.5,0))
local esine=osa("Laatikko",Vector3.new(1,1,1),Vector3.new(4,1001,0))
esine.CanCollide=false
local alku=esine.CFrame
m:PivotTo(m:GetPivot()+Vector3.new(-r.Position.X,1000+hum.HipHeight+r.Size.Y/2-r.Position.Y,-r.Position.Z))
local kohtaus={asetukset={aloitaMustasta=false,kuvatarkastus=false,askelNopeus=8,reitinhaku=false},tapahtumat={
	{t=0,kamera={kohde="Kettu",rajaus="laaja"}},
	{t=0,hahmo="Kettu",pitele="Lavaste_Liikekoe/Laatikko",asento="vyotaro",kasi="auto"},
	{t=1,hahmo="Kettu",irrota=true,pudota=true},
	{t=2,osa="Lavaste_Liikekoe/Laatikko",nayta=true},
	{t=2,osa="Lavaste_Liikekoe/Laatikko",paikkaan=Vector3.new(5,1002,0),kaari=2,kesto=1,tyyli="Linear"},
	{t=3.3,osa="Lavaste_Liikekoe/Laatikko",paikkaan="Kettu.Kasi",kesto=0.4},
	{t=4,hahmo="Kettu",kavele=Vector3.new(8,1000,0),kesto=2,pehmea=false,kadet="rauhallinen",kaaret=false},
	{t=7,hahmo="Kettu",poosi=false},
}}
E.aja(kohtaus)
local id=C.ajoId
local function odota(s) C.odota(s); assert(id==C.ajoId,"Testi keskeytyi") end
odota(0.5)
assert(esine.Position.Y<m.Head.Position.Y-0.5,"Vyötäröesine peittää pään")
local kanta=esine.CFrame
odota(0.9)
assert(esine.LocalTransparencyModifier==1,"Pudotus ei piilottanut alkuperäistä")
local temp=workspace:FindFirstChild("ElokuvaTilapaiset")
local pudonnut=temp and temp:FindFirstChild("Laatikko")
assert(pudonnut and pudonnut.Position.Y<kanta.Position.Y-0.2,"Fysiikkaklooni ei pudonnut")
odota(1.1) -- t=2.5: kaaren puoliväli
assert(esine.Position.Y>1003,"Kaaren nousu puuttuu")
odota(0.6)
assert((esine.Position-Vector3.new(5,1002,0)).Magnitude<0.1,"paikkaan ei saavuta absoluuttista kohdetta")
odota(0.7)
assert((esine.Position-m.RightHand.Position).Magnitude<0.15,"Kettu.Kasi ei osunut käteen")
odota(1.2) -- t=5.0
local d=C.data(m)
assert(d.liike and math.abs(d.liike.jako-8)<0.001,"8 nastan askelsovitus puuttuu")
assert(math.abs(d.liikeNopeus/8-0.5)<0.08,"Animaation tavoitenopeus ei vastaa 4 nastaa/s / 8")
assert(d.kavelyAnim and math.abs(d.kavelyAnim.Speed-0.5)<0.08,"AnimationTrack.Speed ei vastaa toteutunutta liikettä")
assert(C.Ilmaisu.poosiNimi(m)=="kadet_rauhalliset","Rauhalliset kädet puuttuvat")
odota(1.3)
assert(not C.data(m).liike and C.Ilmaisu.poosiNimi(m)~="kadet_rauhalliset","Rauhallinen kävelypoosi jäi päälle")
E.aja({asetukset={aloitaMustasta=false},tapahtumat={{t=1,teksti="R-palautus"}}})
assert(esine.CFrame==alku and esine.LocalTransparencyModifier==0,"R ei palauttanut alkuperäistä esinettä")
print("ERÄ 3 PLAY OK: kantopaikka, pudotus, absoluuttinen/kaariliike, käsikohde, askelsovitus, rauhallisten käsien vapautus ja R")
