# Erä 3: keho, liike ja arkisto

Toteutettu haarassa, odottaa Studio-testiä: #5, #25, #31, #32, #38, #40, #41, #50, #54, #57.
Pohjana erät 1 ja 2. Asenna tämän haaran moduulit testiplaceen; arkistokoe vaatii tyhjän testiplacen.

| Koe / kohtaus | Aika | Odotettu mittaus |
|---|---|---|
| tools/testaa_keho_apurit_studiossa.luau, Edit Command Bar | 0 s | T.piste Y=1000.1 piilotetun osan, ei-törmäävän koristeen ja irtoesineen alla. |
| Sama, kaksoisnimi | 0 s | Kaksi osumaa; paljas nimi antaa varoituksen, polku löytää oikean osan. |
| Sama, arkisto | 0 s | Molemmat Lavaste-kansiot siirtyvät. Käsin lisätty Kasintehty palautuu. Valikoiva palautus jättää loput arkistoon. Nimiristiriita ei siirrä eikä tuhoa mitään. |
| tools/testaa_keho_liike_studiossa.client.luau, oikea Kettu, Ohjaaja pois | 0.5 s | Vyötäröesine vähintään 0.5 nastaa päätä alempana. |
| Sama, pudota | 1.4 s | Alkuperäinen LTM=1, klooni pudonnut yli 0.2 nastaa. |
| Sama, paikkaan + kaari | 2.5 / 3.1 s | Keskellä Y>1003, lopuksi etäisyys Vector3-kohteesta <0.1. |
| Sama, Kettu.Kasi | 3.8 s | Esineen pivot alle 0.15 nastaa RightHandista. |
| Sama, kävely | 5.0 s | HRP-nopeus noin 4 nastaa/s; AnimationTrack.Speed=0.5 ±0.08, rauhallinen käsipoosi aktiivinen. |
| Sama, pysähtyminen / uusi E.aja | 6.3 s / uusi 0 s | Liike ja käsipoosi vapautuneet; esineen alku-CFrame ja näkyvyys palautuneet. |
| Play-kopion kantopaikkamatriisi: vaihda t=0 asento vuorollaan kainalo / olka ja kamera hahmon toiselle puolelle | 0.5 s | Kantopaikka vaihtuu, auto-käsi vaihtuu vastakkaiselle puolelle; R palauttaa esineen. Tarkista suurten esineiden kasvopeitto erikseen. |
| Mallin testikopio, T.reitti lähtö- ja loppupisteillä sekä hahmo=Johtaja | Edit / 48.1 s | Sama PFS-reitti kuin esteet=true-ajossa; pisteet ja esteet tulostuvat. Mittaa GetPartsInPart-osumat reitin varrella. |
| Keho-koe, kävelyn kesto 0.5 s kahdeksan nastan matkalle | Edit / 4 s | Tarkistus varoittaa yli 10 nastan/s kävelystä; rivi säilyy ajettavana. |

Edit-koe jättää testiosat ja jäljellä olevan arkiston tarkasteltaviksi. Käytä uutta tyhjää placea uusintaan.
Paikallinen Luau-testi ei mittaa Roblox-animaatioita, fysiikkaa tai PathfindingServicen navmeshia.
