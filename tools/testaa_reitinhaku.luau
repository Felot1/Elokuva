-- Oikea Keho: sekä rivikäsittelijä että Edit-tarkistus. PFS ja raycast ovat testituplia.
local V={}
V.__index=function(v,k)
	if k=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
	if k=="Unit" then return v/v.Magnitude end
	return V[k]
end
local function vec(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V) end
function V.__add(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function V.__sub(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function V.__mul(a,b) if type(a)=="number" then a,b=b,a end return vec(a.X*b,a.Y*b,a.Z*b) end
function V.__div(a,b) return a*(1/b) end
function V:Cross(b) return vec(self.Y*b.Z-self.Z*b.Y,self.Z*b.X-self.X*b.Z,self.X*b.Y-self.Y*b.X) end
function V:Dot(b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end
local Vector3={new=vec,zero=vec(),yAxis=vec(0,1,0),xAxis=vec(1,0,0)}
local RaycastParams={new=function() return {} end}
local Enum={RaycastFilterType={Exclude=1},PathStatus={Success=1},AnimationPriority={Movement=1}}
local task={spawn=function(f) f() end,defer=function(f) f() end}
local count=0
local function eq(a,b,n) assert(a==b,n..": "..tostring(a).." ~= "..tostring(b)) count+=1 end
local function same(a,b,n) assert((a-b).Magnitude<1e-6,n) count+=1 end
local obstacle={Name="Kasvi",Transparency=0,Position=vec(0,2,-5),Size=vec(1,4,1),
	GetFullName=function() return "Kasvi" end}
local mode,requests="kierto",{}
local odotettuSade=2
local PFS={CreatePath=function(_,agent)
	eq(agent.AgentRadius,odotettuSade,"hahmon leveydestä laskettu AgentRadius")
	eq(agent.AgentHeight,5,"sama AgentHeight")
	eq(agent.AgentCanJump,false,"sama AgentCanJump")
	eq(agent.WaypointSpacing,3,"sama WaypointSpacing")
	local path={Status=mode=="puuttuu" and 0 or 1}
	function path:ComputeAsync(a,b)
		table.insert(requests,{a,b})
		if mode=="virhe" then error("PFS-koevirhe") end
		local x=mode=="kapea" and -1 or -4
		self.points={{Position=a},{Position=vec(x,1,-3)},{Position=vec(x,1,-7)},{Position=b}}
		if mode=="viimekulma" then self.points[#self.points]=nil end
	end
	function path:GetWaypoints() return self.points end
	return path
end}
local game={GetService=function(_,n) return n=="PathfindingService" and PFS or {} end}
local workspace={FindFirstChild=function() end,GetDescendants=function() return {} end}
function workspace:Raycast(a,d)
	-- Tarkka säde yhden laatikon läpi: myös polun sivusäteet osuvat samaan geometriaan.
	local lo,hi=0,1
	for _,k in ipairs({"X","Y","Z"}) do
		local mn,mx=obstacle.Position[k]-obstacle.Size[k]/2,obstacle.Position[k]+obstacle.Size[k]/2
		if math.abs(d[k])<1e-9 then
			if a[k]<mn or a[k]>mx then return nil end
		else
			local t1,t2=(mn-a[k])/d[k],(mx-a[k])/d[k]
			lo,hi=math.max(lo,math.min(t1,t2)),math.min(hi,math.max(t1,t2))
			if lo>hi then return nil end
		end
	end
	return {Instance=obstacle}
end
local function warn() end
local Keho=(function()
-- KEHO
end)()
local root={Position=vec(0,3,0),Size=vec(2,2,1)}
local actor={Name="Kettu",root=root,FindFirstChild=function() end,FindFirstChildOfClass=function() return {HipHeight=2} end}
local data={}
local handlers={}
local points={Loppu=vec(0,0,-10),Alku2=vec(12,0,0),Loppu2=vec(12,0,-10)}
local C={asetukset={reitinhaku=true},K={KAVELYTYYLIT={}},ajoId=1,
	juuri=function(m) return m.root end,hahmot=function() return {actor} end,hahmo=function() end,
	hahmonMitat=function() return 5.5,0 end,etsi=function(n) return points[n] end,etsiOsa=function() end,
	paikka=function(p) return p end,lattia=function() return 0 end,data=function() return data end,
	peru=function() end,soita=function() return {Stop=function() end} end,aika=function() return 0 end,
	kun=function() end,rekisteroi=function() end,rekisteroiHahmo=function(n,fn) handlers[n]=fn end,
	parametrit=function() end,tarkistaja=function() end}
Keho.init(C)
local route=Keho.suunnitteleReitti
local seen={}
Keho.suunnitteleReitti=function(...)
	local list,d,y=route(...)
	table.insert(seen,table.clone(list))
	return list,d,y
end
local function inspect(ev,extra)
	local messages={}
	local list=extra or {}
	table.insert(list,{ev=ev})
	Keho.tarkistaReitit(list,function(s) table.insert(messages,s) end)
	return messages
end
local ev={t=6,hahmo="Kettu",kavele="Loppu",kaaret=false}
local messages=inspect(ev)
eq(#messages,0,"onnistunut leveä kiertopolku ei varoita alkuperäisestä suorasta")
local edit=seen[#seen]
handlers.kavele(actor,ev,1,1,1)
eq(#requests,2,"Edit ja ajo käyttävät molemmat PathfindingServiceä")
same(requests[1][1],requests[2][1],"sama ComputeAsync-alku")
same(requests[1][2],requests[2][2],"sama ComputeAsync-loppu")
eq(#edit,#data.liike.pisteet,"sama välipisteiden määrä Editissä ja ajossa")
for i,p in ipairs(edit) do same(p,data.liike.pisteet[i],"sama polun piste "..i) end
same(root.Position,vec(0,3,0),"Edit ei liikuta hahmoa")
mode="kapea"
messages=inspect(ev)
eq(#messages,1,"PFS-polun keskilinja mahtuu mutta hahmon leveys osuu kasviin")
eq(messages[1]:find("reitinhaun polku",1,true)~=nil,true,"varoitus koskee laskettua polkua")
eq(messages[1]:find("todennäköisesti",1,true),nil,"oikeaa osumaa ei peitetä oletuksella")
mode="puuttuu"
messages=inspect(ev)
eq(#messages,1,"puuttuva polku ei monista samaa osumaa")
eq(messages[1]:find("ei löytänyt polkua",1,true)~=nil,true,"puuttuva polku varoittaa")
mode="virhe"
eq(#inspect(ev),1,"PFS-virhe varoittaa eikä kaada tarkistusta")
mode="kierto"
local calls=#requests
messages=inspect({t=6,hahmo="Kettu",kavele="Loppu",reitinhaku=false})
eq(#requests,calls,"rivikohtainen false ohittaa reitinhaun")
eq(#messages,1,"ilman reitinhakua suora osuma varoittaa")
C.asetukset.reitinhaku=false
eq(#inspect(ev),1,"asetusten false ohittaa reitinhaun")
eq(#requests,calls,"ei palvelukutsua asetusten ollessa false")
eq(#inspect({t=6,hahmo="Kettu",kavele="Loppu",esteet=true}),0,"esteet=true ottaa reitinhaun käyttöön asetuksen false yli")
C.asetukset.reitinhaku=true
eq(#inspect({t=6,hahmo="Kettu",kavele="Loppu2"},{{ev={t=0,hahmo="Kettu",siirra="Alku2"}}}),0,
	"ennakkoarvio aloittaa aiemman siirron kohdalta")
same(root.Position,vec(0,3,0),"ennakkoarvio ei siirrä oikeaa juurta")
eq(#inspect({t=6,hahmo="Kettu",kavele="Loppu2"},{{ev={t=0,hahmo="Kettu",hyppaa=3,kohde="Alku2",kesto=0.6}}}),0,
	"hyppykohde on seuraavan reitin lähtö eikä vanha juuren sijainti")
-- E-haaran kaarisovitus käyttää tätä samaa jatkovaihetta sekä Editissä että ajossa.
if Keho.reitinKaaret then
	local curved={t=6,hahmo="Kettu",kavele="Loppu",kaaret=1.2}
	eq(#inspect(curved),0,"todellinen kaarisovitus säilyttää vapaan kierron")
	local editCurve=seen[#seen]
	handlers.kavele(actor,curved,1,1,1)
	eq(#editCurve>3,true,"E:n todellinen kaarisovitus lisää välipisteitä")
	eq(#editCurve,#data.liike.pisteet,"kaarta ei soviteta ajossa kahdesti")
	for i,p in ipairs(editCurve) do same(p,data.liike.pisteet[i],"sama kaaren piste "..i) end
end
local postprocess=0
Keho.reitinKaaret=function(_,list) postprocess+=1 return list end
inspect(ev)
handlers.kavele(actor,ev,1,1,1)
eq(postprocess,2,"mahdollinen kaarisovitus ajetaan sekä tarkistuksessa että liikkeessä")
C.asetukset.reitinhaku=false
obstacle.Position=vec(0,2,-5)
messages=inspect(ev)
eq(messages[1]:find("VARTALO",1,true)~=nil,true,"keskelle vartaloa osuva reitti on VARTALO")
obstacle.Position=vec(1.7,2,-5)
messages=inspect(ev)
eq(messages[1]:find("KÄSI",1,true)~=nil,true,"vain hahmon leveyden reuna osuu: KÄSI")
C.asetukset.reitinhaku=true
obstacle.Position=vec(0,2,-5)
odotettuSade=3
actor.FindFirstChild=function(_,n)
	if n=="UpperTorso" then return {Size=vec(2,2,1)} end
	if n=="RightUpperArm" then return {Size=vec(0.8,2,0.8)} end
end
mode="viimekulma"
local viime=Keho.suunnitteleReitti(actor,"Loppu",{kaaret=false},1,1,{alku=vec(0,3,0),jalat=0})
eq(#viime,3,"viimeistä PFS-kiertokulmaa ei korvata kohteella")
same(viime[2],vec(-4,3,-7),"PFS:n viimeinen kulma säilyy")
same(viime[3],vec(0,3,-10),"varsinainen päätepiste lisätään")
print("Reitinhaku OK ("..count.." tarkistusta)")
