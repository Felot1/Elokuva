# FoxBlox – pysyvä lähdekartta ja videotuotannon työjärjestys

Päivitetty 2026-10-13. Tämä on **tekijän/assistentin oma työohje** seuraaville
Roblox Shorts -videoille. Käytä sitä aina, kun käyttäjä pyytää tarinaa tai antaa
MP3:n. Tarkista ensin koodin ja tiedostojen nykytila; tämä dokumentti on kartta,
ei väite siitä, että kaikkia ominaisuuksia olisi testattu Studiossa.

## Mistä luen mitä – aina samassa järjestyksessä

| Tarve | Luettava lähde | Mitä siitä käytän |
|---|---|---|
| Sitovat kehityssäännöt | `CLAUDE.md` | Suomalaiset tunnisteet ilman ääkkösiä; vanhat kohtaukset eivät muutu; Roblox API, muutosten rajaus, syntaksitesti, Studio-testi ennen mergeä |
| Olemassa olevat ja uusimmat kohtausavaimet | `docs/KAYTTO.md` ja `src/ReplicatedStorage/Elokuva/*.luau` | Todellinen kenttien semantiikka, poosit, ilmeet, kamerat, äänet ja jokaisen uuden avaimen opt-in-oletukset |
| Korjaustarpeet ja aiempien ongelmien näyttö | `docs/PARANNUSLISTA.md`, etenkin Avoimet #113–119, sekä `tests/` | Tiedossa olevat riskit, yhteensopivuus, valvonnan puutteet |
| Style-reference ja kerrottu tarina | Käyttäjän toimittama **PurpleHat Roblox kanavatutkimus ja käsikirjoitusopas.docx**, 12.10.2026, 14 sivua | Sivut 3–4: kahden suositun tarinan aikarakenne; sivut 6–7: koukku, 2–4 vastaiskua ja lopetus; sivu 8: 9:16-kuvakieli/insertti/laaja kamera; sivut 10–12: 30/55 s käsikirjoituspohjat; sivu 13: julkaisun tarkistuslista. Dokumentti on tämän keskustelun liite, **ei repoon kopioitu tekijänoikeussisältö**. |
| Ilman liitettä käytettävä oma tyyliohje | `docs/TARINAKERRONTA_TYYLIOPAS_20261013.md` | Alkuperäisistä referensseistä koottu itsenäinen 30/55 s rytmikaava, kuvalista, äänellinen ohjaus ja näyteltävien esineiden käyttö seuraaviin keskusteluihin |
| Laajempi 167 Shorts -vertailu | Blender-tuotannon rinnakkaisprojekti `/elokuva_blender-kopio/docs/TUTKIMUS_TOP167_SYVAVERTAILU_20261012.md` ja kolme `TUTKIMUS_*_TOP60_20261012.md` -raporttia, jos samassa koneessa olemassa | MrOnion/PurpleHat/VoidCast, koukut, teknisen editointirytmin mittarit, materiaalit ja todelliset kamerariskit. Jos tiedostot eivät ole saatavissa toisella koneella, älä keksi havaintoja. |
| Äänestä aikaleimat ja tekstitykset | `tools/aanen_sanat.py`, `src/ReplicatedStorage/Elokuva/Ajoitus.luau` | Käyttäjän MP3 → puhujamerkityt Audacity-labelit, JSON-aikaleimat ja SRT 2–3 sanan paloina → `T.tuoMerkit` / `T.runko` |
| Kohtausrunko | `src/ReplicatedStorage/Elokuva/Ajoitus.luau`, `Tyokalut.luau`, `Demo_Elokuva4.luau` | Kamera vaihtuu **siihen puhujaan tai esineeseen, josta puhutaan**, ilman arvattuja hahmon nimiä |
| Kameran ja esineen visuaalinen toteutus | `src/ReplicatedStorage/Elokuva/Kamera.luau` ja `Ohjaustarkistus.luau` | Laaja 95° hahmokuva, 9:16 insertit, seuranta, oikean osan/mallin kehys, näkyvyystarkistukset |
| Kasvot, puhe ja näyttely | `Kirjasto.luau`, `Ilmaisu.luau`, `Keho.luau` | Oma rooli ja tunne kullekin henkilölle, repliikin tahdistettu suu, klassisen pään nimetty kasvo-asset, punastuminen, satunnaiset sivullisten reaktiot |
| Äänisuunnittelu ja editointi | `Aanilista.luau`, `T.aanilista`, `tools/aanen_sanat.py` | Tekijälle CSV-äänitehostevihjeet, Vegasin SRT, samaan osumaan ajoitetut lyhyet SFX:t. **Työkalu ei itse synnytä oikeaa ElevenLabs-ääntä** |
| Testaus ja julkaisu | `tools/tarkista_syntaksi.sh`, `tools/testaa_ajoitus.luau`, `tests/`, `T.tarkistaTeksti`, Studio Play ja OBS/Vegas | Syntaksi ja regressiot ensin, sitten **oikea Roblox Studio** (omistaja testaa). MP4:n visuaalinen läpikäynti, mykistymät, ruututekstit ja kontaktit ennen julkaisua |

