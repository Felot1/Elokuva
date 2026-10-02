# Erä 1: pinnat ja törmäykset — Studio-hyväksyntä

Tila: **Toteutettu haarassa, odottaa Studio-testiä**. Kohdat #15, #20, #21, #22, #26, #28, #29, #36, #37.
Paikallinen Luau-käännös ja testituplat eivät todista Robloxin geometriaa, navigointia tai rigien ulkonäköä.

## Valmistelu

1. Käytä erillistä testiplacea tai tallennettua kopiota videosta. Asenna haaran muuttuneet Elokuva-moduulit
   ja **uudet Tormaykset sekä Tarkistustila** sisarmoduuleiksi Elokuvan alle.
2. Edit-testit ajetaan kokonaisina Command Barissa. Ensimmäiset kaksi rakentavat testilavasteet y=1000:een.
   Uusintaa varten poista vain niiden nimetyt testimallit. Ne eivät siirrä valmiin videon lavasteita.
3. Pooseihin tarvitaan oikeat Workspace.Hahmot.Isa (klassinen pää) ja Kettu (dynaaminen pää).
   Jos nimet poikkeavat, muuta vain testiskriptin nimilistaa.
4. Play-kokeeseen tarvitaan Kettu ja Ohjaaja pois käytöstä. Kopioi
   `tools/testaa_tormaysvahti_studiossa.client.luau` StarterPlayerScriptsiin LocalScriptiksi.
   Poista testiscripti kokeen jälkeen ennen tavallista videon ajoa.

## Automaattiset Studio-kokeet

| Kohtaus / skripti | Aika | Odotettu mittaus |
|---|---|---|
| `tools/testaa_pinnat_studiossa.luau`, Lavaste_Pintakoe | Edit / 0 s | Iso/Pieni: 2 havaintoa, molemmat Z-min/max. Raportointi ei muuta CFrameja. Korjaus siirtää vain Pieni-osaa 0.02; uusinta 0 havaintoa. |
| Sama | Edit / 0 s | Vastakkaiset lattia/laatikko-pinnat ja reunakosketus: 0. Ero 0.004: 2; 0.006: 0. Vino laatikko ohitetaan, 90° identtinen pari: 6. Piilossa ja LTM=1: 0. |
| Sama / Automaatti | Edit / 0 s | `erotaPinnat=true`: 0 päällekkäistä pintaa, samojen osien uudelleenrakennus säilyttää sijainnin. Tulostuu PINTAKOE OK. Iso/Pieni-parin lopullinen automaattivaroitus on tarkoituksellinen. |
| `tools/testaa_ovet_reitit_studiossa.luau`, Lavaste_Ovikoe | Edit / 0 s | Vanha oviaukko 4.0; uusi 5.2, 8 karmiosaa. Pivot on levyn vasemmassa huoneenpuoleisessa alakulmassa. Uuden huoneen pintavaroituksia 0. |
| Sama / KoeOvi | Edit / 0 s | Pyyhkäisy −110°: 0 osumaa; +110°: vähintään 1 seinä/karmiosuma. Alkuperäiset CFramet/pivot säilyvät eikä ElokuvaOvikysely jää Workspaceen. Uudelleenrakennus säilyttää oven paikan. |
| Sama / suljettu–avattu–piilotettu ovi | Tapahtuma 0 s, reitti 1 s | Suljettu ovi varoittaa. Avaus −110° kesto 0.3 ennen reittiä: ei reittivaroitusta. Piilotettu ovi: ei reittivaroitusta; näyttäminen 0.5 s palauttaa varoituksen. |
| Sama / hyppy | Hyppy 0–0.6 s, kävely 1 s | Kävelyreitti alkaa oven sisäpuolen hyppykohteesta; ei virheellistä KoeOvi-reittivaroitusta. |
| Sama / tarkoituksellinen virhe | 1 s | Virhe välittyy, mutta CFrame, CanCollide, CanQuery, LTM ja pivot palautuvat. Apukansiota ei jää. |
| Sama / PFS_Este | Edit / reitti 1 s | Oikea PathfindingService löytää kierron. Palautetun polun leveydelle ei osu PFS_Este. Tulostuu OVI/REITTIKOE OK. |
| `tools/testaa_poosit_studiossa.luau` | Edit / 0 s | Neljä poosia × kaksi päätyyppiä. Raportti sisältää nimen, tyypin ja osat. Keinotekoinen testi löytää tasan Hand/Head ja LowerArm/Head; nivelnaapureita ei raportoida. Alkuperäinen rigi ei siirry. |
| `tools/testaa_tormaysvahti_studiossa.client.luau`, Vahtikoe | Noin 0.5–0.8 s | Levy siirtyy päähän: tasan yksi `Kettu.Head ↔ Lavaste_Vahtikoe.Levy` -kontakti. Aikaleima 0–0.2 s osuman alusta; jatkuva kontakti ei monista riviä. |
| Sama | Noin 1.1–1.7 s | LTM=1: ei uusia osumia, vaikka levy siirretään uudelleen pään kohdalle. |
| Sama | Noin 1.7–2.0 s | Näyttämisen jälkeen kontaktimäärä 2. Kohtauskellon jäädytys säilyttää ajan ja raportin. |
| Sama | Noin 2.3–2.9 s | Molemmat valinnat pois: kontaktimäärä pysyy 2. Attribuutti päälle: määrä 3. |
| Sama / uusi E.aja | Uusi 0 s | R:n käyttämä palauta-ketju tyhjentää raportin. Tulostuu TÖRMÄYSVAHTI OK. |
| Sama / ovikävely (Editin ovikoe tarvitaan ensin) | Uusi ajo, kävely 0.8–4.8 s, mittaus 5.2 s | Kettu päätyy z=−4 ±0.1. Ei KoeOvi- eikä KoeOvi_Karmit-osumaa. Tulostuu OVIKÄVELY OK. |

