# Parannuslista – avoimet viat ja ideat

Tähän kirjataan Elokuva-työkalun viat ja parannusideat, jotka huomataan videon teon tai testauksen aikana mutta joita ei korjata heti. Kun omistaja kysyy "miten parannetaan", lista käydään läpi ja siitä tehdään kehitysprompti.

**Käytäntö**
- Jos vika tulee esiin kesken videon, **video korjataan heti** (kohtauksessa kiertotie, esim. oma poosi, välipiste tai erillinen rivi). Samalla työkalun varsinainen syy kirjataan tänne, jotta työkalu voidaan myöhemmin päivittää eikä vika toistu. Kirjaa myös käytetty kiertotie ja video.
- Myös **parannusideat** kirjataan aina, kun niitä syntyy kesken videon teon (esim. puuttuva ele, hidas työvaihe, toistuva käsityö), vaikka mitään ei olisi rikki. Merkitse Osa-sarakkeeseen "Idea: …".
- Uusi havainto lisätään **Avoimet**-osioon heti, kun se huomataan. Mukaan tulee päivämäärä, kohtaus, aika ja mittaus tai toisto-ohje.
- Kun kohta on korjattu ja testattu Studiossa, se siirretään **Korjatut**-osioon PR-numeron kanssa.
- Valmiiden videoiden omat virheet (esim. Mallin reitit) eivät kuulu tänne, ellei niistä paljastu työkalun vika.
- Prioriteetti: **A** = rikkoo videon tai estää ominaisuuden, **B** = hidastaa tai aiheuttaa korjauskierroksia, **C** = viimeistely.

## Avoimet

