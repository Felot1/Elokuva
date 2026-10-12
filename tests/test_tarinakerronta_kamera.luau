-- Aja Roblox Studion Edit Command Barissa testiplacessa:
-- require(game.ReplicatedStorage.Elokuva) saa olla jo ladattu. Kopioi koko tiedoston sisalto ja suorita.
-- Tarkistaa BasePart- ja Model-kohdistuksen, insertin, laajan kulman ja virheellisen kohdenimen.
assert(not game:GetService("RunService"):IsRunning(), "Aja Edit-tilassa")
local E = require(game.ReplicatedStorage.Elokuva)
local C = E.C
local K = C.Kamera
local edelliset = {
	asetukset = C.asetukset,
	fov = K.S.fov,
	laajaKulmaFov = K.S.laajaKulmaFov,
	base = K.S.base,
	moodi = K.S.moodi,
	tarkennus = K.S.tarkennus,
	fokus = K.S.fokus,
	turvaKohde = K.S.turvaKohde,
	kohde = K.S.kohde,
}
local luodut = {}
local function uusi(laji, nimi, vanhempi)
	local o = Instance.new(laji)
	o.Name = nimi
	o.Parent = vanhempi
	table.insert(luodut, o)
	return o
end
local onnistui, virhe = xpcall(function()
	C.asetukset = { pystyruutu = true, fov = 70, aloitaMustasta = false }
	K.S.fov = 70
	K.S.laajaKulmaFov = nil
	local kansio = uusi("Folder", "TarinakameraKoe", workspace)
	local osa = uusi("Part", "TarinakameraKoe_Osa", kansio)
	osa.Size, osa.CFrame, osa.Anchored = Vector3.new(2.4, 1.6, 1), CFrame.new(0, 1005, 0), true
	local malli = uusi("Model", "TarinakameraKoe_Malli", kansio)
	for i, x in ipairs({ 10, 14 }) do
		local pala = uusi("Part", "Pala" .. i, malli)
		pala.Size, pala.CFrame, pala.Anchored = Vector3.new(2, 1, 1), CFrame.new(x, 1005, 0), true
	end
	local cfMalli, kokoMalli = K.esineMitat(malli)
	assert(math.abs(cfMalli.Position.X - 12) < 0.01, "Model.GetBoundingBox-keskipiste ei vastaa osia")
	assert(math.abs(kokoMalli.X - 6) < 0.01, "Model.GetBoundingBox-leveys ei vastaa osia")
	local cfOsa, kokoOsa = K.esineMitat(osa)
	assert(cfOsa == osa.CFrame and kokoOsa == osa.Size, "BasePart-koko ei vastaa osaa")
	local insertti = assert(K.laske({ kohde = osa.Name, rajaus = "insertti", lapi = true }))
	local aim = osa.Position
	assert(insertti.LookVector:Dot((aim - insertti.Position).Unit) > 0.999,
		"insertti ei katso osan keskelle")
	assert(insertti.Position.Y > aim.Y, "insertti-kuva ei ole hieman ylaetuviistosta")
	local d = (insertti.Position - aim).Magnitude
	local korkeus = math.max(osa.Size.Y * K.RAJAUS.insertti.h,
		osa.Size.X * K.RAJAUS.insertti.w / (9 / 16))
	local odotettu = korkeus / (2 * math.tan(math.rad(70) / 2))
	assert(math.abs(d - odotettu) < 0.1, "insertti-etaisyys ei vastaa 60 % leveytta")
	local kuvaMalli = assert(K.laske({ kohde = malli.Name, rajaus = "insertti", lapi = true }))
	assert((kuvaMalli.Position - cfMalli.Position).Magnitude > d,
		"moniosainen malli ei kayta kokonaisleveyttaan")
	C.suoritaRivi({ t = 0, kamera = { kohde = osa.Name, rajaus = "insertti", lapi = true } })
	assert(K.S.tarkennus and K.S.tarkennus.kohde == osa
		and K.S.tarkennus.sumeus == K.RAJAUS.insertti.dof,
		"esine-insertin automaattinen kevyt syvateravyys puuttuu")
	local hyva, viestit = E.tarkista({
		asetukset = C.asetukset,
		tapahtumat = { { t = 0, kamera = { kohde = malli.Name, rajaus = "insertti" },
			kuvakohteet = { malli.Name } } },
	}, true)
	assert(hyva == 0, "esineen kamera/kuvakohteet ilmoittivat virheita: " .. table.concat(viestit, "; "))
	local puuttuu = E.tarkista({
		asetukset = C.asetukset,
		tapahtumat = { { t = 0, kamera = { kohde = "TarinakameraKoe_Puuttuu", rajaus = "insertti" } } },
	}, true)
	assert(puuttuu > 0, "puuttuva esinekohde ei tuottanut E.tarkista-virhetta")
	local perus = assert(K.laske({ kohde = osa.Name, rajaus = "puoli", lapi = true }))
	local aiempiTahtays = osa.Position + Vector3.new(0, 2.7, 0) -- vanhan puoli-rajauksen katsekohta
	local etaisyysEnnen = (perus.Position - aiempiTahtays).Magnitude
	C.suoritaRivi({ t = 0, kamera = { kohde = osa.Name, rajaus = "puoli", kulma = "laaja", lapi = true } })
	assert(K.S.fov == 95, "laaja-kulma ei vaihtanut FOV-arvoa 95 asteeseen")
	local kuvaLaaja = assert(K.laske({ kohde = osa.Name, rajaus = "puoli", kulma = "laaja", lapi = true }))
	assert(math.abs((kuvaLaaja.Position - aiempiTahtays).Magnitude - etaisyysEnnen) < 0.1,
		"laaja-kulma muutti puoli-rajauksen kameraetaisyytta")
	C.suoritaRivi({ t = 0.5, kamera = { kohde = osa.Name, rajaus = "lahi", kulma = "laaja", lapi = true } })
	assert(K.S.fov == 95 and K.S.laajaKulmaFov == 70, "toinen laaja-kulma korruptoi alkuperaisen FOV-arvon")
	C.suoritaRivi({ t = 1, kamera = { kohde = osa.Name, rajaus = "puoli", lapi = true } })
	assert(K.S.fov == 70 and K.S.laajaKulmaFov == nil, "laajan FOV ei palautunut")
	local hahmot = workspace:FindFirstChild("Hahmot") or uusi("Folder", "Hahmot", workspace)
	local hahmo = uusi("Model", "TarinakameraKoe_Hahmo", hahmot)
	local hum = uusi("Humanoid", "Humanoid", hahmo)
	local root = uusi("Part", "HumanoidRootPart", hahmo)
	root.Size, root.CFrame, root.Anchored = Vector3.new(2, 2, 1), CFrame.new(22, 1003, 0), true
	local paa = uusi("Part", "Head", hahmo)
	paa.Size, paa.CFrame, paa.Anchored = Vector3.new(2, 1, 1), CFrame.new(22, 1006, 0), true
	local torso = uusi("Part", "UpperTorso", hahmo)
	torso.Size, torso.CFrame, torso.Anchored = Vector3.new(2, 2, 1), CFrame.new(22, 1004.5, 0), true
	C.suoritaRivi({ t = 2, kamera = { kohde = hahmo.Name, rajaus = "puoli", kulma = "laaja", lapi = true } })
	local rintaKuva = assert(K.laske({ kohde = hahmo.Name, rajaus = "puoli", kulma = "laaja", lapi = true }))
	assert(math.abs(rintaKuva.Position.Y - torso.Position.Y) < 0.05,
		"laaja-kulman kamera ei pysy hahmon rinnan korkeudella")
	C.suoritaRivi({ t = 2.5, kamera = { kohde = hahmo.Name, rajaus = "puoli", lapi = true } })
	assert(K.S.fov == 70, "hahmon laaja-kulma ei palauttanut FOV:ia")
	print("TARINAKERRONTA KAMERA EDIT OK: osa, malli, insertti, DOF, 60 %, laaja FOV 95, rintakorkeus, etaisyys, validointi")
end, debug.traceback)
for i = #luodut, 1, -1 do
	local o = luodut[i]
	if o.Parent then o:Destroy() end
end
C.asetukset = edelliset.asetukset
for _, nimi in ipairs({ "fov", "laajaKulmaFov", "base", "moodi", "tarkennus",
	"fokus", "turvaKohde", "kohde" }) do
	K.S[nimi] = edelliset[nimi]
end
if not onnistui then error(virhe, 0) end
