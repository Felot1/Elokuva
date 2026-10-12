-- Elokuva.Kirjasto – nimetyt poosit, eleet, ilmeet, äänet, filtterit, tekstityylit, partikkelit, kombot ja kansikuvatyylit.
-- Lisää uusia tänne. Kulmat asteina, akselit hahmon omassa suunnassa:
--   olka/lonkka: x+ = raaja eteen/ylös, z+ = oikea raaja ulos sivulle (vasemmalla z-), y = kierto
--   kyynärpää: x+ = koukistus eteen; polvi: x- = koukistus taakse
--   vartalo/lantio: x+ = taakse, x- = eteen, z+ = kallistus vasemmalle, y+ = kierto vasemmalle
--   paa: x+ = ylös, x- = alas, y+ = vasemmalle, z+ = kallistus vasemmalle
--   dx/dy/dz = siirto (vain lantio), koko=true: määrittelemättömät nivelet suoriksi
--   oKasi/vKasi = { kohde="paa"|"rinta"|"lantio", siirto=Vector3 } -> käsi vietään pisteeseen (IK)
--   maahan=true: poosi lasketaan niin, että alin kohta on lattiassa; ilme="nimi" asettaa ilmeen
local K = {}
local V3 = Vector3.new

K.VARIT = {
	punainen = Color3.fromRGB(255, 45, 45), tummanpunainen = Color3.fromRGB(150, 0, 0), vihrea = Color3.fromRGB(70, 255, 110),
	myrkky = Color3.fromRGB(140, 255, 60), sininen = Color3.fromRGB(60, 140, 255), vaaleansininen = Color3.fromRGB(120, 210, 255),
	keltainen = Color3.fromRGB(255, 220, 40), oranssi = Color3.fromRGB(255, 140, 20), violetti = Color3.fromRGB(170, 70, 255),
	pinkki = Color3.fromRGB(255, 90, 190), valkoinen = Color3.new(1, 1, 1), musta = Color3.new(0, 0, 0),
	harmaa = Color3.fromRGB(128, 128, 128), kulta = Color3.fromRGB(255, 200, 60), turkoosi = Color3.fromRGB(40, 230, 210),
	ruskea = Color3.fromRGB(120, 80, 45),
}

---------------------------------------------------------------- POOSIT
local P = {}
K.POOSIT = P

P.neutraali = { koko = true }
P.seisoo = { koko = true, oOlka = { 0, 0, 4 }, vOlka = { 0, 0, -4 }, oKyynar = { 8, 0, 0 }, vKyynar = { 8, 0, 0 } }
P.neutraali_paa = { paa = { 0, 0, 0 } }
P.neutraali_kadet = { oOlka = { 0, 0, 0 }, oKyynar = { 0, 0, 0 }, oRanne = { 0, 0, 0 }, vOlka = { 0, 0, 0 }, vKyynar = { 0, 0, 0 }, vRanne = { 0, 0, 0 } }

-- pää
P.paa_alas = { paa = { -35, 0, 0 } }
P.paa_ylos = { paa = { 30, 0, 0 } }
P.paa_kallellaan = { paa = { 0, 0, 22 } }
P.paa_vasemmalle = { paa = { 0, 60, 0 } }
P.paa_oikealle = { paa = { 0, -60, 0 } }
P.paa_pudistus_a = { paa = { 0, 28, 0 } }
P.paa_pudistus_b = { paa = { 0, -28, 0 } }

-- yksi käsi (oikea; _v-loppuinen versio vasemmalla kädellä tehdään automaattisesti)
P.osoita = { oOlka = { 90, 0, 6 }, oKyynar = { 4, 0, 0 } }
P.osoita_ylos = { oOlka = { 165, 0, 12 }, oKyynar = { 5, 0, 0 }, paa = { 15, 0, 0 } }
P.osoita_alas = { oOlka = { 40, 0, 12 }, oKyynar = { 0, 0, 0 }, paa = { -20, 0, 0 } }
P.osoita_itseaan = { oKasi = { kohde = "rinta", siirto = V3(0.1, 0.25, -0.75) }, paa = { -8, 0, 0 } }
P.kasi_ylos = { oOlka = { 0, 0, 168 }, oKyynar = { 0, 0, 10 } }
P.vilkutus = { oOlka = { 0, 0, 125 }, oKyynar = { 0, 0, 50 } }
P.vilkutus_b = { oOlka = { 0, 0, 125 }, oKyynar = { 0, 0, 12 } }
P.tuuletus = { oOlka = { 0, 0, 160 }, oKyynar = { 0, 0, 25 }, paa = { 15, 0, 0 } }
P.tuuletus_alas = { oOlka = { 35, 0, 15 }, oKyynar = { 115, 0, 0 }, vartalo = { -8, 0, 0 } }
P.katsoo_puhelinta = { oOlka = { 35, 0, 10 }, oKyynar = { 100, 0, 0 }, paa = { -22, 0, 0 } }
P.puhelin = { oKasi = { kohde = "paa", siirto = V3(0.75, -0.05, -0.1) }, paa = { 0, 0, -8 } }
P.selfie = { oOlka = { 105, 0, 35 }, oKyynar = { 25, 0, 0 }, paa = { 5, -12, 0 } }
P.facepalm = { oKasi = { kohde = "paa", siirto = V3(0.05, -0.05, -0.8) }, paa = { -20, 0, 0 } }
-- puheen käsieleet ja käsien hierominen (IK)
P.selittaa_a = { oKasi = { kohde = "rinta", siirto = V3(0.75, -0.55, -1.05) }, paa = { 0, -4, 3 } }
P.selittaa_b = { vKasi = { kohde = "rinta", siirto = V3(-0.75, -0.5, -1.05) }, oKasi = { kohde = "rinta", siirto = V3(0.55, -0.85, -0.7) }, paa = { 2, 4, -3 } }
P.kadet_hieroo_a = { oKasi = { kohde = "rinta", siirto = V3(0.12, -0.35, -0.95) }, vKasi = { kohde = "rinta", siirto = V3(-0.02, -0.3, -0.95) }, paa = { -8, 0, 0 } }
P.kadet_hieroo_b = { oKasi = { kohde = "rinta", siirto = V3(0.02, -0.3, -0.95) }, vKasi = { kohde = "rinta", siirto = V3(-0.12, -0.35, -0.95) }, paa = { -8, 0, 0 } }
P.miettii = { oKasi = { kohde = "paa", siirto = V3(0.1, -0.5, -0.7) }, vKasi = { kohde = "rinta", siirto = V3(0.55, -0.45, -0.65) }, paa = { 12, 0, 6 } }
P.suu_kiinni = { oKasi = { kohde = "paa", siirto = V3(0.05, -0.28, -0.78) } }
P.kasi_sydamella = { oKasi = { kohde = "rinta", siirto = V3(-0.35, 0.25, -0.65) }, paa = { 5, 0, 0 } }
P.lyonti = { oOlka = { 88, 12, 0 }, oKyynar = { 0, 0, 0 }, vKasi = { kohde = "paa", siirto = V3(-0.35, -0.4, -0.95) }, vartalo = { 0, 22, 0 } }
P.kurkistaa = { vartalo = { 0, 0, -28 }, paa = { 0, 0, -12 }, lantio = { 0, 0, -5 } }
P.potku_valmistelu = { oLonkka = { 55, 0, 0 }, oPolvi = { -95, 0, 0 }, vartalo = { 8, 0, 0 }, oOlka = { 20, 0, 40 }, vOlka = { 20, 0, -40 } }
P.potku = { oLonkka = { 88, 0, 0 }, oPolvi = { -5, 0, 0 }, oNilkka = { -20, 0, 0 }, vartalo = { 18, 0, 0 }, oOlka = { 10, 0, 50 }, vOlka = { 20, 0, -50 } }
P.dab = { paa = { -30, 30, 0 }, oOlka = { 0, 0, 125 }, oKyynar = { 0, 0, 0 }, vKasi = { kohde = "paa", siirto = V3(0.8, 0.35, -0.75) } }
P.polvi_maassa = { koko = true, maahan = true, oLonkka = { 85, 0, 4 }, oPolvi = { -90, 0, 0 }, vLonkka = { -10, 0, -4 }, vPolvi = { -90, 0, 0 }, vNilkka = { -70, 0, 0 }, oOlka = { 40, 0, 5 }, oKyynar = { 40, 0, 0 }, vOlka = { 10, 0, -8 } }

-- molemmat kädet
P.kadet_ylos = { oOlka = { 0, 0, 150 }, oKyynar = { 0, 0, 10 }, vOlka = { 0, 0, -150 }, vKyynar = { 0, 0, -10 }, paa = { 15, 0, 0 } }
P.antautuu = { oOlka = { 0, 0, 85 }, oKyynar = { 0, 0, 95 }, vOlka = { 0, 0, -85 }, vKyynar = { 0, 0, -95 } }
-- Väljät vaihtoehdot: vanhojen kohtausten pooseja ei muuteta ilman rigikohtaista Studio-koetta.
P.antautuu_valja = { oOlka = { 15, 0, 100 }, oKyynar = { 45, 0, 0 }, vOlka = { 15, 0, -100 }, vKyynar = { 45, 0, 0 } }
P.kadet_rauhalliset = { oOlka = { 5, 0, 8 }, vOlka = { 5, 0, -8 }, oKyynar = { 12, 0, 0 }, vKyynar = { 12, 0, 0 } }
P.kadet_levalleen = { oOlka = { 0, 0, 100 }, oKyynar = { 0, 0, 0 }, vOlka = { 0, 0, -100 }, vKyynar = { 0, 0, 0 }, paa = { 10, 0, 0 } }
P.t_poosi = { koko = true, oOlka = { 0, 0, 90 }, vOlka = { 0, 0, -90 } }
P.kadet_lanteille = { oKasi = { kohde = "lantio", siirto = V3(1.05, 0.2, -0.1) }, vKasi = { kohde = "lantio", siirto = V3(-1.05, 0.2, -0.1) } }
P.ylpea = { oKasi = { kohde = "lantio", siirto = V3(1.05, 0.2, -0.1) }, vKasi = { kohde = "lantio", siirto = V3(-1.05, 0.2, -0.1) }, vartalo = { 8, 0, 0 }, paa = { 12, 0, 0 } }
P.kadet_ristissa = { oKasi = { kohde = "rinta", siirto = V3(-0.7, -0.15, -0.65) }, vKasi = { kohde = "rinta", siirto = V3(0.7, -0.05, -0.72) } }
P.kadet_poskille = { oKasi = { kohde = "paa", siirto = V3(0.72, -0.12, -0.3) }, vKasi = { kohde = "paa", siirto = V3(-0.72, -0.12, -0.3) }, vartalo = { 8, 0, 0 }, paa = { 6, 0, 0 } }
P.kadet_poskien_viereen = { oKasi = { kohde = "paa", siirto = V3(2.15, 0.1, -1.25) },
	vKasi = { kohde = "paa", siirto = V3(-2.15, 0.1, -1.25) }, vartalo = { 8, 0, 0 }, paa = { 6, 0, 0 } }
P.peittaa_silmat = { oKasi = { kohde = "paa", siirto = V3(0.28, 0.05, -0.8) }, vKasi = { kohde = "paa", siirto = V3(-0.28, 0.05, -0.8) }, paa = { -10, 0, 0 } }
P.korvat_kiinni = { oKasi = { kohde = "paa", siirto = V3(0.78, 0, -0.05) }, vKasi = { kohde = "paa", siirto = V3(-0.78, 0, -0.05) }, paa = { -8, 0, 0 } }
P.rukoilee = { oKasi = { kohde = "rinta", siirto = V3(0.12, 0.3, -0.9) }, vKasi = { kohde = "rinta", siirto = V3(-0.12, 0.3, -0.9) }, paa = { -15, 0, 0 } }
P.taputus_auki = { oKasi = { kohde = "rinta", siirto = V3(0.5, 0.25, -1.05) }, vKasi = { kohde = "rinta", siirto = V3(-0.5, 0.25, -1.05) } }
P.taputus_kiinni = { oKasi = { kohde = "rinta", siirto = V3(0.1, 0.25, -1.05) }, vKasi = { kohde = "rinta", siirto = V3(-0.1, 0.25, -1.05) } }
P.nyrkit = { oKasi = { kohde = "paa", siirto = V3(0.4, -0.45, -1.0) }, vKasi = { kohde = "paa", siirto = V3(-0.4, -0.35, -0.95) }, vartalo = { -6, 0, 0 } }
P.tahtaa = { oKasi = { kohde = "rinta", siirto = V3(0.25, 0.6, -1.9) }, vKasi = { kohde = "rinta", siirto = V3(0.05, 0.55, -1.55) }, paa = { 0, -6, 0 } }
P.kantaa = { oKasi = { kohde = "rinta", siirto = V3(0.6, -0.35, -1.25) }, vKasi = { kohde = "rinta", siirto = V3(-0.6, -0.35, -1.25) } }
P.halaus = { oOlka = { 80, 0, 35 }, oKyynar = { 30, 0, 0 }, vOlka = { 80, 0, -35 }, vKyynar = { 30, 0, 0 } }
P.olankohautus = { oOlka = { 15, 0, 28 }, oKyynar = { 85, 0, -35 }, vOlka = { 15, 0, -28 }, vKyynar = { 85, 0, 35 }, paa = { 0, 0, 12 } }
P.nayttaa_lihaksia = { oOlka = { 0, 0, 90 }, oKyynar = { 0, 0, 115 }, vOlka = { 0, 0, -90 }, vKyynar = { 0, 0, -115 }, vartalo = { 5, 0, 0 } }
P.voitto = { oOlka = { 0, 0, 160 }, oKyynar = { 0, 0, 25 }, vOlka = { 0, 0, -160 }, vKyynar = { 0, 0, -25 }, paa = { 20, 0, 0 } }
P.naruto_kadet = { oOlka = { -75, 0, 12 }, oKyynar = { 0, 0, 0 }, vOlka = { -75, 0, -12 }, vKyynar = { 0, 0, 0 }, vartalo = { -28, 0, 0 }, paa = { 20, 0, 0 } }
P.zombi_kadet = { oOlka = { 90, 0, 4 }, oKyynar = { 8, 0, 0 }, vOlka = { 90, 0, -4 }, vKyynar = { 8, 0, 0 }, paa = { -5, 0, 10 } }
P.paniikki_a = { oOlka = { 0, 0, 150 }, oKyynar = { 0, 0, 30 }, vOlka = { 0, 0, -110 }, vKyynar = { 0, 0, -60 } }
P.paniikki_b = { oOlka = { 0, 0, 110 }, oKyynar = { 0, 0, 60 }, vOlka = { 0, 0, -150 }, vKyynar = { 0, 0, -30 } }

-- koko keho
P.kyykky = { koko = true, maahan = true, vartalo = { -18, 0, 0 }, paa = { 12, 0, 0 },
	oLonkka = { 80, 0, 8 }, oPolvi = { -125, 0, 0 }, oNilkka = { 45, 0, 0 }, vLonkka = { 80, 0, -8 }, vPolvi = { -125, 0, 0 }, vNilkka = { 45, 0, 0 },
	oOlka = { 30, 0, 12 }, oKyynar = { 45, 0, 0 }, vOlka = { 30, 0, -12 }, vKyynar = { 45, 0, 0 } }
-- pahvilaatikossa: kädet ylhäällä pitelemässä kantta (eivät työnny laatikon seinistä läpi)
P.laatikko_hiipii = { koko = true, maahan = true, vartalo = { -20, 0, 0 }, paa = { 5, 0, 0 }, oLonkka = { 35, 0, 4 }, oPolvi = { -55, 0, 0 }, oNilkka = { 20, 0, 0 },
	vLonkka = { 35, 0, -4 }, vPolvi = { -55, 0, 0 }, vNilkka = { 20, 0, 0 }, oOlka = { 165, 0, 6 }, oKyynar = { 95, 0, 0 }, vOlka = { 165, 0, -6 }, vKyynar = { 95, 0, 0 } }
