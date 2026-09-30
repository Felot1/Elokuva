-- Edit-apuri: olemassa olevat lavasteet, omat nimet ja geometrisesti tarkistetut kamerat.
local M = {}

function M.rakenna(T,nimi,opt)
	opt=table.clone(opt or {})
	assert(opt.valaistus == nil or opt.valaistus == false or type(opt.valaistus) == "string",
		"valaistus: anna tunnelman nimi tai false")
	if opt.valaistus == nil then
		for _,o in ipairs(workspace:GetDescendants()) do
			if (o:IsA("Folder") or o:IsA("Model")) and o.Name:match("^Lavaste_") then
				opt.valaistus=false
				break
			end
		end
	end
	local C=T.elokuva().C
	local spec=C.K.LAVASTEPAKETIT[nimi]
	assert(spec,"tuntematon lavastepaketti: " .. tostring(nimi))
	local teksti=T.valmisLavaste(nimi,opt)
	local alku=(opt.paikka and T.v3(opt.paikka) or Vector3.zero)+Vector3.new(0,0.05,0)
	local keski=alku+Vector3.new(spec[1],0,spec[2])
	local etu=nimi .. "_"
	local a=T.piste(etu.."A",keski+Vector3.new(-1.5,0,0),keski+Vector3.new(1.5,0,0),keski.Y)
	local b=T.piste(etu.."B",keski+Vector3.new(1.5,0,0),a.Position,keski.Y)
	local sisaan=T.piste(etu.."Sisaan",keski+Vector3.new(0,0,-7),keski,keski.Y)
	workspace:SetAttribute("ElokuvaLavastepaketti",nimi)
	local hahmot=C.kansio("Hahmot")
	local ignore=hahmot and {hahmot} or {}
	local raportti,lista,kamerat={}, {}, {}
	for _,p in ipairs({a,b,sisaan}) do
		local este
		for _,y in ipairs({1.2,3.2}) do este=este or C.Kamera.sisalla(p.Position+Vector3.new(0,y,0),ignore) end
		p:SetAttribute("ElokuvaGeometriaOK",este==nil)
		if este then table.insert(raportti,"VAROITUS: piste "..p.Name.." osuu osaan "..este:GetFullName()) end
	end
	local function kamera(n,pos,kohde,paat)
		local valittu
		-- Pienet korjaukset etsivät vapaan paikan; kuvakoko ja olkapuoli pysyvät tunnistettavina.
		for _,dy in ipairs({0,0.5,1,-0.5}) do
			for _,dx in ipairs({0,0.6,-0.6,1.2,-1.2}) do
				local p=pos+Vector3.new(dx,dy,0)
				if p.Y < keski.Y+0.5 or C.Kamera.sisalla(p,ignore) then continue end
				local cf=CFrame.lookAt(p,kohde)
				local ok=true
				for _,head in ipairs(paat) do
					if not C.Kuvatarkastus.paaKuvassa({CFrame=CFrame.new(head),Size=Vector3.new(2,1.5,1)},cf,70)
						or C.Kamera.nakyvaOsuma(p,head-p,ignore) then ok=false break end
				end
				if ok then valittu=p break end
			end
			if valittu then break end
		end
		local cam=T.kamera(etu..n,valittu or pos,kohde)
		cam:SetAttribute("ElokuvaGeometriaOK",valittu~=nil)
		cam:SetAttribute("ElokuvaFOV",70)
		table.insert(kamerat,cam.Name)
		table.insert(lista,{ev={kamera=cam.Name}})
		table.insert(raportti,cam.Name .. (valittu and ": OK (paikka, näkölinja, 9:16-testipäät)" or ": VAROITUS, vapaata kuvaa ei löytynyt; korjaa ennen käyttöä"))
	end
	local ah=keski+Vector3.new(-1.5,4.5,0)
	local bh=keski+Vector3.new(1.5,4.5,0)
	kamera("K_Laaja",keski+Vector3.new(0,5,-11),keski+Vector3.new(0,3,0),{ah,bh})
	kamera("K_Puoli",keski+Vector3.new(-1.5,4.5,-6),ah,{ah})
	kamera("K_OlanYli_A",keski+Vector3.new(-4.5,4.8,-1.8),bh,{bh})
	kamera("K_OlanYli_B",keski+Vector3.new(4.5,4.8,-1.8),ah,{ah})
	kamera("K_Sisaan",keski+Vector3.new(0,4.5,0),sisaan.Position+Vector3.new(0,4.4,0),{sisaan.Position+Vector3.new(0,4.4,0)})
	C.Kamera.tarkistaKamerat(lista,function(s) table.insert(raportti,"VAROITUS: "..s) end)
	local istuimet={}
	local lavaste=workspace.Lavaste:FindFirstChild("Lavaste_"..nimi)
	for _,o in ipairs(lavaste:GetDescendants()) do
		if o:IsA("BasePart") and (o.Name:lower():find("istuin",1,true) or o:IsA("Seat")) then
			o:SetAttribute("ElokuvaIstuin",true)
			table.insert(istuimet,(o:GetFullName():gsub("^Workspace%.",""):gsub("%.","/")))
		end
	end
	table.sort(istuimet)
	local tulos="Luotu/päivitetty: Lavaste_"..nimi.."; pisteet: "..a.Name..", "..b.Name..", "..sisaan.Name
		.."; kamerat: "..table.concat(kamerat,", ").."\n"..teksti.."\n"..table.concat(raportti,"\n")
		.."\nIstuimet (ElokuvaIstuin=true): "..table.concat(istuimet,", ")
	print(tulos)
	return {nimi=nimi,pisteet={a.Name,b.Name,sisaan.Name},kamerat=kamerat,istuimet=istuimet,raportti=tulos}
end

return M