**Jos tiedoissa on ristiriita:** käyttäjän kyseisen videon ohje > `CLAUDE.md` >
todellinen toimiva repo/API ja `docs/KAYTTO.md` > yleinen referenssi. Viimeksi
vahvistettu Studio-renderi voittaa automaattisen heuristiikan. Erityisesti
viitekanavien **katselumäärä ei todista vaikutusta katselupitoon**;
pidä esimerkit havaintoina, älä algoritmin salaisena reseptinä.

## Mitä tehdään, kun käyttäjä pyytää käsikirjoitusta

1. Päätä aiheen perusteella paikka, minä-kertoja (vakiona Kettu),
   repliikkien muut hahmot ja **juoneen todella kuuluva esine/todiste**.
2. Kirjoita viimeinen 2–4 sekunnin punchline **ensin**, sitten selkeä
   0–3 s aloitus, 3–12 s väärä vaatimus, 2–4 lisääntyvää vastaiskua,
   sivullisten **vaihtelevat** reaktiot, tarvittaessa poliisin/opettajan
   ratkaisu. Mukauta 30 s- ja 55 s-versio eri pituuksiin.
3. Jokainen lyhyt repliikki kertoo yhden teon. Selosta minämuodossa
   aktiivisesti, mutta kirjoita toisten hahmojen puheet tarvittaessa
   erillisiksi `PUHUJA:`-riveiksi heidän omille äänilleen.
   Erilaiset reaktiot: yksi tukahduttaa naurun, toinen henkäisee,
   kolmas näyttää puhelinta. Älä toista aina samaa väkijoukkolausetta.
4. Tee heti **kuvalista sekunteina**: kuka näkyy, mikä esine todistaa
   lauseen, mihin kamera leikkaa, mikä ilme/ele, missä kohtaa insertin
   näkökohde (BasePart/Model) näkyy. Tarinan 0 sekunnilla näkyy jo
   ristiriita; älä aloita tyhjällä logolla.
5. Tarjoa selostukseen sopiva hahmojen ääni- ja SFX-työlista. Kunkin
   hahmon ElevenLabs-ääni on käyttäjän päätettävä ja tuotettava.
   Väitä tiettyä mallia, voice ID:tä tai säätöarvoa vain, jos se on
   todellisuudessa tarkistettu; älä päättele kilpailijan ääni-ID:tä.
6. Anna käyttäjälle selkeät puhujat sisältävä **lopullinen teksti**
   MP3-tuotantoa varten. Älä rakenna MP3:een perustuvaa aikaa
   puuttuvan MP3:n oletetusta sananopeudesta.

## Mitä teen, kun käyttäjä antaa lopullisen MP3:n

1. Tarkista, että MP3 vastaa juuri hyväksyttyä käsikirjoitusta;
   huomioi puuttuvat sanat, tauot ja useat äänet. Jaa käsikirjoitus
   repliikeiksi, esim. `KETTU: I was driving|NAINEN: He hit me!`.