P.laatikko_kyykky = { koko = true, maahan = true, vartalo = { -18, 0, 0 }, paa = { 0, 0, 0 },
	oLonkka = { 80, 0, 8 }, oPolvi = { -125, 0, 0 }, oNilkka = { 45, 0, 0 }, vLonkka = { 80, 0, -8 }, vPolvi = { -125, 0, 0 }, vNilkka = { 45, 0, 0 },
	oOlka = { 165, 0, 6 }, oKyynar = { 95, 0, 0 }, vOlka = { 165, 0, -6 }, vKyynar = { 95, 0, 0 } }
P.kyykky_kevyt = { koko = true, maahan = true, vartalo = { -8, 0, 0 }, oLonkka = { 35, 0, 4 }, oPolvi = { -55, 0, 0 }, oNilkka = { 20, 0, 0 },
	vLonkka = { 35, 0, -4 }, vPolvi = { -55, 0, 0 }, vNilkka = { 20, 0, 0 }, oOlka = { 10, 0, 8 }, vOlka = { 10, 0, -8 }, oKyynar = { 20, 0, 0 }, vKyynar = { 20, 0, 0 } }
P.hiipii = { koko = true, maahan = true, vartalo = { -20, 0, 0 }, paa = { 15, 0, 0 }, oLonkka = { 35, 0, 4 }, oPolvi = { -55, 0, 0 }, oNilkka = { 20, 0, 0 },
	vLonkka = { 35, 0, -4 }, vPolvi = { -55, 0, 0 }, vNilkka = { 20, 0, 0 }, oOlka = { 50, 0, 20 }, oKyynar = { 70, 0, 0 }, vOlka = { 50, 0, -20 }, vKyynar = { 70, 0, 0 } }
-- sängyssä istuminen (jalat suorana eteen) + käsivariaatiot
P.sanky_istuu = { koko = true, maahan = true, vartalo = { 6, 0, 0 }, oLonkka = { 90, 0, 6 }, oPolvi = { -6, 0, 0 }, vLonkka = { 90, 0, -6 }, vPolvi = { -6, 0, 0 },
	oOlka = { -15, 0, 12 }, vOlka = { -15, 0, -12 }, oKyynar = { 20, 0, 0 }, vKyynar = { 20, 0, 0 } }
P.sanky_kasi = { koko = true, maahan = true, vartalo = { 6, 0, 0 }, oLonkka = { 90, 0, 6 }, oPolvi = { -6, 0, 0 }, vLonkka = { 90, 0, -6 }, vPolvi = { -6, 0, 0 },
	oOlka = { 0, 0, 160 }, oKyynar = { 0, 0, 10 }, vOlka = { -15, 0, -12 }, vKyynar = { 20, 0, 0 }, paa = { 8, 0, 0 } }
P.sanky_paniikki = { koko = true, maahan = true, vartalo = { -4, 0, 0 }, oLonkka = { 90, 0, 6 }, oPolvi = { -6, 0, 0 }, vLonkka = { 90, 0, -6 }, vPolvi = { -6, 0, 0 },
	oOlka = { 0, 0, 150 }, oKyynar = { 0, 0, 10 }, vOlka = { 0, 0, -150 }, vKyynar = { 0, 0, -10 }, paa = { 10, 0, 0 } }
-- lääkäri painaa potilaan vatsaa (seisoo sängyn vieressä)
P.painaa_vatsaa = { vartalo = { -38, 0, 0 }, paa = { 20, 0, 0 }, oOlka = { 75, 0, -8 }, oKyynar = { 15, 0, 0 }, vOlka = { 75, 0, 8 }, vKyynar = { 15, 0, 0 } }
P.istuu = { koko = true, lantio = { 0, 0, 0, dy = -0.75 }, oLonkka = { 90, 0, 4 }, oPolvi = { -90, 0, 0 }, vLonkka = { 90, 0, -4 }, vPolvi = { -90, 0, 0 },
	oOlka = { 25, 0, 6 }, oKyynar = { 45, 0, 0 }, vOlka = { 25, 0, -6 }, vKyynar = { 45, 0, 0 } }
-- istuu pulpetissa: oletuskädet reisien päällä pöytälevyn alapuolella
P.istuu_rento = { koko = true, lantio = { 0, 0, 0, dy = -0.75 }, oLonkka = { 90, 0, 4 }, oPolvi = { -90, 0, 0 }, vLonkka = { 90, 0, -4 }, vPolvi = { -90, 0, 0 },
	oOlka = { 4, 0, 2 }, oKyynar = { 12, 0, 0 }, vOlka = { 4, 0, -2 }, vKyynar = { 12, 0, 0 } }
P.istuu_maassa = { koko = true, maahan = true, vartalo = { 8, 0, 0 }, oLonkka = { 90, 0, 6 }, oPolvi = { -8, 0, 0 }, vLonkka = { 90, 0, -6 }, vPolvi = { -8, 0, 0 },
	oOlka = { -30, 0, 18 }, vOlka = { -30, 0, -18 } }
P.polvillaan = { koko = true, maahan = true, oLonkka = { 0, 0, 5 }, oPolvi = { -90, 0, 0 }, oNilkka = { -70, 0, 0 }, vLonkka = { 0, 0, -5 }, vPolvi = { -90, 0, 0 }, vNilkka = { -70, 0, 0 } }
P.epatoivo = { koko = true, maahan = true, oLonkka = { 0, 0, 5 }, oPolvi = { -90, 0, 0 }, oNilkka = { -70, 0, 0 }, vLonkka = { 0, 0, -5 }, vPolvi = { -90, 0, 0 }, vNilkka = { -70, 0, 0 },
	oOlka = { 0, 0, 150 }, oKyynar = { 0, 0, 10 }, vOlka = { 0, 0, -150 }, vKyynar = { 0, 0, -10 }, paa = { 35, 0, 0 }, vartalo = { 12, 0, 0 }, ilme = "huuto" }
P.makaa_selallaan = { koko = true, maahan = true, lantio = { 90, 0, 0 }, oOlka = { 0, 0, 25 }, vOlka = { 0, 0, -25 }, oLonkka = { 0, 0, 6 }, vLonkka = { 0, 0, -6 } }
P.makaa_vatsallaan = { koko = true, maahan = true, lantio = { -90, 0, 0 }, paa = { 35, 0, 0 }, oOlka = { 0, 0, 20 }, vOlka = { 0, 0, -20 } }
P.kumarrus = { vartalo = { -50, 0, 0 }, paa = { -10, 0, 0 }, oOlka = { 0, 0, 0 }, vOlka = { 0, 0, 0 }, oKyynar = { 0, 0, 0 }, vKyynar = { 0, 0, 0 } }
P.nojaa_taakse = { vartalo = { 18, 0, 0 }, paa = { 12, 0, 0 }, oOlka = { 35, 0, 28 }, oKyynar = { 65, 0, 0 }, vOlka = { 35, 0, -28 }, vKyynar = { 65, 0, 0 } }
P.nojaa_eteen = { vartalo = { -25, 0, 0 }, paa = { 18, 0, 0 }, oOlka = { -25, 0, 10 }, vOlka = { -25, 0, -10 } }
-- selkä seinää vasten piiloutuessa: kämmenet seinää vasten sivuilla, rinta auki
P.seinaa_vasten = { vartalo = { 7, 0, 0 }, paa = { 5, 0, 0 }, oOlka = { -14, 0, 24 }, oKyynar = { 12, 0, 0 }, vOlka = { -14, 0, -24 }, vKyynar = { 12, 0, 0 } }
P.hyppy_ilmassa = { koko = true, oLonkka = { 70, 0, 6 }, oPolvi = { -110, 0, 0 }, vLonkka = { 70, 0, -6 }, vPolvi = { -110, 0, 0 },
	oOlka = { 0, 0, 150 }, oKyynar = { 0, 0, 15 }, vOlka = { 0, 0, -150 }, vKyynar = { 0, 0, -15 } }
P.ilohyppy = { koko = true, lantio = { 0, 0, 0, dy = 1.3 }, oLonkka = { 45, 0, 6 }, oPolvi = { -80, 0, 0 }, vLonkka = { 45, 0, -6 }, vPolvi = { -80, 0, 0 },
	oOlka = { 0, 0, 150 }, oKyynar = { 0, 0, 15 }, vOlka = { 0, 0, -150 }, vKyynar = { 0, 0, -15 }, paa = { 15, 0, 0 } }
P.lentaa_taakse = { koko = true, lantio = { 30, 0, 0 }, vartalo = { 12, 0, 0 }, paa = { 18, 0, 0 }, oOlka = { 105, 0, 30 }, vOlka = { 80, 0, -30 },
	oLonkka = { 45, 0, 5 }, vLonkka = { 65, 0, -5 }, vPolvi = { -35, 0, 0 } }
P.superman = { koko = true, lantio = { -80, 0, 0 }, paa = { 60, 0, 0 }, oOlka = { 175, 0, 5 }, vOlka = { 0, 0, -12 } }
P.juoksu_poosi = { koko = true, vartalo = { -15, 0, 0 }, oLonkka = { -30, 0, 0 }, oPolvi = { -85, 0, 0 }, vLonkka = { 55, 0, 0 }, vPolvi = { -40, 0, 0 },
	oOlka = { 60, 0, 10 }, oKyynar = { 85, 0, 0 }, vOlka = { -50, 0, -10 }, vKyynar = { 65, 0, 0 } }
P.pelkaa = { maahan = true, vartalo = { -15, 0, 0 }, paa = { -18, 0, 0 }, oKasi = { kohde = "paa", siirto = V3(0.3, -0.1, -0.95) }, vKasi = { kohde = "paa", siirto = V3(-0.3, 0.05, -0.95) },
	oLonkka = { 25, 0, 6 }, oPolvi = { -45, 0, 0 }, vLonkka = { 25, 0, -6 }, vPolvi = { -45, 0, 0 }, oNilkka = { 20, 0, 0 }, vNilkka = { 20, 0, 0 }, ilme = "pelko" }
P.suru = { vartalo = { -15, 0, 0 }, paa = { -35, 0, 0 }, oOlka = { 5, 0, -2 }, vOlka = { 5, 0, 2 }, oKyynar = { 5, 0, 0 }, vKyynar = { 5, 0, 0 }, ilme = "suru" }
P.vihainen = { oOlka = { 0, 0, 18 }, oKyynar = { 25, 0, 0 }, vOlka = { 0, 0, -18 }, vKyynar = { 25, 0, 0 }, vartalo = { -8, 0, 0 }, paa = { -8, 0, 0 }, ilme = "vihainen" }
P.itku = { oKasi = { kohde = "paa", siirto = V3(0.3, 0.05, -0.75) }, vKasi = { kohde = "paa", siirto = V3(-0.3, 0.05, -0.75) }, paa = { -20, 0, 0 }, vartalo = { -10, 0, 0 }, ilme = "itku" }
P.nauru_taakse = { vartalo = { 15, 0, 0 }, paa = { 20, 0, 0 }, oKasi = { kohde = "lantio", siirto = V3(0.5, 0.45, -0.65) }, vKasi = { kohde = "lantio", siirto = V3(-0.5, 0.45, -0.65) }, ilme = "naurava" }
P.nauru_eteen = { vartalo = { -15, 0, 0 }, oKasi = { kohde = "lantio", siirto = V3(0.5, 0.45, -0.65) }, vKasi = { kohde = "lantio", siirto = V3(-0.5, 0.45, -0.65) }, ilme = "naurava" }

-- v4.2: arkiset liikkeet ja eleiden osat (käsissä IK: kohde + siirto, x oikealle, y ylös, -z eteen)
P.ennakko = { vartalo = { -7, 0, 0 }, paa = { -6, 0, 0 }, oOlka = { -8, 0, 8 }, vOlka = { -8, 0, -8 }, oKyynar = { 20, 0, 0 }, vKyynar = { 20, 0, 0 },
	lantio = { 0, 0, 0, dy = -0.15 }, oLonkka = { 12, 0, 0 }, vLonkka = { 12, 0, 0 }, oPolvi = { -22, 0, 0 }, vPolvi = { -22, 0, 0 } }
P.kadet_taskuissa = { oKasi = { kohde = "lantio", siirto = V3(0.72, -0.35, -0.3) }, vKasi = { kohde = "lantio", siirto = V3(-0.72, -0.35, -0.3) }, vartalo = { 4, 0, 0 } }
P.kadet_paan_takana = { oKasi = { kohde = "paa", siirto = V3(0.4, 0.1, 0.45) }, vKasi = { kohde = "paa", siirto = V3(-0.4, 0.1, 0.45) }, vartalo = { 8, 0, 0 }, paa = { 10, 0, 0 } }
P.venyttely = { oOlka = { 0, 0, 165 }, oKyynar = { 0, 0, 5 }, vOlka = { 0, 0, -165 }, vKyynar = { 0, 0, -5 }, vartalo = { 12, 0, 0 }, paa = { 20, 0, 0 }, ilme = "silmat_kiinni" }
P.haukottelu = { oKasi = { kohde = "paa", siirto = V3(0.05, -0.3, -0.72) }, paa = { 18, 0, 0 }, vartalo = { 6, 0, 0 }, ilme = "haukotus" }
P.henkaisee = { oKasi = { kohde = "paa", siirto = V3(0.13, -0.3, -0.75) }, vKasi = { kohde = "paa", siirto = V3(-0.13, -0.32, -0.75) }, vartalo = { 6, 0, 0 }, paa = { 6, 0, 0 }, ilme = "shokki" }
P.kutsuu_a = { oKasi = { kohde = "rinta", siirto = V3(0.45, -0.15, -1.5) }, paa = { 0, 0, 5 } }
P.kutsuu_b = { oKasi = { kohde = "rinta", siirto = V3(0.45, 0.1, -0.85) }, paa = { 0, 0, 5 } }
P.torjuu_a = { oKasi = { kohde = "rinta", siirto = V3(0.45, 0.2, -1.25) }, vKasi = { kohde = "rinta", siirto = V3(-0.15, 0.2, -1.25) }, vartalo = { 6, 0, 0 } }
P.torjuu_b = { oKasi = { kohde = "rinta", siirto = V3(0.15, 0.2, -1.25) }, vKasi = { kohde = "rinta", siirto = V3(-0.45, 0.2, -1.25) }, vartalo = { 6, 0, 0 } }
P.koputtaa_a = { oKasi = { kohde = "rinta", siirto = V3(0.3, 0.5, -1.45) } }
P.koputtaa_b = { oKasi = { kohde = "rinta", siirto = V3(0.3, 0.5, -1.15) } }
P.kirjoittaa_a = { oKasi = { kohde = "rinta", siirto = V3(0.35, -0.55, -1.1) }, vKasi = { kohde = "rinta", siirto = V3(-0.3, -0.62, -1.05) }, paa = { -12, 0, 0 } }
P.kirjoittaa_b = { oKasi = { kohde = "rinta", siirto = V3(0.3, -0.62, -1.05) }, vKasi = { kohde = "rinta", siirto = V3(-0.35, -0.55, -1.1) }, paa = { -12, 0, 0 } }
P.syo_suu = { oKasi = { kohde = "paa", siirto = V3(0.08, -0.35, -0.62) }, paa = { -4, 0, 0 } }
P.syo_alas = { oKasi = { kohde = "rinta", siirto = V3(0.4, -0.6, -0.85) }, paa = { -8, 0, 0 } }
P.juo = { oKasi = { kohde = "paa", siirto = V3(0.08, -0.3, -0.6) }, paa = { 28, 0, 0 }, vartalo = { 6, 0, 0 } }
P.raapii_paata_a = { oKasi = { kohde = "paa", siirto = V3(0.5, 0.55, -0.1) }, paa = { 0, 0, -10 } }
P.raapii_paata_b = { oKasi = { kohde = "paa", siirto = V3(0.42, 0.62, 0.08) }, paa = { 0, 0, -12 } }
P.hengastyy_a = { vartalo = { -38, 0, 0 }, paa = { 25, 0, 0 }, oKasi = { kohde = "lantio", siirto = V3(0.55, -1.35, -0.75) }, vKasi = { kohde = "lantio", siirto = V3(-0.55, -1.35, -0.75) } }
P.hengastyy_b = { vartalo = { -32, 0, 0 }, paa = { 28, 0, 0 }, oKasi = { kohde = "lantio", siirto = V3(0.55, -1.3, -0.72) }, vKasi = { kohde = "lantio", siirto = V3(-0.55, -1.3, -0.72) } }
P.tervehtii = { oKasi = { kohde = "paa", siirto = V3(0.45, 0.3, -0.45) }, paa = { 5, 0, 0 } }
P.katsoo_kauas = { oKasi = { kohde = "paa", siirto = V3(0.1, 0.35, -0.55) }, paa = { 8, 0, 0 }, vartalo = { -4, 0, 0 } }
P.peukku = { oOlka = { 55, 0, 12 }, oKyynar = { 70, 0, 0 }, oRanne = { 0, 0, -20 } }
P.sapsahdys = { lantio = { 0, 0, 0, dy = 0.45 }, oOlka = { 0, 0, 65 }, oKyynar = { 0, 0, 45 }, vOlka = { 0, 0, -65 }, vKyynar = { 0, 0, -45 },
	vartalo = { 10, 0, 0 }, paa = { 12, 0, 0 }, ilme = "shokki" }
