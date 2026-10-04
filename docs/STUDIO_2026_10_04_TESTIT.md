# Studio-uusintatesti 2026-10-04

Pohja: `parannus/viimeistely-ja-raportit`, commit `9626989`.
Korjaushaara: `korjaus/studio-2026-10-04`. Havainnot: PR #19, kohdat 60–79.
Alla on tämän PR:n 12 korjauksen hyväksymisrajat. **Studio-tuloksia ei ole vielä vahvistettu.**
Valmiita kohtaustiedostoja ei muuteta; Lentokoneen kiertotiet poistetaan vain testin muistissa olevasta taulukkokopiosta.
Asenna muuttuneet Elokuva-moduulit ja Ohjaaja. Käytä testiplacea, aja kokeet peräkkäin.
Play-kokeissa Ohjaaja pois, paitsi viimeisessä käynnistyskokeessa. Stop jokaisen Play-kokeen jälkeen.

## A- ja B-prioriteetit

| Kohta | Ajo / kohtaus ja aika | Odotettu mittaus |
|---|---|---|
| 75: testiajon jumitus | `tools/testaa_testiajo_studiossa.client.luau` LocalScriptiksi. Ajat 0.3, 1.3, 3.3 s. | Kaikki raportit palaavat; viimeinen `C.aika()` 3.300 ± 0.01. Vahti valmistuu 3.5 s kohdalle. Ei script timeout / coroutine-virheitä. |
| 76: PFS | Edit-Command Bar: `tools/testaa_ovet_reitit_studiossa.luau`. Sisäinen PFS-reitti t=1. | Kaikki välit läpäisevät `C.Keho.este(ed,p,1000,params,1.8)==nil`. AgentRadius=3 tälle 1.8 puolileveyden hahmolle. Viimeinen kiertokulma säilyy; tavoite lisätään tarvittaessa sen jälkeen. Output: OVI/REITTIKOE OK. |
| 77: pinnat | Edit: `print(T.tarkistaPinnat())` ja `print(T.tarkistaTeksti("Lentokone"))`. | Kokonaan laatikon sisään peittyneitä pintalaikkuja ei raportoida. Pintaviestit enintään 10 malliryhmää + yhteenveto; avoimessa tilassa samantasoinen koriste/seinä raportoidaan yhä. Havainnot saa täydellisinä apurin toisesta paluuarvosta. |
| 78: poosi | Edit: `tools/testaa_poosit_studiossa.luau`, Kettu ja Isa. | `kadet_poskien_viereen`: kummallakin **0** GetPartsInPart-osumaa. Testi asserttoi rajan; virhe ei saa jäädä pelkäksi tulosteeksi. Klassisen pään puuttuessa OHITETTU, muut kokeet jatkuvat. Kuvasta kädet pään sivuilla/edessä. Vanha `kadet_poskille` säilyy. |
| 79: testijäänteet | Edit: ovikoe → kamerakehyskoe → poosikoe → ovikoe uudelleen. | Kukin siivoaa luomansa Workspace-oliot myös assert-virheessä. Ei Lavaste_Ovikoe/Lavaste_Kehyskoe/PoosiEsikatselu-jäänteitä, vanhat omat mallit säilyvät. Älä aja testejä samanaikaisesti tai rakenna niiden aikana. |
| 79: vahti | Play: istuva Lentokone, `T.tormaysvahti("Lentokone",0,16)`. Lisäksi uusi törmäävä osa myöhemmin testitaulukossa. | Ajon alussa jo leikkaavat osaparit ja CanCollide=false-lavasteosat ohitetaan. Uusi kontakti näkyy kerran/parina: alku, viimeinen havainto ja näytemäärä. Enintään 10 ensivaroitusta; koonti attribuutissa ElokuvaTormaysraportti, enintään 500 paria. |

## Videon teossa löytyneet

`tools/testaa_studiokorjaukset.client.luau` luo omat testihahmot ja osat kauas lavasteesta ja siivoaa ne myös virheessä.
Sillä mitataan kameraosan leikkaus 0.3 s, 12 kasvovalon summa 0.3 s, valojen sammutus 1.3 s ja hahmo-osumat välillä 0–0.6 s.
Outputin pitää päättyä `STUDIOKORJAUKSET PLAY OK`. Sisällä olevan kameran varoitus on tässä tarkoituksellinen.

