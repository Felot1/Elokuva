# FoxBlox – oma tarinallinen Shorts-tyyli ja ohjaajan muistilista

Päivitetty 2026-10-13. Tämä on **itsenäinen työohje** tilanteeseen,
jossa käyttäjän 14-sivuinen PurpleHat-tutkimusliite ei ole uudessa
keskustelussa ladattuna. Taustalla käyttäjän 12.10.2026 toimittama
*PurpleHat Roblox kanavatutkimus ja käsikirjoitusopas*, rinnalla
kolmen kanavan 167 julkisen Shorts-videon paikallinen vertailu.
Mallit ovat omaa tuotantoa varten; älä kopioi julkaistuja tarinoita,
hahmojen yksilöllistä ulkoasua tai jonkun oikeaa ääntä.

## Ymmärrettävä peruslupaus katsojalle

Jokainen 30–60 s video alkaa konkreettisesta ongelmasta, jonka voi
selittää **yhdellä ensimmäisellä lauseella**. Minä-kertoja (Kettu)
tekee jotain arkista, toinen henkilö puuttuu asiaan järjettömällä
vaatimuksella ja seuraukset kasvavat. Lopun kolmas hahmo kertoo
yllätyksen tai tekee ratkaisevan havainnon.

Pitkä esittely, maailmansäännön monologi tai "hei kaikki" ei kuulu
arkisen minä-tarinan alkuun. Jos tarina perustuu fantasiamaailman
omaan sääntöön, ilmoita se heti ja näytä sen seuraus kuvassa.

## Tarinan rytmi kahdella pituudella

| Tehtävä | 30 s | 55 s |
|---|---|---|
| Koukun näkyvä ongelma | 0–2 s | 0–3 s |
| Vastapuolen törkeä, konkreettinen vaatimus | 2–7 s | 3–12 s |
| Ensimmäinen looginen vastaisku | 7–11 s | 12–20 s |
| Vastaiskut, vastapuolen reaktiot | 11–20 s, 1–2 kpl | 20–38 s, 2–4 kpl |
| Todiste / uusi väite / auktoriteetti | 20–27 s | 38–52 s |
| Kolmannen hahmon lopullinen punchline | viimeiset 2–3 s | viimeiset 2–4 s |

**Kirjoita loppulyönti ennen keskikohtaa.** Jokainen myöhempi
repliikki rakentaa siitä johdonmukaisen. Vaatimus on konkreettinen
(raha, paikka, jonovuoro, näkyvä esine), ja vastaisku kääntää
vastapuolen oman säännön häntä vastaan. Loppurepliikin pitää
toimia lainauksena yksinään. Älä käytä ulkonäön pilkkaamista,
jos saman logiikkavitsin voi kertoa hauskemmin.

## Puhe ja näyttely

- Päähenkilö kertoo minämuodossa, helposti puhuttavilla
  lyhyillä lauseilla. Joka lauseessa näkyy yksi konkreettinen teko
  tai havainto. Julkisista referensseistä puherytmiksi arvioitiin
  usein noin **4–5 sanaa/s**, mutta säädä lopullinen ajoitus
  **käyttäjän oikean MP3:n** ja luonnollisen artikulaation mukaan.
- Hahmolla A ja B on eri äänenväri ja selkeä rooli. Kirjoita
  `KETTU:`, `NAINEN:`, `POLIISI:` aikaleimasyötteeseen; niiden
  äänten ElevenLabs-presetit valitsee käyttäjä. Älä väitä tuntevasi
  referenssikanavan oikeaa ElevenLabs-voice-ID:tä tai asetuksia.
- Tunteen vihjesana välittää ohjauksen: `angrily` raivo,
  `confidently` omahyväisyys, `shocked` shokki,
  `smiled` virne. Näyttele ilme ennen punchlinea tai sen aikana.
- Toisto väsyttää: älä aina laita koko väkijoukkoa nauramaan.
  Käytä välillä yhden sivullisen henkäisyä, hillittyä taputusta
  tai puhelimella kuvaamista. Keskeisen reaktion pitää näkyä
  samassa ruudussa kuin lause, joka sen laukaisee.
- Oma alkuperäinen sivuhahmo (poliisi, opettaja, kassanhoitaja,
  lapsi) saattaa lopussa kumota koko vastapuolen logiikan.

## Kuva vaihtuu puheen kanssa, ja esine todistaa asian

Pystyruudun kuva näyttää sen, kenestä/ mistä juuri puhutaan:
minä/naisen kasvot/esineen tarkka kuva/poliisin vastaus. Useat
kuvat vaihtuvat 1–2 sekunnissa, mutta pidempi jatkuva liike on
hyvä, **jos toiminta pysyy selvästi luettavana**. Pelkkä
automaattinen leikkausmäärä ei todista suosiota.

