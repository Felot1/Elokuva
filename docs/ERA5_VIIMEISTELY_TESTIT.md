# Erä 5: viimeistely ja raportit

Toteutettu haarassa, odottaa Studio-testiä: #1–4, #6–8, #16–19, #23–24, #27, #35, #39, #56.
Pohjana erät 1–4. Asenna kaikki muuttuneet moduulit ja uusi Ohjaustarkistus.
Paikallinen testi ei todista Roblox-kuvan, rigien, fysiikan tai ulkonäön toimivuutta.

| Koe / kohtaus | Aika | Odotettu mittaus / tulos |
|---|---|---|
| tools/testaa_viimeistely_studiossa.luau Editissä | 0 s | Mustan näytön teksti valkoinen, PixelsPerStud=150, LightInfluence=0. Tausta piiloutuu ja alkuperäiset liput palautuvat. |
| Sama, julkisivu | 0 s | Katto ja ohuet seinät; ei umpinaista Runko-osaa. Tarkista 5.2 nastan aukko silmällä. |
| Sama, kuusi rekvisiittatyyppiä | 0 s | Mallit ja Kahvat löytyvät; toinen kutsu samalla nimellä virhe eikä korvausta. Jako säilyttää CFramen täsmälleen. |
| Sama, klassinen pää | Edit / 0 s | Ilme shokki antaa varoituksen, ei riviä ohittavaa virhettä; T.ilmetuki kertoo EI TUKEA. |
| Sama, ohjaustarkistus | 0.4 ja 1 s | Kaksi nopeaa poosia huomataan; vastakkaiselle puolelle leikkaava kamera antaa 180°-varoituksen. |
| tools/testaa_viimeistely_studiossa.client.luau oikealla Ketulla, Ohjaaja pois | 0–2.3 s | PostSimulation-mittaus: Neckin suurin kulmanopeus enintään 181°/s asetuksella katseNopeus=180. Toista myös matalalla FPS:llä. |
| Sama, kaanny+katse | 1.2–2.2 s | Pää seuraa käännöstä, ei yli-120°-varoitusta samasta kohteesta. Vertaa valinta pois: vanha liike säilyy. |
| Sama, puhelinpoosi / 2D-hiki | 0.3 / 2.5 s | Käsi rinnalla, katse alas; siniset vinoviivat pään vieressä, ei pisaraa kasvojen päällä. Ota kuva hyväksyttäväksi. |
| Sama, lumivyöry | 3–4.7 s | Kuusi pyörivää porrastettua lentoa; lopuksi kaikki kloonit Y=1000.5 ±0.1 ja vähintään 3 nastaa hahmosta, alkuperäisten LTM=1. R palauttaa CFramet/näkyvyyden. |
| Sama, hiljainen otos | 4.7 s | Yksi päätelty varakohde, kaikki sen havainnot INFO. |
| Mall, K_K_Kettu ja muut taustanukkeja sisältävät kuvat | koko ajo / raportti 0.3 s leikkauksesta | Päätelty lista sisältää enintään yhden hahmon; Nukke_1–5 eivät tuota varoitusryöppyä. Eksplisiittiset kuvakohteet tarkistetaan kaikki. |
| B_Kuvat testikopio, kasvot profiilissa ja sitten selkä kameraan, ilme samalla otoksella | 0.3 s leikkauksesta | Profiilin dot≈0 ei anna ilmevaroitusta; dot<−0.1 antaa. Osittainen peitto säilyy raportissa. |
| Reittikoe / Mallin oma jäljennös | Edit, Johtaja 48.1 s | Torso-osuma VARTALO; vain ulkoreunan leveyden osuma KÄSI. Vertaile toteutuneeseen T.tormaysvahtiin 48–49 s. |
| Äänikohtaus: t=0 aani=ding/pituus=.5/ilme=shokki, t=.02 zoomi, t=.09 heilunta/kesto=.8, t=.11 aaniVihje | Edit / 0–0.11 s | CSV: 2 riviä, ensimmäinen alku 0.000 kesto 0.890; kaikki hakusanat säilyvät, ei ylimääräistä ilmevihjettä. yhdista=false palauttaa erilliset vihjeet. |
| T.runko kahdelle 2 s repliikille, elava=true | kummankin alku+.3 / +1.2 s | Nyökkäys ja vapautus näkyvät; ilman optiota niitä ei generoida. |
| JaaMalli: kahden osan välinen WeldConstraint, valitse vain toinen | Edit | Virhe ennen muutoksia; molemmat osat ja liitos pysyvät alkuperäisessä mallissa. |

Uudet pohjat ja 2D-tyyli ovat ehdotuksia. Hyväksy niiden kuvallinen laatu erikseen.
Äänilistan koostaminen ei muuta kohtauksen ääniä; tarkista CSV myös nykyisellä VEGAS-tuontiskriptillä.
Kohtia #10, #11, #48 ja #49 ei tehty tässä erässä.