| Kohta | Ajo / kohtaus ja aika | Odotettu mittaus |
|---|---|---|
| 70: hahmo-osumat | Yllä oleva Play-koe; lisäksi `T.tarkistaOsumat("Lentokone",{alku=4,loppu=6})`. | Päällekkäiset kädet raportoidaan kehonosapareina 0.1 s näytteistyksellä myös CanCollide=false-kehonosista. Pari ei tuplaannu A→B/B→A. Ensimmäinen/viimeinen osuma-aika ja näytemäärä näkyvät. Lähekkäisyys ilman geometriaosumaa ei riitä. |
| 62: kameraosa | Play-koe 0.3 s; Lentokoneen K_Nappi 18.25–18.55 s alkuperäisessä ongelmapaikassa. | Kameran paikka enintään 0.02 nastaa kameraosasta, jos lattiaraja ei vaadi nostoa; kuva vaihtuu ja sisälläolosta tulee nimetty varoitus. Kameraosan oma koko ei vaikuta. 0.15 nastan päässä oleva lippa ei yksin aiheuta sisälläoloa. |
| 61/12: istuva lähikuva | Edit: `testaa_kamerakehys_studiossa.luau` (nyt ilman käsin annettua kehys=true). Play-taulukkokopio: Noah 6.9 s, Kettu 9.2 s, Mia 12.8 s suhteutetuilla lähikuvilla. | Istuvan Head-osan kaikki kulmat 9:16-kuvassa. Väistö ei lyhennä etäisyyttä kehysminimin alle. Jos sopivaa paikkaa ei ole, selvä varoitus suosittelee kameraosaa ja edellinen toimiva kuva säilyy. Kameraosa ei tarvitse kehystä. |
| 60: kasvovalot | Play-koe 0.3 s; Lentokoneen taulukkokopioon kasvovalot=true, t=4.8 s. | 12 lähekkäisen oletustäytevalon Brightness-summa ≤0.81 (aiemmin 9.6); reunavalojen summa vastaavasti ≤1.21. Tiheydestä yksi huomio. Tarkista lisäksi kasvot ja seinät kuvasta: lavasteen oma valaistus vaikuttaa edelleen. |
| 63: välkyntä | Play-koe: välkyntä alkaa 0, sammuta 0.2, tarkista 1.3 s. | Light.Enabled=false ja Neon→SmoothPlastic myös välkynnän päätyttyä. Erillinen testi: alun perin sammutettu valo palaa välkynnän jälkeen sammutetuksi. Pysäytys/hidastus noudattaa kohtauskelloa, R ei anna vanhan välkynnän muuttaa uuden ajon valoja. |
| 72: suu | Mia, Lentokoneen taulukkokopio 12.3–14.8 s: poista toistuvat ilmekiertotiet; yksi huuto-ilme ja suu=2.5. Vertaa laatu=1 ja 2. | JawDrop vaihtelee, silmät eivät jää koko puheen ajaksi kiinni. Mittaa FaceControls.LeftEyeClosed/RightEyeClosed 0.05 s välein. Tarkkaa eristyskoetta varten ilme=neutraali, rapytys=false ja elavoitys=false: molemmat silmäkanavat 0 koko suu-jakson ajan. Ilme silmat_kiinni saa yhä sulkea silmät tarkoituksellisesti. Tarkista myös Mian renderöity pää: paikallinen testi ei todista yksittäisen mesh-rigin muodonmuutoksia. |
| 74: Ohjaaja | Play, Ohjaaja käytössä ja testikohtauksen asetuksista automaattinen pois (nil). | Kohtaus käynnistyy 2 s valmistelun jälkeen ilman R:ää. automaattinen=false odottaa R:ää. automaattinen=0 käynnistää seuraavassa päivityksessä. Paina R odotusaikana: automaattinen ajastin ei käynnistä kohtausta toista kertaa. |

## Paikallinen tarkistus

`bash tools/tarkista_syntaksi.sh` ennen committia.
Seitsemän testiä: `node tools/testaa_ajoitus.mjs <luau> <ajoitus|turvarajat|reitinhaku|pinnat|kehys|muokkaus|studiokorjaukset>`.
Ne käyttävät oikeaa moduulikoodia ja palvelutuplia: viivejonon uudelleenlisäys, pysähdy=alku, esikelauksen 3000 päivityksen raja,
leveyteen perustuva PFS-agentti ja viimeinen välipiste, peittyvät pinnat, silmäkanavan ylikirjoitus, valojen kilpailevat komennot,
alkukontaktien ohitus ja osaparien yhdistäminen. Robloxin PFS/IK/GetPartsInPart ja renderöidyt kasvot vahvistetaan yllä Studiossa.
Älä siirrä havaintoja Korjatut-osioon ennen Studio-hyväksyntää.