P.kurottaa_alas = { vartalo = { -55, 0, 0 }, paa = { 20, 0, 0 }, oOlka = { 60, 0, 5 }, oKyynar = { 10, 0, 0 }, vOlka = { 20, 0, -8 } }
P.tanssi_a = { vartalo = { 0, 15, 6 }, lantio = { 0, -8, 0, dx = 0.12 }, oOlka = { 0, 0, 125 }, oKyynar = { 0, 0, 55 }, vOlka = { 20, 0, -25 }, vKyynar = { 60, 0, 0 }, paa = { 0, -10, 8 } }
P.disco_a = { oOlka = { 165, 0, 25 }, oKyynar = { 5, 0, 0 }, vOlka = { 20, 0, -30 }, vKyynar = { 0, 0, 0 }, lantio = { 0, 10, 0, dx = 0.1 }, paa = { 10, -15, 0 } }
P.makaa_kylki = { koko = true, maahan = true, lantio = { 0, 0, 90 }, paa = { 0, 0, -25 }, oOlka = { 20, 0, 25 }, oKyynar = { 50, 0, 0 }, vOlka = { 70, 0, -10 },
	oLonkka = { 25, 0, 0 }, oPolvi = { -40, 0, 0 }, vLonkka = { 10, 0, 0 }, vPolvi = { -20, 0, 0 } }
P.istuu_nojaa = { koko = true, lantio = { 0, 0, 0, dy = -0.75 }, vartalo = { 14, 0, 0 }, paa = { 6, 0, 0 }, oLonkka = { 80, 0, 6 }, oPolvi = { -75, 0, 0 },
	vLonkka = { 80, 0, -6 }, vPolvi = { -75, 0, 0 }, oKasi = { kohde = "paa", siirto = V3(0.4, 0.1, 0.45) }, vKasi = { kohde = "paa", siirto = V3(-0.4, 0.1, 0.45) } }
P.lepotuoli = { koko = true, lantio = { 0, 0, 0, dy = 0.45 }, vartalo = { 20, 0, 0 }, paa = { 4, 0, 0 },
	oLonkka = { 84, 0, 6 }, oPolvi = { -26, 0, 0 }, vLonkka = { 84, 0, -6 }, vPolvi = { -26, 0, 0 },
	oKasi = { kohde = "paa", siirto = V3(0.4, 0.1, 0.45) }, vKasi = { kohde = "paa", siirto = V3(-0.4, 0.1, 0.45) } }
P.istuu_surullinen = { koko = true, lantio = { 0, 0, 0, dy = -0.75 }, vartalo = { -25, 0, 0 }, paa = { -30, 0, 0 }, oLonkka = { 90, 0, 4 }, oPolvi = { -90, 0, 0 },
	vLonkka = { 90, 0, -4 }, vPolvi = { -90, 0, 0 }, oKasi = { kohde = "lantio", siirto = V3(0.45, -0.1, -1.1) }, vKasi = { kohde = "lantio", siirto = V3(-0.45, -0.1, -1.1) }, ilme = "suru" }
P.puhuu_kasilla = { oKasi = { kohde = "rinta", siirto = V3(0.7, -0.4, -1.15) }, vKasi = { kohde = "rinta", siirto = V3(-0.7, -0.4, -1.15) }, vartalo = { -4, 0, 0 } }
P.laskee_sormilla = { oKasi = { kohde = "rinta", siirto = V3(0.25, -0.1, -1.1) }, vKasi = { kohde = "rinta", siirto = V3(-0.15, -0.2, -1.05) }, paa = { -12, 0, 0 } }
P.hiipii_kadet = { oKasi = { kohde = "rinta", siirto = V3(0.5, 0.1, -1.0) }, vKasi = { kohde = "rinta", siirto = V3(-0.5, 0.1, -1.0) } }

-- kävelytyylit (vain ylävartalo; kerrostuu kävelyanimaation päälle, kavelytyyli = "…")
P.kavely_hiipii = { vartalo = { -18, 0, 0 }, paa = { 14, 0, 0 }, oKasi = { kohde = "rinta", siirto = V3(0.5, 0.1, -1.0) }, vKasi = { kohde = "rinta", siirto = V3(-0.5, 0.1, -1.0) } }
P.kavely_ylpea = { vartalo = { 9, 0, 0 }, paa = { 12, 0, 0 } }
P.kavely_surullinen = { vartalo = { -12, 0, 0 }, paa = { -28, 0, 0 } }
P.kavely_kiire = { vartalo = { -14, 0, 0 }, paa = { 8, 0, 0 } }
P.kavely_reipas = { vartalo = { 3, 0, 0 }, paa = { 6, 0, 0 } }
P.kavely_zombi = { oOlka = { 90, 0, 4 }, oKyynar = { 8, 0, 0 }, vOlka = { 90, 0, -4 }, vKyynar = { 8, 0, 0 }, paa = { -5, 0, 10 }, vartalo = { -6, 0, 0 } }
K.KAVELYTYYLIT = { hiipii = { "kavely_hiipii", 0.6 }, ylpea = { "kavely_ylpea", 0.9 }, surullinen = { "kavely_surullinen", 0.7 }, kiire = { "kavely_kiire", 1.25 },
	reipas = { "kavely_reipas", 1.1 }, zombi = { "kavely_zombi", 0.6 } } -- { poosi, nopeuskerroin }

-- Vain asetukset.poosiversio=2 ottaa uudet väljät asennot käyttöön.
local P2 = {}
K.POOSIT2 = P2
P2.osoita_itseaan = { oKasi = { kohde = "rinta", siirto = V3(0.45, 0.25, -1.15), kyynarpaa = "alas" }, paa = { -8, 0, 0 } }
P2.kadet_lanteille = { oKasi = { kohde = "lantio", siirto = V3(1.55, 0.2, -0.65) }, vKasi = { kohde = "lantio", siirto = V3(-1.55, 0.2, -0.65) } }
P2.ylpea = { oKasi = { kohde = "lantio", siirto = V3(1.55, 0.2, -0.65) }, vKasi = { kohde = "lantio", siirto = V3(-1.55, 0.2, -0.65) }, vartalo = { 8, 0, 0 }, paa = { 12, 0, 0 } }
P2.kadet_poskille = { oKasi = { kohde = "paa", siirto = V3(1.4, -0.35, -0.8), kyynarpaa = "alas" }, vKasi = { kohde = "paa", siirto = V3(-1.4, -0.35, -0.8), kyynarpaa = "alas" }, vartalo = { 8, 0, 0 }, paa = { 6, 0, 0 } }
P2.nayttaa_lihaksia = { oOlka = { 15, 0, 80 }, oKyynar = { 65, 0, 0 }, vOlka = { 15, 0, -80 }, vKyynar = { 65, 0, 0 }, vartalo = { 5, 0, 0 } }
P2.istuu = { koko = true, lantio = { 0, 0, 0, dy = -0.75 }, oLonkka = { 90, 0, 4 }, oPolvi = { -90, 0, 0 }, vLonkka = { 90, 0, -4 }, vPolvi = { -90, 0, 0 },
	oKasi = { kohde = "lantio", siirto = V3(0.7, 0.1, -1.35), kyynarpaa = "alas" }, vKasi = { kohde = "lantio", siirto = V3(-0.7, 0.1, -1.35), kyynarpaa = "alas" } }
P2.istuu_rento = { koko = true, lantio = { 0, 0, 0, dy = -0.75 }, oLonkka = { 90, 0, 4 }, oPolvi = { -90, 0, 0 }, vLonkka = { 90, 0, -4 }, vPolvi = { -90, 0, 0 },
	oKasi = { kohde = "lantio", siirto = V3(0.7, 0.1, -1.35), kyynarpaa = "alas" }, vKasi = { kohde = "lantio", siirto = V3(-0.7, 0.1, -1.35), kyynarpaa = "alas" } }

-- näistä tehdään peilikuva nimellä <nimi>_v (vasen käsi/jalka)
K.PEILAA = { "kutsuu_a", "kutsuu_b", "koputtaa_a", "koputtaa_b", "tervehtii", "peukku", "raapii_paata_a", "raapii_paata_b", "katsoo_kauas",
	"tanssi_a", "disco_a", "syo_suu", "syo_alas", "juo", "makaa_kylki", "osoita", "osoita_ylos", "osoita_alas", "osoita_itseaan", "kasi_ylos", "vilkutus", "vilkutus_b", "tuuletus", "tuuletus_alas",
	"puhelin", "selfie", "facepalm", "miettii", "suu_kiinni", "lyonti", "kurkistaa", "potku_valmistelu", "potku", "dab", "polvi_maassa", "kasi_sydamella" }

---------------------------------------------------------------- ELEET (poosisarjat)
-- { pituus = kierroksen pituus, kerrat = oletustoistot, loppu = pito ennen vapautusta, pida = true (ei vapauteta),
--   { aika, "poosi", siirtymä, tyyli, ilme = "..." }, ... }
local E = {}
K.ELEET = E
E.nyokkaa = { pituus = 0.6, kerrat = 1, loppu = 0.05, { 0, "paa_alas", 0.12 }, { 0.15, "neutraali_paa", 0.12 }, { 0.3, "paa_alas", 0.12 }, { 0.45, "neutraali_paa", 0.12 } }
E.pudistaa = { pituus = 0.8, kerrat = 1, loppu = 0.05, { 0, "paa_pudistus_a", 0.12 }, { 0.16, "paa_pudistus_b", 0.14 }, { 0.34, "paa_pudistus_a", 0.14 }, { 0.52, "paa_pudistus_b", 0.14 }, { 0.68, "neutraali_paa", 0.1 } }
E.vilkuttaa = { pituus = 0.5, kerrat = 3, loppu = 0.15, { 0, "vilkutus", 0.2, "Sine" }, { 0.25, "vilkutus_b", 0.2, "Sine" } }
E.taputtaa = { pituus = 0.28, kerrat = 5, loppu = 0.1, { 0, "taputus_auki", 0.1 }, { 0.14, "taputus_kiinni", 0.08 } }
E.tuulettaa = { pituus = 0.4, kerrat = 2, loppu = 0.3, { 0, "tuuletus", 0.12, "Back" }, { 0.2, "tuuletus_alas", 0.12 } }
E.hyppii_ilosta = { pituus = 0.5, kerrat = 3, loppu = 0.1, { 0, "kyykky_kevyt", 0.1 }, { 0.12, "ilohyppy", 0.18, "Quad" }, { 0.32, "kyykky_kevyt", 0.16, "Quad" } }
E.tuplatakki = { kerrat = 1, loppu = 0.6, { 0, "paa_oikealle", 0.15 }, { 0.3, "neutraali_paa", 0.12 }, { 0.6, "paa_oikealle", 0.07, "Back", ilme = "shokki" } }
E.facepalm = { kerrat = 1, loppu = 1.2, { 0, "facepalm", 0.25 } }
E.olankohautus = { kerrat = 1, loppu = 0.7, { 0, "olankohautus", 0.15, "Back" } }
E.kumartaa = { kerrat = 1, loppu = 0.6, { 0, "kumarrus", 0.35 } }
E.lyo = { kerrat = 1, loppu = 0.25, { 0, "nyrkit", 0.1 }, { 0.14, "lyonti", 0.06, "Quad" }, { 0.4, "nyrkit", 0.12 } }
E.lyo_sarja = { pituus = 0.5, kerrat = 3, loppu = 0.2, { 0, "lyonti", 0.06 }, { 0.12, "nyrkit", 0.1 }, { 0.25, "lyonti_v", 0.06 }, { 0.37, "nyrkit", 0.1 } }
E.potkaisee = { kerrat = 1, loppu = 0.25, { 0, "potku_valmistelu", 0.12 }, { 0.16, "potku", 0.07, "Quad" } }
E.paniikki = { pituus = 0.26, kerrat = 6, loppu = 0.1, { 0, "paniikki_a", 0.12 }, { 0.13, "paniikki_b", 0.12 } }
E.nauraa = { pituus = 0.36, kerrat = 4, loppu = 0.1, { 0, "nauru_taakse", 0.15 }, { 0.18, "nauru_eteen", 0.16 } }
E.itkee = { kerrat = 1, loppu = 2, { 0, "itku", 0.3 } }
E.kaatuu_taakse = { kerrat = 1, pida = true, { 0, "lentaa_taakse", 0.18, "Quad" }, { 0.22, "makaa_selallaan", 0.35, "Bounce" } }
E.nousee = { kerrat = 1, loppu = 0.2, { 0, "polvillaan", 0.45 }, { 0.5, "kyykky", 0.3 }, { 0.8, "seisoo", 0.3 } }
E.dab = { kerrat = 1, loppu = 1.0, { 0, "dab", 0.12, "Back" } }
E.osoittaa = { kerrat = 1, loppu = 1.2, { 0, "osoita", 0.15, "Back" } }
E.ihmettelee = { kerrat = 1, loppu = 0.2, { 0, "paa_vasemmalle", 0.3 }, { 0.6, "paa_oikealle", 0.45 }, { 1.3, "neutraali_paa", 0.3 } }
E.selfie = { kerrat = 1, loppu = 1.5, { 0, "selfie", 0.3 } }
E.kutsuu = { pituus = 0.5, kerrat = 2, loppu = 0.2, { 0, "kutsuu_a", 0.18, "Sine" }, { 0.25, "kutsuu_b", 0.2, "Sine" } }
E.torjuu = { pituus = 0.36, kerrat = 3, loppu = 0.2, { 0, "torjuu_a", 0.16, "Sine", ilme = "irvistys" }, { 0.18, "torjuu_b", 0.16, "Sine" } }
E.koputtaa = { pituus = 0.3, kerrat = 3, loppu = 0.3, { 0, "koputtaa_a", 0.1 }, { 0.15, "koputtaa_b", 0.12 } }
E.kirjoittaa = { pituus = 0.24, kerrat = 8, loppu = 0.2, { 0, "kirjoittaa_a", 0.1, "Sine" }, { 0.12, "kirjoittaa_b", 0.1, "Sine" } }
E.syo = { pituus = 0.9, kerrat = 2, loppu = 0.2, { 0, "syo_suu", 0.25, "Sine", ilme = "tyytyvainen" }, { 0.45, "syo_alas", 0.3, "Sine" } }
P.aivastus_nousu={vartalo={12,0,0},paa={18,0,0},oKasi={kohde="paa",siirto=V3(0.15,-0.3,-0.65)}}
P.aivastus_laukaus={vartalo={-28,0,0},paa={-18,0,0},oKasi={kohde="paa",siirto=V3(0.15,-0.3,-0.6)},ilme="silmat_kiinni"}
P.kurkistus_suora={lantio={0,0,0,dx=0.45},vartalo={0,12,0},paa={0,-12,0}}
P.kompastus={koko=true,lantio={-12,0,0},vartalo={-35,0,0},paa={25,0,0},oOlka={80,0,15},vOlka={65,0,-15},
	oLonkka={35,0,0},oPolvi={-45,0,0},vLonkka={-15,0,0},ilme="shokki"}
