# Jatkosuunnitelma – FoxBlox-tarinavideoiden työkaluketju

Suunnitelma 2026-10-13, perustana PurpleHat-kanavan 30–60 s mallin
analyysi ja käyttäjän seitsemän tarinakerrontatoiminnon toimeksianto.
**Tämän listan tulevia vaiheita ei ole toteutettu vain siksi, että ne
esiintyvät tässä tiedostossa.** Ei vanhojen kohtausten oletusmuutoksia.

| Järjestys | Ehto / mitattava tulos | Mitä tehdään |
|---|---|---|
| 1. Nykyinen PR | Luau-syntaksi, uudet regressiot, yksi vanha Kotiintulo; Studiossa hyväksyttävä uusien avainten toiminta | Puhujat/MP3/SRT, aiheesta kamera, insertit, meemikasvot/punastu, sivulliset, 95° lähikuva ja paitateksti. PR pidetään auki kunnes Studio-testi hyväksytty. |
| 2. Yksi oikea 45–55 s pilottitarina | Käyttäjän hyväksymä käsikirjoitus ja erillinen MP3 jokaiselle äänelle | Näytä yksi selkeä riita, 2–3 vastaiskua, näkyvä todistusesine ja kolmannen hahmon punchline; ajoita kohtaus MP3:een ja testaa jokainen kriittinen repliikki/kuvaruutu |
| 3. Toistettava Studio QA | 0 tuntematonta hahmoa/esinettä/roolia; kameran insertit todella näkyvät kuvassa | Automaattinen 9:16-kuvakohteen näkyvyyden raportti sekä konkreettiset Play-kuvakaappaukset, etenkin päiden leikkautuminen ja seinäeste |
| 4. Ääni-/tekstityksen laadunvarmistus | Puhe ei leikkaudu, jokainen SRT-tavu näkyy ajallaan ja oikea puhuja kuuluu | Aikaleimojen manuaalinen kuuntelutarkistus, Vegas-karaoketeksti, SFX vihjeiden kontrollointi, äänten tasot; vertaa editorissa |
| 5. Hahmo- ja asset-kirjasto | Omistaja vahvistanut ainakin neljä erilaista ServerStorage.Hahmopohjat-roolia ja klassisten meemikasvojen sallitut asset-ID:t | Luo vasta sitten luotettava uudelleenkäytettävä hahmopankki eikä käytä tuntemattomia kaupallisia assetteja |
| 6. Rakennusympäristöt | Luokka, katu ja koti näkyvät oikeassa Robloxin 9:16-videossa useasta kuvasta ilman läpileikkauksia | Rakenna tarkoitukseen sopiva ympäristö käyttäen erikseen lisensoituja Roblox-assetointeja; Blender-ympäristö ei muutu automaattisesti Roblox Studio -ympäristöksi |
| 7. Jatkuva parantaminen | Kolme julkaistua omaa pilottiluonnosta verrattavissa omilla katselutiedoilla | Kirjaa palautteet, katso missä koukku/punchline epäonnistuu; paranna tekstien ja kuvien yhteispeliä mitattujen omien tulosten mukaan |

**Ensimmäisen pilotin hyväksymisehdot Studiossa:** puhujan suu vain oman
repliikin ajan; kertojan suu pois ellei `kertojaSuu=true`; puheen
`she`-viite näyttää Naisen, `dent`-viite näyttää Lommon; insertti
todella rajautuu kunnolla; punastuminen palauttaa alkuperäisen
päänvärin; sivulliset eivät reagoi täysin identtisesti; paitateksti
on luettavissa 9:16-koossa; `kulma="laaja"` näyttää kasvot eikä
lävistä seinää; vanha Kotiintulo ei muutu.

**Tärkein ratkaisematon rajapinta ennen julkaisua:** käyttäjä tuottaa
ElevenLabs-äänet, omistajan pitää täyttää sallitut meemikasvojen
ID:t sekä Roblox Studio -pohjahahmot. Näihin ei aseteta arvattuja
arvoja, vaikka tarinan rungon teko voidaan valmistella jo etukäteen.
