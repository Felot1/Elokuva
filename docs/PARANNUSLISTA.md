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
| 12 | 2026-10-01 | A | Kamera (suhteutettu) | `rajaus = "lahi"/"puoli"/"erlahi"` rajaa pään pois istuvalta hahmolta ja kun poosi muuttaa pään paikkaa (esim. `puhelin`). Kehys näyttää laskevan seisovan hahmon korkeudesta. | Kotiintulo t=10.5, 14.5, 19.25 (Kettu istuu sohvalla) ja t=0 poosilla `puhelin`: pää rajautuu yläreunasta. | Laske kehys pään todellisesta sijainnista (Head.Position) kuvan hetkellä, ei rigin oletuskorkeudesta. |
| 13 | 2026-10-01 | A | Kamera (suhteutettu) | Kulma lasketaan hahmon suunnasta kameran vaihtohetkellä. Jos samalla hetkellä alkaa `kaanny`, kamera päätyy hahmon taakse. | Kotiintulo t=13.5: Aiti kääntyy Kettua kohti (kesto 0.3) ja `kulma = "vino"` → takaraivo. | Käytä kulmassa kaanny-rivin loppusuuntaa, jos kaanny alkaa ±0.2 s sisällä kameravaihdosta. |
| 14 | 2026-10-01 | B | Kamera (suhteutettu) | `tarkka = true` ilman `seuraa` + `hyppaa kohde` → hahmo hyppää kuvasta ulos. Myös `sivulta`/`sammakko` voi osua suoraan aidan kohdalle (kamera aidan sisällä). | Kotiintulo t=6.0 ja t=7.12 (aidan ylihypyt), t=8.95 (hyppy sohvalle). | Sovita kehys hypyn alku- ja loppupisteeseen; kameran väistö huomioimaan ohuet osat (aidat). |
| 15 | 2026-10-01 | B | Reittitarkistus | Väärät varoitukset: tarkistus ei huomioi `hyppaa kohde` -siirtymää (luulee hahmon olevan vielä aidan takana) eikä aiemmin avattua ovea (`osa = "Ovi", kaanna`). | Kotiintulo: varoitukset t=6.55, 7.60 (aita), 8.32 ja 16.35 (ovi), vaikka ajo on kunnossa. | Simuloi hyppaa-loppupiste ja osien kaanna/piilota tila tarkistuksessa. |
| 16 | 2026-10-01 | B | Lavaste / L:teksti | `L:teksti` tekee tumman tekstin (20,20,20) valoon reagoivana → näkymätön tummalla osalla (kello, puhelin). | Kotiintulo: Kello ja Puh_Iso näyttivät tyhjiltä. | Valinnat `vari`, `fontti`, `hehku` (LightInfluence 0); oletuksena kontrastiväri osan väristä. PixelsPerStud 50 on lähikuvassa pikselöitynyt → 150+. |
| 17 | 2026-10-01 | C | Lavaste (arkisto) | Palautetussa Lavaste_Ulko/Kuisti-mallissa on musta `Taivas`-seinä (40×22) ja talosta puuttuu ulkoseinä ja katto → pihakuvat eivät toimi. | Video_TheRemote-arkisto. | Merkitse taustaseinät attribuutilla (esim. Tausta = true), jotta ne voi piilottaa yhdellä apurilla; lisää valmis talon julkisivu (Lavaste_Julkisivu nyt tehty). |
| 18 | 2026-10-01 | C | Ilmaisu | Poosi `puhelin` = puhelin korvalla; puhelimen katsomiseen ei ole poosia. | Kotiintulo t=0. | Lisää poosi `katsoo_puhelinta` (käsi rinnan edessä, pää alas). |
| 19 | 2026-10-01 | A | Efektit / reaktiot | Omistajan palaute: `reaktio` (!, !!, hiki) ja `efekti = "hiki"` näyttävät huonoilta ("vesipisara naamalla", "veripisara"), ja niin on käynyt monessa videossa. | Kotiintulo t=0, 6.7, 14.5, 20.4 → poistettiin kaikki. | Uusi tyyli (selkeä 2D-sarjakuvamerkki, oikea mittakaava ja paikka pään vieressä, pop-animaatio) tai oletuksena pois; ohjeeseen: älä käytä reaktioita ilman pyyntöä. |
| 20 | 2026-10-01 | A | Lavaste / osa kaanna | `osa = "Ovi", kaanna = -100` kääntää oven pivotin ympäri, joka on levyn keskellä paksuussuunnassa → oven kulma menee seinän läpi (Seina_etu_A), ja 85°:ssa ovi jää kulkureitille (käsi oven läpi). | Kotiintulo: GetPartsInPart-mittaus kulmilla −60…−120. Korjattu siirtämällä Ovi.WorldPivot levyn sisäpinnan saranakulmaan ja kulmaksi −110. | Oville pivot saranakulmaan lavasteen rakentajassa + tarkistus, joka testaa kaanna-kulman osumat ja varoittaa. Reittitarkistus huomioimaan avatun oven. |
| 21 | 2026-10-01 | B | Rakentaja / tarkistus | Päällekkäiset osat näkyvät tekstuurin välkkeenä (z-fighting): lisäämäni katto (kiila) meni sisäkaton ja kattovalojen sisään → punainen/harmaa välke keittiön katossa. | Kotiintulo t=11.4. | `T.tarkistaLavaste()`: listaa uudet osat, jotka leikkaavat olemassa olevia (GetPartsInPart), erityisesti samantasoiset pinnat. |
| 22 | 2026-10-01 | B | Ilmaisu / poosit | `antautuu` taivuttaa kyynärpäät niin, että kädet/hihat menevät toistensa läpi (klassinen keho, Isa). `kadet_poskille` Ketulla: kädet pään/korvien läpi. | Kotiintulo t=20.4 ja t=0. Korvattu `kadet_ylos` / ei poosia. | Säädä antautuu-kulmat; lisää poosien esikatseluun törmäystesti käsi–pää/vartalo. |
| 23 | 2026-10-01 | B | Ohjaus / kuvasuunnat | Juoksun ruutusuunta vaihtui kesken jakson (osa kuvista oikealta vasemmalle) → näytti huonolta. | Kotiintulo: K_Aita2 ja K_OviSisa väärällä puolella. | `T.tarkista` voisi laskea liikkeen ruutusuunnan jokaisessa kuvassa ja varoittaa, jos saman hahmon juoksu vaihtaa suuntaa (180°-sääntö). |
| 24 | 2026-10-01 | C | Ilmaisu | Paikallaan seisova puhuva/elehtivä hahmo näyttää jähmeältä muistikuvassa (omistajan palaute). | Kotiintulo t=3.2–6.0. | Kohtausrunkoon oletuksena pieni liike (ajo, 2–3 ele-/poosivaihtoa) jokaiseen yli 1.5 s otokseen. |

## Korjatut

| # | Havainto | Korjattu | Testattu |
|---|---|---|---|
| – | Nivelkierron kertautuminen (lysähdys), kombo + ilme, istumapohja, leikkaukseen sidottu siirto, ryhmäkuva lattian alla, varmuusraja, Edit-kyselyosa | PR #6 | 2026-09-30 |
| – | Lavastepaketin gsub-kaatuminen, valaistuksen ja Ketun suoja | PR #10 | 2026-09-30 |
| – | Lasit RigidConstraintilla, idle jähmettymisen jälkeen, paniikkijuoksun vapautus | PR #11 | 2026-09-30 |
| – | Reitinhaun polun tarkistus, tiheät säteet, osittainen peittyminen, taustahahmot raportista | PR #8 | 2026-09-30 |
