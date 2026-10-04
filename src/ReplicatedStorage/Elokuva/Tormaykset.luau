-- Yhteiset geometriahavainnot Edit-apureille ja valinnaiselle testiajolle.
local M = {}
local AKSELIT = { "X", "Y", "Z" }
local SUUNNAT = { X = Vector3.xAxis, Y = Vector3.yAxis, Z = Vector3.zAxis }

function M.nimi(o)
	return (o:GetFullName():gsub("^Workspace%.", ""):gsub("^workspace%.", ""))
end

function M.nakyva(p, alkutila)
	if p.Transparency >= 0.95 or p.LocalTransparencyModifier >= 0.95 then return false end
	if not alkutila then return true end
	local o = p
	while o and o ~= workspace do
		if o:GetAttribute("Piilossa") then return false end
		o = o.Parent
	end
	return true
end

function M.osat(juuret)
	local osat, mukana = {}, {}
	for _, juuri in ipairs(juuret) do
		local lista = juuri:GetDescendants()
		table.insert(lista, juuri)
		for _, p in ipairs(lista) do
			if p:IsA("BasePart") and not mukana[p] then
				mukana[p] = true
				table.insert(osat, p)
			end
		end
	end
	table.sort(osat, function(a, b) return a:GetFullName() < b:GetFullName() end)
	return osat
end

-- Vain suorakulmaiset laatikot: meshin/kiilan rajalaatikko ei todista tasaista pintaa.
local function rajat(p)
	if not p:IsA("Part") or p.Shape ~= Enum.PartType.Block then return nil end
	local cf, koko = p.CFrame, p.Size
	for _, v in ipairs({ cf.RightVector, cf.UpVector, cf.LookVector }) do
		if math.max(math.abs(v.X), math.abs(v.Y), math.abs(v.Z)) < 1 - 1e-6 then return nil end
	end
	local puoli = (cf.RightVector:Abs() * koko.X + cf.UpVector:Abs() * koko.Y + cf.LookVector:Abs() * koko.Z) / 2
	return p.Position - puoli, p.Position + puoli
end

function M.pinnat(osat)
	local tiedot, tulos = {}, {}
	for _, p in ipairs(osat) do
		if M.nakyva(p, true) then
			local ala, yla = rajat(p)
			if ala then table.insert(tiedot, { osa = p, min = ala, max = yla }) end
		end
	end
	-- Tasokohtainen pyyhkäisy välttää koko lavasteen kaikkien parien vertailun.
	for _, akseli in ipairs(AKSELIT) do
		for _, puoli in ipairs({ "min", "max" }) do
			table.sort(tiedot, function(a, b) return a[puoli][akseli] < b[puoli][akseli] end)
			for i, a in ipairs(tiedot) do
				for j = i + 1, #tiedot do
					local b = tiedot[j]
					if b[puoli][akseli] - a[puoli][akseli] >= 0.005 then break end
					local leikkaa = true
					for _, muu in ipairs(AKSELIT) do
						if muu ~= akseli and math.min(a.max[muu], b.max[muu]) - math.max(a.min[muu], b.min[muu]) <= 1e-5 then
							leikkaa = false
							break
						end
					end
					if leikkaa then
						-- Vain päällekkäinen pintalaikku merkitsee: sen ulkopuolella
						-- oleva peittävä laatikko tekee koko laikkusta näkymättömän.
						for _, c in ipairs(tiedot) do
							local taso=a[puoli][akseli]
							local ulos=puoli=="max" and c.max[akseli]>taso+0.005 or puoli=="min" and c.min[akseli]<taso-0.005
							if not ulos or c.min[akseli]>taso+0.001 or c.max[akseli]<taso-0.001 then continue end
							local peittaa=true
							for _, muu in ipairs(AKSELIT) do
								if muu~=akseli and (c.min[muu]>math.max(a.min[muu],b.min[muu])+0.001 or c.max[muu]<math.min(a.max[muu],b.max[muu])-0.001) then peittaa=false break end
							end
							if peittaa then leikkaa=false break end
						end
					end
					if leikkaa then
						table.insert(tulos, { a = a.osa, b = b.osa, akseli = akseli, puoli = puoli, taso = a[puoli][akseli] })
					end
				end
			end
		end
	end
	return tulos
