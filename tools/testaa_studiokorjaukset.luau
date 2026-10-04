-- Oikeat Lavaste/Keho/Tormaykset, palvelut ja korutiinikello testituplia.
local maara,nyt=0,0
local function eq(a,b,n) assert(a==b,n..": "..tostring(a).." ~= "..tostring(b)) maara+=1 end
local Enum={Material={Neon=1,SmoothPlastic=2},RaycastFilterType={Include=1,Exclude=2}}
local Vector3={xAxis={},yAxis={},zAxis={}}
local OverlapParams={new=function() return {} end}
local game={GetService=function() return {} end}
local tyot={}
local task={}
function task.spawn(fn)
	local th=coroutine.create(fn)
	local ok,s=coroutine.resume(th) assert(ok,s)
	if coroutine.status(th)~="dead" then table.insert(tyot,{th=th,t=nyt+s}) end
end
function task.defer(fn) fn() end
local function etene(t)
	nyt=t
	local vanhat=tyot tyot={}
	for _,j in ipairs(vanhat) do
		if j.t<=nyt then
			local ok,s=coroutine.resume(j.th) assert(ok,s)
			if coroutine.status(j.th)~="dead" then table.insert(tyot,{th=j.th,t=nyt+s}) end
		else table.insert(tyot,j) end
	end
end
local hooks,handlers,attrs,viestit={},{},{},{}
local function warn(s) table.insert(viestit,s) end
local workspace={
	GetDescendants=function() return {} end,FindFirstChild=function() end,
	GetAttribute=function(_,n) return attrs[n] end,SetAttribute=function(_,n,v) attrs[n]=v end,
}
local function objekti(n,luokka,parent)
	local o={Name=n,Parent=parent or workspace,Transparency=0,LocalTransparencyModifier=0,CanCollide=true}
	function o:IsA(c) return c==luokka or (luokka=="Part" and c=="BasePart") end
	function o:GetFullName() return self.Parent==workspace and self.Name or self.Parent:GetFullName().."."..self.Name end
	function o:GetDescendants() return {} end
	function o:GetChildren() return self.lapset or {} end
	function o:GetAttribute() return nil end
	function o:IsDescendantOf(p) return self.Parent==p end
	return o
end
local lamppu=objekti("Lamppu","Part")
lamppu.Material,lamppu.Color=1,"valkoinen"
local valo=objekti("Valo","Light",lamppu)
valo.Enabled,valo.Color,valo.Brightness=true,"valkoinen",1
lamppu.GetDescendants=function() return {valo} end
local C={K={},asetukset={},ajoId=1,kaynnissa=true,
	aika=function() return nyt end,odota=function(s) coroutine.yield(s) end,
	etsiOsa=function() return lamppu end,peru=function() end,
	kun=function(n,fn) hooks[n]=hooks[n] or {} table.insert(hooks[n],fn) end,
	parametrit=function() end,tarkistaja=function() end,
	rekisteroi=function(n,fn) handlers[n]=fn end,rekisteroiHahmo=function() end}
local L=(function()
-- LAVASTE
end)()
L.init(C)
handlers.valot({valot="Lamppu",valkkyy=2},1)
etene(0.3)
handlers.valot({valot="Lamppu",sammuta=true},1)
for i=4,30 do etene(i/10) end
eq(valo.Enabled,false,"välkyntä ei ohita myöhempää sammuta-riviä")
eq(lamppu.Material,2,"myös Neon jää sammuksiin")
handlers.valot({valot="Lamppu",valkkyy=1},1)
for i=31,45 do etene(i/10) end
eq(valo.Enabled,false,"välkyntä palauttaa alkuperäisen pois-tilan")
handlers.valot({valot="Lamppu",sytyta=true},1)
eq(lamppu.Material,1,"sytyta löytää myös sammutetun Neon-osan")
handlers.valot({valot="Lamppu",valkkyy=1},1)
for i=1,10 do etene(4.5) end
eq(#tyot>0,true,"pysäytetty kohtauskello ei kuluta välkyntää")
C.ajoId=2
handlers.valot({valot="Lamppu",sammuta=true},2)
etene(10)
eq(valo.Enabled,false,"vanha ajo ei sytytä uuden ajon valoja")

local G=(function()
-- TORMAYKSET
end)()
local Keho=(function()
-- KEHO
end)()
local f=objekti("Hahmot","Folder")
local a,b=objekti("A","Model",f),objekti("B","Model",f)
local ka,kb=objekti("RightHand","Part",a),objekti("LeftHand","Part",b)
ka.CanCollide,kb.CanCollide=false,false
a.lapset,b.lapset,f.lapset={ka},{kb},{a,b}
local selka,uusi,koriste=objekti("Selka","Part"),objekti("UusiEste","Part"),objekti("Koriste","Part")
koriste.CanCollide=false
local lisaa=false
function workspace:GetPartsInPart(p,op)
	if op.FilterType==Enum.RaycastFilterType.Include then return {p==ka and kb or ka} end
	return lisaa and {selka,koriste,uusi} or {selka,koriste}
end
workspace.FindFirstChild=function(_,n) return n=="Hahmot" and f end
C.kansio=function(n) return n=="Hahmot" and f end
C.juuri=function() return {} end
C.data=function() return {} end
C.asetukset={tormaysvahti=true,hahmoOsumat=true}
eq(#G.hahmoLavaste(a,{f}),1,"CanCollide=false-lavaste ohitetaan")
eq(#G.hahmoHahmo(a,f),1,"hahmon käsi havaitaan myös CanCollide=false")
hooks={}
Keho.init(C)
hooks.aloita[1]()
lisaa=true
for i=1,10 do nyt=10+i*0.11 Keho.tormaysvahti() end
local lav=attrs.ElokuvaTormaysraportti
eq(lav:find("Selka",1,true),nil,"alussa jo olemassa oleva pari ohitetaan")
eq(lav:find("Koriste",1,true),nil,"koriste ei päädy raporttiin")
eq(lav:find("UusiEste",1,true)~=nil,true,"uusi osuma raportoidaan")
local function riveja(s) local n=0 for _ in s:gmatch("[^\n]+") do n+=1 end return n end
eq(riveja(lav),2,"kahden hahmon uudet osumat yhdistetään yhdeksi riviksi per pari")
eq(riveja(attrs.ElokuvaHahmoOsumat),1,"hahmoparin molemmat kyselysuunnat yhdistetään")
eq(attrs.ElokuvaHahmoOsumat:find("näytteitä=10",1,true)~=nil,true,"osuman alku/loppu ja näytemäärä säilyvät")
print("Studiokorjaukset OK ("..maara.." tarkistusta)")