E.aivastus={pituus=1.4,kerrat=1,{0,"aivastus_nousu",0.55,"Sine"},{0.65,"aivastus_laukaus",0.08},{0.9,"neutraali_paa",0.3}}
E.kurkistus={pituus=1,kerrat=1,pida=true,{0,"kurkistus_suora",0.4,"Sine"}}
E.paniikkijuoksu={pituus=0.3,looppi=true,liikkeessa=true,{0,"paniikki_a",0.14},{0.15,"paniikki_b",0.14}}
E.syo_silmukka={pituus=0.9,looppi=true,{0,"syo_suu",0.25,"Sine"},{0.45,"syo_alas",0.3,"Sine"}}
E.sapsahdus_hyppy={pituus=0.6,kerrat=1,hyppy=0.7,{0,"sapsahdys",0.07},{0.4,"kyykky_kevyt",0.12}}
E.kompastuu={pituus=1,kerrat=1,{0,"kompastus",0.12},{0.35,"kyykky_kevyt",0.2},{0.65,"seisoo",0.3}}
E.jahmettyy={erikois="jahmettyy"}
E.lasit_alas={erikois="lasit_alas"}
E.juo = { kerrat = 1, loppu = 0.3, { 0, "syo_alas", 0.2 }, { 0.25, "juo", 0.35, "Sine", ilme = "silmat_kiinni" }, { 1.2, "syo_alas", 0.3 } }
E.raapii_paata = { pituus = 0.3, kerrat = 4, loppu = 0.2, { 0, "raapii_paata_a", 0.14, "Sine", ilme = "hammentynyt" }, { 0.15, "raapii_paata_b", 0.14, "Sine" } }
E.hengastyy = { pituus = 0.7, kerrat = 3, loppu = 0.4, { 0, "hengastyy_a", 0.3, "Sine", ilme = "vasynyt" }, { 0.35, "hengastyy_b", 0.3, "Sine" } }
E.haukottelee = { kerrat = 1, loppu = 0.4, { 0, "haukottelu", 0.5, "Sine" }, { 1.3, "venyttely", 0.5, "Sine" } }
E.venyttelee = { kerrat = 1, loppu = 0.5, { 0, "venyttely", 0.6, "Sine" } }
E.tervehtii = { kerrat = 1, loppu = 0.8, { 0, "tervehtii", 0.15, "Back" } }
E.peukku = { kerrat = 1, loppu = 0.8, { 0, "peukku", 0.15, "Back", ilme = "virne" } }
E.sapsahtaa = { kerrat = 1, loppu = 0.35, { 0, "sapsahdys", 0.07, "Back" }, { 0.3, "pelkaa", 0.2 } }
E.henkaisee = { kerrat = 1, loppu = 1.0, { 0, "henkaisee", 0.12, "Back" } }
E.etsii = { kerrat = 1, loppu = 0.3, { 0, "katsoo_kauas", 0.25 }, { 0.3, "paa_vasemmalle", 0.35 }, { 0.9, "paa_oikealle", 0.45 }, { 1.6, "katsoo_kauas", 0.3 } }
E.tanssii = { pituus = 0.8, kerrat = 4, loppu = 0.2, { 0, "tanssi_a", 0.3, "Sine", ilme = "virne" }, { 0.4, "tanssi_a_v", 0.3, "Sine" } }
E.disco = { pituus = 0.9, kerrat = 3, loppu = 0.2, { 0, "disco_a", 0.2, "Back", ilme = "omahyvainen" }, { 0.45, "neutraali_kadet", 0.2 } }
E.kaatuu_eteen = { kerrat = 1, pida = true, { 0, "nojaa_eteen", 0.12, "Quad", ilme = "shokki" }, { 0.16, "makaa_vatsallaan", 0.3, "Bounce" } }
E.puhuu_kasilla = { pituus = 1.0, kerrat = 2, loppu = 0.25, { 0, "puhuu_kasilla", 0.3, "Sine" }, { 0.5, "selittaa_a", 0.3, "Sine" } }
E.laskee = { pituus = 0.45, kerrat = 3, loppu = 0.2, { 0, "laskee_sormilla", 0.15, "Sine", ilme = "miettii" }, { 0.22, "neutraali_paa", 0.12 } }
E.selittaa = { pituus = 1.1, kerrat = 2, loppu = 0.2, { 0, "selittaa_a", 0.3, "Sine" }, { 0.55, "selittaa_b", 0.3, "Sine" } }
E.hieroo_kasia = { pituus = 0.3, kerrat = 5, loppu = 0.3, { 0, "kadet_hieroo_a", 0.14, "Sine", ilme = "ilkea" }, { 0.15, "kadet_hieroo_b", 0.14, "Sine" } }
E.hermostuu = { kerrat = 1, loppu = 0.2, { 0, "paa_vasemmalle", 0.12, ilme = "hermostunut" }, { 0.3, "paa_oikealle", 0.15 }, { 0.6, "paa_vasemmalle", 0.15 }, { 0.9, "neutraali_paa", 0.2 } }

---------------------------------------------------------------- ILMEET (dynaaminen pää, FaceControls 0..1)
local I = {}
K.ILMEET = I
I.normaali = {}
I.hymy = { LeftLipCornerPuller = 0.9, RightLipCornerPuller = 0.9, LeftCheekRaiser = 0.5, RightCheekRaiser = 0.5 }
I.virne = { LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftCheekRaiser = 0.8, RightCheekRaiser = 0.8, LeftUpperLipRaiser = 0.35, RightUpperLipRaiser = 0.35,
	LeftLowerLipDepressor = 0.3, RightLowerLipDepressor = 0.3, JawDrop = 0.08, LeftLipStretcher = 0.3, RightLipStretcher = 0.3 }
I.naurava = { JawDrop = 0.55, LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftCheekRaiser = 1, RightCheekRaiser = 1, LeftEyeClosed = 0.55, RightEyeClosed = 0.55,
	LeftInnerBrowRaiser = 0.3, RightInnerBrowRaiser = 0.3 }
I.karmiva = { JawDrop = 0.12, LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftLipStretcher = 1, RightLipStretcher = 1, LeftCheekRaiser = 0.8, RightCheekRaiser = 0.8 }
I.shokki = { JawDrop = 0.75, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftOuterBrowRaiser = 1, RightOuterBrowRaiser = 1, LeftLipStretcher = 0.4, RightLipStretcher = 0.4,
	LeftEyeUpperLidRaiser = 1, RightEyeUpperLidRaiser = 1 }
I.yllattynyt = { LeftInnerBrowRaiser = 0.9, RightInnerBrowRaiser = 0.9, LeftOuterBrowRaiser = 0.9, RightOuterBrowRaiser = 0.9, LeftEyeUpperLidRaiser = 0.8, RightEyeUpperLidRaiser = 0.8,
	JawDrop = 0.35, Funneler = 0.3 }
I.pelko = { JawDrop = 0.3, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftBrowLowerer = 0.3, RightBrowLowerer = 0.3, LeftLipStretcher = 0.8, RightLipStretcher = 0.8,
	LeftEyeUpperLidRaiser = 0.8, RightEyeUpperLidRaiser = 0.8 }
I.kauhu = { JawDrop = 0.9, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftOuterBrowRaiser = 0.6, RightOuterBrowRaiser = 0.6, LeftBrowLowerer = 0.3, RightBrowLowerer = 0.3,
	LeftLipStretcher = 1, RightLipStretcher = 1, LeftEyeUpperLidRaiser = 1, RightEyeUpperLidRaiser = 1, Corrugator = 0.4 }
I.huuto = { JawDrop = 1, LeftLipStretcher = 0.7, RightLipStretcher = 0.7, LeftUpperLipRaiser = 0.6, RightUpperLipRaiser = 0.6, LeftLowerLipDepressor = 0.8, RightLowerLipDepressor = 0.8,
	LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftBrowLowerer = 0.4, RightBrowLowerer = 0.4, LeftEyeUpperLidRaiser = 0.7, RightEyeUpperLidRaiser = 0.7,
	LeftNoseWrinkler = 0.3, RightNoseWrinkler = 0.3 }
I.paniikki = { JawDrop = 0.6, LeftLipStretcher = 1, RightLipStretcher = 1, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftEyeUpperLidRaiser = 1, RightEyeUpperLidRaiser = 1, Corrugator = 0.5 }
I.vihainen = { LeftBrowLowerer = 1, RightBrowLowerer = 1, LeftLipStretcher = 0.3, RightLipStretcher = 0.3, JawDrop = 0.1, LeftNoseWrinkler = 0.3, RightNoseWrinkler = 0.3,
	LipPresser = 0.4, LeftEyeUpperLidRaiser = 0.3, RightEyeUpperLidRaiser = 0.3 }
I.raivo = { LeftBrowLowerer = 1, RightBrowLowerer = 1, LeftNoseWrinkler = 0.8, RightNoseWrinkler = 0.8, LeftUpperLipRaiser = 0.8, RightUpperLipRaiser = 0.8, JawDrop = 0.35,
	LeftLipStretcher = 0.8, RightLipStretcher = 0.8, Corrugator = 1, LeftEyeUpperLidRaiser = 0.6, RightEyeUpperLidRaiser = 0.6 }
I.suru = { LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftBrowLowerer = 0.2, RightBrowLowerer = 0.2, LeftLipCornerDown = 1, RightLipCornerDown = 1, ChinRaiser = 0.5,
	LeftEyeClosed = 0.2, RightEyeClosed = 0.2, EyesLookDown = 0.3 }
I.itku = { LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, Corrugator = 0.6, LeftLipCornerDown = 1, RightLipCornerDown = 1, JawDrop = 0.35, LeftLipStretcher = 0.6, RightLipStretcher = 0.6,
	LeftEyeClosed = 0.7, RightEyeClosed = 0.7, ChinRaiser = 0.4 }
I.inho = { LeftNoseWrinkler = 1, RightNoseWrinkler = 1, LeftUpperLipRaiser = 0.9, RightUpperLipRaiser = 0.9, LeftBrowLowerer = 0.6, RightBrowLowerer = 0.6,
	LeftLipCornerDown = 0.4, RightLipCornerDown = 0.4, LeftEyeClosed = 0.25, RightEyeClosed = 0.25, MouthLeft = 0.3 }
I.epaily = { LeftBrowLowerer = 0.8, RightOuterBrowRaiser = 0.7, RightInnerBrowRaiser = 0.3, LeftEyeClosed = 0.35, RightEyeClosed = 0.3, LipPresser = 0.5, MouthRight = 0.3 }
I.hammentynyt = { LeftInnerBrowRaiser = 0.8, LeftOuterBrowRaiser = 0.6, RightBrowLowerer = 0.6, MouthLeft = 0.4, LipPresser = 0.3, EyesLookUp = 0.3 }
I.tylsistynyt = { LeftEyeClosed = 0.45, RightEyeClosed = 0.45, LipPresser = 0.3, MouthLeft = 0.2, LeftLipCornerDown = 0.2, RightLipCornerDown = 0.2 }
I.vasynyt = { LeftEyeClosed = 0.6, RightEyeClosed = 0.6, JawDrop = 0.1, LeftInnerBrowRaiser = 0.3, RightInnerBrowRaiser = 0.3, LeftLipCornerDown = 0.3, RightLipCornerDown = 0.3 }
I.silmat_kiinni = { LeftEyeClosed = 1, RightEyeClosed = 1 }
I.iske = { LeftEyeClosed = 1, LeftCheekRaiser = 0.6, LeftLipCornerPuller = 0.6, RightLipCornerPuller = 0.9, RightCheekRaiser = 0.3 }
I.omahyvainen = { RightLipCornerPuller = 1, LeftLipCornerPuller = 0.2, RightCheekRaiser = 0.5, LeftEyeClosed = 0.3, RightEyeClosed = 0.3, LeftBrowLowerer = 0.2, RightOuterBrowRaiser = 0.3 }
I.pusu = { Pucker = 1, Funneler = 0.4, LeftEyeClosed = 0.7, RightEyeClosed = 0.7 }
I.kieli = { JawDrop = 0.3, TongueOut = 1, TongueDown = 0.3, LeftLipCornerPuller = 0.5, RightLipCornerPuller = 0.5, LeftEyeClosed = 0.3 }
I.miettii = { EyesLookUp = 0.6, EyesLookRight = 0.4, MouthRight = 0.4, LipPresser = 0.4, LeftBrowLowerer = 0.4, RightOuterBrowRaiser = 0.4 }
I.nolo = { LeftLipCornerPuller = 0.5, RightLipCornerPuller = 0.5, LipPresser = 0.4, EyesLookDown = 0.7, LeftInnerBrowRaiser = 0.6, RightInnerBrowRaiser = 0.6, LeftEyeClosed = 0.2, RightEyeClosed = 0.2 }
I.tyytyvainen = { LeftLipCornerPuller = 0.6, RightLipCornerPuller = 0.6, LeftCheekRaiser = 0.4, RightCheekRaiser = 0.4, LeftEyeClosed = 0.5, RightEyeClosed = 0.5 }
I.posket = { LeftCheekPuff = 1, RightCheekPuff = 1, LipsTogether = 1 }
-- meemi-ilmeet
I.irvistys = { LeftLipStretcher = 1, RightLipStretcher = 1, LeftUpperLipRaiser = 0.45, RightUpperLipRaiser = 0.45, LeftLowerLipDepressor = 0.55, RightLowerLipDepressor = 0.55,
	LeftInnerBrowRaiser = 0.6, RightInnerBrowRaiser = 0.6, LeftEyeClosed = 0.3, RightEyeClosed = 0.3, LeftNoseWrinkler = 0.3, RightNoseWrinkler = 0.3 }
I.hermostunut = { LeftLipCornerPuller = 0.5, RightLipCornerPuller = 0.5, LeftLipStretcher = 0.6, RightLipStretcher = 0.6, LeftInnerBrowRaiser = 0.9, RightInnerBrowRaiser = 0.9,
	Corrugator = 0.3, LeftEyeUpperLidRaiser = 0.35, RightEyeUpperLidRaiser = 0.35, LipsTogether = 0.4 }
I.ilkea = { LeftLipCornerPuller = 1, RightLipCornerPuller = 0.8, LeftCheekRaiser = 0.7, RightCheekRaiser = 0.6, LeftBrowLowerer = 1, RightBrowLowerer = 1,
	LeftEyeClosed = 0.3, RightEyeClosed = 0.3, LeftUpperLipRaiser = 0.25, RightUpperLipRaiser = 0.25, LeftLipStretcher = 0.4, RightLipStretcher = 0.4 }
