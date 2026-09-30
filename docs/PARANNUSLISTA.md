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

## Korjatut

| # | Havainto | Korjattu | Testattu |
|---|---|---|---|
| – | Nivelkierron kertautuminen (lysähdys), kombo + ilme, istumapohja, leikkaukseen sidottu siirto, ryhmäkuva lattian alla, varmuusraja, Edit-kyselyosa | PR #6 | 2026-09-30 |
| – | Lavastepaketin gsub-kaatuminen, valaistuksen ja Ketun suoja | PR #10 | 2026-09-30 |
| – | Lasit RigidConstraintilla, idle jähmettymisen jälkeen, paniikkijuoksun vapautus | PR #11 | 2026-09-30 |
| – | Reitinhaun polun tarkistus, tiheät säteet, osittainen peittyminen, taustahahmot raportista | PR #8 | 2026-09-30 |
