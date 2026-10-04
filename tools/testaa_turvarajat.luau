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
local Vector2={new=function(x,y) return {Magnitude=math.sqrt(x*x+y*y)} end}
local task={defer=function(fn) fn() end,spawn=function(fn) fn() end}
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
function CF:VectorToObjectSpace(v) return v end
function CF:VectorToWorldSpace(v) return v end
function CF:Lerp(b,t) return frame(self.Position+(b.Position-self.Position)*t,self.axis,self.angle+(b.angle-self.angle)*t) end
CF.__index=function(self,k) if k=="Rotation" then return frame(vec(),self.axis,self.angle) end return CF[k] end
local CFrame = { new=function(x,y,z) return frame(type(x)=="table" and x or vec(x,y,z)) end,
	fromAxisAngle=function(axis,angle) return frame(vec(),axis,angle) end,
	lookAt=function(p,target) local cf=frame(p) cf.LookVector=(target-p).Unit return cf end }
CFrame.identity=frame()
local running, live, count = false, 0, 0
local function eq(a,b,label) assert(a==b,label..": "..tostring(a).." ~= "..tostring(b)) count+=1 end
local function near(a,b,label) assert(math.abs(a-b)<1e-6,label) count+=1 end
local Enum = { EasingDirection={In="In",Out="Out",InOut="InOut"}, RaycastFilterType={ Include=1, Exclude=2 }, PartType={ Ball=1 } }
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
	if name=="TweenService" then return {GetValue=function(_,x) return x end} end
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
local C={ tyyli=function(x) return x end, suunta=function(x,default) return x or default end, cam=cam, asetukset={}, kansio=function(n) return folders[n] end, kun=function() end,
	parametrit=function() end, rekisteroi=function() end, tarkistaja=function() end,
	hahmo=function(n) return actors[n] end, juuri=function(m) return m.root end,
	hahmonMitat=function() return 6,1000 end }
K.init(C)

