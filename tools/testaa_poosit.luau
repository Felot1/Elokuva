-- Oikeat Ilmaisu/Keho/Kirjasto; matriisit ja palvelut ovat testituplia.
-- Testaa FK-matematiikan ja kerrostuksen, ei Robloxin Motor6D-simulaatiota.
local V = {}
V.__index = function(v,k)
	if k=="Magnitude" then return math.sqrt(v:Dot(v)) end
	if k=="Unit" then return v/v.Magnitude end
	return V[k]
end
local function v(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V) end
function V.__add(a,b) return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function V.__sub(a,b) return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function V.__unm(a) return a*-1 end
function V.__mul(a,b) if type(a)=="number" then a,b=b,a end return v(a.X*b,a.Y*b,a.Z*b) end
function V.__div(a,b) return a*(1/b) end
function V:Dot(b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end
local Vector3={new=v,zero=v(),xAxis=v(1,0,0),yAxis=v(0,1,0),zAxis=v(0,0,1)}
local F, frame = {}, nil
frame=function(p,r) return setmetatable({Position=p or v(),r=r or {1,0,0,0,1,0,0,0,1}},F) end
F.__index=function(a,k)
	local r=a.r
	if k=="Rotation" then return frame(v(),r) end
	if k=="RightVector" then return v(r[1],r[4],r[7]) end
	if k=="UpVector" then return v(r[2],r[5],r[8]) end
	if k=="LookVector" then return v(-r[3],-r[6],-r[9]) end
	return F[k]
end
function F:VectorToWorldSpace(p)
	local r=self.r
	return v(r[1]*p.X+r[2]*p.Y+r[3]*p.Z,r[4]*p.X+r[5]*p.Y+r[6]*p.Z,r[7]*p.X+r[8]*p.Y+r[9]*p.Z)
end
function F.__mul(a,b)
	if getmetatable(b)==V then return a.Position+a:VectorToWorldSpace(b) end
	local r={}
	for i=0,2 do for j=1,3 do
		r[i*3+j]=a.r[i*3+1]*b.r[j]+a.r[i*3+2]*b.r[j+3]+a.r[i*3+3]*b.r[j+6]
	end end
	return frame(a*b.Position,r)
end
function F:Inverse()
	local r=self.r
	local out=frame(v(),{r[1],r[4],r[7],r[2],r[5],r[8],r[3],r[6],r[9]})
	out.Position=out:VectorToWorldSpace(-self.Position)
	return out
end
function F:PointToObjectSpace(p) return self:Inverse()*p end
function F:Lerp(b,t) assert(t==0 or t==1,"Testissä vain valmiit poosit") return t==0 and self or b end
local CFrame={identity=frame(),new=function(x,y,z) return frame(type(x)=="table" and x or v(x,y,z)) end}
function CFrame.Angles(x,y,z)
	local c,s=math.cos,math.sin
	return frame(v(),{1,0,0,0,c(x),-s(x),0,s(x),c(x)})
		*frame(v(),{c(y),0,s(y),0,1,0,-s(y),0,c(y)})
		*frame(v(),{c(z),-s(z),0,s(z),c(z),0,0,0,1})
end
function CFrame.lookAt(p,look) assert(look.X==p.X and look.Y==p.Y and look.Z<p.Z) return frame(p) end
local Color3={new=v,fromRGB=v}
local NumberRange={new=function() return {} end}
local Enum={EasingDirection={Out=1,InOut=2},RaycastFilterType={Include=1,Exclude=2}}
local RaycastParams={new=function() return {} end}
local task={defer=function(fn) fn() end}
local game={GetService=function() return {} end}
local function warn(s) error(s) end
local workspace={SetAttribute=function() end,GetChildren=function() return {} end,
	Raycast=function(_,p) return {Position=v(p.X,1,p.Z),Normal=v(0,1,0)} end}
local K=(function()
-- KIRJASTO
end)()
local I=(function()
-- ILMAISU
end)()
local B=(function()
-- KEHO
end)()
local hooks,objects,models,datat={},{},{},{}
local C={K=K,Ilmaisu=I,asetukset={},hahmoData=datat,ajoId=1,
	kun=function(n,fn) hooks[n]=hooks[n] or {} table.insert(hooks[n],fn) end,
	parametrit=function() end,rekisteroi=function() end,rekisteroiHahmo=function() end,tarkistaja=function() end,
	juuri=function(m) return m.root end,data=function(m) return datat[m] end,
	laatu=function() return 1 end,aika=function() return 0 end,peru=function() end,lopetaAnim=function() end,
	lerpCF=function(a,b,t) return a:Lerp(b,t) end,
	tween=function(fn,_,b) fn(b) return {} end,
	kansio=function(n) return n=="Hahmot" and {GetChildren=function() return models end} or nil end}
I.init(C) B.init(C)
local count=0
local function ok(e,msg) assert(e,msg) count+=1 end
local function near(a,b,msg) ok(math.abs(a-b)<1e-8,msg..": "..tostring(a).." / "..tostring(b)) end
local function same(a,b,msg)
	near((a.Position-b.Position).Magnitude,0,msg.." paikka")
	for k=1,9 do near(a.r[k],b.r[k],msg.." kierto "..k) end
end
local function model()
	local m={Name="Ilmassa",Parent=true,root={CFrame=CFrame.new(6,120,-6),Parent=true},parts={}}
	function m:IsA(n) return n=="Model" end
	function m:GetChildren() return {} end
	function m:GetDescendants() return {} end
	function m:FindFirstChild(n) return self.parts[n] end
	function m:FindFirstChildOfClass() end
	for key,n in pairs(I.OSAT) do
		local pos=v()
		if key=="vartalo" or key=="paa" then pos=v(0,1,0)
		elseif key:find("Olka") then pos=v(key:sub(1,1)=="o" and 1.1 or -1.1,0.6,0)
		elseif key:find("Kyynar") or key:find("Ranne") or key:find("Polvi") then pos=v(0,-0.7,0)
		elseif key:find("Lonkka") then pos=v(key:sub(1,1)=="o" and 0.5 or -0.5,-0.5,0) end
		local j={Transform=CFrame.identity,C0=CFrame.new(pos),C1=CFrame.identity,Parent=true,IsA=function(_,c) return c=="Motor6D" end}
		local data={FindFirstChildOfClass=function() end,Name=n,Size=key=="vartalo" and v(2,1.698,1) or v(0.8,0.7,0.6),CFrame=m.root.CFrame,
			FindFirstChild=function(_,name) return name==I.NIVELET[key] and j or nil end}
		-- Ainoa sallittu poosikirjoitus on nivelen Transform. Vanha alkukuva kaatuu tähän.
		m.parts[n]=setmetatable({},{__index=data,__newindex=function(_,k) error("Osakirjoitus: "..n.."."..k) end})
	end
	datat[m]={nopeudet={}}
	table.insert(models,m)
	return m
end
-- Tallennettu oikeista PR #20:n (2d9192f) Kirjasto/Ilmaisu-moduuleista samalla
-- yllä määritellyllä matriisi- ja rigituplalla. Ei käyttäjän avatarien Studio-mittaus.
local pr20={
 ylpea={0,0,0,1.054892899363,0.473763667713,0.115293179921,-1.054892899363,0.473763667713,0.115293179921},
 osoita_itseaan={0,0,0,0.426938497687,1.159741876397,-0.614474394089,-1.1,0.2,0},
 kadet_poskille={0,0,0,0.947417628478,1.666985340040,-0.237556334244,-0.942295949768,1.658102817927,-0.235955938297},
 nayttaa_lihaksia={0,0,0,1.504167216782,2.229718127455,0.107586395485,-1.504167216782,2.229718127455,0.107586395485},
 kadet_lanteille={0,0,0,1.054211832161,0.476459947152,0.078561675194,-1.054211832161,0.476459947152,0.078561675194},
 istuu={0,-0.75,0,1.224908873930,-0.017896682213,-0.950851075500,-1.224908873930,-0.017896682213,-0.950851075500},
 istuu_rento={0,-0.75,0,1.148325448968,-0.520336553271,-0.241716839444,-1.148325448968,-0.520336553271,-0.241716839444},
}
local m=model()
for nimi,arvot in pairs(pr20) do
 local cf=I.fk(I.rigi(m),I.laske(m,nimi).T)
 for i,key in ipairs({"lantio","oRanne","vRanne"}) do
  near((cf[key].Position-v(arvot[i*3-2],arvot[i*3-1],arvot[i*3])).Magnitude,0,"PR20 FK "..nimi.." / "..key)
 end
end
B.tallennaAlut()
local alku=m.root.CFrame
for _,t in ipairs({0.5,10,22}) do
	m.root.CFrame=CFrame.new(t*100,120-t,t)*CFrame.Angles(0,t,0)
	B.tallennaAlut() -- toistuva valmistelu ei korvaa raakaa alkutilaa
	for _,fn in ipairs(hooks.palauta) do fn() end
	B.palautaAlut()
	ok(m.root.CFrame==alku,"Palautus asettaa alkuperäisen CFramen täsmälleen: "..t)
end
local kulmat={oOlka={50,0,0},oKyynar={68,0,0},vOlka={50,0,0},vKyynar={68,0,0}}
local r=I.rigi(m)
local function asento(sailyta)
	I.poosi(m,"istuu",0)
	I.poosi(m,{vartalo={0,35,0},oRanne={25,0,0}},0)
	I.poosi(m,kulmat,0,nil,nil,nil,nil,nil,sailyta)
	I.alkukuva()
	local T={}
	for k,j in pairs(r.nivel) do T[k]=j.Transform end
	return T,I.fk(r,T)
end
local T,cf=asento(nil)
same(T.vartalo,CFrame.identity,"Vartalon aiempi kierto vapautuu oletuksena")
same(T.oRanne,CFrame.identity,"Ranteen aiempi kierto vapautuu oletuksena")
same(T.oOlka,CFrame.Angles(math.rad(50),0,0),"Eksplisiittinen olka ohittaa pohjan")
same(T.oKyynar,CFrame.Angles(math.rad(68),0,0),"Eksplisiittinen kyynärpää ohittaa pohjan")
same(T.lantio,CFrame.new(0,-0.75,0),"Istumapohjan lantio säilyy")
same(m.root.CFrame,alku,"Alkukuva ei kirjoita juurta eikä osia")
local saved,cfSaved=asento(true)
same(saved.vartalo,CFrame.Angles(0,math.rad(35),0),"sailyta=true säilyttää vartalon")
ok((cfSaved.oRanne.Position-cf.oRanne.Position).Magnitude>0.05,"Säilytys voi muuttaa käden paikkaa samoilla olka/kyynärkulmilla")
-- PR #20:n kirjaston kulmat, ei uuden toteutuksen laskemia odotusarvoja.
for _,n in ipairs({"istuu","istuu_rento"}) do
	local p=K.POOSIT[n]
	ok(p.oKasi==nil and p.vKasi==nil,n..": oletuksessa ei uutta käsi-IK:ta")
	near(p.oOlka[1],n=="istuu" and 25 or 4,n.." olka")
	near(p.oKyynar[1],n=="istuu" and 45 or 12,n.." kyynärpää")
	C.asetukset.poosiversio=2
	local uusi=I.laske(m,n)
	C.asetukset.poosiversio=nil
	local vanha=I.laske(m,n)
	ok(uusi~=vanha,"Poosiversion vaihto ei käytä väärää välimuistia")
end
local seat={CFrame=CFrame.new(6,1,-6),Position=v(6,1,-6),Size=v(3,0.3,3),Transparency=0,Name="Istuin",
	IsA=function(_,n) return n=="BasePart" end,GetAttribute=function() return true end}
local lantio=I.fk(r,I.laske(m,"istuu").T).lantio
local legacy=B.istuinPaikka(m,seat,"istuu",v(0,0,-1))
near(legacy.Y,1-lantio.Position.Y+r.koko.lantio.Y/2+0.03,"PR20 lantion alapinnan sovitus")
C.asetukset.istuinsovitus=2
local uusi=B.istuinPaikka(m,seat,"istuu",v(0,0,-1))
ok(math.abs(uusi.Y-legacy.Y)>0.05,"Uusi reisien sovitus vaatii asetuksen")
seat.Transparency=1
ok(B.istuimenEtaisyys(seat,v(6,3,-6))~=nil,"Versio 2 hyväksyy nimetyn näkymättömän istuimen")
C.asetukset.istuinsovitus=nil
ok(B.istuimenEtaisyys(seat,v(6,3,-6))==nil,"Oletus ei sovita uuteen näkymättömään tukiosaan")
print("Poosit ja palautus OK ("..count.." tarkistusta; ei Studio-simulaatio)")
