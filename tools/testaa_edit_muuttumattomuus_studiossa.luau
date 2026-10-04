-- #95: aja KOKO tiedosto Edit-Command Barissa testiplacessa. Ei Play-tilassa.
-- Testi ei palauta alkuperäistä geometriaa: muuttumaton tarkoittaa 0 kirjoitusta.
assert(not game:GetService("RunService"):IsRunning(), "Aja Edit-tilassa")
local RS = game:GetService("ReplicatedStorage")
local tunnus = "Koe95_" .. game:GetService("HttpService"):GenerateGUID(false):gsub("-", "")
local luodut, yhteydet = {}, {}
local function luo(luokka, nimi, parent)
	local o = Instance.new(luokka)
	table.insert(luodut, o)
	o.Name, o.Parent = nimi, parent
	return o
end
local function kansio(nimi, parent)
	return parent:FindFirstChild(nimi) or luo("Folder", nimi, parent)
end
local ok, virhe = xpcall(function()
	local hahmot = kansio("Hahmot", workspace)
	local pisteet = kansio("Pisteet", workspace)
	local lavaste = kansio("Lavaste", workspace)
	local lav = luo("Model", tunnus .. "_Lavaste", lavaste)
	local function osa(nimi, koko, cf, parent)
		local p = luo("Part", nimi, parent)
		p.Size, p.CFrame, p.Anchored = koko, cf, true
		return p
	end
	local perus = Vector3.new(9000,1000,9000)
	osa("Lattia", Vector3.new(160,1,160), CFrame.new(perus-Vector3.new(0,0.5,0)), lav)
	local liikkuva = luo("Model", tunnus .. "_Vaunu", lav)
	local levy = osa("Levy", Vector3.new(3,1,3), CFrame.new(perus+Vector3.new(30,2,0)), liikkuva)
	local selka = osa("Selka", Vector3.new(3,3,1), levy.CFrame+Vector3.new(0,2,1), liikkuva)
	liikkuva.PrimaryPart = levy
	local hitsi = luo("WeldConstraint", "Kytkenta", levy)
	hitsi.Part0, hitsi.Part1 = levy, selka
	local p1 = osa(tunnus.."_Alas", Vector3.new(0.2,0.2,0.2), CFrame.new(perus+Vector3.new(10,0.1,0)), pisteet)
	local p2 = osa(tunnus.."_Hyppy", p1.Size, p1.CFrame+Vector3.new(5,0,0), pisteet)
	p1.CanCollide, p2.CanCollide, p1.Transparency, p2.Transparency = false, false, 1, 1
	local nimet = {}
	for i=1,5 do
		local m = luo("Model", tunnus.."_"..i, hahmot)
		table.insert(nimet, m.Name)
		local root = osa("HumanoidRootPart", Vector3.new(2,2,1),
			CFrame.new(perus+Vector3.new(i*6,120,0)), m)
		root.Transparency, root.CanCollide = 1, false
		m.PrimaryPart = root
		local hum = luo("Humanoid", "Humanoid", m)
		hum.HipHeight = 2
		for j,n in ipairs({"Head","UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm",
			"LeftLowerArm","RightLowerArm","LeftHand","RightHand","LeftUpperLeg","RightUpperLeg",
			"LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"}) do
			local offset = n=="Head" and Vector3.new(0,2,0) or Vector3.new((j%3)-1,-j/10,0)
			local part = osa(n,Vector3.new(1,1,1),root.CFrame+offset,m)
			part.Anchored, part.CanCollide = false, false
			local joint = luo("Motor6D",n.."_Nivel",root)
			joint.C0, joint.Part0, joint.Part1 = root.CFrame:ToObjectSpace(part.CFrame), root, part
		end
	end
	local ev = {
		{t=0,hahmo=nimet,siirra=p1.Name,leikkauksessa=true},
		{t=0,kamera={kohde=nimet,rajaus="koko",tarkka=true}},
	}
	for i=1,9 do table.insert(ev,{t=i/10,kamera={kohde=nimet,rajaus="puoli",kehys=true,tarkka=true}}) end
	table.insert(ev,{t=1,hahmo=nimet,hyppaa=4,kohde=p2.Name,kesto=0.5})
	table.insert(ev,{t=1.5,kamera={kohde=nimet}})
	table.insert(ev,{t=2,osa=liikkuva.Name,kaanna=20,kesto=0})
	table.insert(ev,{t=3,osa=liikkuva.Name,liiku=Vector3.new(2,0,0),kesto=1})
	table.insert(ev,{t=3.5,hahmo=nimet[1],kavele=p2.Name})
	table.insert(ev,{t=4,osa=liikkuva.Name,piilota=true})
	table.insert(ev,{t=5,osa=liikkuva.Name,nayta=true})
	table.insert(ev,{t=6,osa=liikkuva.Name,palauta=true})
	local data = {asetukset={aloitaMustasta=false,kameraElo=0,reitinhaku=false},tapahtumat=ev}
	-- E.tarkista käyttää yllä olevaa dataa. T-apureille sama kohtaus lähteenä.
	local mod = luo("ModuleScript",tunnus,kansio("Kohtaukset",RS))
	local nimetLua = {}
	for _,n in ipairs(nimet) do table.insert(nimetLua,string.format("%q",n)) end
	mod.Source = string.format([=[
local nimet={%s}
local ev={{t=0,hahmo=nimet,siirra=%q,leikkauksessa=true},{t=0,kamera={kohde=nimet,rajaus="koko",tarkka=true}}}
for i=1,9 do table.insert(ev,{t=i/10,kamera={kohde=nimet,rajaus="puoli",kehys=true,tarkka=true}}) end
table.insert(ev,{t=1,hahmo=nimet,hyppaa=4,kohde=%q,kesto=0.5})
table.insert(ev,{t=1.5,kamera={kohde=nimet}})
table.insert(ev,{t=2,osa=%q,kaanna=20,kesto=0})
table.insert(ev,{t=3,osa=%q,liiku=Vector3.new(2,0,0),kesto=1})
table.insert(ev,{t=3.5,hahmo=nimet[1],kavele=%q})
table.insert(ev,{t=4,osa=%q,piilota=true})
table.insert(ev,{t=5,osa=%q,nayta=true})
table.insert(ev,{t=6,osa=%q,palauta=true})
return {asetukset={aloitaMustasta=false,kameraElo=0,reitinhaku=false},tapahtumat=ev}
]=],table.concat(nimetLua,","),p1.Name,p2.Name,liikkuva.Name,liikkuva.Name,p2.Name,liikkuva.Name,liikkuva.Name,liikkuva.Name)
	task.wait() -- fixture valmiiksi ennen tilannekuvaa ja signaalien tilausta
	local ennen, muutoksia, maara = {}, 0, 0
	for _,ryhma in ipairs(workspace:GetChildren()) do
		if ryhma==hahmot or ryhma.Name:match("^Lavaste") then
			local osat=ryhma:GetDescendants()
			if ryhma:IsA("BasePart") then table.insert(osat,ryhma) end
			for _,p in ipairs(osat) do
				if not p:IsA("BasePart") then continue end
				ennen[p]={cf=p.CFrame,luvut={p.CFrame:GetComponents()},polku=p:GetFullName()}
				maara+=1
				table.insert(yhteydet,p:GetPropertyChangedSignal("CFrame"):Connect(function() muutoksia+=1 end))
			end
		end
	end
	local function samat()
		for p,s in pairs(ennen) do
			assert(p.Parent and p.CFrame==s.cf,"CFrame muuttui: "..s.polku)
			for j,a in ipairs({p.CFrame:GetComponents()}) do
				assert(a==s.luvut[j],"CFrame-komponentti muuttui: "..s.polku.." #"..j)
			end
		end
		assert(muutoksia==0,"Tarkistus kirjoitti CFramea hetkellisesti: "..muutoksia)
	end
	local T = require(RS.Elokuva.Tyokalut:Clone())
	local E = T.elokuva()
	local function kelpaa(n,viestit)
		local teksti=table.concat(viestit,"\n")
		assert(n==0,"Testikohtauksen rivivirhe: "..teksti)
		assert(not teksti:find("epäonnistui",1,true),"Tarkistuspolku ei valmistunut: "..teksti)
	end
	for kierros=1,3 do
		for _,aja in ipairs({
			function() kelpaa(E.tarkista(data,true)) end,
			function() kelpaa(T.tarkista(tunnus)) end,
			function()
				local teksti=T.tarkistaTeksti(tunnus)
				assert(teksti:match("^0 virhettä"),teksti)
				assert(not teksti:find("epäonnistui",1,true),teksti)
			end,
		}) do
			aja() samat() task.wait() samat()
		end
	end
	-- Kameran kyselyvirhe ei saa käynnistää alkuperäisen geometrian palautuskirjoituksia.
	E.C.Kamera.nakyvaOsuma=function() error("KOE95: tarkoituksellinen kyselyvirhe") end
	local _,viestit=E.tarkista(data,true)
	assert(table.concat(viestit,"\n"):find("KOE95",1,true),"Virhepolku ei käynnistynyt")
	samat() task.wait() samat()
	print(("EDIT95 OK: %d osaa, 9 tarkistusta + kyselyvirhe, 0 CFrame-muutosta"):format(maara))
end,debug.traceback)
for _,y in ipairs(yhteydet) do y:Disconnect() end
-- Tuhoa vain tämän testin luomat oliot, myös epäonnistumisessa.
for i=#luodut,1,-1 do luodut[i]:Destroy() end
if not ok then error(virhe,0) end
