-- Kohtaus: Two Girlfriends (englanninkielinen)
return {
	asetukset = { pystyruutu = true, kellonaika = 18.2, aloitaMustasta = true, fov = 70, automaattinen = 2 },
	tapahtumat = {
		-- Avaus: pariskunta kävelee, vastaan tulee kaksoisolento
		{ t = 0, seuraa = "Mies", etaisyys = Vector3.new(1.5, 3, 11) },
		{ t = 0, haivytys = "auki", kesto = 0.6 },
		{ t = 0, hahmo = "Mies", kavele = "Stop_Mies", kesto = 5 },
		{ t = 0, hahmo = "Nainen1", kavele = "Stop_N1", kesto = 5 },
		{ t = 0, hahmo = "Nainen2", kavele = "Stop_N2", kesto = 5 },
		{ t = 0.4, teksti = "Someone is walking towards us...", kesto = 2.8, paikka = "yla" },

		{ t = 5, kamera = "Kamera_Olka" },
		{ t = 5, fov = 55, liuku = 1.3 },
		{ t = 6.4, kamera = "Kamera_Mies1" },
		{ t = 6.4, fov = 70 },
		{ t = 6.6, hahmo = "Mies", kaanny = "Nainen1" },
		{ t = 7.2, hahmo = "Mies", kaanny = "Nainen2" },
		{ t = 7.8, hahmo = "Mies", kaanny = "Nainen1" },

		-- Välähdys: naiset ovat sekoittuneet
		{ t = 8.4, haivytys = "valahdys", kesto = 0.7 },
		{ t = 8.45, hahmo = "Mies", siirra = "Mies_2" },
		{ t = 8.45, hahmo = "Nainen1", siirra = "N1_2" },
		{ t = 8.45, hahmo = "Nainen2", siirra = "N2_2" },
		{ t = 8.45, kamera = "Kamera_Sivu" },
		{ t = 9.0, hahmo = "Mies", kaanny = "Nainen1" },
		{ t = 9.5, hahmo = "Mies", kaanny = "Nainen2" },
		{ t = 10.0, hahmo = "Mies", kaanny = "Naisten_Valissa" },

		-- Dialogi
		{ t = 10.4, kamera = "Kamera_Mies2" },
		{ t = 10.5, hahmo = "Mies", puhu = "Wait... which one of you is my girlfriend?", kesto = 3 },
		{ t = 13.6, kamera = "Kamera_N1" },
		{ t = 13.7, hahmo = "Nainen1", puhu = "Me, obviously!", kesto = 1.9 },
		{ t = 15.7, kamera = "Kamera_N2" },
		{ t = 15.8, hahmo = "Nainen2", puhu = "Don't listen to her. I'm the real one!", kesto = 2.8 },
		{ t = 18.7, kamera = "Kamera_Mies2" },
		{ t = 18.8, hahmo = "Mies", puhu = "Okay... what's my favorite food?", kesto = 2.6 },

		-- Pizza
		{ t = 21.5, kamera = "Kamera_Naiset" },
		{ t = 21.9, hahmo = "Nainen1", puhu = "Pizza.", kesto = 1.8 },
		{ t = 21.9, hahmo = "Nainen2", puhu = "Pizza.", kesto = 1.8 },
		{ t = 21.9, fov = 50, liuku = 0.25, tyyli = "Quad" },

		-- Paniikki
		{ t = 23.8, kamera = "Kamera_Mies2" },
		{ t = 23.8, fov = 70 },
		{ t = 23.8, heilunta = 1.2, kesto = 1.8 },
		{ t = 23.9, hahmo = "Mies", kaanny = "Nainen1", kesto = 0.15 },
		{ t = 24.3, hahmo = "Mies", kaanny = "Nainen2", kesto = 0.15 },
		{ t = 24.7, hahmo = "Mies", kaanny = "Nainen1", kesto = 0.15 },
		{ t = 25.1, hahmo = "Mies", kaanny = "Nainen2", kesto = 0.15 },
		{ t = 25.5, hahmo = "Mies", kaanny = "Naisten_Valissa", kesto = 0.2 },

		-- Puhelu
		{ t = 25.8, teksti = "📱\n<b>Girlfriend ❤️</b>\ncalling...", kesto = 2.4, paikka = "keski", koko = 1.5 },
		{ t = 28.3, hahmo = "Mies", puhu = "Hello?", kesto = 1.4 },
		{ t = 29.9, fov = 45, liuku = 3.5 },
		{ t = 29.9, teksti = "📞 <i>\"Where are you? I'm waiting for you at home.\"</i>", kesto = 3.4, paikka = "ala" },

		-- Naiset astuvat lähemmäs
		{ t = 33.5, kamera = "Kamera_Naiset" },
		{ t = 33.5, fov = 70 },
		{ t = 33.55, fov = 52, liuku = 2.4 },
		{ t = 33.9, hahmo = "Nainen1", kavele = "N1_Askel", kesto = 1.4 },
		{ t = 33.9, hahmo = "Nainen2", kavele = "N2_Askel", kesto = 1.4 },

		-- Pako ja loppu
		{ t = 36.0, kamera = "Kamera_Mies2" },
		{ t = 36.0, fov = 70 },
		{ t = 36.0, heilunta = 2, kesto = 0.5 },
		{ t = 36.1, hahmo = "Mies", kaanny = 180, kesto = 0.25 },
		{ t = 36.4, hahmo = "Mies", juokse = "Pako", nopeus = 18 },
		{ t = 36.9, kamera = "Kamera_Loppu" },
		{ t = 37.7, hahmo = "Nainen1", kaanny = "Kamera_Loppu", kesto = 1.3 },
		{ t = 37.7, hahmo = "Nainen2", kaanny = "Kamera_Loppu", kesto = 1.3 },
		{ t = 38.4, fov = 48, liuku = 2.2 },
		{ t = 40.6, haivytys = "mustaan", kesto = 0.25 },
	},
}