I.bruh = { LeftEyeClosed = 0.45, RightEyeClosed = 0.45, LipsTogether = 0.6, LipPresser = 0.3, ChinRaiser = 0.3, LeftBrowLowerer = 0.15, RightBrowLowerer = 0.15 }
I.sivusilma = { EyesLookLeft = 0.85, LeftEyeClosed = 0.35, RightEyeClosed = 0.35, LipPresser = 0.5, LeftBrowLowerer = 0.45, RightBrowLowerer = 0.45, MouthRight = 0.2 }
I.sivusilma_b = { EyesLookRight = 0.85, LeftEyeClosed = 0.35, RightEyeClosed = 0.35, LipPresser = 0.5, LeftBrowLowerer = 0.45, RightBrowLowerer = 0.45, MouthLeft = 0.2 }
I.rakastunut = { LeftCheekRaiser = 0.7, RightCheekRaiser = 0.7, LeftLipCornerPuller = 0.8, RightLipCornerPuller = 0.8, LeftEyeClosed = 0.35, RightEyeClosed = 0.35,
	LeftInnerBrowRaiser = 0.6, RightInnerBrowRaiser = 0.6 }
I.pettynyt = { LeftLipCornerDown = 0.7, RightLipCornerDown = 0.7, LeftEyeClosed = 0.35, RightEyeClosed = 0.35, ChinRaiser = 0.45, LeftBrowLowerer = 0.3, RightBrowLowerer = 0.3,
	EyesLookDown = 0.35 }
I.helpottunut = { LeftEyeClosed = 0.8, RightEyeClosed = 0.8, LeftLipCornerPuller = 0.5, RightLipCornerPuller = 0.5, LeftInnerBrowRaiser = 0.6, RightInnerBrowRaiser = 0.6, JawDrop = 0.15 }
I.innoissaan = { JawDrop = 0.35, LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftCheekRaiser = 0.7, RightCheekRaiser = 0.7, LeftInnerBrowRaiser = 0.8, RightInnerBrowRaiser = 0.8,
	LeftOuterBrowRaiser = 0.8, RightOuterBrowRaiser = 0.8, LeftEyeUpperLidRaiser = 0.6, RightEyeUpperLidRaiser = 0.6 }
I.keskittynyt = { LeftBrowLowerer = 0.6, RightBrowLowerer = 0.6, LeftEyeClosed = 0.2, RightEyeClosed = 0.2, TongueOut = 0.35, MouthLeft = 0.4, JawDrop = 0.12 }
I.viaton = { Pucker = 1, Funneler = 0.3, EyesLookUp = 0.6, LeftOuterBrowRaiser = 0.5, RightOuterBrowRaiser = 0.5, LeftInnerBrowRaiser = 0.3, RightInnerBrowRaiser = 0.3 }
I.kiusaantunut = { LeftBrowLowerer = 0.6, RightBrowLowerer = 0.6, LeftEyeClosed = 0.4, RightEyeClosed = 0.4, LipPresser = 0.6, MouthRight = 0.3, LeftNoseWrinkler = 0.2, RightNoseWrinkler = 0.2 }
I.hammasta_purren = { LeftLipStretcher = 1, RightLipStretcher = 1, LeftUpperLipRaiser = 0.7, RightUpperLipRaiser = 0.7, LeftLowerLipDepressor = 0.7, RightLowerLipDepressor = 0.7,
	LeftBrowLowerer = 1, RightBrowLowerer = 1, Corrugator = 0.6, LeftNoseWrinkler = 0.5, RightNoseWrinkler = 0.5 }
I.kuolaa = { JawDrop = 0.3, TongueOut = 0.5, LeftEyeUpperLidRaiser = 0.6, RightEyeUpperLidRaiser = 0.6, LeftLipCornerPuller = 0.4, RightLipCornerPuller = 0.4,
	LeftInnerBrowRaiser = 0.5, RightInnerBrowRaiser = 0.5 }
I.haukotus = { JawDrop = 1, LeftEyeClosed = 0.9, RightEyeClosed = 0.9, Funneler = 0.3, LeftInnerBrowRaiser = 0.5, RightInnerBrowRaiser = 0.5 }
I.jahmettynyt = { JawDrop = 0.45, LeftEyeUpperLidRaiser = 0.55, RightEyeUpperLidRaiser = 0.55 }

---------------------------------------------------------------- ÄÄNET (nimi -> id; myös rbxassetid-numerot käyvät suoraan)
K.AANET = {
	ding = "rbxasset://sounds/electronicpingshort.wav", tomahdys = "rbxasset://sounds/collide.wav", oof = "rbxasset://sounds/uuhhh.mp3",
	hyppy = "rbxasset://sounds/action_jump.mp3", putoaminen = "rbxasset://sounds/action_falling.mp3", loiskis = "rbxasset://sounds/impact_water.mp3",
	klikkaus = "rbxasset://sounds/button.wav", napsautus = "rbxasset://sounds/snap.wav", klik = "rbxasset://sounds/clickfast.wav",
	kytkin = "rbxasset://sounds/switch.wav", lasi = "rbxasset://sounds/glassbreak.wav", litsahdys = "rbxasset://sounds/splat.wav",
	isku = "rbxasset://sounds/hit.wav", voitto = "rbxasset://sounds/victory.wav", boom = "rbxasset://sounds/bass.wav",
	laukaus = "rbxasset://sounds/Rocket shot.wav", raketti = "rbxasset://sounds/Launching rocket.wav", suhahdus = "rbxasset://sounds/Rocket whoosh 01.wav",
	whoosh = "rbxasset://sounds/swordlunge.wav", viuh = "rbxasset://sounds/swordslash.wav", miekka = "rbxasset://sounds/unsheath.wav",
	haamu = "rbxasset://sounds/HalloweenGhost.wav", askeleet = "rbxasset://sounds/action_footsteps_plastic.mp3", askeleet2 = "rbxasset://sounds/bfsl-minifigfoots1.mp3",
	nousu = "rbxasset://sounds/action_get_up.mp3", uinti = "rbxasset://sounds/action_swim.mp3", laskeutuminen = "rbxasset://sounds/action_jump_land.mp3",
	auts = "rbxasset://sounds/Kid saying Ouch.wav", paintball = "rbxasset://sounds/paintball.wav",
}

---------------------------------------------------------------- ESINEET (ota = "nimi": luodaan käteen)
-- osa: { nimi, {koko}, {paikka}, {r,g,b}, materiaali, muoto ("sylinteri"|"pallo"|"kiila"), kierto = {x,y,z}, valo = {kirkkaus, kantama, {r,g,b}} }
-- pysty = true: esine pysyy pystyssä hahmon suunnassa käden kohdalla (x oikealle, y ylös, -z eteen);
-- muuten esine seuraa kämmentä (käsi alhaalla: -z = eteenpäin, -y = alas).
local SYL = { 0, 0, 90 }
K.ESINEET = {
	puhelin = { pysty = true, { "Runko", { 0.5, 0.95, 0.08 }, { 0, 0.3, -0.15 }, { 25, 25, 30 } },
		{ "Naytto", { 0.44, 0.84, 0.02 }, { 0, 0.3, -0.2 }, { 90, 160, 255 }, "Neon" } },
	muki = { pysty = true, { "Muki", { 0.6, 0.5, 0.5 }, { 0, 0.15, -0.3 }, { 240, 240, 235 }, "SmoothPlastic", "sylinteri", kierto = SYL },
		{ "Kahva", { 0.1, 0.32, 0.12 }, { 0.3, 0.15, -0.3 }, { 240, 240, 235 } }, { "Kahvi", { 0.02, 0.44, 0.44 }, { 0, 0.44, -0.3 }, { 90, 55, 30 }, "SmoothPlastic", "sylinteri", kierto = SYL } },
	limsa = { pysty = true, { "Tolkki", { 0.65, 0.36, 0.36 }, { 0, 0.15, -0.28 }, { 210, 30, 40 }, "Metal", "sylinteri", kierto = SYL } },
	kirja = { pysty = true, { "Kansi", { 0.95, 1.25, 0.28 }, { 0, 0.2, -0.3 }, { 170, 50, 50 } }, { "Sivut", { 0.88, 1.17, 0.3 }, { 0.04, 0.2, -0.3 }, { 245, 240, 225 } } },
	paperi = { pysty = true, { "Paperi", { 0.85, 1.1, 0.03 }, { 0, 0.3, -0.3 }, { 250, 250, 250 } }, { "Arvosana", { 0.25, 0.25, 0.02 }, { 0.2, 0.62, -0.32 }, { 220, 30, 30 }, "Neon" } },
	laukku = { pysty = true, { "Laukku", { 1.3, 1, 0.55 }, { 0, -0.65, 0 }, { 60, 90, 160 }, "Fabric" }, { "Hihna", { 0.12, 0.6, 0.12 }, { 0, -0.05, 0 }, { 30, 30, 35 } } },
	pizza = { pysty = true, { "Laatikko", { 1.7, 0.22, 1.7 }, { 0, 0.05, -0.75 }, { 225, 200, 160 }, "Cardboard" } },
	-- pizzapala: kaksi kiilaa kolmioksi (kärki eteen), reunus kädessä, kaksi pepperonia
	pizzapala = { pysty = true, { "Pala1", { 0.08, 0.45, 1.1 }, { -0.225, 0.05, -0.55 }, { 250, 200, 85 }, "SmoothPlastic", "kiila", kierto = { 0, 0, 90 } },
		{ "Pala2", { 0.08, 0.45, 1.1 }, { 0.225, 0.05, -0.55 }, { 250, 200, 85 }, "SmoothPlastic", "kiila", kierto = { 0, 0, -90 } },
		{ "Reunus", { 0.95, 0.17, 0.17 }, { 0, 0.07, 0 }, { 200, 140, 70 }, "SmoothPlastic", "sylinteri" },
		{ "Pepperoni1", { 0.03, 0.2, 0.2 }, { -0.1, 0.1, -0.35 }, { 180, 40, 35 }, "SmoothPlastic", "sylinteri", kierto = { 0, 0, 90 } },
		{ "Pepperoni2", { 0.03, 0.17, 0.17 }, { 0.12, 0.1, -0.6 }, { 180, 40, 35 }, "SmoothPlastic", "sylinteri", kierto = { 0, 0, 90 } } },
	pallo = { pysty = true, { "Pallo", { 1, 1, 1 }, { 0, 0, -0.5 }, { 235, 120, 40 }, "SmoothPlastic", "pallo" } },
	jaatelo = { pysty = true, { "Tuutti", { 0.55, 0.28, 0.28 }, { 0, 0.15, -0.25 }, { 210, 160, 90 }, "SmoothPlastic", "sylinteri", kierto = SYL },
		{ "Pallo", { 0.42, 0.42, 0.42 }, { 0, 0.55, -0.25 }, { 255, 170, 200 }, "SmoothPlastic", "pallo" } },
	lahja = { pysty = true, { "Paketti", { 1, 0.85, 1 }, { 0, 0.1, -0.55 }, { 210, 40, 50 } }, { "Nauha1", { 1.02, 0.87, 0.18 }, { 0, 0.1, -0.55 }, { 250, 210, 60 } },
		{ "Nauha2", { 0.18, 0.87, 1.02 }, { 0, 0.1, -0.55 }, { 250, 210, 60 } } },
	kyltti = { pysty = true, { "Keppi", { 0.12, 3, 0.12 }, { 0, 1.2, -0.2 }, { 150, 105, 68 }, "Wood" }, { "Taulu", { 2.4, 1.6, 0.1 }, { 0, 3.1, -0.2 }, { 250, 250, 245 } } },
	miekka = { { "Kahva", { 0.2, 0.2, 0.8 }, { 0, -0.15, -0.1 }, { 60, 40, 30 } }, { "Vaste", { 1, 0.14, 0.18 }, { 0, -0.15, -0.55 }, { 200, 170, 60 }, "Metal" },
		{ "Terä", { 0.1, 0.32, 3.2 }, { 0, -0.15, -2.2 }, { 210, 215, 225 }, "Metal" } },
	maila = { { "Maila", { 0.3, 0.3, 3 }, { 0, -0.15, -1.3 }, { 190, 150, 100 }, "Wood" } },
	-- pyöreä pesäpallomaila: nuppi, teipattu kahva, kapeneva varsi ja paksu pää
	pesapallomaila = { { "Nuppi", { 0.12, 0.32, 0.32 }, { 0, -0.15, 0.36 }, { 55, 42, 34 }, "Wood", "sylinteri", kierto = { 0, 90, 0 } },
		{ "Kahva", { 1.2, 0.2, 0.2 }, { 0, -0.15, -0.3 }, { 55, 42, 34 }, "Fabric", "sylinteri", kierto = { 0, 90, 0 } },
		{ "Varsi", { 0.7, 0.28, 0.28 }, { 0, -0.15, -1.25 }, { 205, 165, 110 }, "Wood", "sylinteri", kierto = { 0, 90, 0 } },
		{ "Paksu", { 1.2, 0.42, 0.42 }, { 0, -0.15, -2.2 }, { 215, 175, 120 }, "Wood", "sylinteri", kierto = { 0, 90, 0 } },
		{ "Paa", { 0.42, 0.42, 0.42 }, { 0, -0.15, -2.8 }, { 215, 175, 120 }, "Wood", "pallo" } },
	taskulamppu = { { "Runko", { 0.28, 0.28, 1 }, { 0, -0.15, -0.45 }, { 40, 40, 45 }, "Metal" },
		{ "Linssi", { 0.26, 0.26, 0.05 }, { 0, -0.15, -0.97 }, { 255, 250, 220 }, "Neon", valo = { 3, 40, { 255, 245, 220 } } } },
}

---------------------------------------------------------------- PUHEÄÄNET (siansaksa: lyhyt pätkä ääntä jokaisella tavulla)
-- aani = nimi/id, savel = perussävel, vaihtelu = satunnainen sävelero, alku = {min, max} (mistä kohtaa näytettä pätkä otetaan),
-- pituus = pätkän pituus (s), voimakkuus. Oma ääni: asetukset.puheaanet = { Kettu = { aani = 1234567, savel = 1.2 } }
K.PUHEAANET = {
	piippi = { aani = "ding", savel = 2.1, vaihtelu = 0.35, pituus = 0.07, voimakkuus = 0.3 },
	matala = { aani = "ding", savel = 1.25, vaihtelu = 0.2, pituus = 0.08, voimakkuus = 0.35 },
	lapsi = { aani = "auts", savel = 1.25, vaihtelu = 0.25, alku = { 0.02, 0.2 }, pituus = 0.09, voimakkuus = 0.55 },
	mumina = { aani = "oof", savel = 1.1, vaihtelu = 0.25, alku = { 0.03, 0.3 }, pituus = 0.1, voimakkuus = 0.5 },
	hirvio = { aani = "oof", savel = 0.6, vaihtelu = 0.12, alku = { 0.03, 0.3 }, pituus = 0.13, voimakkuus = 0.6 },
	robotti = { aani = "klik", savel = 0.9, vaihtelu = 0.05, pituus = 0.06, voimakkuus = 0.5 },
	haamu = { aani = "haamu", savel = 1.4, vaihtelu = 0.3, alku = { 0.1, 0.8 }, pituus = 0.12, voimakkuus = 0.45 },
}
-- oletusäänet, joista hahmolle valitaan nimen perusteella oma (sävel vaihtelee hahmoittain)
K.PUHEAANI_OLETUS = { "piippi", "matala" }