end

function M.erotaPinnat(havainnot, vainOsa)
	local siirrot = {}
	for _, h in ipairs(havainnot) do
		local a, b = h.a, h.b
		local va, vb = a.Size.X * a.Size.Y * a.Size.Z, b.Size.X * b.Size.Y * b.Size.Z
		local p = va < vb and a or b
		if va == vb then p = a:GetFullName() < b:GetFullName() and b or a end
		if vainOsa and p ~= vainOsa then continue end
		local s = siirrot[p] or {}
		-- Sama osa siirtyy kullakin akselilla kerran; max on etusijalla, jos molemmat täsmäävät.
		if not s[h.akseli] or h.puoli == "max" then s[h.akseli] = h.puoli == "max" and 1 or -1 end
		siirrot[p] = s
	end
	local muutokset = {}
	for p, s in pairs(siirrot) do
		local delta = Vector3.zero
		for akseli, merkki in pairs(s) do delta += SUUNNAT[akseli] * merkki * 0.02 end
		p.CFrame += delta
		table.insert(muutokset, { osa = p, siirto = delta })
	end
	return muutokset
end

local KASI = { LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
	RightUpperArm = true, RightLowerArm = true, RightHand = true, ["Left Arm"] = true, ["Right Arm"] = true }
local KEHO = { Head = true, UpperTorso = true, LowerTorso = true, Torso = true }
local NAAPURIT = { LeftUpperArm = { "UpperTorso", "LeftLowerArm" }, LeftLowerArm = { "LeftHand" },
	RightUpperArm = { "UpperTorso", "RightLowerArm" }, RightLowerArm = { "RightHand" },
	["Left Arm"] = { "Torso" }, ["Right Arm"] = { "Torso" } }

function M.poosi(m)
	local osat, naapurit = {}, {}
	local function pari(a, b)
		naapurit[a] = naapurit[a] or {}
		naapurit[b] = naapurit[b] or {}
		naapurit[a][b], naapurit[b][a] = true, true
	end
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA("BasePart") and (KASI[p.Name] or KEHO[p.Name]) then table.insert(osat, p) end
	end
	for nimi, lista in pairs(NAAPURIT) do
		local a = m:FindFirstChild(nimi)
		for _, toinen in ipairs(lista) do
			local b = m:FindFirstChild(toinen)
			if a and b then pari(a, b) end
		end
	end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = osat
	-- Klooneissa CanCollide on usein false; tarkistetaan renderöity keho silti.
	op.BruteForceAllSlow = true
	local tulos, tutkitut = {}, {}
	for _, a in ipairs(osat) do
		if not KASI[a.Name] then continue end
		for _, b in ipairs(workspace:GetPartsInPart(a, op)) do
			if b == a or b.Parent ~= m or not (KASI[b.Name] or KEHO[b.Name])
				or (naapurit[a] and naapurit[a][b]) then continue end
			local avain = a.Name < b.Name and (a.Name .. "|" .. b.Name) or (b.Name .. "|" .. a.Name)
			if not tutkitut[avain] then
				tutkitut[avain] = true
				table.insert(tulos, { a = a, b = b })
			end
		end
	end
	return tulos
end

function M.hahmoHahmo(m, kansio)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = { kansio }
	op.BruteForceAllSlow = true
	local tulos = {}
	for _, a in ipairs(m:GetChildren()) do
		if not a:IsA("BasePart") or a.Name == "HumanoidRootPart" or not M.nakyva(a) then continue end
		for _, b in ipairs(workspace:GetPartsInPart(a, op)) do
			if b.Parent and b.Parent ~= m and b.Parent.Parent == kansio and b.Parent:IsA("Model")
				and b.Name ~= "HumanoidRootPart" and M.nakyva(b) then
				table.insert(tulos, { a = a, b = b })
			end
		end
	end
	return tulos
