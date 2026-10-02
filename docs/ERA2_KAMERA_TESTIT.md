# Erä 2: kameran kehystys

Toteutettu haarassa, odottaa Studio-testiä: #12, #13, #14, #33, #34, #47, #53.
PR pohjautuu erään 1; asenna sen lisäksi uusi Kehys-moduuli sekä tämän haaran Kamera, Keho ja Tyokalut.
Vanhoissa kohtauksissa kehys on pois. Tee videokohtaiset kokeet kopioon, älä muuta hyväksyttyä lähdettä.

| Koe / kohtaus | Aika | Odotettu tulos |
|---|---|---|
| tools/testaa_kamerakehys_studiossa.luau Edit-Command Barissa | 0 s | Kahden kymmenen nastan päässä toisistaan olevan hahmon päät mahtuvat kokonaan 9:16-kuvaan. |
| Sama: Head lasketaan 2 nastaa | 0 s | Lähikuva seuraa todellista pään korkeutta, kaikki 8 kulmaa mahtuvat. |
| Sama: 0.1 nastan OhutPylvas | 0 s | Pään keskilinjan peitto löytyy, sivukulman uusi kuva on vapaa ja molemmat päät mahtuvat. Kamera ei ole osan sisällä. |
| tools/testaa_kamerakehys_studiossa.client.luau LocalScript, Ohjaaja pois, oikea Kettu | 0.3–1.8 s | istuu → puhelin: 0 rajautumista jokaisen renderin jälkeisessä paaKuvassa-mittauksessa. |
| Sama | kaanny 2 s, leikkaus 2.1 s, mittaus 2.5 s | Kameran suunta pisteestä hahmoon kuuluu loppusuunnan etupuolelle (pistetulo >0). |
| Sama | hyppy 4–5.2 s | Pää mahtuu kaikissa mitatuissa ruuduissa myös tarkka=true ilman seuraa-valintaa; HRP x=8 ±0.1 lopussa. |
| Sama / uusi E.aja | 0 s | R:n käynnistämä uusi ajo rakentaa kehystilan uudelleen ilman vanhaa kääntötavoitetta. |
| Kotiintulo testikopio, lisää kehys=true vain kokeiltaviin kameroihin | 0, 10.5, 14.5, 19.25 s | puhelin/sohvapoosi: pää ei rajaa yläreunaa, vertaa myös lähikuvan taiteellista väljyyttä. |
| Kotiintulo testikopio | 13.5 s | Äidin käännöksen loppusuunta + vino tuottaa kasvopuolen kuvan. |
| Kotiintulo testikopio | 6.0, 7.12, 8.95 s | Hyppy pysyy kehystetyssä kuvassa; aitaan päätyvä ehdokas hylätään tai peitosta varoitetaan. |
| KymmenenSek / K_KaappiSisa | kameraosa Edit + oma leikkausaika | Jos alapuolinen hylly aiheuttaa turvanoston, Output näyttää alku-Y:n, loppu-Y:n ja siirron. Kameran varsinainen paikka ei muutu Edit-tarkistuksessa. |
| Kirppis / K_Poyta, K_Mummo, kuvakohteet annettu | Edit / 0 s | Monitorin/kuulokkeiden pään eteen osuva geometria nimetään; viesti kertoo arvioivansa Edit-alkuasentoja. |
| Mall / vanhat kamerat, kehys puuttuu | koko video | Aiemmat kameraliikkeet ja FOV säilyvät; uudet Edit-havainnot ovat varoituksia, eivät ohitettuja rivejä. |

Edit-kokeessa syntyvät KehysA/KehysB, Lavaste_Kehyskoe ja K_Kehyskoe. Poista vain nämä ennen uusintaa.
Play-koe rakentaa lattian y=1000 ja asettaa testirigin sinne. Mittauskoodin epäonnistunut assert tai
kuvaan sopimaton sommittelu estää hyväksynnän; paikallinen syntaksitesti ei korvaa tätä.

Paikallisesti: ajoitus 93, turvarajat 200, reitinhaku 77, pinnat 20 ja perspektiivirajat 29.
Perspektiivitesti kattaa 9:16 vs 16:9, FOV:n muutoksen, syvyyserot ja reunan marginaalin.