---------------------------------------------------------------- TTS-ÄÄNET (oikea puhe: asetukset.tts / rivillä tts = "nimi"; Robloxin AudioTextToSpeech)
-- id = Robloxin VoiceId, savel = sävelsiirto puolisävelaskelina (-12..12), nopeus = puhenopeus (0.5..2), voimakkuus (0..3)
K.TTS_AANET = {
	brit_mies = { id = "1" }, brit_nainen = { id = "2" },
	us_mies = { id = "3" }, us_nainen = { id = "4" }, us_mies2 = { id = "5" }, us_nainen2 = { id = "6" },
	aus_mies = { id = "7" }, aus_nainen = { id = "8" },
	retro = { id = "9" }, retro2 = { id = "10" }, juontaja = { id = "11" },
	-- hahmoäänet (sävel ja tempo muutettu)
	lapsi = { id = "4", savel = 4, nopeus = 1.08 },
	poika = { id = "5", savel = 3, nopeus = 1.05 },
	tytto = { id = "6", savel = 3, nopeus = 1.05 },
	vanhus = { id = "1", savel = -3, nopeus = 0.85 },
	sigma = { id = "3", savel = -5, nopeus = 0.9 },
	orava = { id = "6", savel = 9, nopeus = 1.25 },
	hirvio = { id = "5", savel = -10, nopeus = 0.8 },
	robotti = { id = "9", nopeus = 0.95 },
}
-- asetukset.tts = true: hahmot saavat eri äänet tässä järjestyksessä (ensimmäisestä puhujasta alkaen)
K.TTS_OLETUS = { "us_mies", "us_nainen", "brit_mies", "brit_nainen", "us_mies2", "us_nainen2", "aus_mies", "aus_nainen" }
K.TTS_KERTOJA = "juontaja"

---------------------------------------------------------------- ÄÄNISUOTIMET (suodin = "nimi"): puheen efektiketju Robloxin Audio*-efekteillä
K.AANISUOTIMET = {
	puhelin = { { "AudioEqualizer", { LowGain = -40, MidGain = 3, HighGain = -30, MidRange = NumberRange.new(400, 3200) } }, { "AudioDistortion", { Level = 0.2 } } },
	radio = { { "AudioEqualizer", { LowGain = -40, MidGain = 6, HighGain = -24, MidRange = NumberRange.new(600, 2600) } }, { "AudioDistortion", { Level = 0.5 } } },
	megafoni = { { "AudioEqualizer", { LowGain = -30, MidGain = 8, HighGain = -12, MidRange = NumberRange.new(800, 3500) } }, { "AudioDistortion", { Level = 0.75 } } },
	kaiku = { { "AudioEcho", { DelayTime = 0.24, Feedback = 0.45, DryLevel = 0, WetLevel = -3 } } },
	halli = { { "AudioReverb", { DecayTime = 2.8, DryLevel = 0, WetLevel = -2 } } },
	ajatus = { { "AudioReverb", { DecayTime = 1.4, DryLevel = -1, WetLevel = -5 } } },
	robotti = { { "AudioFlanger", { Depth = 0.8, Mix = 0.7, Rate = 2 } }, { "AudioDistortion", { Level = 0.15 } } },
}

---------------------------------------------------------------- FILTTERIT (ColorCorrection + lisät)
K.FILTTERIT = {
	normaali = {},
	mustavalko = { Saturation = -1, Contrast = 0.12 },
	sepia = { Saturation = -0.65, TintColor = Color3.fromRGB(255, 226, 185), Contrast = 0.05 },
	vanha = { Saturation = -0.7, TintColor = Color3.fromRGB(255, 225, 180), Contrast = 0.1, Brightness = -0.03, vinjetti = 0.8 },
	punainen = { TintColor = Color3.fromRGB(255, 120, 120), Saturation = 0.2, Contrast = 0.25 },
	kylma = { TintColor = Color3.fromRGB(190, 215, 255), Saturation = -0.2 },
	lammin = { TintColor = Color3.fromRGB(255, 226, 190), Saturation = 0.12 },
	kauhu = { Saturation = -0.55, TintColor = Color3.fromRGB(205, 255, 215), Contrast = 0.35, Brightness = -0.08, vinjetti = 0.9 },
	unelma = { Brightness = 0.08, Saturation = -0.1, Contrast = -0.12, sumennus = 3, bloom = 1.2 },
	muisto = { Saturation = -0.7, TintColor = Color3.fromRGB(255, 240, 220), Brightness = 0.05, sumennus = 2, vinjetti = 0.7 },
	kirkas = { Saturation = 0.45, Contrast = 0.2 },
	kontrasti = { Contrast = 0.4, Saturation = 0.25 },
	yonako = { Saturation = -1, TintColor = Color3.fromRGB(120, 255, 120), Brightness = 0.12, Contrast = 0.2, vinjetti = 0.8 },
	raivo = { TintColor = Color3.fromRGB(255, 90, 90), Saturation = 0.3, Contrast = 0.45, Brightness = -0.02, vinjetti = 0.6 },
	aavemainen = { Saturation = -0.4, TintColor = Color3.fromRGB(190, 200, 255), Brightness = 0.04, bloom = 1.5 },
	myrkky = { TintColor = Color3.fromRGB(170, 255, 140), Saturation = 0.1 },
	-- valvontakameran yökuva (viileä, tummempi, vinjetti; yhdessä valvonta = "03:00 AM" -kehyksen kanssa)
	valvonta = { Saturation = -0.3, TintColor = Color3.fromRGB(205, 222, 255), Brightness = -0.06, Contrast = 0.18, vinjetti = 0.65 },
}

---------------------------------------------------------------- TEKSTITYYLIT (teksti/otsikko: tyyli="...")
local VALK, MUSTA = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
K.TEKSTITYYLIT = {
	tiktok = { fontti = "GothamBold", vari = VALK, reuna = MUSTA, paksuus = 1 },
	meemi = { fontti = "LuckiestGuy", vari = VALK, reuna = MUSTA, paksuus = 1.6, isot = true, koko = 1.25 },
	tekstitys = { fontti = "BuilderSansBold", vari = Color3.fromRGB(255, 232, 70), reuna = MUSTA, paksuus = 1, paikka = "ala", koko = 0.9 },
	iso = { fontti = "GothamBlack", vari = VALK, reuna = MUSTA, paksuus = 2, koko = 2.2, paikka = "keski", pop = true },
	kauhu = { fontti = "Creepster", vari = Color3.fromRGB(230, 30, 30), reuna = Color3.fromRGB(20, 0, 0), paksuus = 1.2, koko = 1.4 },
	kasin = { fontti = "PermanentMarker", vari = VALK, reuna = MUSTA, paksuus = 1 },
	sarjakuva = { fontti = "Bangers", vari = Color3.fromRGB(255, 230, 40), reuna = MUSTA, paksuus = 1.8, koko = 1.3 },
	konekirjoitus = { fontti = "SpecialElite", vari = VALK, reuna = MUSTA, paksuus = 0.8, kirjoitus = true },
	uutinen = { fontti = "GothamBlack", vari = VALK, tausta = Color3.fromRGB(200, 20, 30), paikka = "ala", koko = 0.9, isot = true },
}

---------------------------------------------------------------- VALAISTUKSET (asetukset.valaistus / valaistus = "nimi", kesto)
-- Lighting-ominaisuudet + atmosfaari, bloom, auringonsateet ja savy (ColorCorrection). Värit {r,g,b}.
local function valaistus(v, atm, bloom, sateet, savy) v.atmosfaari, v.bloom, v.auringonsateet, v.savy = atm, bloom, sateet, savy return v end
K.VALAISTUKSET = {
	elokuva = valaistus({ vinjetti = 0.35, ClockTime = 15.2, Brightness = 2.4, Ambient = { 72, 74, 86 }, OutdoorAmbient = { 125, 128, 142 }, ExposureCompensation = 0.1,
		EnvironmentDiffuseScale = 0.7, EnvironmentSpecularScale = 0.7, ShadowSoftness = 0.2, GeographicLatitude = 38 },
		{ Density = 0.28, Haze = 1.1, Glare = 0.25, Offset = 0.15, Color = { 205, 214, 228 }, Decay = { 110, 116, 132 } },
		{ Intensity = 0.5, Size = 28, Threshold = 1.5 }, { Intensity = 0.06, Spread = 0.7 },
		{ Brightness = 0.02, Contrast = 0.14, Saturation = 0.12, TintColor = { 255, 249, 242 } }),
	aurinkoinen = valaistus({ ClockTime = 13, Brightness = 3, Ambient = { 90, 90, 95 }, OutdoorAmbient = { 140, 140, 150 }, ExposureCompensation = 0,
		EnvironmentDiffuseScale = 0.8, EnvironmentSpecularScale = 0.8, ShadowSoftness = 0.15, GeographicLatitude = 30 },
		{ Density = 0.22, Haze = 0.6, Glare = 0.1, Offset = 0.1, Color = { 200, 220, 245 }, Decay = { 120, 140, 170 } },
		{ Intensity = 0.4, Size = 24, Threshold = 1.8 }, { Intensity = 0.04, Spread = 0.6 },
		{ Brightness = 0.02, Contrast = 0.1, Saturation = 0.22, TintColor = { 255, 255, 250 } }),
	ilta = valaistus({ vinjetti = 0.4, ClockTime = 17.7, Brightness = 2.2, Ambient = { 90, 70, 70 }, OutdoorAmbient = { 150, 115, 100 }, ExposureCompensation = 0.15,
		EnvironmentDiffuseScale = 0.6, EnvironmentSpecularScale = 0.8, ShadowSoftness = 0.3, GeographicLatitude = 45 },
		{ Density = 0.35, Haze = 1.8, Glare = 0.6, Offset = 0.2, Color = { 255, 196, 150 }, Decay = { 180, 100, 90 } },
		{ Intensity = 0.8, Size = 32, Threshold = 1.3 }, { Intensity = 0.14, Spread = 0.9 },
		{ Brightness = 0.02, Contrast = 0.15, Saturation = 0.18, TintColor = { 255, 232, 210 } }),
	yo = valaistus({ vinjetti = 0.55, ClockTime = 0.5, Brightness = 1.2, Ambient = { 45, 52, 78 }, OutdoorAmbient = { 60, 70, 110 }, ExposureCompensation = 0.25,
		EnvironmentDiffuseScale = 0.4, EnvironmentSpecularScale = 0.6, ShadowSoftness = 0.35, GeographicLatitude = 40 },
		{ Density = 0.35, Haze = 1.2, Glare = 0, Offset = 0.1, Color = { 90, 105, 150 }, Decay = { 40, 50, 80 } },
		{ Intensity = 1, Size = 30, Threshold = 1.1 }, nil,
		{ Brightness = 0, Contrast = 0.15, Saturation = -0.1, TintColor = { 215, 225, 255 } }),
	sisatila = valaistus({ Brightness = 1.6, Ambient = { 105, 98, 92 }, OutdoorAmbient = { 110, 108, 115 }, ExposureCompensation = 0.1,
		EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 0.5, ShadowSoftness = 0.45 },
		{ Density = 0.2, Haze = 0.3, Glare = 0, Offset = 0, Color = { 220, 215, 205 }, Decay = { 150, 140, 130 } },
		{ Intensity = 0.45, Size = 26, Threshold = 1.4 }, nil,
		{ Brightness = 0.02, Contrast = 0.12, Saturation = 0.1, TintColor = { 255, 246, 235 } }),
	-- sarjakuva: kirkas, pehmeät varjot, vahvat värit (Adopt Me- / cartoon-tyyli; sopii ääriviivojen kanssa)
	sarjakuva = valaistus({ ClockTime = 14, Brightness = 2.2, Ambient = { 140, 140, 150 }, OutdoorAmbient = { 170, 172, 182 }, ExposureCompensation = 0.1,
		EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 0.2, ShadowSoftness = 1, GeographicLatitude = 20 },
		{ Density = 0.12, Haze = 0, Glare = 0, Offset = 0, Color = { 225, 235, 250 }, Decay = { 200, 210, 230 } },
		{ Intensity = 0.25, Size = 20, Threshold = 2.2 }, nil,
		{ Brightness = 0.04, Contrast = 0.08, Saturation = 0.35, TintColor = { 255, 252, 245 } }),
	-- liminaali: tasainen kellertävä loisteputkivalo, sumuinen, hieman haalea (backrooms, anomaliat)
	liminaali = valaistus({ ClockTime = 12, Brightness = 1.2, Ambient = { 150, 140, 95 }, OutdoorAmbient = { 140, 132, 95 }, ExposureCompensation = 0.25,
		EnvironmentDiffuseScale = 0.3, EnvironmentSpecularScale = 0.2, ShadowSoftness = 0.8 },
		{ Density = 0.32, Haze = 1.4, Glare = 0, Offset = 0, Color = { 225, 210, 150 }, Decay = { 170, 150, 90 } },
		{ Intensity = 0.6, Size = 30, Threshold = 1.1 }, nil,
		{ Brightness = 0.03, Contrast = -0.05, Saturation = -0.15, TintColor = { 255, 245, 205 } }),
	studio = valaistus({ ClockTime = 12, Brightness = 2.6, Ambient = { 125, 125, 130 }, OutdoorAmbient = { 150, 150, 155 }, ExposureCompensation = 0.05,
		EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 0.6, ShadowSoftness = 0.6, GeographicLatitude = 20 },
		{ Density = 0.15, Haze = 0, Glare = 0, Offset = 0, Color = { 230, 235, 240 }, Decay = { 190, 195, 205 } },
		{ Intensity = 0.3, Size = 24, Threshold = 2 }, nil,
		{ Brightness = 0.03, Contrast = 0.08, Saturation = 0.2, TintColor = { 255, 255, 255 } }),
	pilvinen = valaistus({ vinjetti = 0.25, ClockTime = 11, Brightness = 1.4, Ambient = { 100, 104, 110 }, OutdoorAmbient = { 135, 140, 148 }, ExposureCompensation = 0.1,
		EnvironmentDiffuseScale = 0.9, EnvironmentSpecularScale = 0.3, ShadowSoftness = 0.9, GeographicLatitude = 50 },
		{ Density = 0.4, Haze = 2.5, Glare = 0, Offset = 0.3, Color = { 190, 195, 200 }, Decay = { 150, 155, 160 } },
		{ Intensity = 0.25, Size = 24, Threshold = 2 }, nil,
		{ Brightness = 0, Contrast = 0.08, Saturation = -0.15, TintColor = { 240, 245, 255 } }),
	kauhu = valaistus({ vinjetti = 0.8, ClockTime = 0, Brightness = 0.6, Ambient = { 28, 32, 34 }, OutdoorAmbient = { 35, 42, 45 }, ExposureCompensation = 0,
		EnvironmentDiffuseScale = 0.2, EnvironmentSpecularScale = 0.8, ShadowSoftness = 0.1, GeographicLatitude = 40 },
		{ Density = 0.5, Haze = 2.2, Glare = 0, Offset = 0.05, Color = { 70, 85, 80 }, Decay = { 20, 30, 28 } },
		{ Intensity = 0.9, Size = 36, Threshold = 1 }, nil,
		{ Brightness = -0.02, Contrast = 0.25, Saturation = -0.45, TintColor = { 215, 240, 225 } }),
	neon = valaistus({ vinjetti = 0.45, ClockTime = 22, Brightness = 1, Ambient = { 60, 40, 90 }, OutdoorAmbient = { 70, 50, 110 }, ExposureCompensation = 0.3,
		EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 1, ShadowSoftness = 0.3, GeographicLatitude = 40 },
		{ Density = 0.35, Haze = 1.5, Glare = 0, Offset = 0.1, Color = { 150, 90, 220 }, Decay = { 60, 30, 110 } },
		{ Intensity = 1.2, Size = 36, Threshold = 0.9 }, nil,
		{ Brightness = 0.02, Contrast = 0.2, Saturation = 0.35, TintColor = { 240, 225, 255 } }),
}

