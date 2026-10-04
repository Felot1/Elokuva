-- Play / LocalScript, Ohjaaja pois. Erillinen testiplace. Ei muuta kohtaustiedostoja.
local E=require(game.ReplicatedStorage.Elokuva)
local T=require(game.ReplicatedStorage.Elokuva.Tyokalut)
local C=E.C
local luodut={}
local function uusi(luokka,nimi,parent)
	local o=Instance.new(luokka) o.Name=nimi o.Parent=parent
	table.insert(luodut,o) return o
end
local function kansio(nimi)
	return workspace:FindFirstChild(nimi) or uusi("Folder",nimi,workspace)
end
local function osa(nimi,koko,pos,parent)
	local p=uusi("Part",nimi,parent)
	p.Size,p.Position,p.Anchored=koko,pos,true
	return p
end
local ok,virhe=xpcall(function()
	assert(not workspace:FindFirstChild("StudioKorjauskoe"),"Testimalli on jo olemassa")
	local f=uusi("Folder","StudioKorjauskoe",workspace)
	local hahmot,kamerat=kansio("Hahmot"),kansio("Kamerat")
	assert(not hahmot:FindFirstChild("SK_A") and not kamerat:FindFirstChild("SK_Kamera"),"Testinimet ovat käytössä")
	local V=Vector3.new
	osa("Lattia",V(60,1,60),V(3000,999.5,0),f)
	local lamppu=osa("SK_Lamppu",V(1,1,1),V(3010,1006,0),f)
	lamppu.Material=Enum.Material.Neon
	local valo=uusi("PointLight","Valo",lamppu)
	local ka=osa("SK_Kamera",V(0.2,0.2,0.2),V(3000,1005,-8),kamerat)
	ka.Transparency,ka.CanCollide=1,false
	ka.CFrame=CFrame.lookAt(ka.Position,V(3000,1005,0))
	osa("SK_KameraEste",V(2,2,2),ka.Position,f)
	local mallit={}
	for i=1,12 do
		local nimi=i==1 and "SK_A" or i==2 and "SK_B" or "SK_"..i
		assert(not hahmot:FindFirstChild(nimi),"Hahmon testinimi on jo käytössä")
		local m=uusi("Model",nimi,hahmot)
		local pos=V(3000+(i-1)*0.2,1003,0)
		local r=osa("HumanoidRootPart",V(2,2,1),pos,m)
		r.Transparency,r.CanCollide=1,false m.PrimaryPart=r
		osa("Head",V(2,1.2,1),pos+V(0,2,0),m).CanCollide=false
		osa("UpperTorso",V(2,2,1),pos,m).CanCollide=false
		osa("RightHand",V(1,1,1),pos+V(1.3,0,0),m).CanCollide=false
		table.insert(mallit,m)
	end
	local data={asetukset={idle=false,aloitaMustasta=false,kuvatarkastus=false,valvonta=false,kasvovalot=true},tapahtumat={
		{t=0,kamera="SK_Kamera"},
		{t=0,valot="SK_Lamppu",valkkyy=1},
		{t=0.2,valot="SK_Lamppu",sammuta=true},
	}}
	E.aja(data)
	C.odota(0.3)
	assert((C.cam.CFrame.Position-ka.Position).Magnitude<0.02,"Nimetty kameraleikkaus jäi tekemättä")
	local summa=0
	for _,m in ipairs(mallit) do
		summa+=m.Head.ElokuvaKasvovalo:FindFirstChildOfClass("PointLight").Brightness
	end
	assert(summa<=0.81,"12 lähekkäisen hahmon täytevalot kasautuivat")
	C.odota(1)
	assert(not valo.Enabled and lamppu.Material==Enum.Material.SmoothPlastic,"Välkyntä ohitti sammuta-rivin")
	local raportti=T.tarkistaOsumat(data,{alku=0,loppu=0.6})
	assert(raportti:find("RightHand",1,true) and raportti:find("näytteitä=",1,true),"Hahmojen käsiosumat puuttuvat")
	print("STUDIOKORJAUKSET PLAY OK: nimetty leikkaus, 12 kasvovaloa, sammutus ja hahmo-osumat")
end,debug.traceback)
E.seis()
for i=#luodut,1,-1 do luodut[i]:Destroy() end
if not ok then error(virhe,0) end