| Tilanne | Kuvavalinta | Visuaalinen vaatimus |
|---|---|---|
| Ensimmäinen ongelma | laaja/puoli Kettu + vastapuoli | ensimmäisessä ruudussa näkyy ristiriita, ei tyhjä taivas |
| Nainen väittää vastaan | lahi kasvoihin | ilme, vaatimuksen esine mahdollisuuksien mukaan takana |
| Kettu vastaa itsevarmasti | laaja lähikuva `kulma="laaja"` | FOV 95° ei rajaa päätä pois |
| Todiste: lommo, lippu, maksu, puhelin | `rajaus="insertti"` | esine vie noin 60 % 9:16-kuvan leveydestä ja tarkentuu |
| Nauru / henkäys | kuvassa yksi tai useampi sivullinen | reaktio näkyy fyysisenä eleenä, ajoissa |
| Poliisi tai lapsi sanoo viimeisen sanan | erottuva lähikuva, tarvittaessa hidas pushIn | ratkaiseva ele/ilme ja loppupunchline näkyvät, ei ylimääräistä loppuruutua |

Kameralle voi antaa noin rinnan korkeudelta kuvatun 95°-lähikuvan,
kun naaman perspektiivin halutaan olevan humoristinen.
`insertti` kuuluu fyysiselle BasePart-/Model-esineelle,
ei keksitylle tyhjälle nimelle. Hahmon oikea suu liikkukoon
vain puhuessaan; vakionarratoria ei synkronoida huulilla
ellei nimenomaan pyydetä.

## Lavasteen, tekstien ja efektien tehtävät

Lavasteen tulee kertoa **missä asia tapahtuu** yhdellä silmäyksellä:
kaupan hylly ja kassakone, koulun pulpetti ja ikkuna, kadun
suojatie ja liikennevalo, kodin keittiötaso. Jokainen lavaste
tarvitsee toiminnan kannalta oikean tuen/esteen, mutta
ylimääräiset pienet kalusteet eivät korvaa luettavaa tarinaa.

Yksi hyvin näkyvä taustan pieni palkinto (paitateksti, kyltti,
huijarin puhelimen näyttö) voi palkita tarkkaan katsoneen
katsojan. Älä sijoita keskeistä tekstiä YouTuben Shorts-
käyttöliittymän peittämälle alareunalle. Vegasissa näkyy
yleensä 2–3 sanaa kerrallaan, selkeä fontti ja voimakas reuna;
aktiivisen sanan korostus on viimeistelyä, jonka tehdään
editorissa. SRT:n energiaan perustuva sanakohtainen jako on
vain alustava ajoitus.

SFX valitaan **toiminnan mukaan**: auton jarrut, mobiilin
kameran suljin, kohahdus, nopea kameran siirtymä, viimeinen
äänellinen isku. SFX ei saa peittää puhujan viimeistä sanaa.
Äänilistan hakuvihje ei ole valmiiksi lisätty tai lisensoitu
äänitiedosto. Tarkista jokaiselle MP3/SFX-lähteelle käyttöoikeus.

## Havaintojen rajat

Käyttäjän PurpleHat-dokumentin mukaan minä-tarinat
alkoivat 15.8.2026, ja jakson 36 Shortsin katselulukujen
mediaani oli noin 8 miljoonaa. Tämä tukee vahvaa ideaa
selkeän tarinarungon hyödyllisyydestä **kanavan sisällä**,
mutta julkiset katseluluvut eivät osoita, että juuri jokin
tietty puhenopeus, kuvakohde tai ääniefekti aiheuttaisi
suosion. Dokumentti ei mitannut äänen yksittäisiä efektejä
kuuntelemalla. Älä siksi kopioi väitettyjä varmoja TTS-
asetuksia tai käsittele estimaatteja teknisinä faktoina.

## Lopullinen tuotantotehtävä tässä repossa

1. Pyydä vain tarvittava aihe/pituus, kirjoita omaperäinen
   käsikirjoitus ja kuvalista. Tallenna muuttumaton hyväksytty teksti.
2. Käyttäjä antaa omaäänisten puhujien lopullisen MP3:n.
3. `tools/aanen_sanat.py` tuottaa Audacity-labelit ja SRT:n.
4. `T.tuoMerkit` ja `T.runko` kohdistavat puhujat/aiheet/
   tunneilmeet, esineinsertit ja suu-rivit.
5. Lisää puuttuvat fyysiset toiminnot ja esiintyjät.
6. `T.tarkistaTeksti` ja oikean Roblox Studion kuvakatselmus;
   tarkista etenkin otteen, jalan ja tukipinnan uskottavuus.
7. OBS/Vegas-viimeistely, oikean MP4:n koko katselu sekä
   käsikirjoituksen ja äänen yhtenäisyys ennen julkaisua.

Lue ensin `CLAUDE.md` ja `docs/KAYTTO.md`, tämä täydentää
`docs/TARINAKERRONTA_TYONKULKU.md`-työjärjestystä.