Play-kokeen odotukset seuraavat kohtauskelloa; ruudunpäivitys voi siirtää todellisia aikoja hieman.
R-keskeytys kesken automatisoidun testin keskeyttää sen, joten mittaa ensin koko testi ilman näppäinpainalluksia.

## Kuvallinen ja olemassa olevien videoiden hyväksyntä

- **Isa ja Kettu, poosiesikatselu, Edit / 0 s:** kuvaa kaikki neljä poosia. Uusien
  `antautuu_valja` / `kadet_poskien_viereen` hyväksymisraja on 0 käsi–pää/vartalo/toinen käsi -osumaa
  kummallakin pohjalla sekä kuvassa ehjät hihat/korvat. Vanhat poosit saavat edelleen varoittaa:
  niiden data säilytettiin yhteensopivuuden vuoksi. Esikatselurivit ovat eri z-koordinaateissa.
  Accessory-geometria ei sisälly automaattiseen poosimittaukseen.
- **Kotiintulo, T.tarkistaTeksti Editissä:** t=6.55 ja 7.60 ei vanhasta hyppyä edeltävästä
  lähtöpisteestä johtuvaa aitavaroitusta; t=8.32 ja 16.35 ei jo avatusta ovesta johtuvaa varoitusta.
  Aidosti kapean polun varoitusta ei pidä vaientaa.
- **Kotiintulo, Edit / t=11.4 kuvan lavaste:** T.tarkistaPinnat nimeää mahdolliset suorakulmaiset
  päällekkäiset samanpuoleiset pinnat. Kiilakaton pintaa ei tämän erän akselitarkistuksella mitata.
  T.tarkistaTeksti sisältää samat pintavaroitukset VAROITUS-lukumäärässä, ei VIRHE-lukumäärässä.
- **KymmenenSek, t=6.2–6.9:** ota testikopiossa käyttöön aiempi ongelmallinen nojaa_eteen-tilanne
  kaapin ovella ja tormaysvahti=true. Odota Head/Hand ↔ oven Levy -havaintoa ruudussa, jossa ne
  todella leikkaavat. Nykyinen korjattu zombi_kadet/piste/ovi-yhdistelmä ei saa tuottaa samaa
  läpimenohavaintoa. Lyhyet alle 0.1 s osumat arvioidaan myös kuvasta.
- **KymmenenSek, ovesta kävely t=8.3 / oman kohtauksen ovijakso:** mittaa oikealla Äiti-rigilläkin
  kädet vastaan karmit, jos pohja on Kettua leveämpi. 5.2 on lähtömitoitus, ei lupaus kaikille rigeille.
- **Mall kokonaan:** asetukset.tormaysvahti pois, vanha valvonta ennallaan. Vertaa aiemmin hyväksyttyyn
  ajoon. Ota vahti erikseen päälle ja vertaa aidot osumat vanhoihin mittauksiin:
  Vartija/Pylvas42 t=16.27 ja Johtaja/Kasvi1_Ruukku 48.48–48.58. Yhden ruudun osuma voi osua näytteiden väliin.
- **R ja peruutus:** käynnistä tavallinen kohtaus uudelleen kahdesti, ensin vahti päällä ja sitten
  pois. Raportti alkaa aina tyhjästä. Aja Edit-tarkistus kahdesti: lavasteiden CFramet, pivotit,
  näkyvyys ja törmäysliput ovat täsmälleen ennallaan.

Kirjaa tuloksiin haaran SHA, kohtaus, aika, rigien nimet, osumamäärä sekä kuva, jos havainto näyttää
väärältä. Kohdat pysyvät Avoimet-taulukossa siihen asti, että omistaja hyväksyy Studio-tulokset.