end

function M.hahmoLavaste(m, ohita, tuki, myosKoristeet)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = ohita
	op.BruteForceAllSlow = myosKoristeet == true
	local tulos = {}
	for _, a in ipairs(m:GetChildren()) do
		if not a:IsA("BasePart") or a.Name == "HumanoidRootPart" or not M.nakyva(a) then continue end
		for _, b in ipairs(workspace:GetPartsInPart(a, op)) do
			if (b.CanCollide or myosKoristeet) and b ~= tuki and M.nakyva(b) and not b:IsDescendantOf(m) then
				table.insert(tulos, { a = a, b = b })
			end
		end
	end
	return tulos
end

-- Tutki kopioitu geometria. Oikean oven CFramea, pivotia tai lippuja ei muuteta.
function M.ovenKaanto(o, kulmat)
	local alku = o:GetPivot()
	local kysely = Instance.new("Folder")
	kysely.Name = "ElokuvaOvikysely"
	kysely.Parent = workspace
	local kopiot = {}
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	local ohita = { o, kysely }
	for _, nimi in ipairs({ "Hahmot", "Pisteet", "Kamerat", "PoosiEsikatselu", "ElokuvaTilapaiset" }) do
		local f = workspace:FindFirstChild(nimi)
		if f then table.insert(ohita, f) end
	end
	if workspace.CurrentCamera then table.insert(ohita, workspace.CurrentCamera) end
	op.FilterDescendantsInstances = ohita
	local tulos, tutkitut = {}, {}
	local ok, virhe = xpcall(function()
		for _, p in ipairs(M.osat({ o })) do
			if not M.nakyva(p) then continue end
			local arkistoitava = p.Archivable
			p.Archivable = true
			local onnistui, k = pcall(function() return p:Clone() end)
			p.Archivable = arkistoitava
			if not onnistui then error(k, 0) end
			k:ClearAllChildren()
			k.Anchored, k.CanCollide, k.CanQuery, k.CanTouch, k.Transparency = true, false, false, false, 1
			k.Parent = kysely
			k.CFrame = p.CFrame
			local alussa = {}
			for _, este in ipairs(workspace:GetPartsInPart(k, op)) do alussa[este] = true end
			table.insert(kopiot, { osa = p, kopio = k, suhde = alku:ToObjectSpace(p.CFrame), alussa = alussa })
		end
		for _, kulma in ipairs(type(kulmat) == "table" and kulmat or { kulmat }) do
			assert(type(kulma) == "number" and kulma == kulma and math.abs(kulma) <= 720, "oven kulma: numero -720…720")
			local askelia = math.max(1, math.ceil(math.abs(kulma) / 3))
			for i = 0, askelia do
				local a = kulma * i / askelia
				local pivot = alku * CFrame.Angles(0, math.rad(a), 0)
				for _, pari in ipairs(kopiot) do pari.kopio.CFrame = pivot * pari.suhde end
				for _, pari in ipairs(kopiot) do
					for _, este in ipairs(workspace:GetPartsInPart(pari.kopio, op)) do
						local avain = tostring(kulma) .. "|" .. M.nimi(pari.osa) .. "|" .. M.nimi(este)
						if not pari.alussa[este] and not tutkitut[avain] and M.nakyva(este) then
							tutkitut[avain] = true
							table.insert(tulos, { osa = pari.osa, este = este, kulma = a, tavoite = kulma })
						end
					end
				end
			end
		end
	end, debug.traceback)
	kysely:Destroy()
	if not ok then error(virhe, 0) end
	return tulos
end

return M
