-- Oikeat Kamera- ja Ilmaisu-moduulit; matemaattiset tyypit ja kyselypalvelu ovat testituplia.
-- Tämä varmistaa rajapäätökset, ei Robloxin törmäysgeometriaa tai visuaalista animaatiota.
local V = {}
V.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X*v.X + v.Y*v.Y + v.Z*v.Z) end
	if k == "Unit" then return v / v.Magnitude end
	return V[k]
end
local function vec(x, y, z) return setmetatable({ X=x or 0, Y=y or 0, Z=z or 0 }, V) end
function V.__add(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function V.__sub(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function V.__unm(a) return vec(-a.X,-a.Y,-a.Z) end
function V.__mul(a,b)
	if type(a)=="number" then a,b=b,a end
	if type(b)=="table" then return vec(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
	return vec(a.X*b,a.Y*b,a.Z*b)
end
function V.__div(a,b) return a*(1/b) end
function V:Dot(b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end
function V:Cross(b) return vec(self.Y*b.Z-self.Z*b.Y,self.Z*b.X-self.X*b.Z,self.X*b.Y-self.Y*b.X) end
local Vector3 = { new=vec, zero=vec(), yAxis=vec(0,1,0) }
local CF = {}; CF.__index = CF
local function frame(p, axis, angle)
	return setmetatable({ Position=p or vec(), axis=axis or vec(0,1,0), angle=angle or 0,
		LookVector=vec(0,0,-1), RightVector=vec(1,0,0), UpVector=vec(0,1,0) }, CF)
end
function CF:ToAxisAngle() return self.axis,self.angle end
function CF.__mul(a,b)
	if b.X then return a.Position+b end
	return frame(a.Position+b.Position,b.axis,a.angle+b.angle)
end
function CF.__add(a,b) return frame(a.Position+b,a.axis,a.angle) end
function CF:PointToObjectSpace(p) return p-self.Position end
local CFrame = { new=function(x,y,z) return frame(type(x)=="table" and x or vec(x,y,z)) end,
	fromAxisAngle=function(axis,angle) return frame(vec(),axis,angle) end,
	lookAt=function(p,target) local cf=frame(p) cf.LookVector=(target-p).Unit return cf end }
CFrame.identity=frame()
local running, live, count = false, 0, 0
local function eq(a,b,label) assert(a==b,label..": "..tostring(a).." ~= "..tostring(b)) count+=1 end
local function near(a,b,label) assert(math.abs(a-b)<1e-6,label) count+=1 end
local Enum = { RaycastFilterType={ Include=1, Exclude=2 }, PartType={ Ball=1 } }
local OverlapParams = { new=function() return {} end }
local RaycastParams = { new=function() return {} end }
local Instance = { new=function()
	live+=1
	return { Destroy=function(self) self.Parent=nil live-=1 end }
end }
local function part(name,trans,pos)
	return { Name=name, Transparency=trans or 0, LocalTransparencyModifier=0, Position=pos or vec(), CFrame=frame(pos),
		IsA=function(_,name) return name=="BasePart" end, GetFullName=function() return name end,
		GetAttribute=function() return nil end }
end
local floor=part("Lattia")
local solid=part("Betoni")
local glass=part("Lasi",0.7)
local overlaps, allBlocked = {}, false
local cam={ CFrame=frame(vec(0,1005,-5)), FindFirstChild=function() return nil end }
local markerA,markerB=part("Kaytetty",0,vec(20,1005,0)),part("EiKaytossa",0,vec(30,1005,0))
local folders={ Kamerat={ FindFirstChild=function(_,n) return n=="Kaytetty" and markerA or n=="EiKaytossa" and markerB or nil end } }
local workspace = {
	GetPartBoundsInRadius=function(_,pos) return allBlocked and {solid} or overlaps end,
	GetPartsInPart=function(_,query,op) return op.FilterDescendantsInstances end,
	Raycast=function(_,p,d)
		if d.Y<0 and p.Y>=1000 and p.Y+d.Y<=1000 then
			local t=(1000-p.Y)/d.Y
			return { Instance=floor, Position=p+d*t, Normal=vec(0,1,0), Distance=d.Magnitude*t }
		end
	end,
	FindFirstChild=function(_,n) return folders[n] end,
}
local game={ GetService=function(_,name)
	return name=="RunService" and { IsRunning=function() return running end } or {}
end }
local function warn() end
local K = (function()
-- KAMERA
end)()
local I = (function()
-- ILMAISU
end)()
local Q = (function()
-- KUVATARKASTUS
end)()
local Keho = (function()
-- KEHO
end)()
local actors={}
local C={ cam=cam, asetukset={}, kansio=function(n) return folders[n] end, kun=function() end,
	parametrit=function() end, rekisteroi=function() end, tarkistaja=function() end,
	hahmo=function(n) return actors[n] end, juuri=function(m) return m.root end,
	hahmonMitat=function() return 6,1000 end }
K.init(C)

local axis=vec(0.2,0.8,0.4)
local pose=frame(vec(1,2,3),axis,math.rad(150))
local limited,changed=I.rajaaKierto(pose,math.rad(100))
near(math.deg(limited.angle),100,"150 astetta rajautuu 100:aan")
eq(limited.axis,axis,"kiertoakseli säilyy")
eq(changed,true,"ylitys tunnistetaan")
near(limited.Position.Y,2,"nivelen sijainti säilyy")
local small=frame(vec(),axis,math.rad(70))
eq(I.rajaaKierto(small,math.rad(100)),small,"sallittu poosi säilyy")

overlaps={solid}
eq(K.sisalla(vec()),solid,"kiinteä este havaitaan")
eq(live,0,"Edit-tarkistus poistaa apuosan")
overlaps={glass}
local hit,transparent=K.sisalla(vec())
eq(hit,nil,"lasi ei ole kiinteä este")
eq(transparent,glass,"lasi ilmoitetaan erikseen")
running=true
K.sisalla(vec())
eq(live,1,"ajossa apuosaa käytetään uudelleen")
K.sisalla(vec())
eq(live,1,"apukysely ei monistu")
running=false
K.sisalla(vec())
eq(live,0,"Edit-tilaan ei jää kyselyosaa")
overlaps={}
near(K.lattiaraja(vec(0,1003,0)),1000.5,"kohteen lattiaraja")
local good=frame(vec(-6,1005,-5))
eq(K.turvallinen(good,1000.5),good,"toimiva kuva muistetaan")
eq(K.turvallinen(frame(vec(-0.1,998.7,1.4)),1000.5),good,"lattianalainen tyhjä tila käyttää edellistä kuvaa")

local originalInside=K.sisalla
K.sisalla=function(p) return p.X==10 and solid or nil end
eq(K.turvallinen(frame(vec(10,1005,0)),1000.5),good,"kiinteä este käyttää edellistä kuvaa")
K.sisalla=originalInside
for i,n in ipairs({"A","B"}) do
	local p=vec(i==1 and -6 or 2,1003,0)
	local head={Position=p+vec(0,2,0)}
	actors[n]={root={Position=p,CFrame=frame(p)},FindFirstChild=function(_,name) return name=="Head" and head or nil end}
end
local group=K.laske({kohde={"A","B"}})
assert(group and group.Position.Y>=1000.5,"ryhmäkuva pysyy lattian yläpuolella") count+=1
allBlocked=true
eq(K.laske({kohde={"A","B"}}),nil,"umpinainen geometria palauttaa nil ilman assertia")
allBlocked=false
local visited={}
K.sisalla=function(p) visited[p.X]=true return solid end
local warnings={}
K.tarkistaKamerat({{ev={kamera="Kaytetty"}},{ev={rata={"Kaytetty"}}}},function(s) table.insert(warnings,s) end)
eq(visited[20],true,"käytetty kamera tarkistetaan")
eq(visited[30],nil,"käyttämätöntä kameraa ei tarkisteta")
eq(#warnings,1,"rata ja kamera eivät monista tarkistusta")

local projection=frame(vec())
local head={CFrame=frame(vec(0,0,-10)),Position=vec(0,0,-10),Size=vec(2,2,2)}
eq(Q.paaKuvassa(head,projection,70),true,"pää mahtuu 9:16-kuvaan")
head.CFrame=frame(vec(4,0,-10))
eq(Q.paaKuvassa(head,projection,70),false,"9:16-reunasta leikkautuva pää havaitaan")
eq(Q.projisoi(vec(0,0,1),projection,70),nil,"kameran takana oleva pää ei ole kuva-alassa")
head.CFrame=frame(head.Position)
local actor={Name="A",FindFirstChild=function(_,n) return n=="Head" and head or nil end}
local callbacks={}
local shotTime=3
C.aika=function() return shotTime end
C.kun=function(n,fn) callbacks[n]=fn end
C.hahmot=function() return {actor} end
C.cam.CFrame,C.cam.FieldOfView=projection,70
C.Kamera={nakyvaOsuma=function() return nil end}
Q.init(C)
callbacks.rivi({hahmo="A",ilme="shokki"})
local observed=Q.tarkista({kuvakohteet={"A"}})
eq(#observed,1,"poispäin katsovan hahmon ilmeestä huomautetaan")
eq(observed[1]:find("ilme ei näy",1,true)~=nil,true,"kasvojen suuntavaroitus")
C.Kamera.nakyvaOsuma=function() return {Instance=solid} end
observed=Q.tarkista({kuvakohteet={"A"}})
eq(#observed,2,"näkyvyyseste ja kasvojen suunta raportoidaan erikseen")
C.Kamera.nakyvaOsuma=function(_,d) return d.X>0.1 and {Instance=solid} or nil end
observed=Q.tarkista({kuvakohteet={"A"}})
eq(observed[1]:find("osittain peitossa",1,true)~=nil,true,"vapaa keskipiste ei peitä kasvojen kulmien estettä")
C.Kamera.nakyvaOsuma=function() return nil end
shotTime=9.3
eq(#Q.tarkista({kuvakohteet={"A"}},9),0,"kolmen sekunnin ilme ei varoita yhdeksän sekunnin kuvassa")
shotTime=8
callbacks.rivi({hahmo="A",ilme="shokki"})
shotTime=9.3
eq(#Q.tarkista({kuvakohteet={"A"}},9),1,"sekunti ennen leikkausta annettu ilme kuuluu otokseen")
head.Transparency,head.LocalTransparencyModifier=0,0
local background={Name="Nukke_1",FindFirstChild=function() return head end}
folders.Hahmot={GetChildren=function() return {actor,background} end}
local _, inferred=Q.tarkista({},9)
eq(#inferred,1,"vain äskettäin toiminut hahmo päätellään kohteeksi")
eq(inferred[1],"A","taustanukke ohitetaan")
shotTime=10.1
local _, stale=Q.tarkista({},10)
eq(#stale,0,"yli kaksi sekuntia vanha hahmorivi ei riitä pääkohteeksi")
workspace.Raycast=function(_,p,d) return math.abs(p.X)>1 and {Instance=solid} or nil end
eq(Keho.este(vec(),vec(0,0,-10),0,{}),nil,"keskisäde mahtuu kasvin ohi")
eq(Keho.este(vec(),vec(0,0,-10),0,{},1.5),solid,"hahmon leveys paljastaa kasviin osuvan reitin")
local seat=part("Tuoli_Istuin",0,vec(1.49,1.5,0))
seat.Size=vec(3,0.4,3)
local exitRight=Keho.istuimenVierus(seat,vec(1.49,3,0),1.5)
near(exitRight.X-seat.Position.X,3.3,"nousupaikka jättää puolileveyden ja 0.3 nastaa reunan jälkeen")
near(exitRight.Y,3,"nousupaikka säilyttää seisomakorkeuden")
local exitLeft=Keho.istuimenVierus(seat,vec(-4,3,0),2)
near(exitLeft.X-seat.Position.X,-3.8,"leveä hahmo poistuu alkuperäiselle puolelle")
seat.GetAttribute=function() return nil end
near(Keho.istuimenEtaisyys(seat,vec(0,3,0)),1.49,"istuin alle 1,5 nastan päässä kelpaa")
eq(Keho.istuimenEtaisyys(seat,vec(-0.01,3,0)),nil,"tasan 1,5 nastaa ei sovita viereiseen tuoliin")
eq(Keho.istuimenEtaisyys(seat,vec(0,8,0)),nil,"eri kerroksen istuinta ei valita")
seat.Name="Betonipalkki"
eq(Keho.istuimenEtaisyys(seat,vec(0,3,0)),nil,"satunnainen tukiosa ei ole nimetty istuin")

C.aika=function() return 1 end
C.Kamera.nakyvaOsuma=function() return nil end
local prop=part("Lamppu",0,vec(0,0,-8))
prop.Parent=true
prop.LocalTransparencyModifier=0
prop.GetPivot=function() return frame(prop.Position) end
prop.GetDescendants=function() return {{IsA=function(_,n) return n=="Light" end,Enabled=true}} end
Q.irrotettu(prop,{})
eq(#Q.jatkuvuus(),0,"irrotuskuva ei ole myöhempi otos")
callbacks.leikkaus({})
local continuation=Q.jatkuvuus()
eq(#continuation,1,"irrotettu esine havaitaan myöhemmässä kuvassa")
eq(continuation[1]:find("valo on päällä",1,true)~=nil,true,"päälle jäänyt valo nimetään")
prop.Position=vec(1,0,-8)
eq(Q.jatkuvuus()[1]:find("eri paikassa",1,true)~=nil,true,"näkyvän rekvisiitan siirtymä havaitaan")
Q.nostettu(prop)
eq(#Q.jatkuvuus(),0,"uudelleen käteen otettu esine poistuu irrotusseurannasta")
Q.irrotettu(prop,{piilota=true})
eq(#Q.jatkuvuus(),0,"piilotettua irrotusta ei seurata")
local hidden=part("Piilo_A",1,vec(0,0,-8))
folders.Pisteet={GetDescendants=function() return {hidden} end}
eq(#Q.jatkuvuus(),1,"näkyvä piilopiste varoittaa vaikka marker on läpinäkyvä")
C.Kamera.nakyvaOsuma=function() return {Instance=solid} end
eq(#Q.jatkuvuus(),0,"seinän takainen piilopiste ei varoita")
local decal={Texture="alku",Parent=true}
local value={Value="rbxassetid://123",IsA=function(_,n) return n=="StringValue" end}
local classic={Name="Johtaja",FindFirstChild=function(_,n)
	if n=="Head" then return {FindFirstChildOfClass=function() return decal end} end
	if n=="ElokuvaIlmeet" then return {FindFirstChild=function(_,k) return k=="shokki" and value or nil end} end
end}
eq(I.klassinenIlme(classic,"shokki"),true,"klassisen ilmeen kartta löytyy")
eq(decal.Texture,"rbxassetid://123","klassinen ilme vaihtaa decal-kuvan")
eq(I.klassinenIlme(classic,"suru"),false,"puuttuva decal-kartta ei esitä toimivansa")
I.palautaKlassiset()
eq(decal.Texture,"alku","uudelleenkäynnistys palauttaa alkuperäisen kasvon")
local LP=(function()
-- LAVASTEPAKETTI
end)()
local markers={}
local function marker(n,p)
	local o=markers[n] or {Name=n,attributes={}}
	o.Position=p
	o.SetAttribute=function(_,k,v) o.attributes[k]=v end
	markers[n]=o
	return o
end
local blocked=false
local packageC={K={LAVASTEPAKETIT={kauppakeskus={0,0}}},kansio=function() return nil end,
	Kamera={sisalla=function() return blocked and solid or nil end,nakyvaOsuma=function() return nil end,tarkistaKamerat=function() end},
	Kuvatarkastus={paaKuvassa=function() return true end}}
local packageSeat=part("Istuin")
packageSeat.GetFullName=function() return "Workspace.Lavaste.Lavaste_kauppakeskus.Ruokapiha_Tuoli_1.Istuin" end
packageSeat.SetAttribute=function() end
workspace.Lavaste={FindFirstChild=function() return {GetDescendants=function() return {packageSeat} end} end}
local existingSets={}
workspace.GetDescendants=function() return existingSets end
workspace.SetAttribute=function() end
local lightingOption
local packageT={elokuva=function() return {C=packageC} end,valmisLavaste=function(_,opt) lightingOption=opt.valaistus return "valmis" end,
	v3=function(p) return p end,piste=marker,kamera=marker}
local built=LP.rakenna(packageT,"kauppakeskus",{paikka=vec(0,1000,0)})
eq(built.istuimet[1],"Lavaste/Lavaste_kauppakeskus/Ruokapiha_Tuoli_1/Istuin","gsub palauttaa yhden istuinpolun insertiin")
eq(lightingOption,nil,"tyhjä paikka saa oletusvalaistuksen")
existingSets={{Name="Lavaste_Mall",IsA=function(_,n) return n=="Model" end}}
local packageOptions={paikka=vec(0,1000,0)}
LP.rakenna(packageT,"kauppakeskus",packageOptions)
eq(lightingOption,false,"olemassa oleva videolavaste suojaa valaistuksen")
eq(packageOptions.valaistus,nil,"kutsujan asetusta ei muuteta")
LP.rakenna(packageT,"kauppakeskus",{valaistus="yo"})
eq(lightingOption,"yo","nimetty valaistus on tietoinen valinta")
eq(#built.kamerat,5,"paketissa viisi kamerakulmaa")
eq(#built.pisteet,3,"paketissa dialogi ja sisäänkäynti")
eq(markers.kauppakeskus_K_Laaja.attributes.ElokuvaGeometriaOK,true,"vapaa kamerapaikka hyväksytään")
local first=markers.kauppakeskus_K_Laaja
LP.rakenna(packageT,"kauppakeskus",{paikka=vec(0,1000,0)})
eq(markers.kauppakeskus_K_Laaja,first,"toistuva pakettiluonti käyttää samoja nimiä")
blocked=true
LP.rakenna(packageT,"kauppakeskus",{paikka=vec(0,1000,0)})
eq(first.attributes.ElokuvaGeometriaOK,false,"umpikujaa ei merkitä tarkistetuksi kameraksi")
workspace.Raycast=function(_,p) return math.abs(p.X-0.7)<0.11 and {Instance=solid} or nil end
eq(Keho.este(vec(),vec(0,0,-10),0,{},1.5),solid,"kapea este vanhojen kolmen säteen välissä havaitaan")
print("Turvarajat OK ("..count.." tarkistusta)")