---------------------------------------------------------------- REAKTIOT (merkki hahmon pään yläpuolelle)
K.REAKTIOT = {
	["!"] = { "!", "keltainen" }, ["!!"] = { "!!", "punainen" }, ["?"] = { "?", "vaaleansininen" }, ["?!"] = { "?!", "oranssi" },
	["..."] = { "...", "valkoinen" }, vihainen = { "💢" }, hiki = { "💧" }, sydan = { "❤️" }, zzz = { "💤" }, idea = { "💡" },
	tahdet = { "✨" }, kallo = { "💀" }, tuli = { "🔥" }, nuotti = { "🎵" }, raha = { "💰" }, silmat = { "👀" }, kauhu = { "😱" },
}

---------------------------------------------------------------- PARTIKKELIT (efekti="nimi")
-- tekstuuri: smoke, fire, sparkles, core, shockwave, implosion, esmoke, firesparks, glow, vortex tai rbxassetid
K.TEKSTUURIT = {
	smoke = "rbxasset://textures/particles/smoke_main.dds", fire = "rbxasset://textures/particles/fire_main.dds",
	sparkles = "rbxasset://textures/particles/sparkles_main.dds", core = "rbxasset://textures/particles/explosion01_core_main.dds",
	shockwave = "rbxasset://textures/particles/explosion01_shockwave_main.dds", implosion = "rbxasset://textures/particles/explosion01_implosion_main.dds",
	esmoke = "rbxasset://textures/particles/explosion01_smoke_main.dds", firesparks = "rbxasset://textures/particles/fire_sparks_main.dds",
	glow = "rbxasset://textures/particles/forcefield_glow_main.dds", vortex = "rbxasset://textures/particles/forcefield_vortex_main.dds",
}
local G = Color3.fromRGB
K.PARTIKKELIT = {
	savu = { tekstuuri = "smoke", vari = { G(205, 205, 205), G(245, 245, 245) }, koko = { 1.5, 5 }, lapi = { 0.2, 1 }, elinika = { 0.7, 1.3 },
		nopeus = { 4, 9 }, levinta = { 180, 180 }, vastus = 3, maara = 28, kierto = { 0, 360 }, kiertonopeus = { -60, 60 }, kiihtyvyys = V3(0, 2, 0) },
	savupilvi = { tekstuuri = "smoke", vari = { G(150, 150, 150), G(220, 220, 220) }, koko = { 3, 9 }, lapi = { 0.35, 1 }, elinika = { 2, 3.5 },
		nopeus = { 1, 3 }, levinta = { 180, 180 }, vastus = 1, tiheys = 12, kesto = 3, kierto = { 0, 360 }, kiertonopeus = { -25, 25 }, kiihtyvyys = V3(0, 1.2, 0) },
	poly = { tekstuuri = "smoke", vari = { G(190, 170, 140) }, koko = { 1, 4 }, lapi = { 0.3, 1 }, elinika = { 0.6, 1.1 }, nopeus = { 7, 12 },
		suunta = "Top", levinta = { 85, 85 }, vastus = 4, maara = 30, kiihtyvyys = V3(0, -2, 0), korkeus = -2.6 },
	tuli = { tekstuuri = "fire", vari = { G(255, 200, 60), G(255, 60, 20) }, koko = { 2, 0.4 }, lapi = { 0.1, 1 }, valo = 1, elinika = { 0.4, 0.8 },
		nopeus = { 3, 6 }, suunta = "Top", levinta = { 12, 12 }, tiheys = 70, kesto = 3, valonvari = G(255, 140, 40), alue = V3(1.5, 0.3, 1.5) },
	kipinat = { tekstuuri = "sparkles", vari = { G(255, 240, 120), G(255, 140, 30) }, koko = { 0.35, 0 }, valo = 1, elinika = { 0.3, 0.7 },
		nopeus = { 15, 30 }, levinta = { 180, 180 }, kiihtyvyys = V3(0, -40, 0), maara = 45 },
	-- tunnelmahiukkaset: valossa leijuva pöly ja putoavat lehdet (paikka = huoneen/alueen keskipiste, kesto = kauanko jatkuu)
	polyhiukkaset = { tekstuuri = "sparkles", vari = { G(255, 245, 220) }, koko = { 0.09, 0.07 }, lapi = { 0.35, 1 }, valo = 0.4, elinika = { 4, 7 },
		nopeus = { 0.1, 0.35 }, levinta = { 180, 180 }, tiheys = 22, kesto = 30, alue = V3(24, 10, 24), kiihtyvyys = V3(0, 0.05, 0) },
	lehdet = { tekstuuri = "sparkles", vari = { G(230, 140, 40), G(200, 80, 30) }, koko = { 0.45, 0.4 }, lapi = { 0, 0.2 }, elinika = { 4, 6 },
		nopeus = { 0.5, 1.5 }, levinta = { 180, 180 }, tiheys = 8, kesto = 30, alue = V3(30, 14, 30), kiihtyvyys = V3(0.6, -1.2, 0),
		kierto = { 0, 360 }, kiertonopeus = { -120, 120 } },
	kaasu = { tekstuuri = "smoke", vari = { G(100, 255, 100), G(160, 255, 120) }, koko = { 3, 9 }, lapi = { 0.5, 1 }, elinika = { 2.5, 4 },
		nopeus = { 1, 3 }, levinta = { 180, 180 }, tiheys = 14, kesto = 3, kiihtyvyys = V3(0, 0.6, 0), kiertonopeus = { -20, 20 }, vastus = 0.5 },
	roiske = { tekstuuri = "sparkles", vari = { G(200, 20, 20) }, koko = { 0.5, 0.2 }, elinika = { 0.4, 0.8 }, nopeus = { 10, 22 },
		levinta = { 70, 70 }, kiihtyvyys = V3(0, -50, 0), maara = 35 },
	konfetti = { tekstuuri = "sparkles", varit = { "punainen", "keltainen", "sininen", "vihrea", "pinkki" }, koko = { 0.35, 0.3 }, elinika = { 1.5, 2.5 },
		nopeus = { 18, 30 }, suunta = "Top", levinta = { 35, 35 }, kiihtyvyys = V3(0, -25, 0), vastus = 1.5, maara = 60, kiertonopeus = { -300, 300 } },
	aura = { tekstuuri = "sparkles", vari = { G(120, 200, 255) }, koko = { 0.6, 0 }, elinika = { 0.8, 1.3 }, nopeus = { 3, 6 }, suunta = "Top",
		levinta = { 10, 10 }, tiheys = 40, alue = V3(3, 0.2, 2), valo = 1, kesto = 3, korkeus = -2.6 },
	kimallus = { tekstuuri = "sparkles", vari = { G(255, 255, 200) }, koko = { 0.5, 0 }, valo = 1, elinika = { 0.5, 1 }, nopeus = { 1, 3 },
		levinta = { 180, 180 }, maara = 25, alue = V3(2, 4, 2) },
	pyorre = { tekstuuri = "vortex", vari = { G(170, 90, 255) }, koko = { 6, 10 }, lapi = { 0.3, 1 }, valo = 1, elinika = { 1, 1.5 },
		nopeus = { 0, 0 }, tiheys = 6, kesto = 3, kiertonopeus = { 90, 180 } },
}

-- kelluvat emojit (efekti="nimi"): merkki, määrä, liike
K.KELLUJAT = {
	hiki = { "💧", maara = 1, liike = "valuu" }, sydamet = { "❤️", maara = 5, liike = "nousee" }, zzz = { "💤", maara = 3, liike = "nousee" },
	tahdet = { "⭐", maara = 3, liike = "kiertaa" }, nuotit = { "🎵", maara = 4, liike = "nousee" }, raha = { "💸", maara = 6, liike = "nousee" },
	kysymys = { "❓", maara = 3, liike = "nousee" }, vihainen = { "💢", maara = 2, liike = "sykkii" },
}

---------------------------------------------------------------- KOMBOT (kombo="nimi"): valmiit yhdistelmät, dt = viive
-- "$nimi" = kombotapahtuman arvo (esim. "$hahmo"), "$nimi|oletus" = oletusarvolla
K.KOMBOT = {
	lumivyory = { { dt = 0, lumivyory = "$osa", kohde = "$kohde", kesto = "$kesto|1.2" } },
	vineboom = { { zoomi = 1.35, kesto = 0.05, palaa = 0.7 }, { aani = "boom", voimakkuus = 1 }, { heilunta = 1.4, kesto = 0.25 } },
	isku = { { heilunta = 2.2, kesto = 0.3 }, { aani = "isku" }, { haivytys = "valahdys", kesto = 0.12 }, { zoomi = 1.12, kesto = 0.04, palaa = 0.25 } },
	jumpscare = { { zoomi = 1.55, kesto = 0.05 }, { heilunta = 3.5, kesto = 0.5 }, { filtteri = "punainen", kesto = 0, pois = 0.45 }, { aani = "boom", voimakkuus = 1 } },
	dramaattinen = { { zoomi = 1.5, kesto = "$kesto|1.4", tyyli = "Quad" }, { filtteri = "kontrasti", kesto = 0.4, pois = 2 }, { efekti = "vinjetti", kesto = 2 } },
	pysaytyskuva = { { pysayta = "$kesto|1.5" }, { filtteri = "mustavalko", kesto = 0, pois = "$kesto|1.5" }, { zoomi = 1.25, kesto = 0.12, palaa = "$kesto|1.5" }, { aani = "napsautus" } },
	meemiloppu = { { pysayta = "$kesto|2.5" }, { filtteri = "mustavalko", kesto = 0.2, pois = "$kesto|2.5" }, { emoji = "$emoji|😐", paikka = "ala", koko = 0.4, kesto = "$kesto|2.5" } },
	oof = { { aani = "oof" }, { heilunta = 0.8, kesto = 0.15 } },
	paljastus = { { haivytys = "valahdys", kesto = 0.4 }, { aani = "ding" }, { zoomi = 1.1, kesto = 0.3, tyyli = "Back", palaa = 1.2 } },
	voitto = { { efekti = "konfetti", paikka = "$hahmo" }, { aani = "voitto" } },
	muutos = { { haivytys = "valahdys", kesto = 0.35 }, { efekti = "savu", paikka = "$hahmo" }, { heilunta = 1.5, kesto = 0.3 }, { aani = "boom" } },
	nolo = { { zoomi = 1.2, kesto = 0.8, tyyli = "Sine" }, { reaktio = "hiki", hahmo = "$hahmo" } },
	vauhti = { { vauhtiviivat = true, kesto = "$kesto|1" }, { aani = "whoosh" }, { zoomi = 1.1, kesto = 0.15, palaa = "$kesto|1" } },
	kauhu_paljastus = { { filtteri = "kauhu", kesto = 0.2 }, { heilunta = 1.2, kesto = 0.6 }, { aani = "haamu" } },
	-- reaktiopaketit (ilme + keho + merkki + kamera); äänet voi lisätä editissä
	tajuaa = { { hahmo = "$hahmo", ilme = "yllattynyt", reaktio = "!" }, { hahmo = "$hahmo", poosi = "paa_ylos", kesto = 0.1, napakka = true, pida = 0.6 },
		{ zoomi = 1.22, kesto = 0.06, palaa = 0.8 } },
	hammennys = { { hahmo = "$hahmo", ilme = "hammentynyt", reaktio = "?" }, { hahmo = "$hahmo", poosi = "paa_kallellaan", kesto = 0.25, pida = 1.2 },
		{ zoomi = 1.1, kesto = 0.5, tyyli = "Sine", palaa = 1.2 } },
	raivostuu = { { hahmo = "$hahmo", poosi = "vihainen", kesto = 0.12, napakka = true }, { hahmo = "$hahmo", ilme = "raivo", reaktio = "vihainen" },
		{ hahmo = "$hahmo", vapina = 0.6, kesto = "$kesto|1.2" }, { filtteri = "raivo", kesto = 0.1, pois = "$kesto|1.2" }, { heilunta = 1.2, kesto = 0.3 },
		{ zoomi = 1.25, kesto = 0.08, palaa = "$kesto|1.2" } },
	rakastuu = { { hahmo = "$hahmo", poosi = "kasi_sydamella", kesto = 0.3 }, { hahmo = "$hahmo", ilme = "rakastunut", reaktio = "sydan" },
		{ efekti = "sydamet", paikka = "$hahmo" }, { filtteri = "unelma", kesto = 0.4, pois = 1.5 } },
	sus = { { hahmo = "$hahmo", ilme = "sivusilma" }, { zoomi = 1.3, kesto = "$kesto|0.8", tyyli = "Sine", palaa = 1.5 }, { efekti = "vinjetti", kesto = 1.5 } },
	kauhistuu = { { hahmo = "$hahmo", poosi = "pelkaa", kesto = 0.1, napakka = true }, { hahmo = "$hahmo", ilme = "kauhu", reaktio = "!!" },
		{ hahmo = "$hahmo", vapina = 0.8, kesto = 1 }, { zoomi = 1.4, kesto = 0.05, palaa = 0.9 }, { heilunta = 1.6, kesto = 0.35 } },
	helpotus = { { hahmo = "$hahmo", ilme = "helpottunut", reaktio = "hiki" }, { hahmo = "$hahmo", poosi = "paa_ylos", kesto = 0.4, tyyli = "Sine", pida = 0.8 } },
	juoni = { { hahmo = "$hahmo", ele = "hieroo_kasia" }, { hahmo = "$hahmo", katse = "kamera" }, { zoomi = 1.25, kesto = 1.2, tyyli = "Sine", palaa = 2 },
		{ filtteri = "kontrasti", kesto = 0.3, pois = 2 }, { efekti = "vinjetti", kesto = 2 } },
	-- kahden hahmon kosketukset (hahmot n. 2.5–3.5 nastan päässä toisistaan, kasvot vastakkain)
	ylavitonen = { { hahmo = "$hahmo", kosketa = "$toinen", kohta = "yla", kesto = 0.14, tyyli = "Back", pida = 0.35 },
		{ hahmo = "$toinen", kosketa = "$hahmo", kohta = "yla", kesto = 0.14, tyyli = "Back", pida = 0.35 },
		{ hahmo = "$hahmo", ilme = "innoissaan" }, { hahmo = "$toinen", ilme = "innoissaan" },
		{ dt = 0.14, efekti = "kipinat", paikka = "$hahmo" }, { dt = 0.14, zoomi = 1.12, kesto = 0.05, palaa = 0.4 } },
	kattely = { { hahmo = "$hahmo", kosketa = "$toinen", kohta = "keski", kesto = 0.3, pida = "$kesto|1" },
		{ hahmo = "$toinen", kosketa = "$hahmo", kohta = "keski", kesto = 0.3, pida = "$kesto|1" } },
	olalle = { { hahmo = "$hahmo", kosketa = "$toinen", kohta = "olka", kesto = 0.35, pida = "$kesto|1.2" }, { hahmo = "$toinen", katse = "$hahmo" } },
	halaa = { { hahmo = "$hahmo", kosketa = "$toinen", kohta = "selka", kasi = "molemmat", kesto = 0.4, pida = "$kesto|1.5" },
		{ hahmo = "$toinen", kosketa = "$hahmo", kohta = "selka", kasi = "molemmat", kesto = 0.4, pida = "$kesto|1.5" },
		{ hahmo = "$hahmo", ilme = "tyytyvainen" }, { hahmo = "$toinen", ilme = "tyytyvainen" }, { dt = 0.3, efekti = "sydamet", paikka = "$hahmo" } },
	kaatuminen = { { hahmo = "$hahmo", ragdoll = true, isku = "$isku", voima = "$voima|14" }, { aani = "oof", dt = 0.1 }, { heilunta = 1, kesto = 0.2, dt = 0.1 } },
	-- komiikan ja meemien perusliikkeet: tuplakatse (double take), katse kameraan (mockumentary), sigma edit, eepos ("cinematic bars")
	tuplakatse = { { hahmo = "$hahmo", katse = "$kohde" }, { dt = 0.5, hahmo = "$hahmo", katse = false },
		{ dt = 1.0, hahmo = "$hahmo", katse = "$kohde", kesto = 0.08 }, { dt = 1.0, hahmo = "$hahmo", ilme = "shokki", reaktio = "?!" },
		{ dt = 1.0, hahmo = "$hahmo", poosi = "sapsahdys", kesto = 0.1, napakka = true, pida = 0.6 }, { dt = 1.0, zoomi = 1.25, kesto = 0.06, palaa = 0.9 } },
	kameraan = { { hahmo = "$hahmo", katse = "kamera", kesto = "$kesto|0.9" }, { hahmo = "$hahmo", ilme = "$ilme|bruh" },
		{ dt = 0.3, zoomi = 1.15, kesto = 1.4, tyyli = "Sine", palaa = 2.4 } },
	sigma = { { kaistat = true, kesto = "$kesto|3" }, { filtteri = "mustavalko", kesto = 0.2, pois = "$kesto|3" }, { hidastus = 0.5, kesto = "$kesto|3", liuku = 0.25 },
		{ hahmo = "$hahmo", katse = "kamera", kesto = 0.6 }, { hahmo = "$hahmo", ilme = "omahyvainen" } },
	eepos = { { kaistat = true, kesto = "$kesto|2.5" }, { hidastus = 0.35, kesto = "$kesto|2.5", liuku = 0.2 },
		{ zoomi = 1.12, kesto = 2, tyyli = "Sine", palaa = "$kesto|2.5" } },
	-- viivästynyt reaktio (slow burn): ilmeetön pito ja hidas työntö, sitten tajuaminen kerralla (kesto = pidon pituus)
	tajuaa_hitaasti = { { hahmo = "$hahmo", ilme = "tylsistynyt" }, { hahmo = "$hahmo", katse = "$kohde|kamera" }, { liike = "tyonto", kesto = "$kesto|1.6", maara = 0.18 },
		{ dt = "$kesto|1.6", hahmo = "$hahmo", ilme = "shokki", reaktio = "!!" },
		{ dt = "$kesto|1.6", hahmo = "$hahmo", poosi = "sapsahdys", kesto = 0.1, napakka = true, pida = 0.7 },
		{ dt = "$kesto|1.6", zoomi = 1.25, kesto = 0.06, palaa = 0.9 } },
	-- anime-isku: hetken pysäytys (hitstop) + kontrastiset iskuruudut + zoomi + tärähdys
	iskuruutu = { { pysayta = "$kesto|0.14" }, { efekti = "iskuruutu", kesto = "$kesto|0.14" }, { zoomi = 1.18, kesto = 0.03, palaa = 0.3 },
		{ heilunta = 2.4, kesto = 0.35 }, { aani = "isku", voimakkuus = 1 } },
}

