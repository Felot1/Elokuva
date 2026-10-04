-- Kameran kehystys todellisista pään/osan kulmista. Ei muuta kohteiden geometriaa.
local M = {}

-- Virtuaalinen juurisiirto: vain CFrame-arvojen laskentaa, ei Instance-kirjoituksia.
function M.siirretty(C, m, cf, paikat)
	local juuri = paikat and paikat[m] and C.juuri(m)
	return juuri and paikat[m] * juuri.CFrame:Inverse() * cf or cf
end

function M.kulmat(cf, koko)
	local p = {}
	for _, x in ipairs({-0.5, 0.5}) do
		for _, y in ipairs({-0.5, 0.5}) do
			for _, z in ipairs({-0.5, 0.5}) do
				table.insert(p, cf * Vector3.new(x*koko.X, y*koko.Y, z*koko.Z))
			end
		end
	end
	return p
end

function M.etaisyys(pisteet, fov, suhde, marginaali)
	local ty = math.tan(math.rad(fov)/2) * (1 - math.clamp(marginaali or 0.1, 0, 0.45))
	local tx, d = ty * suhde, 0.5
	for _, p in ipairs(pisteet) do
		d = math.max(d, p.Z + math.abs(p.X)/tx, p.Z + math.abs(p.Y)/ty, p.Z + 0.5)
	end
	return d
end

function M.kohteet(C, nimet, opt)
	opt = opt or {}
	local pisteet, kohteet, paat = {}, {}, {}
	for _, nimi in ipairs(type(nimet) == "table" and nimet or {nimet}) do
		local o = typeof(nimi) == "Instance" and nimi or C.etsiMika(nimi)
		if not o then error("kehys: kohdetta '" .. tostring(nimi) .. "' ei löydy") end
		local head = o:IsA("Model") and o:FindFirstChild("Head")
		local cf, koko
		if head then
			cf, koko = M.siirretty(C, o, head.CFrame, opt.paikat), head.Size
			table.insert(paat, { m = o, head = head, cf = cf, ohita = opt.ohita })
		elseif o:IsA("BasePart") then cf, koko = o.CFrame, o.Size
		elseif o:IsA("Model") then cf, koko = o:GetBoundingBox()
		else error("kehys: kohteen on oltava hahmo, malli tai osa") end
		table.insert(kohteet, o)
		local kulmat = M.kulmat(cf, koko)
		for _, p in ipairs(kulmat) do table.insert(pisteet, p) end
		if head and opt.hyppy and C.data and C.juuri(o) then
			local h = C.data(o).hyppy
			if h then
				-- Kiinteä koko hypyn tilavuus: alku, loppu sekä kaaren yläraja.
				local r = C.juuri(o)
				local loppu = h.kohde or h.alkuPos
				local y1 = h.kohdeY or h.y0
				for _, q in ipairs({h.alkuPos, Vector3.new(loppu.X, y1, loppu.Z),
					Vector3.new(h.alkuPos.X, math.max(h.y0,y1)+h.korkeus, h.alkuPos.Z),
					Vector3.new(loppu.X, math.max(h.y0,y1)+h.korkeus, loppu.Z)}) do
					for _, p in ipairs(kulmat) do table.insert(pisteet, p + q - r.Position) end
				end
			end
		end
	end
	if #pisteet == 0 then error("kehys: tyhjä kohdelista") end
	return pisteet, kohteet, paat
end

function M.sovita(cf, pisteet, fov, suhde, marginaali, vahintaan)
	local keski = Vector3.zero
	for _, p in ipairs(pisteet) do keski += p end
	keski /= #pisteet
	local kanta = cf.Rotation + keski
	local paikalliset = {}
	for _, p in ipairs(pisteet) do table.insert(paikalliset, kanta:PointToObjectSpace(p)) end
	local d = math.max(vahintaan or 0, M.etaisyys(paikalliset, fov, suhde, marginaali))
	return kanta + (-cf.LookVector * d), d
end

function M.peitto(C, cf, paat)
	local tulos = {}
	for _, p in ipairs(paat) do
		local head, n, este = p.head, 0, nil
		local cfPaa = p.cf or head.CFrame
		local pisteet = {cfPaa.Position}
		for _, x in ipairs({-0.4,0.4}) do
			for _, y in ipairs({-0.4,0.4}) do
				table.insert(pisteet, cfPaa * Vector3.new(x*head.Size.X,y*head.Size.Y,-head.Size.Z/2))
			end
		end
		for _, q in ipairs(pisteet) do
			local osuma = C.Kamera.nakyvaOsuma(cf.Position, q-cf.Position, p.ohita or {p.m})
			if osuma then n += 1 este = este or osuma.Instance end
		end
		if este then table.insert(tulos, {hahmo=p.m, este=este, maara=n, osittain=n<#pisteet}) end
	end
	return tulos
end

-- Rajaus ja näkyvyys testataan jokaiselle ehdokkaalle erikseen. Ei paluuta esteen sisälle.
function M.laske(C, cf, nimet, opt)
	opt = opt or {}
	local pisteet, kohteet, paat = M.kohteet(C, nimet, opt)
	local ohita = opt.ohita or kohteet
	local fov, suhde = opt.fov or 70, opt.suhde or 9/16
	local ehdot = opt.vaista == false and {0} or {0,15,-15,30,-30,60,-60}
	local keski = Vector3.zero
	for _, p in ipairs(pisteet) do keski += p end
	keski /= #pisteet
	local vahintaan = opt.sailytaEtaisyys and (cf.Position-keski).Magnitude or nil
	local paras, peitto, matka
	for _, kulma in ipairs(ehdot) do
		local suunta = CFrame.Angles(0, math.rad(kulma), 0) * cf.Rotation
		local kuva, d = M.sovita(suunta, pisteet, fov, suhde, opt.marginaali, vahintaan)
		local keski = kuva.Position + kuva.LookVector*d
		local minY = C.Kamera.lattiaraja(keski, ohita)
		if minY and kuva.Position.Y < minY then
			-- Nosta suuntaa, sovita kulmat uudelleen jotta 9:16-rajat säilyvät.
			kuva, d = M.sovita(CFrame.lookAt(kuva.Position + Vector3.new(0,minY-kuva.Position.Y,0), keski), pisteet, fov, suhde, opt.marginaali, vahintaan)
		end
		if (not minY or kuva.Position.Y >= minY-0.001) and not C.Kamera.sisalla(kuva.Position, ohita) then
			local havainnot = M.peitto(C, kuva, paat)
			if not peitto or #havainnot < #peitto then paras, peitto, matka = kuva, havainnot, d end
			if #havainnot == 0 then break end
		end
	end
	return paras, peitto or {}, matka, kohteet
end

return M