2. Aja `python3 tools/aanen_sanat.py testi.mp3 '...' --audacity m.txt
   --srt m.srt`. Tarkista tulostettu aikamerkkien alku ja loppu
   **kuuntelemalla**. Automaattinen äänen energiasegmentointi ei
   ole sanatasoinen forced aligner; erityisesti päällekkäinen puhe
   ja suuret taustatehosteet voivat siirtää ajoja.
3. Importoi puhujalliset merkit `T.tuoMerkit(...)`. Anna hahmot ja
   kohtauksen esineet eksplisiittisesti `opt.kohteet`-taulukossa
   (esim. `she="Nainen", cop="Poliisi", dent="Lommo"`).
   Runko valitsee puhujan tai aiheen perusteella kohteen; kertoja
   ei tee erillistä suu-riviä oletuksena.
4. Täydennä runkoon oikeat tapahtumat: `insertti` fyysiselle
   todisteelle, emotionaaliset ilmeet ja named KASVOT jos omistaja on
   täyttänyt ID:t, sivulliset, vaatetuksen tekstit, kamera FOV ja
   opt-in punastuminen. **Tarkista omistajan Studio-assetit ja nimikkeet**
   ennen kuin otat automaattisen riviin lisäyksen käyttöön.
5. Aja Luau-syntaksitesti, `T.tarkistaTeksti` sekä esikatselut Studio
   Playssa. Kiinnitä huomiota: insertin kohde 60 % ruudun leveydestä,
   puhujan suu oikean repliikin ajan, lavaste näkyy taustalla,
   hahmojen kasvot eivät leikkaudu 9:16-reunaan.
6. Omistaja vie äänen/kuvan editointiin OBS/Vegasissa.
   Vegasin SRT on 2–3 sanan **ajallinen arvio**, jonka
   aktiivisen sanan karaokeväritys viimeistellään editorissa.
   Tarkista lopullinen koko MP4 ennen julkaisua, mutta älä väitä
   Studio-testin tai renderin tapahtuneen, jos sitä ei tehty.

## Jokaisen uuden videon tarkistuslista

- [ ] Koukun ensimmäisessä ruudussa näkyy *ongelma* ja hahmo/toiminta.
- [ ] Repliikkien puhuja ja kameran kohde vastaavat aina oikeaa henkilöä.
- [ ] Jos kuvassa puhutaan esineestä, sille on oma näkyvä insertti.
- [ ] Ääni on selkeä ja eri hahmojen äänet erotettavat; SRT-tekstit luettavia.
- [ ] Naama (ilme/mahdollinen KASVOT-ID), suu, ele ja sivullisen reaktio
      tapahtuvat oikeaan aikaan, myös usean hahmon kuvassa.
- [ ] Insertit ja laajakuvaiset lähikuvat näyttävät oikeasti hyvältä
      Studio 9:16-esikatselussa, eivät vain koodin tai tarkistimen mukaan.
- [ ] Viimeinen punchline kuuluu ja näkyy; sen perässä ei ole tarpeetonta
      tyhjää loppua. Oikean MP4:n ensimmäinen ja viimeinen ruutu tarkistettu.
- [ ] Vanhan kohtauksen vertailu säilyttää aikaisemman oletustoiminnan.

## Mitä tällä PR:llä toteutetaan ja mitä se ei automaattisesti tee

`parannus/tarinakerronta` lisää käyttäjän pyytämät 7 valinnaista
ominaisuusryhmää. Tarkat toteumat ja Studio-hyväksyntä kirjataan
PR-kuvaukseen. Kun testit ovat vihreitä, tämä antaa **mahdollisuuden**
tuottaa aiempaa nopeammin käsikirjoituksen mukaista kuvaa; se ei
automatisoi ElevenLabs-palveluun kirjautumista, eri äänten luontia,
Roblox-hahmopohjien lisenssointia, käytettävien asset-ID:iden hankintaa
eikä videon julkaisua.