---------------------------------------------------------------- NIMETYT KUVAUSRESEPTIT: kamerarivin liikepresetsit
-- Parametrit avataan ennen ajoa; rivin omat avaimet voittavat mallin oletukset.
K.KAMERAMALLIT = {
	koukku = { pushIn = 0.25, kesto = 0.6, suunta = "Out" },
	tajuaa = { pushIn = 0.2, kesto = 0.8, suunta = "Out" },
	paljastus = { pullOut = 0.4, kesto = 0.7, suunta = "Out" },
	kaari = { kaariajo = 25, kesto = 1.5, suunta = "InOut" },
	nosto = { liike = "nosto", kesto = 1 },
	huono_uutinen = { dollyZoom = 1.5, kohde = "$kohde", kesto = 1 },
	vauhti = { liike = "sivuliuku", kesto = 1.2 },
	rauhallinen = { drift = 0.3 },
	valvonta = { drift = false },
}

-- Uusien ohjausmittarien tavoitearvot; vanhojen kohtausten kameroita ei muuteta.
K.TYYLIPOHJAT = {
	foxblox = { liikeOsuus = 0.5, samaRajausMax = 2, staattinenMax = 3,
		koukku = 2, lyhytMediaani = 1 },
}

---------------------------------------------------------------- KANSIKUVAT (thumbnail-tyylit: kansikuva = { tyyli = "..." })
-- tausta: "sumea" (oikea lavaste sumeana) | "sateet" (värikäs säteilevä taustalevy) | "vari" (liukuväri) | false
-- reuna = hahmon ääriviiva, hehku = täyttöväri, sumeus = taustan sumennus (0..1), vinjetti = reunojen tummennus,
-- kyllaisyys/kontrasti/kirkkaus/savy = värisäätö, tekstikulma = tekstin kallistus asteina
K.KANSIKUVAT = {
	meemi = { fontti = "LuckiestGuy", tekstivari = "#FFFFFF", korostusvari = "#FFD400", tekstireuna = "#000000", isot = true, tekstikulma = -4,
		tausta = "sumea", taustavari = "#1E90FF", taustavari2 = "#7FD4FF", reuna = "#FFFFFF", sumeus = 0.8, vinjetti = 0.55,
		kyllaisyys = 0.35, kontrasti = 0.18, kirkkaus = 0.02 },
	sarjakuva = { fontti = "Bangers", tekstivari = "#FFE628", korostusvari = "#FF3B30", tekstireuna = "#000000", isot = true, tekstikulma = -6,
		tausta = "sateet", taustavari = "#FF6A00", taustavari2 = "#FFD000", reuna = "#FFFFFF", sumeus = 0.2, vinjetti = 0.25,
		kyllaisyys = 0.4, kontrasti = 0.15, kirkkaus = 0.03 },
	kauhu = { fontti = "GothamBlack", tekstivari = "#FFFFFF", korostusvari = "#FF2020", tekstireuna = "#000000", isot = true, tekstikulma = -3,
		tausta = "sumea", taustavari = "#3A0000", taustavari2 = "#B00000", reuna = "#FF2B2B", sumeus = 0.9, vinjetti = 0.95,
		kyllaisyys = -0.3, kontrasti = 0.35, kirkkaus = -0.05, savy = Color3.fromRGB(255, 228, 228) },
	siisti = { fontti = "GothamBlack", tekstivari = "#FFFFFF", korostusvari = "#FF3B3B", tekstireuna = "#000000", isot = true, tekstikulma = 0,
		tausta = "sumea", taustavari = "#202020", taustavari2 = "#505050", reuna = false, sumeus = 0.55, vinjetti = 0.35,
		kyllaisyys = 0.2, kontrasti = 0.1, kirkkaus = 0 },
}

-- kansikuvan automaattinen hetki: videon rivit pisteytetään ja paras reaktio lavastetaan kansikuvaksi
K.KANSIKUVAPISTEET = {
	ilmeet = { shokki = 10, kauhu = 10, huuto = 9, paniikki = 9, pelko = 8, raivo = 8, karmiva = 8, yllattynyt = 7, naurava = 6, itku = 6,
		vihainen = 6, virne = 5, inho = 5, omahyvainen = 4, hammentynyt = 4, epaily = 3, nolo = 3, suru = 3, iske = 3, kieli = 3, hymy = 2 },
	kombot = { jumpscare = 5, vineboom = 4, iskuruutu = 4, kauhu_paljastus = 4, isku = 3, dramaattinen = 3, paljastus = 2, pysaytyskuva = 2,
		muutos = 2, nolo = 1, oof = 1, voitto = 1 },
	rajaus = { erlahi = 3, lahi = 3, puoli = 2, amerikkalainen = 1 },
	reaktio = 2, napakka = 1, vapina = 1, zoomi = 2, heilunta = 1,
}

---------------------------------------------------------------- peilikuvat
local function peilaaArvo(v)
	if type(v) ~= "table" then return v end
	local u = table.clone(v)
	if u[2] then u[2] = -u[2] end
	if u[3] then u[3] = -u[3] end
	if u.dx then u.dx = -u.dx end
	return u
end

function K.peilaa(p)
	local u = {}
	for k, v in pairs(p) do
		local nk = k
		if type(k) == "string" then
			local a = k:sub(1, 1)
			if (a == "o" or a == "v") and k:sub(2, 2):match("%u") then
				nk = (a == "o" and "v" or "o") .. k:sub(2)
			end
		end
		if type(nk) == "string" and nk:sub(2) == "Kasi" and type(v) == "table" then
			local s = table.clone(v)
			if s.siirto then s.siirto = Vector3.new(-s.siirto.X, s.siirto.Y, s.siirto.Z) end
			if s.ranne then s.ranne = peilaaArvo(s.ranne) end
			u[nk] = s
		elseif type(v) == "table" then
			u[nk] = peilaaArvo(v)
		else
			u[nk] = v
		end
	end
	return u
end

for _, n in ipairs(K.PEILAA) do
	if P[n] and not P[n .. "_v"] then P[n .. "_v"] = K.peilaa(P[n]) end
	if P2[n] then P2[n .. "_v"] = K.peilaa(P2[n]) end
end

-- sänkyvariaatiot: istuva alavartalo (sanky_istuu) + ylävartalon poosi, esim. sanky_suu_kiinni
for _, n in ipairs({ "suu_kiinni", "osoita_ylos", "olankohautus", "halaus", "peukku_v", "kadet_poskille", "facepalm", "kasi_sydamella" }) do
	if P[n] and P.sanky_istuu then
		local u = table.clone(P.sanky_istuu)
		if P[n].oKasi then u.oOlka, u.oKyynar = nil, nil end
		if P[n].vKasi then u.vOlka, u.vKyynar = nil, nil end
		for k, v in pairs(P[n]) do if k ~= "koko" and k ~= "maahan" then u[k] = v end end
		P["sanky_" .. n] = u
	end
end

K.AJOITUSSANAT = {
	tunne = { "locked", "scared", "terrified", "afraid", "shocked", "panic", "cried", "angry", "happy", "pelko", "vihainen", "shokki" },
	toiminta = { "ran", "run", "walk", "walked", "chased", "fell", "escaped", "opened", "jumped", "juoksi", "putosi", "avasi" },
	kaanne = { "but", "suddenly", "actually", "until", "mutta", "yhtakkia", "kunnes" },
	ilmeet = {
		angrily = "raivo", angry = "vihainen", confidently = "omahyvainen", shocked = "shokki",
		scared = "pelko", laughed = "naurava", confused = "hammentynyt", smiled = "virne",
	},
}

-- Klassisten paiden ilmekuvien omat hyvaksytyt asset-ID:t lisataan tanne.
-- Ei ladattuja kolmannen osapuolen tarroja tai oletus-ID:ita.
K.KASVOT = {}

-- Paketin dialogipaikan lattian keskipiste; nimet saavat paketin etuliitteen.
K.LAVASTEPAKETIT = {
	makuuhuone={1,1}, olohuone={2,0}, kaytava={0,0}, katu={0,9.6},
	kellari={1,0}, kauppa={3,1}, vessa={1,-3}, metsa={0,-8}, kauppakeskus={0,0},
}
K.ROOLIT = {
	paahenkilo={pohja="Kettu"}, kettu={pohja="Kettu"},
	vartija={pohja="Vartija"}, opettaja={pohja="Opettaja"},
	aiti={pohja="Aiti"}, johtaja={pohja="Johtaja",klassinen=true},
	vastapuoli={pohja="Vastapuoli"}, poliisi={pohja="Poliisi"},
	lapsi={pohja="Lapsi"}, sivullinen={pohja="Sivullinen"},
}
K.PERSOONAT = {
	hermostunut={tahti=1.8,liike=1.4,katse=1.5},
	rento={tahti=0.65,liike=0.75,katse=0.6},
}

K.AANIVIHJEET = {
	kombo = {
		vineboom = "vine boom, bass boom meme", isku = "punch impact, bonk", jumpscare = "jumpscare scream, horror sting",
		dramaattinen = "dramatic zoom sound, dun dun dun", pysaytyskuva = "record scratch freeze frame", meemiloppu = "record scratch, awkward silence meme",
		oof = "roblox oof", paljastus = "reveal sparkle, anime wow", voitto = "victory fanfare, crowd cheer", muutos = "magic poof, transformation sound",
		nolo = "awkward cricket, bruh sound effect", vauhti = "whoosh, cartoon zoom", kauhu_paljastus = "horror sting, creepy reveal",
		kaatuminen = "cartoon fall, bonk, oof", tajuaa = "anime wow, realization ding", hammennys = "huh sound, confused sound effect",
		raivostuu = "angry growl meme, rage sound", rakastuu = "romantic harp, heartbeat, anime love", sus = "sus sound effect, suspicious pizzicato",
		kauhistuu = "shock scream, dramatic sting", helpotus = "relief sigh, phew", juoni = "evil laugh, villain music sting",
		ylavitonen = "high five clap", kattely = "handshake cloth sound", olalle = "shoulder pat", halaa = "aww sound, romantic harp",
		tuplakatse = "record scratch, huh sound, cartoon double take", kameraan = "awkward silence, cricket sound", sigma = "phonk bass drop, sigma music",
		eepos = "epic choir sting, cinematic boom",
	},
	reaktio = {
		["!"] = "anime wow, alert ding", ["!!"] = "shock sting, vine boom", ["?"] = "huh sound, question sound", ["?!"] = "surprised huh, record scratch",
		["..."] = "awkward cricket", vihainen = "angry grunt", hiki = "nervous gulp, awkward sound", sydan = "love sound, heartbeat",
		zzz = "snoring sound", idea = "idea ding, lightbulb", kallo = "bruh sound effect", tuli = "fire whoosh", raha = "cash register ka-ching",
		silmat = "sus sound effect", kauhu = "scream sound effect", nuotti = "happy humming",
	},
	ilme = { shokki = "shock sound, vine boom", kauhu = "scream, horror sting", itku = "sad violin meme", suru = "sad piano, sad trombone",
		raivo = "angry growl", naurava = "laugh track, kids laughing", irvistys = "awkward cringe sound", bruh = "bruh sound effect" },
	ele = { lyo = "punch sound", lyo_sarja = "punch combo, fight sounds", potkaisee = "kick impact", taputtaa = "clapping", nauraa = "laughing sound",
		itkee = "crying sound", kaatuu_taakse = "cartoon fall, thud", hyppii_ilosta = "boing, yay", paniikki = "panic scream, alarm", facepalm = "facepalm slap" },
	sivulliset = { nauraa = "crowd laughing", henkaisee = "audience gasp", taputtaa = "crowd clapping", kuvaa = "phone camera shutter" },
	efekti = { rajahdys = "explosion", salama = "thunder crack", savu = "poof", konfetti = "party popper", shokkiaalto = "shockwave boom",
		valahdys = "camera flash", rewind = "rewind sound, vhs rewind", kyyneleet = "sad violin" },
}

K.AANIVIHJEET.aani={ding="notification ding",vineboom="vine boom, bass hit",whoosh="whoosh",bonk="cartoon bonk",oof="roblox oof",click="click",
	tomahdys="thud",hyppy="cartoon jump",putoaminen="falling whistle",loiskis="water splash",klikkaus="button click",napsautus="snap",klik="click",
	kytkin="switch click",lasi="glass break",litsahdys="splat",isku="punch impact",voitto="victory fanfare",boom="bass boom",
	laukaus="rocket shot",raketti="rocket launch",suhahdus="rocket whoosh",viuh="sword slash",miekka="sword unsheathe",haamu="ghost moan",
	askeleet="footsteps plastic",askeleet2="footsteps",nousu="getting up foley",uinti="swimming",laskeutuminen="jump landing",auts="ouch voice",paintball="paintball shot"}
K.AANIVIHJEET.ele.aivastus="sneeze, inhale"
K.AANIVIHJEET.ele.kompastuu="stumble, trip, thud"
K.AANIVIHJEET.ele.sapsahdus_hyppy="cartoon jump, startled gasp"
K.AANIVIHJEET.ele.syo_silmukka="eating, chewing"
return K
