-- Kansikuvan asetelma (ei videoon): Kettu paniikissa leikkauspöydällä, lääkäri neula ylhäällä takana.
return {
	asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = false, fov = 60, kasivara = 0, idle = true, rapytys = false },
	tapahtumat = {
		{ t = 0, hahmo = "Laakari2", piilota = true, kesto = 0 },
		{ t = 0, hahmo = "Kettu", poosi = "sanky_kadet_poskille", kesto = 0, ilme = "kauhu" },
		{ t = 0.05, hahmo = "Kettu", katse = "kamera" },
		{ t = 0, hahmo = "Laakari", siirra = "KK_Laakari" },
		{ t = 0.02, hahmo = "Laakari", skaala = 1.2, kesto = 0 },
		{ t = 0.05, hahmo = "Laakari", pitele = "Neula", siirto = CFrame.Angles(-math.pi / 2, 0, 0) },
		{ t = 0.1, hahmo = "Laakari", poosi = "kasi_ylos", kesto = 0.1, ilme = "karmiva" },
		{ t = 0.12, hahmo = "Laakari", katse = "kamera" },
		{ t = 0, valot = "Leikkausvalo", sytyta = true },
		{ t = 0, kamera = "K_KK", fov = 60 },
	},
}