-- Uudet kameratoiminnot: päätepisteet, aikakäyrä ja vanha poiskytkentä.
near(K.elo({},{}),0,"uusi drift ei muuta vanhaa kohtausta")
near(K.elo({kameraElo=0.35},{}),0.35,"drift vaatii valinnan")
near(K.elo({elavakamera=true},{}),0.35,"vanha eksplisiittinen elavakamera säilyy")
near(K.elo({elavakamera=false},{}),0,"vanha false säilyy")
near(K.elo({kameraElo=0.8},{drift=false}),0,"otos ohittaa globaalin elon")
near(K.elo({kameraElo=0},{}),0,"globaali poiskytkentä")
near(K.edistyma(0,"Linear","In",{alku=0.2,loppu=2}),0,"ramppi alkaa nollasta")
near(K.edistyma(1,"Linear","In",{alku=0.2,loppu=2}),1,"ramppi saavuttaa kohteen")
near(K.edistyma(0.5,"Linear","In",{alku=0.2,loppu=2}),0.325/1.1,"ramppi integroi nopeuden")
local aa,bb=frame(vec()),frame(vec(10,0,0))
near(K.liukuCF(aa,bb,0,3).Position.Magnitude,0,"kaari alkaa lähtöpisteestä")
near(K.liukuCF(aa,bb,1,3).Position.X,10,"kaari päättyy kohteeseen")
near(K.liukuCF(aa,bb,0.5,3).Position.Y,3,"kaaren korkeus keskellä")
local alkuAvain={pushIn=0.2}
local uusiAvain=K.kameraAvaimet(alkuAvain)
eq(uusiAvain.liike,"tyonto","pushIn käyttää samaa liikerataa")
eq(alkuAvain.liike,nil,"normalisointi ei muuta kohtausdataa")
eq(K.kameraAvaimet({kaariajo=-30}).liike,"kaari_vasen","kaaren suunta")
near(K.liikeCF(frame(),{tapa="tyonto",alku=2,kesto=2,d0=10,maara=0.2},4).Position.Z,-2,"push-in loppuetäisyys")
local dollyD,dollyFov=K.dollyArvot(10,70,1.5,1)
near(dollyD,15,"dolly saavuttaa uuden etäisyyden")
near(dollyD*math.tan(math.rad(dollyFov)/2),10*math.tan(math.rad(70)/2),"dolly säilyttää kohdetason kuvakoon")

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
	local head={Position=p+vec(0,2,0),CFrame=frame(p+vec(0,2,0))}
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
eq(#stale,1,"hiljaisessa otoksessa käytetään näkyvää varakohdetta")
eq(stale[1],"A","varakohde säilyttää etualan hahmon")
shotTime=10.2
callbacks.rivi({hahmo="A",ilme="shokki"})
local info=Q.tarkista({},10)
eq(info[1]:sub(1,5),"INFO:","pääteltyjen kohteiden huomio on INFO")
local vanhaLook=head.CFrame.LookVector
head.CFrame.LookVector=vec(1,0,0)
eq(#Q.tarkista({kuvakohteet={"A"}},10),0,"profiili ei anna ilme-ei-näy-varoitusta")
head.CFrame.LookVector=vanhaLook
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
	local print=function() end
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
local curve=Keho.pehmennaReitti(vec(),{vec(0,0,-5),vec(5,0,-5)},1,function() return true end)
eq(#curve>2,true,"kulmaan syntyy pehmeä kaari")
near((curve[#curve]-vec(5,0,-5)).Magnitude,0,"kaari säilyttää päätepisteen")
local stoppedCurve=Keho.pehmennaReitti(vec(),{vec(0,0,-5),vec(5,0,-5)},1,function() return false end)
eq(#stoppedCurve,2,"esteellinen kaari hylätään")
near(Keho.matkaOsuus(0),0,"lähtö ei siirry")
near(Keho.matkaOsuus(1),1,"aikaan sidottu liike päättyy tarkasti")
near(Keho.matkaOsuus(0.5),0.5,"matkan puoliväli")
local faceValues={JawDrop=0.5,LeftInnerBrowRaiser=0.9,LeftEyeClosed=0.3}
local enhanced=I.vahvistaIlme(faceValues,true)
near(enhanced.JawDrop,0.7,"lasit vahvistavat suuta")
near(enhanced.LeftInnerBrowRaiser,1,"kulmakarvat rajautuvat arvoon yksi")
near(enhanced.LeftEyeClosed,0.3,"lasit eivät muuta silmien sulkemista")
near(faceValues.JawDrop,0.5,"vahvistus ei muuta kirjaston ilmedataa")
eq(I.vaihe("Anna")~=I.vaihe("Emma"),true,"samanpituiset nimet saavat eri idle-vaiheen")

local moveTime=0
local root=setmetatable({CFrame=frame(),Size=vec(2,2,1)}, {__index=function(t,k) if k=="Position" then return t.CFrame.Position end end})
local mover={Name="Kavelytesti",Parent=true,root=root,FindFirstChild=function() return nil end}
local md={}
local handlers,hooks={},{}
local moveC={asetukset={reitinhaku=false},K={KAVELYTYYLIT={}},hahmoData={[mover]=md},
	kun=function(n,fn) hooks[n]=fn end,parametrit=function() end,rekisteroi=function() end,tarkistaja=function() end,
	rekisteroiHahmo=function(n,fn) handlers[n]=fn end,juuri=function(m) return m.root end,data=function() return md end,
	etsi=function() return vec(10,0,0) end,paikka=function(p) return p end,hahmo=function() end,peru=function() end,
	aika=function() return moveTime end,hahmonMitat=function() return 5.5,0 end,
	soita=function() return {Stop=function() end} end,animNopeus=function(_,_,v) md.testinopeus=v end}
Enum.AnimationPriority={Movement=1}
Keho.init(moveC)
handlers.kavele(mover,{kavele="Loppu",kesto=2,askelNopeus=10},1,1,1)
moveTime=0.5 hooks.paivitys(0.5)
near(root.Position.X,1.5625,"pehmeä lähtö noudattaa kestoa")
near(md.testinopeus,1.5625/0.5/10,"askeltahti seuraa toteutunutta lähtönopeutta")
moveTime=1 hooks.paivitys(0.5)
near(root.Position.X,5,"kävely matkan puolivälissä")
moveTime=2 hooks.paivitys(1)
near(root.Position.X,10,"kävely saavuttaa päätepisteen annetussa kestossa")
eq(md.liike,nil,"valmis kävely vapauttaa liikkeen")
moveC.tween=function(fn,_,b) fn(b) return {} end
moveC.kansio=function() return nil end
I.init(moveC)
local weld={C1=frame(),Parent=true,IsA=function(_,n) return n=="Weld" end}
local glasses={Name="Sunglasses",IsA=function(_,n) return n=="Accessory" end,GetAttribute=function() end,
	FindFirstChild=function() return {FindFirstChild=function() return weld end} end}
local wearer={Name="Kettu",GetChildren=function() return {glasses} end}
I.lasitAlas(wearer,0.3)
near(weld.C1.Position.Y,-0.22,"lasit liukuvat alas")
I.lasitAlas(wearer,0.3)
near(weld.C1.Position.Y,-0.22,"lasit_alas ei kumuloi siirtymää")
hooks.palauta()
near(weld.C1.Position.Y,0,"R palauttaa lasit")

local rigidHandle={CFrame=frame()}
local attachment={Name="FaceCenterAttachment",CFrame=frame(vec(),vec(1,0,0),0.3),Parent=rigidHandle}
local headAttachment={CFrame=frame(),Parent={}}
local rc={Attachment0=attachment,Attachment1=headAttachment,IsA=function(_,n) return n=="RigidConstraint" end}
rigidHandle.FindFirstChild=function(_,n) return n=="AccessoryRigidConstraint" and rc or nil end
rigidHandle.FindFirstChildOfClass=function() return rc end
local rigidGlasses={Name="Black Sunglasses",IsA=glasses.IsA,GetAttribute=glasses.GetAttribute,
	FindFirstChild=function() return rigidHandle end}
local rigidWearer={Name="Kettu",GetChildren=function() return {rigidGlasses} end,
	FindFirstChild=function() return {CFrame=frame()} end}
I.lasitAlas(rigidWearer,0.3)
near(attachment.CFrame.Position.Y,0.22,"RigidConstraintin oma attachment nousee: Handle laskee")
near(attachment.CFrame.Position.Z,0.08,"lasien kiinnityssiirtymä tuo lasit eteen")
near(attachment.CFrame.angle,0.3,"kiinnityksen alkuperäinen kierto säilyy")
I.lasitAlas(rigidWearer,0.3)
near(attachment.CFrame.Position.Y,0.22,"RigidConstraintin toinen kutsu ei kumuloi")
hooks.palauta()
near(attachment.CFrame.Position.Y,0,"R palauttaa Handlen attachmentin")
rc.Attachment0,rc.Attachment1=headAttachment,attachment
I.lasitAlas(rigidWearer,0.3)
near(attachment.CFrame.Position.Y,0.22,"myös Attachment1 voi olla Handlen kiinnitys")
near(headAttachment.CFrame.Position.Y,0,"pään oma attachment säilyy")
hooks.palauta()

Enum.EasingDirection={Out=1,InOut=2}
moveC.laatu=function() return 1 end
moveC.Keho={pysayta=function() md.liike=nil end}
moveC.K.ELEET={jahmettyy={erikois="jahmettyy"},
	paniikkijuoksu={pituus=0.3,looppi=true,liikkeessa=true,{0,"paniikki_a",0.14},{0.15,"paniikki_b",0.14}},
	uusi={pituus=0.3,{0,"uusi",0.1}}}
local idle={Parent=nil,IsPlaying=true,Speed=1}
local scale=1
md.nopeudet={[idle]=1}
moveC.animNopeus=function(_,t,n) md.nopeudet[t]=n t.Speed=n*scale end
handlers.ele(mover,{ele="jahmettyy"})
near(idle.Speed,0,"jahmettyy pysäyttää Parent=nil-idlen")
handlers.ele(mover,{ele=false})
near(idle.Speed,1,"ele=false palauttaa Parent=nil-idlen nopeuden")
near(md.nopeudet[idle],1,"myös kellon käyttämä nopeus palautuu")
handlers.ele(mover,{ele="jahmettyy"})
handlers.ele(mover,{ele="jahmettyy"})
scale=0.5
handlers.ele(mover,{ele=false})
near(idle.Speed,0.5,"toistuva jäädytys vapautuu nykyiseen kelloskaalaan")
handlers.ele(mover,{ele="jahmettyy"})
hooks.palauta()
near(md.nopeudet[idle],1,"R vapauttaa myös jäädytetyn raidan")

local queued, poseCalls, releaseDuration = {},0,nil
moveC.viive=function(_,fn) table.insert(queued,fn) end
local originalPose,originalRelease=I.poosi,I.vapauta
I.poosi=function() poseCalls+=1 end
I.vapauta=function(m,kesto) releaseDuration=kesto originalRelease(m,kesto) end
md.liike={}
handlers.ele(mover,{ele="paniikkijuoksu"})
queued[1]()
eq(poseCalls,1,"paniikkiele alkaa liikkeessä")
md.liike=nil
hooks.paivitys(1/60)
near(releaseDuration,0.2,"paniikkiele vapautuu ensimmäisellä päivityksellä 0.2 sekunnissa")
for i=2,#queued do queued[i]() end
eq(poseCalls,1,"vanhat jonossa olevat paniikkipoosit eivät palauta käsiä ylös")
queued={} releaseDuration=nil md.liike={}
handlers.ele(mover,{ele="paniikkijuoksu"})
handlers.ele(mover,{ele="uusi"})
md.liike=nil
hooks.paivitys(1/60)
eq(releaseDuration,nil,"uusi ele ei peruunnu vanhan juoksun päättyessä")
-- Oikea juoksu ja Ilmaisun päivitys yhdessä: liike-tilaa ei nollata testistä.
local ilmePaivitys=hooks.paivitys
Keho.init(moveC)
local liikePaivitys=hooks.paivitys
workspace.Raycast=function() return nil end
moveC.laatu=function() return 2 end
moveC.tyyli=function(t) return t end
moveC.suunta=function(s,o) return s or o end
moveC.viive=function(s,fn) table.insert(queued,{aika=moveTime+s,fn=fn}) end
local vapautusAika,vapautukset
I.vapauta=function(m,kesto)
	vapautusAika=moveTime vapautukset+=1 releaseDuration=kesto originalRelease(m,kesto)
end
for _,pehmea in ipairs({true,false}) do
	for _,delta in ipairs({0.1,0.7,1.234567,3.31,8.713}) do
		queued={} poseCalls=0 releaseDuration=nil vapautusAika=nil vapautukset=0
		moveTime=18
		root.CFrame=frame(vec(1.2345,1003,2.71828))
		local kohde=vec(-1.5+delta,1003,0.1)
		moveC.etsi=function() return kohde end
		handlers.juokse(mover,{juokse="kauppakeskus_A",kesto=1.5,pehmea=pehmea},1,1,1)
		local tehty=0
		md.liike.valmis=function() tehty+=1 end
		moveTime=18.01
		handlers.ele(mover,{ele="paniikkijuoksu"})
		local pysahtyneenKutsut
		for frameN=1,198 do
			moveTime=18+frameN/60
			-- Ytimen järjestys: viiveet, Keho, Ilmaisu.
			local due=queued queued={}
			for _,job in ipairs(due) do
				if job.aika<=moveTime then job.fn() else table.insert(queued,job) end
			end
			liikePaivitys(1/60) ilmePaivitys(1/60)
			if frameN==89 then eq(md.liike~=nil,true,"juoksu ei pääty ennen kestoaan") end
			if frameN==108 then
				eq(md.liike,nil,"desimaalireitin liike poistuu ilman testin nollausta")
				near((root.Position-kohde).Magnitude,0,"päätepiste saavutetaan")
				eq(poseCalls>3,true,"paniikkisilmukka ehti pyöriä juoksun aikana")
				eq(vapautusAika~=nil and vapautusAika<=19.5+1/60,true,"liikeEle-koukku laukeaa heti")
				near(releaseDuration,0.2,"laatu 2 vapauttaa eleen 0.2 sekunnissa")
				pysahtyneenKutsut=poseCalls
			end
		end
		eq(poseCalls,pysahtyneenKutsut,"paniikkipoosit eivät jatku 19.8–21.3 s")
		eq(vapautukset,1,"ele vapautetaan kerran")
		eq(tehty,1,"perillä-kutsu tapahtuu kerran")
		eq(md.liikeNopeus,0,"päättynyt juoksu ei jätä nopeutta päälle")
	end
end
I.poosi,I.vapauta=originalPose,originalRelease
workspace.Raycast=function(_,p) return math.abs(p.X-0.7)<0.11 and {Instance=solid} or nil end
eq(Keho.este(vec(),vec(0,0,-10),0,{},1.5),solid,"kapea este vanhojen kolmen säteen välissä havaitaan")
-- Animaattorin silmäkanava voi muuttua myös silloin, kun edellinen oma arvo oli 0.
-- Pelkkä suu kirjoittaa silmien perustilan uudelleen laatu 1:ssäkin.
moveC.asetukset.rapytys=false
moveC.asetukset.elavoitys=false
moveC.laatu=function() return 1 end
I.init(moveC)
local fc={Parent=true,LeftEyeClosed=0,RightEyeClosed=0}
local puhuja={Name="SuuKoe",FindFirstChild=function(_,n)
	if n=="Head" then return {FindFirstChildOfClass=function() return fc end} end
end}
I.puhe(puhuja,3)
for _=1,20 do
	fc.LeftEyeClosed,fc.RightEyeClosed=1,1
	moveTime+=0.1
	hooks.paivitys(0.1)
	near(fc.LeftEyeClosed,0,"suu ei lukitse vasenta silmää")
	near(fc.RightEyeClosed,0,"suu ei lukitse oikeaa silmää")
end
eq(fc.JawDrop>0,true,"suun liike jatkuu samalla")
-- #95: kamera-arvio lukee vain osia myös ilmasta alkavassa kohtauksessa.
function CF:Inverse() return frame(-self.Position,self.axis,-self.angle) end
local kirjoitukset=0
local function lukittu(n,p,koko)
	local tiedot={Name=n,CFrame=frame(p),Size=koko or vec(1,1,1),Parent=true,
		IsA=function(_,luokka) return luokka=="BasePart" end}
	return setmetatable({}, {__index=function(_,k) if k=="Position" then return tiedot.CFrame.Position end return tiedot[k] end,
		__newindex=function(_,k) kirjoitukset+=1 error("Edit kirjoitti alkuperäistä osaa: "..k) end})
end
local rr=lukittu("HumanoidRootPart",vec(0,120,0),vec(2,2,1))
local hh=lukittu("Head",vec(0,122,0))
local mm={Name="Ilmakettu",root=rr,IsA=function(_,l) return l=="Model" end,
	FindFirstChild=function(_,n) return n=="Head" and hh or n=="HumanoidRootPart" and rr end,
	FindFirstChildOfClass=function() return {HipHeight=2} end,
	GetDescendants=function() return {rr,hh} end}
actors.Ilmakettu=mm
local piste=lukittu("Alas",vec(20,0.1,0),vec(0.2,0.2,0.2))
C.etsiMika=function(n) return n=="Alas" and piste or actors[n] end
C.hahmot=function(n) return n=="Ilmakettu" and {mm} or {} end
C.ajoitaSiirrot=function(rivit) return rivit end -- ajoitus testataan oikealla ytimellä erikseen
C.data=function() error("Edit ei saa alustaa Animator-tilaa") end C.Kamera=K C.kaynnissa=false
K.init(C) K.sisalla=function() return nil end
local sadePaikat={}
K.nakyvaOsuma=function(_,d) table.insert(sadePaikat,d) return nil end
local rivit={{ev={t=0,hahmo="Ilmakettu",siirra="Alas",leikkauksessa=true}},
	{ev={t=0,kamera={kohde="Ilmakettu",lapi=true}}},
	{ev={t=1,hahmo="Ilmakettu",hyppaa=4,kohde="Alas"}},
	{ev={t=2,kamera={kohde="Ilmakettu"}}}}
local ennenRoot,ennenHead=rr.CFrame,hh.CFrame
for _=1,10 do
	local havainnot={}
	K.tarkistaKamerat(rivit,function(s) table.insert(havainnot,s) end)
	eq(#havainnot,0,"numeerinen kamera-arvio onnistuu")
	eq(rr.CFrame,ennenRoot,"juuren tarkka CFrame säilyy")
	eq(hh.CFrame,ennenHead,"pään tarkka CFrame säilyy")
end
eq(kirjoitukset,0,"ei edes väliaikaisia kirjoituksia")
local paikat=K.aikajananPaikat(rivit,0)
near(paikat[mm].Position.X,20,"siirtopaikan X arvioidaan luvuista")
near(paikat[mm].Position.Y,3,"120 nastaa ilmassa oleva juuri arvioidaan pisteen korkeudelle")
local _,epa=K.aikajananPaikat(rivit,2)
eq(epa[mm],true,"hypyn jälkeistä paikkaa ei väitetä tunnetuksi")
local kuva=K.laske({kohde="Ilmakettu",lapi=true},paikat,{mm})
eq(kuva.Position.Y<20,true,"kamerakin käyttää siirrettyä päätä")
K.nakyvaOsuma=function() error("kyselyvirhe") end
local havainnot={}
K.tarkistaKamerat(rivit,function(s) table.insert(havainnot,s) end)
eq(#havainnot,1,"kyselyvirhe raportoidaan")
eq(rr.CFrame,ennenRoot,"virhepolun juuri säilyy täsmälleen")
eq(hh.CFrame,ennenHead,"virhepolun pää säilyy täsmälleen")
eq(kirjoitukset,0,"virhepolkukaan ei palauta kirjoittamalla")
-- Vanhan algoritmin vastatesti: yhteenkytkettyjen osien CFrame-siirto
-- siirtää koko kokoonpanoa. Matematiikkatupla, ei Robloxin fysiikkatesti.
local y=120
for _=1,9 do
	local delta=3-y
	local talteen={}
	for j=1,16 do talteen[j]=y+j y+=delta end
	for j=1,16 do y+=talteen[j]-(y+j) end
end
eq(math.abs(y)>1e12,true,"vanha osa kerrallaan siirto/palautus kasvaa biljooniin ilman nollalla jakoa")
print("Vanhan algoritmin mallinnus: Y="..y.." (9 kamera-arviota, 16 kytkettyä osaa)")
print("Turvarajat OK ("..count.." tarkistusta)")
