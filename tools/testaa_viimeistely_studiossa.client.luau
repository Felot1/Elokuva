-- Play, oikea Kettu testiplacessa, Ohjaaja pois. Tarkasta myös kuvat silmällä.
local E=require(game.ReplicatedStorage.Elokuva)
local C=E.C
local m=assert(workspace.Hahmot:FindFirstChild("Kettu"))
local r,hum=m.HumanoidRootPart,m:FindFirstChildOfClass("Humanoid")
local f=Instance.new("Folder") f.Name="Lavaste_Era5Play" f.Parent=workspace
local function osa(n,k,p,parent)
	local o=Instance.new("Part") o.Name=n o.Size=k o.CFrame=CFrame.new(p) o.Anchored=true o.Parent=parent or f return o
end
osa("Lattia",Vector3.new(80,1,80),Vector3.new(0,999.5,0))
m:PivotTo(m:GetPivot()+Vector3.new(-r.Position.X,1000+hum.HipHeight+r.Size.Y/2-r.Position.Y,-r.Position.Z))
local tavoite=osa("KatseKohde",Vector3.one,Vector3.new(0,1003,12))
tavoite.CanCollide=false
local kasa=Instance.new("Folder") kasa.Name="Irtotavarat" kasa.Parent=f
local alut={}
for i=1,6 do local p=osa("Esine"..i,Vector3.one,Vector3.new(-8,1001+i,0),kasa) alut[p]=p.CFrame end
local data={asetukset={aloitaMustasta=false,laatu=2,katseNopeus=180,kuvatarkastus=true},tapahtumat={
	{t=0,kamera={kohde="Kettu",rajaus="laaja",kehys=true}},
	{t=0,hahmo="Kettu",poosi="katsoo_puhelinta"},
	{t=1,hahmo="Kettu",poosi=false},
	{t=1.2,hahmo="Kettu",kaanny="Lavaste_Era5Play/KatseKohde",katse="Lavaste_Era5Play/KatseKohde",kesto=1},
	{t=2.3,hahmo="Kettu",reaktio="hiki",reaktiotyyli="sarjakuva2d"},
	{t=3,lumivyory="Lavaste_Era5Play/Irtotavarat",kohde="Kettu",kesto=1.2},
	{t=5,hahmo="Kettu",katse=false},
}}
E.aja(data)
local id=C.ajoId
local neck=m:FindFirstChild("Neck",true)
local edellinen,maxNopeus=nil,0
local yhteys=game:GetService("RunService").PostSimulation:Connect(function(dt)
	if id~=C.ajoId or C.aika()>2.3 then return end
	if edellinen and dt>0 then
		local _,a=(edellinen.Rotation:Inverse()*neck.Transform.Rotation):ToAxisAngle()
		maxNopeus=math.max(maxNopeus,math.deg(math.abs(a))/dt)
	end
	edellinen=neck.Transform
end)
C.odota(2.4) yhteys:Disconnect()
assert(maxNopeus<=181,"Kaulan kulmanopeus ylittää 180°/s: "..maxNopeus)
print("Kaulan suurin nopeus",maxNopeus)
C.odota(2.3) -- t=4.7; viimeinen porrastettu lento on päättynyt.
local havainnot,nimet,paatelty=C.Kuvatarkastus.tarkista({})
assert(paatelty and #nimet==1,"Hiljainen kuva ei löytänyt yhtä varakohdetta")
for _,h in ipairs(havainnot) do assert(h:sub(1,5)=="INFO:","Päätelty kohde tuotti varoituksen") end
local temp=workspace:FindFirstChild("ElokuvaTilapaiset")
for p in pairs(alut) do
	assert(p.LocalTransparencyModifier==1)
	local klooni=temp and temp:FindFirstChild(p.Name)
	assert(klooni and klooni.Anchored and not klooni.CanCollide,"Lentokasa puuttuu")
	assert(math.abs(klooni.Position.Y-1000.5)<0.1,"Esine ei jää lattialle")
	assert((Vector3.new(klooni.Position.X,0,klooni.Position.Z)-Vector3.new(r.Position.X,0,r.Position.Z)).Magnitude>=3,"Esine jäi hahmon sisään")
end
E.aja({asetukset={aloitaMustasta=false},tapahtumat={{t=0,teksti="Palautus"}}})
for p,cf in pairs(alut) do assert(p.CFrame==cf and p.LocalTransparencyModifier==0,"R ei palauta esineitä") end
print("ERÄ 5 PLAY OK: kaulan nopeus, lumivyöryn lennot/kasa ja R. Tarkista puhelinpoosi ja 2D-merkki kuvista.")