| # | Pvm | Prio | Osa | Havainto | Toisto / mittaus | Ehdotus |
|---|---|---|---|---|---|---|
| 1 | 2026-09-30 | B | Kuvatarkastus | Päätellyt kohteet ottavat mukaan kaikki viimeisen 2 s aikana aktiiviset hahmot. Mallin K_K_Kettu-lähikuva raportoi, ettei Vartijan pää mahdu kuvaan, vaikka kuva on tarkoitettu vain Ketulle. | Mall-ajo 735c12e: 31/46 otosta sai huomion, suuri osa tällaisia. | Anna päätellyssä tilassa huomio vain kuvan keskimmäisestä hahmosta tai merkitse muut INFO-tasolle. Uusissa kohtauksissa aina `kuvakohteet` kamerariville. |
| 2 | 2026-09-30 | C | Kuvatarkastus | Kun yksikään hahmo ei ole ollut aktiivinen 2 s:iin, raportti sanoo "päähahmoa ei voitu päätellä". | Testikohtaus: laaja kuva 3 s viimeisen hahmorivin jälkeen. | Käytä viimeisintä kuvan kohdetta tai lähintä hahmoa varalla. |
| 3 | 2026-09-30 | C | Kuvatarkastus | "Ilme ei näy" laukeaa myös profiilikuvassa (kasvot sivuttain), jossa ilme näkyy osittain. | Kuva, jossa hahmot katsovat toisiaan ja kamera on edessä. | Laske raja noin 0.2 → -0.1 tai käytä kasvojen näkyvää pinta-alaa. |
| 4 | 2026-09-30 | B | Reittitarkistus | Ei erottele vakavuutta: "koko vartalo esineen läpi" ja "käsi hipaisee" näyttävät samalta. | Mall: Johtaja kasvin läpi (vartalo, jalat) ja 5 kohtaa, joissa vain käsi osuu. | Kaksi tasoa: VARTALO (lantio/torso) ja KÄSI (vain leveyden reuna). |
| 5 | 2026-09-30 | B | Keho / irrota | `irrota` jättää esineen leijumaan siihen, missä käsi oli (esim. pään takana 1004.6), eikä pudota sitä. | C_Jatkuvuus: lamppu jäi ilmaan istuvan hahmon pään taakse. | Valinnainen `pudota = true` tai oletuksena lasku lattialle; varoitus leijuvasta esineestä. |
| 6 | 2026-09-30 | C | Ilmaisu | Kaanny + katse: kaula hyppää alussa noin 28° yhdessä ruudussa (hitaalla ruudunpäivityksellä). | R_Koe t=3, Neck-mittaus 0.25 s välein. | Rajoita kaulan kulmanopeutta (°/s), ei vain kulmaa. |
| 7 | 2026-09-30 | C | Ilmaisu | "katsoo yli 120 astetta taakse" -varoitus tulee myös, kun sama rivi kääntää hahmon kohdetta kohti. | R_Koe t=3: kaanny + katse samaan kohteeseen. | Ohita varoitus, kun rivillä on kaanny samaan kohteeseen. |
| 8 | 2026-09-30 | B | Äänilista | Samaan kohtaan tulee päällekkäisiä vihjeitä (kamera-isku + kameran tärähdys + reaktio 0.02 s välein), ja jokainen ilme tuottaa äänivihjeen. | Mallin CSV: noin 60 riviä, joista osa samaan hetkeen. | Yhdistä 0.1 s sisällä olevat samaan riviin; ilmeille vihje vain, jos rivillä ei jo ole ääntä. |
| 9 | 2026-09-30 | C | Ajoitus / runko | Runko tekee kameranvaihdon jokaiselle repliikille; lyhyissä repliikeissä leikkauksia tulee liikaa. | T.runko kolmelle repliikille → 3 kameraa. | Yhdistä alle 1.2 s repliikit edelliseen kuvaan. |
| 10 | 2026-09-30 | A | Hahmopohjat | `T.hahmoLavasteeseen` tarvitsee ServerStorage.Hahmopohjat-kansioon valmiit Vartija-, Opettaja- ja Aiti-pohjat; nyt on vain Kettu. | "Lisää valmis, puettu roolipohja ServerStorage.Hahmopohjat.Vartija". | Kerran tehtävä: kopioi hyväksytyt hahmot pohjiksi (dynaaminen pää). |
| 11 | 2026-09-30 | B | VEGAS | Tuo_aanimerkit.cs ja Tuo_repliikit.cs on käännetty VEGAS Pro 23:n DLL:ää vasten, mutta niitä ei ole ajettu oikeassa VEGASissa. | docs/F_VEGAS_TESTIT.md kohdat 1–6. | Omistaja testaa ja raportoi. |
| 12 | 2026-09-30 | A | Keho / lavaste | Hahmo ei seuraa liikkuvaa huonekalua. Nojatuolin kaatuessa makuuasento piti hakea käsin (lantio 56°, dy -0.35, dz 1.2) mittaamalla läpäisy tuolin osiin. Kiertotie TheRemotessa: kohtauksen omat poosit MAKUU_YLOS/PYSTY_VIHAINEN. | TheRemote t=9.0 ja 14.75–18.12. | `istu = "Tuoli/Istuin", seuraa = "Nojatuoli_Selka"` tai `kiinnita = osa`: lantio ja selkä seuraavat osan CFramea. |
| 13 | 2026-09-30 | B | Lavaste / osa | `kaanna` kiertää aina pivotin Y-akselin ympäri. Saranan (selkänoja, jalkatuki) tekeminen vaati WorldPivotin kääntämistä CFrame.Angles(0, 0, -90°). | Nojatuoli_Selka/Jalkatuki, rakennusskripti. | `kaanna = 56, akseli = "x"` ja `sarana = "Attachment"`; Tyokalut: `L:sarana(malli, piste, akseli)`. |
| 14 | 2026-09-30 | B | Lavaste / valot | `valot = …, sytyta` käsittelee vain osia, jotka ovat jo Neonia, eikä SurfaceGuita. Lisäksi palautus kytkee snapatun mallin SurfaceGuit päälle, joten TV-kuva näkyi heti alussa. Kiertotie: erillinen TvKuva-osa + Piilossa-attribuutti ja `osa = "TvKuva", nayta = true`. | TheRemote, Tv.Ruutu.Kuva. | Snapshot tallentaa Materialin, SurfaceGui.Enabled-tilan ja palauttaa ne; `sytyta` kytkee myös SurfaceGuit. |
| 15 | 2026-09-30 | B | Äänilista | Puheettomassa videossa automaattiset vihjeet ovat vääriä: ilme shokki → "vine boom", ilme raivo → "angry growl", valot sytyta → "fluorescent buzz" (TV), ja kävelyaskeleet tulevat päällekkäin oman aaniVihjeen kanssa. Poistettiin käsin CSV:stä. | T.aanilista("TheRemote"): 4 riviä pois. | Asetus `puheeton = true` (tai `automaattivihjeet = false`): ei meemiääniä ilmeille, eikä automaattiaskelia, jos samalla hetkellä on aaniVihje. |
| 16 | 2026-09-30 | B | Kamera | Suhteutetut kamerat (kohde + rajaus + kulma) epäonnistuivat ahtaassa olohuoneessa: 5/9 kuvaa meni seinään, lampunvarjostimeen tai käsivarren sisään (Kettu nojatuolissa). Korvattiin 10 kameraosalla. | TheRemote, ensimmäinen kuvasarja. | Hylkää kulma, jos kasvot peittyvät tai kamera on alle nastan päässä pinnasta; kokeile seuraavaa kulmaa. |
| 17 | 2026-09-30 | C | Kamera / ruutu | Otsikko peittää pään useimmissa lähi- ja puolikuvissa, koska rajaus ei huomioi otsikon aluetta. | TheRemote kuvat 2–5 ennen korjausta. | Kun `asetukset.otsikko` on päällä, pystysommittelu jättää ylälaitaan noin 22 % tilaa (`otsikkovara`). |
| 18 | 2026-09-30 | C | Keho / pitele | `pitele` asettaa esineen käden pituusakselin suuntaisesti. Pöydältä poimiessa (käsi alaspäin) kaukosäädin upposi pöytään, kunnes poosi haettiin mittaamalla. | TheRemote t=0.85. | `pitele = …, suunta = "vaaka"` tai lyhyt tarttumissiirtymä, joka säilyttää esineen asennon ensimmäiset 0.2 s. |
| 19 | 2026-09-30 | C | Tarkistus | Kamerageometrian Edit-tarkistus varoittaa hahmojen Edit-sijainneista (K_Nappi "Isän sisällä"), vaikka Isä istuu ajossa sohvalla. | T.tarkista("TheRemote"). | Arvioi hahmon paikka kameran käyttöhetkellä tai laske varoitus INFO-tasolle. |
| 20 | 2026-09-30 | C | Ilmaisu | Idea: kohtauksen omat poosit (poosi = taulukko) toimivat, mutta ovat dokumentoimattomia eikä tarkistus validoi nivelnimiä. Tarvitaan myös apuri, joka mittaa poosin läpäisyn lavasteeseen annetulla HRP-paikalla (tein sen käsin: 27 näytepistettä per osa). | TheRemote: 8 omaa poosia. | Dokumentoi KAYTTO.md:hen; `T.poosiTesti(hahmo, poosi, hrpCF)` → läpäisyt osittain. |
| 21 | 2026-09-30 | C | Kirjasto | Idea: puuttuva "hiljaa"-poosi (sormi/kämmen suun edessä). Tarvittiin Late to the Exam -käsikirjoituksessa. | – | Lisää P.hiljaa ja P.hiljaa_v. |
| 22 | 2026-09-30 | B | Keho / istu | `istu` kävelee istuimen sivulle (`istuimenVierus`) tarkistamatta, onko sivupiste vapaa. Isä käveli nojatuolin ja sohvan käsinojan läpi, ja Kettu kävi sohvan käsinojan sisällä ennen istumista. Kiertotie: Isälle siirra + `istuu_rento` (automaattisovitus), Ketulle kävely tuolin eteen ja `istu` alle 2.4 nastan päästä (istuu suoraan). | TheRemote t=0.2–0.5 ja t=6.1, ajonaikainen läpikulkutarkistus. | Valitse lähestymispiste (sivu tai etuosa), joka on vapaa hahmon leveydellä; muuten lähesty edestä. |
| 23 | 2026-09-30 | C | Ohjaaja | Ilman `automaattinen`-asetusta kohtaus jää Playssä ensimmäiseen ruutuun odottamaan R-näppäintä. Omistaja luuli kohtauksen puuttuvan ("näkyy vain Kettu ja kaukosäädin"). | TheRemote ennen korjausta. | Näytä odotustilassa pieni vihje ("R = aloita"), joka ei näy nauhoituksessa, tai tee `automaattinen` oletukseksi uusille kohtauksille. |

## Korjatut

| # | Havainto | Korjattu | Testattu |
|---|---|---|---|
| – | Nivelkierron kertautuminen (lysähdys), kombo + ilme, istumapohja, leikkaukseen sidottu siirto, ryhmäkuva lattian alla, varmuusraja, Edit-kyselyosa | PR #6 | 2026-09-30 |
| – | Lavastepaketin gsub-kaatuminen, valaistuksen ja Ketun suoja | PR #10 | 2026-09-30 |
| – | Lasit RigidConstraintilla, idle jähmettymisen jälkeen, paniikkijuoksun vapautus | PR #11 | 2026-09-30 |
| – | Reitinhaun polun tarkistus, tiheät säteet, osittainen peittyminen, taustahahmot raportista | PR #8 | 2026-09-30 |
