# Studio-testit 2026-10-05: kohdat 80–96 ja kameraliike

**Tila: käyttäjän Studio-koe PR #21 / 1c94c3e hylätty kohdassa 95 (2026-10-05).** Edit-tarkistus rikkoi hahmojen sijainnit. Kohta 96 toistui käyttäjän istunnossa neljä kertaa, myös aiemmalla versiolla. Kameraliikkeiden, käsien ja istumisen kokeet jäivät tämän vuoksi ajamatta. Tässä korjauskierroksessa Studioa ei ole ajettu; alla olevat uudet kokeet odottavat uusinta-ajoa.
Pohja on PR #20:n haara korjaus/studio-2026-10-04, commit 2d9192fe3e57b90c86e11f4a35d38a7531c5e4d7.
Havainnot 80–96 on luettu haarasta docs/parannuslista-lentokone (95–96: 3442ca2) ja säilytetty avoimina.
Testaa kopiossa placesta. Synkronoi koko Elokuva-moduulikansio sekä Demo; älä sekoita eri versioiden moduuleja.
Poista automaattinen Ohjaaja käytöstä yksittäisten kokeiden ajaksi, paitsi #96-kokeessa, joka tarvitsee sen. Käytä Playn **client**-kontekstia, kun niin lukee.

Paikallisesti on ajettu seitsemän Luau-testisarjaa, yhteensä 676 tarkistusta. Ennen committia ajettu bash tools/tarkista_syntaksi.sh läpäisi kaikki 39 lähdetiedostoa. Myös git diff --check läpäisi.
Testituplat eivät toteuta Robloxin fysiikkaa, Motor6D:n simulointijärjestystä tai oikeita renderöintipalveluita.

## Aja nämä ensin: #95 ja #96

| Testi | Ajo | Hyväksymisraja | Tila |
|---|---|---|---|
| A95.1: tarkka muuttumattomuus | Aja koko [testaa_edit_muuttumattomuus_studiossa.luau](../tools/testaa_edit_muuttumattomuus_studiossa.luau) Edit-Command Barissa testiplacessa. Se luo 5 Motor6D-kytkettyä 16-osaista hahmoa, joiden juuri on 120 nastaa lattian yllä, siirra + leikkauksessa, 10 kamerariviä ennen hyppyä, hyppaa + kohde ja hitsatun liikkuvan lavasteen. | Jokaisen workspace.Hahmot-osan ja Lavaste-alkuisten mallien kaikkien osien CFrame sekä 12 komponenttia täsmälleen samat ennen/jälkeen; 0 CFrame-muutossignaalia myös tarkistuksen aikana. E.tarkista, T.tarkista ja T.tarkistaTeksti × 3 + tarkoituksellinen kamerakyselyvirhe läpi. Vain testin omat oliot poistuvat. | AJAMATTA |
| A95.2: oma Vuoristorata | Käytä ehjistä pohjista luotuja hahmoja. Ota sama CFrame-/signaalitilannekuva kuin A95.1:ssä ja aja T.tarkistaTeksti("Vuoristorata") kolme kertaa. Tarkista jokainen osa, ei vain juuria. | 0 muutosta, toleranssi 0. Playn ensimmäisessä kuvassa kaikki 5 hahmoa näkyvät, juuret alle 1e5 nastan päässä. Kirjaa puuttuva kohtaus AJAMATTA. | AJAMATTA |
| A95.3: aloitussuoja | Play-clientissä testiplacessa, automaattinen Ohjaaja pois. Lisää Hahmot-kansioon kertakäyttömalli ja ankkuroitu HumanoidRootPart. Aseta juuri arvoihin (100000,0,0), (100001,0,0), (−1e12,0,0), (80000,80000,0); kutsu E.aja tyhjällä kohtauksella erikseen. Tuhoa testimalli lopuksi. | 100000 hyväksytään. Muut kolme estävät ajon ennen t=0-rivejä: E.aja=false, C.kaynnissa=false, C.ajovirhe sisältää VIRHE ja hahmon nimen, skaala=0. 0 kameran/kohtausajan muutosta seuraavan 0,3 s aikana. | AJAMATTA |
| A95.4: ajonaikainen suoja | Sama kertakäyttömalli ensin (0,120,0). Käynnistä, muuta sen juuri 100001 nastan päähän Playssa, tarkista seuraava render-/simulaatiokierros. Testaa erikseen NaN ja Inf CFrame.new-arvoilla; jos Studio estää arvon asettamisen, merkitse tämä API-rajoitus eikä läpäisyä. | Viimeistään seuraavassa päivityksessä VIRHE ja ajo pois; kellon muutos seuraavan 0,3 s aikana 0. Jonossa oleva tapahtuma ja reaaliaikainen tween eivät jatka. ElokuvaJatka ei vapauta. Testimallin poiston jälkeen uusi E.aja onnistuu. | AJAMATTA |
| C96.1: saman ruudun attribuutit | Ohjaaja päällä, kohtauksesta muut pysäytykset/alkukelaukset pois. Aja koko [testaa_pysaytys_uudelleen.client.luau](../tools/testaa_pysaytys_uudelleen.client.luau) Play-clientissä. Vanha aika vähintään 1,6 s, uusi pysäytys 0,7 s; molemmat attribuuttijärjestykset 20 kertaa. Testi jättää viimeisen kuvan pysäytetyksi. | 40/40 pysähtyy: aika 0,7 ±0,001 s, skaala=0; 0,3 s reaaliajan jälkeen sama aika. Ei vaadittua viivettä attribuuttikutsujen väliin. | AJAMATTA |
| C96.2: esilataus ja R | Toista C96.1 kohtauksella, jonka TTS-esilataus kestää yli 0,7 s. Toista tämän jälkeen R:llä, aseta pysäytys 0,7 ja jatka ElokuvaJatka=true. | 2/2 järjestystä pysähtyy 0,7 ±0,001 s; 0 ennen käynnistystä kulutettua pysäytyspyyntöä. Jatko etenee 0,1 s reaaliajassa 0,10 ±0,03 s normaalinopeudella. Jos latausviivettä ei synny, merkitse viivekoe AJAMATTA. | AJAMATTA |

### Vian 95 syy ja tarkistuspolun auditointi

Kamera.tarkistaKamerat laski delta-siirron kerran mutta kirjoitti sen sitten jokaiseen alkuperäiseen BasePartiin. Se tallensi osan lähtöarvon vasta kyseisen osan vuorolla. Robloxin CFrame-kirjoitus siirtää myös osaan kytkettyjä osia ([BasePart.CFrame, virallinen dokumentaatio](https://create.roblox.com/docs/reference/engine/classes/BasePart#CFrame)). Näin myöhempien osien tallennetut arvot olivat jo muuttuneita. Lopun osakohtainen palautus siirsi samaa kokoonpanoa uudelleen; pairs-järjestys vaikutti lopputulokseen. Seuraava kamerarivi laski uuden deltan tästä väärästä juuresta.

Paikallinen vastatesti mallintaa 16 kytkettyä osaa ja yhden mahdollisen palautusjärjestyksen. Alku-Y=120, tavoite-Y=3, yhdeksän kamera-arviota: Y=−2417342473725. Tavoitevirhe kertautuu tässä järjestyksessä kertoimella −14. Tämä osoittaa biljoonakasvun ilman nollalla jakoa. Se ei toista käyttäjän tarkkaa −4,8e12-lukua tai Robloxin fysiikkaa. Tarkistuspolusta ei löytynyt tässä kasvussa tarvittavaa nollalla jakoa: lavasteinterpoloinnin nimittäjä on suojattu ja kameran siirtolaskenta ei jaa lattiakorkeudella. Ilmassa oleva alku kasvattaa ensimmäisen deltan suuruutta; puuttuva lattia ei ole tarpeellinen kasvumekanismille.

| Polku T.tarkistaTeksti → T.tarkista → E.tarkista | Auditoinnin tulos |
|---|---|
| Kamera.tarkistaKamerat → aikajananPaikat / laske → Kehys | Alkuperäisiin osiin kohdistuneet molemmat CFrame-silmukat poistettu. Virtuaalinen juuri, pää, ankkuri ja kehys lasketaan arvoina. |
| Keho.tarkistaReitit → Tarkistustila.aja | Kaikki 3 PivotTo-kohtaa sekä CFrame-/WorldPivot-palautus poistettu. Myös alkuperäisten näkyvyys-/törmäyslippujen tilapäinen muutos poistettu. |
| Kamera.sisalla | Ainoa kysely-CFrame kirjoitetaan itse luotuun Partiin; ei nimetyn vanhan osan uudelleenkäyttöä. Editissä osa tuhotaan myös GetPartsInPart-virheessä. |
| Tormaykset.ovenKaanto | CFrame-kirjoitukset vain ClearAllChildren-käsiteltyihin osakopioihin; kyselykansio tuhotaan xpcallin jälkeen myös virheessä. Alkuperäisen Archivable-lippu palautetaan kloonauksen jälkeen; alkuperäistä CFramea ei kirjoiteta. |
| Rekisteröidyt tarkistajat, Ohjaustarkistus, T.pisteet, T.asettelu | Lukukyselyt/numeeriset arviot. Ei alkuperäisten CFrame/PivotTo-kirjoituksia. |
| T.tarkistaPinnat | Automaattinen kutsu käyttää vain hiljaa=true. Kirjoittava erotaPinnat kuuluu vain erikseen pyydettyyn korjaa=true-apuriin. |
| E.valmistele / E.aja ja moduulien päivityskoukut | Ajon kirjoitukset säilyvät; T.tarkista ei kutsu niitä. Juuren turvaraja tarkistetaan ennen valmistelua ja ajon aikana. |

Muuttuneen lavasteen myöhempi PFS-reitti ja kaanna-pyyhkäisy jätetään tässä korjauksessa ilmoitetusti Play-testattaviksi: numeerisen tilan sovittaminen PFS:ään vaatisi erillisen kopioidun maailman ratkaisun. Alkuperäisiä osia ei siirretä tätä varten. Siirrettyjen hahmojen keskinäinen peitto ja täysi poosianimaatio vaativat myös Play-kuvan. Vanhojen kohtausten ajonaikaista reitinhakua ei muutettu.

## Kohtakohtainen toteutustila

“Korjattu koodissa” ei tarkoita hyväksyttyä Studio-tulosta. Kaikki rivit pysyvät parannuslistassa.

| Kohta | Tila | Mitä tehtiin / mitä puuttuu |
|---|---|---|
| 94 (A) | Korjattu koodissa, visuaalinen hyväksyntä avoin | Pään piste + siirto torson suunnassa, pään/torson läpäisyn kustannus IK:ssa, viiden nimetyn poosin väljennys. Pohjakoodissa oli jo osittain samaa torsoakseli-ajatusta; alkuperäistä virhettä ei toistettu Studiossa tässä työssä. Pehmeä IK-kustannus ei takaa kaikkien avatarien 0 osumaa. |
| 88 (A) | Korjattu koodissa | Istuu-pohja säilyy leikkaussiirrossa, jos uusi istuin löytyy; sovitus siirron jälkeen. Seisovan hahmon ja istuimen leikkauksesta ajonaikainen varoitus. |
| 80 (A) | Osittain | Normaalin kellon osumamittaus, todelliset osapolut, omat osat ja käsien lavasteosumat, kellon/attribuuttien palautus. Aiempaan kohtaukseen palataan uudelleenajolla: satunnainen fysiikka ja kaikki transientit eivät palaudu täsmälleen. |
| 92 (A) | Korjattu koodissa | t=0-siirrot ja poosit ennen kuvaa, FK-kirjoitus ensimmäiselle ruudulle; istuu/istuu_rento-kädet reisille. |
| 89 (B) | Korjattu rajatussa tapauksessa | Läpinäkyvä ElokuvaIstuin hyväksytään ja reisien alapinta sovitetaan. Tukiosan pitää olla CanQuery=true; kalteva/monimutkainen mesh tarvitsee visuaalisen tarkistuksen. |
| 91 (B) | Korjattu koodissa | Osittainen poosi säilyttää nimeämättömät nivelten tavoitteet; sailyta=false palauttaa vapauttavan käytöksen. |
| 83 (B) | Korjattu; Edit-varoitus osittainen | raja ja vartalo=false; pään lopullisen kulman rajoitus. Takana olevan kohteen Edit-varoitus ei simuloi koko kaanny-aikajanaa. |
| 95 (A) | Korjattu koodissa, Studio-uusinta AJAMATTA | Numeerinen kamera- ja lavastetila, 0 alkuperäisen CFrame-kirjoitusta. Tarkka muuttumattomuuskoe ja juuren turvaraja. |
| 96 (C) | Korjattu koodissa, Studio-uusinta AJAMATTA | Uudelleenajon tunniste estää vanhaa renderiä kuluttamasta pysäytystä; pysäytys rajaa kellon tavoiteaikaan. |
| 81 (B) | Korjattu rajatussa tapauksessa, #95-uusinta avoin | Tunnetut ajoitetut siirra-paikat kameratarkistukseen; tuntemattoman paikan peittovaroitus ohitetaan. Ei täyttä Play-simulaatiota. |
| 82 (B) | Osittain | Alkuperäisen tilan pyyhkäisyn lähtökontaktit pois, havainnot ryhmitelty ja pintaryhmät lopuksi. Aiemman lavastemuutoksen jälkeinen pyyhkäisy ilmoitetaan Play-testattavaksi (#95). |
| 85 (B) | Korjattu koodissa | kyydissa seuraa koko pivotia; irrotus false/siirra/R. osa-liiku tukee In/Out/InOut; vanha Out-oletus säilyy. |
| 84 (C) | Toteutettu ohjaus, geometria avoin | kyynarpaa alas/ulos vaikuttaa IK:n kustannukseen; ei jäykkä nivelsuunnan takuu. |
| 86 (C) | Korjattu koodissa | Play-clientin kameraKoe ja Editiin kopioitava T.kamera-rivi. |
| 87 (C) | Korjattu koodissa | T.pisteen ilmassa-valinta, Y:n säilytys ja korkeuserovaroituksen hiljennys. |
| 90 (C) | Ei tehty | T.vaki sekä lähdehahmojen valinta/staattisen rigauksen työnkulku eivät kuulu tähän toteutukseen; A/B ja kamera priorisoitiin. |
| 93 (C) | Osittain | Käsi–lavaste-osumat raportoidaan. Pintaan tukeutuvaa osa/ote-IK:ta ei toteutettu; se tarvitsee erillisen kontaktiratkaisijan. |

## Yhteinen valmistelu ja mittaus

Käytä puhdasta testipaikkaa tai videoplacen kopiota. Tarvitaan Hahmot-kansioon R15-hahmot Kettu, Mia ja Noah (tai vaihda nimet testidataan). Älä käytä oikean tuotantoplacen ainoaa kopiota. Aseta sivuhahmot aluksi vähintään 20 nastan päähän testattavasta. Luo tasainen lattia ja testattavalle hahmolle riittävä vapaa tila.

Editissä luo kaksi erillistä vaakasuoraa istuinta Lavaste/KoeIstuinA ja Lavaste/KoeIstuinB: koko (5,0.4,3), Anchored=true, CanQuery=true, ElokuvaIstuin=true, vähintään 10 nastan väli. KoeIstuinB:n Transparency=1. Luo niiden keskelle Pisteet/KoeA ja KoeB sopivalle lähtökorkeudelle. Läpinäkyvä tukiosa saa olla CanCollide=false. Lisää erillinen Lavaste/KoeKaide käsiosumatestiin. Luo Lavaste/KoeVaunu-malli, jossa on ankkuroitu osa ja tunnettu pivot.

Tallenna alla käytetyt rivit väliaikaiseen ReplicatedStorage.Kohtaukset.Studio_2026_10_05-moduuliin. Näin Editin T.tarkista("Studio_2026_10_05") voi lukea saman datan. Yksittäisiä datataulukoita voi ajaa clientissä:

```lua
local E = require(game.ReplicatedStorage.Elokuva)
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut)
local data = {
    asetukset = {aloitaMustasta=false, kameraElo=0, kasivara=0, laatu=0},
    tapahtumat = {
        {t=0, hahmo="Kettu", siirra="KoeA"},
        {t=0, hahmo="Kettu", poosi="istuu"},
        {t=0, kamera={kohde="Kettu",rajaus="koko"}, drift=false},
        {t=4, haivytys="mustaan",kesto=0.1},
    },
}
E.aja(data)
-- Pysäytetyt tarkastushetket:
T.testiajo(data, {0.01, 0.3, 1.5, 3.9})
```

Kytke automaattinen hengitys/puhe-eleet pois nivelvertailussa. Mittaa 60 fps -tallenteesta ruutuja 0–120 ensimmäisen kahden sekunnin kokeissa. Käytä vähintään yhtä klassista ja yhtä dynaamista R15-päätä; jos toista ei ole, merkitse testi puuttuvaksi.

Kiertovirheen mittari kahden CFramen välillä:

```lua
local function kulma(a,b)
    local _, r = a:ToObjectSpace(b):ToAxisAngle()
    return math.deg(math.abs(r))
end
local function alareuna(osa)
    local cf, s = osa.CFrame, osa.Size
    return cf.Position.Y - (math.abs(cf.RightVector.Y)*s.X
        + math.abs(cf.UpVector.Y)*s.Y + math.abs(cf.LookVector.Y)*s.Z)/2
end
```

Nastat tarkoittavat Robloxin stud-yksikköä. Osumamittauksessa kosketus ja mesh-bounding box voivat erota näkyvästä pinnasta; hyväksyntä tarvitsee sekä numeerisen tarkistuksen että lähikuvan.

## A-prioriteetin testit

| Testi | Mitä ajetaan | Mitä pitää näkyä / numeerinen hyväksymisraja |
|---|---|---|
| A94.1 – pään IK-akselit | Anna t=0 poosi, jossa paa={30,0,0} ja oKasi={kohde="paa",siirto=Vector3.new(1.4,-0.35,-0.8),kyynarpaa="alas"}. Vaihda katse eteen/oikealle/vasemmalle/kameraan 0,5 s välein. Toista raja=45,vartalo=false. | Käsi pysyy pään sivulla; siirtovektori torson suunnassa eroaa annetusta vektorista enintään 0,001 nastaa laskentatasolla. Pään pyöriminen ei kierrä vektoria rintaan. Käsi–torso/pää/oma olkavarsi: 0 näkyvää läpäisyä 120 ruudussa. |
| A94.2 – nimetyt poosit | T.esikatselePoosit("Kettu", {"ylpea","osoita_itseaan","kadet_poskille","nayttaa_lihaksia","kadet_lanteille"}). Aja samat Play-riveinä 2 s per poosi ja mittaa viimeinen 1 s; toista toisella R15-hahmolla. | 5 × 2 = 10 tapausta. OMA-ryhmän Hand↔UpperTorso/Head/oma UpperArm: 0 osumaa vakiintuneen sekunnin aikana. Hylkää poosi, jos näkyvä käsi katoaa edes yhdeksi ruuduksi. |
| A88.1 – istuminen leikkauksessa | t=0 KoeA + istuu; t=0.99 poosi=istuu; t=1 siirra=KoeB,leikkauksessa=true ja samanaikainen kameraosa-/suhteellinen leikkaus. | t=1,00–1,20: 0 seisovan oletusasennon ruutua; uusi istuin on B, ei A. Molempien reisien alareunan etäisyys tukipinnasta 0…0,08 nastaa vaakasuoralla tuolilla. |
| A88.2 – seisomisvaroitus | Aseta hahmo tarkoituksella seisomaan istuimen sisään, automaattiIstuin=false eikä istuu-poosia. Aja vähintään 2 s hahmovalvonnan ollessa päällä. | Vähintään 1 varoitus, jossa oikea hahmo ja istuinosa, enintään 1 sama ryhmitelty varoitus/pari. Kun hahmo siirretään vapaaksi, uusia saman parin varoituksia ei synny. |
| A80.1 – oikeat parit | Sijoita Kettu ja Mia tarkoituksella käsikosketukseen; Noah vähintään 20 nastan päähän. Aja T.tarkistaOsumat(data,{alku=0,loppu=2}) ja rinnalla oma GetPartsInPart-mittaus PostSimulationissa 0,1 s välein. | Jokainen apurin HAHMOT-pari kuuluu todelliseen osumapariin; 0 Noah-paria. Ensimmäisen ja viimeisen näytteen ero rinnakkaiseen mittaukseen enintään 0,12 s. Raportissa täydet oikeiden osien polut. |
| A80.2 – omat osat ja lavaste | Aseta erillisessä testissä käsi torson/pään/oman olkavarren sisään ja sitten KoeKaiteen sisään. Kaide CanCollide=false, CanQuery=true. | OMA-ryhmä tunnistaa jokaisen 3 tarkoituksellisesti toteutetun parin; LAVASTE tunnistaa käsi–kaide-parin. Yksi raporttirivi per pari, n vähintään 5 yhden sekunnin pysyvässä osumassa. |
| A80.3 – kellon/pysäytyksen palautus | Aja deterministinen kohtaus 3,0 s:iin, pysäytä, tallenna C.kelloTila ja pysäytys-/kuvasarja-attribuutit. Suorita osumatesti 0–2 s. Sen jälkeen odota 0,5 s reaaliaikaa, jatka, pysäytä uudestaan ja käytä R:ää. Toista ennen testiä nopeudella 0.5 ja ilman pysäytystä. | Palautuksen heti jälkeinen kohtausaika poikkeaa tallennetusta enintään 0,02 s; pysäytettynä 0,5 s reaaliaikaa aiheuttaa enintään 0,001 s muutoksen. Jatkuvana nopeudella 0.5 yhden reaaliaikasekunnin kasvu 0,45…0,55 s. Attribuutit samat; seuraava pysäytys toimii 1 ruudun sisällä tavoiteajasta. Satunnaisen fysiikan identtisyys ei ole toteutettu hyväksyntäkohde. |
| A80.4 – R kesken mittauksen | Käynnistä pitkä osumatesti ja R:llä uusi kohtaus kesken sen. | Vanha mittaus keskeytyy, 0 vanhan kohtauksen palautusta uuden päälle, 0 ylimääräistä pysäytystä. |
| A92 – ensimmäiset ruudut | Tallenna E.valmistele + E.aja ja R viisi kertaa kohtauksella, jonka t=0-poosi on listassa ennen siirra-riviä. KoeB-istuin; aloitaMustasta=false. | 5 × ensimmäiset 3 ruutua: 0 oletusasennon/seisomisen välähdystä, kädet näkyvät reisien päällä. Aloitusrootin ero tavoitteen sovitetusta sijainnista enintään 0,05 nastaa; t=0-käsiasento ei käynnisty uudelleen seuraavalla päivityksellä. |

## B- ja C-prioriteetin testit

| Kohta | Mitä ajetaan | Hyväksymisraja ja rajaus |
|---|---|---|
| 89 | Sama istuu-koe näkyvällä A:lla ja näkymättömällä B:llä, molemmilla ElokuvaIstuin=true/CanQuery=true. Mittaa alareuna kummastakin UpperLeg-osasta 0,5 s jälkeen. | Valituksi tulee oikea tukiosa 2/2 tapauksessa. Vaakatuolissa kummankin reiden alareuna 0…0,08 nastaa pinnan yläpuolella; 0 näkyvää uppoamista. CanQuery=false ei kuulu hyväksyttyyn tapaukseen. |
| 91 | t=0 käsipoosi kadet_lanteille; t=1 poosi={paa={15,0,0}}; t=2 sama pääpoosi sailyta=false. Poista hengitys/idle ja odota kunkin siirtymän asettuminen. | t=1,5: käsien olka/kyynär/rannenivelten tavoitemuutos enintään 0,1° ja 0,001 nastaa; pää muuttuu 15° ±1°. sailyta=false: aiempi käsitavoite vapautuu, muutos vähintään 1° jossakin käden nivelessä. |
| 83 | Kohde oikealla, vasemmalla ja 135° takana. katse-kokeet raja=45,vartalo=false, sitten vartalo=true. Poista muut vartaloliikkeet. Editissä lisää kuvakohteeksi sama hahmo. | Pään lopullinen kierto enintään 45,5°; vartalo=false: UpperTorso-muutos enintään 0,1°. Takakohteesta Edit-varoitus 1 tai useampi, etukohteesta 0. Aikajanan käännön jälkeistä Edit-suuntatarkkuutta ei hyväksytä tällä kokeella. |
| 81 | Editissä hahmo seinän takana. Aikajanalle t=1 siirra avoimeen KoeA-pisteeseen leikkauksessa=true ja kamera t=1. Toista kävelyllä, jonka paikka on tuntematon. Aja T.tarkista("Studio_2026_10_05"). | Avoimen siirtopaikan vuoksi 0 vanhan seinän peittovaroitusta. Tuntemattoman kävelypaikan vuoksi 0 varmaksi esitettyä hahmon peittovaroitusta. Tarkistuksen aikana 0 CFrame-muutossignaalia ja lopuksi kaikkien hahmo- ja lavasteosien CFrame sekä kaikki 12 komponenttia täsmälleen samat (toleranssi 0). Käytä lisäksi A95.1-koetta. |
| 82 | Saranoitu osa koskettaa jalustaa jo 0°:ssa; erillinen este osuu vasta 40°:ssa. Käännä 20 kertaa saman mallin osia, lisää 250 toistuvaa pintaparia, aja T.tarkista. | 0 lähtöjalustan kaanna-varoitusta; uusi este havaitaan. Enintään 1 kaanna-yhteenveto per malli, mukana määrä ja aikaväli; pintatuloste enintään 10 ryhmää + yhteenveto. Varsinaiset virheet näkyvät ennen pintaryhmiä. |
| 85.1 | kyydissa="Lavaste/KoeVaunu"; liikuta pivotia 20 nastaa, kierrä yaw 90°, kallista roll 25° ja pitch 15° esimerkiksi erillisellä Studio-testiskriptin PivotTo:lla. Tallenna alun vaunu:GetPivot():ToObjectSpace(root.CFrame). | Koko matkan suhteellinen CFrame pysyy 0,02 nastan/0,2° sisällä, myös kallistuksissa. kyydissa=false jälkeen seuraava 5 nastan vaunusiirto liikuttaa hahmoa enintään 0,02 nastaa. R poistaa kiinnityksen. |
| 85.2 | osa=KoeVaunu,liiku=(20,0,0),kesto=2,tyyli=Quad,suunta=In. Toista Out ja InOut. | Puoliajassa sijaintiosuus In=0,25 ±0,02, Out=0,75 ±0,02, InOut=0,50 ±0,02. Loppuvirhe enintään 0,02 nastaa. Ilman suuntaa sama kuin Out. |
| 84 | Sama eteen/rinnan lähelle suuntautuva IK, ensin alas sitten ulos, kaksi R15-mittaa. | Alas-ratkaisun kyynärpää ei ole kättä ylempänä yli 0,1 nastaa; ulos-asetuksella etäisyys torson keskilinjasta kasvaa vähintään 0,1 nastaa tässä testiasetelmassa. 0 uusia käsi–torso-osumia. Jos pehmeä kustannus ei täytä rajaa, merkitse osittaiseksi. |
| 86 | Play-clientissä T.kameraKoe("K_Koe",paikka,"Kettu"); kopioi tulostettu rivi, lopeta Play ja aja se Editissä. | Play-kello pysähtyy: muutos 0,5 s reaaliajassa enintään 0,001 s. Edit-kamera vastaa kokeiltua paikkaa/suuntaa 0,0001 nastan ja 0,001° sisällä. 1 kopioitava kutsu, ei väitettä automaattisesta tallennuksesta. |
| 87 | Editissä T.piste("KoeIlma",Vector3.new(0,8,0),nil,{ilmassa=true}); T.pisteet(). Toista ilmassa=false ja numeromuotoisella lattiaY:llä. | Ilmassa-asetuksen Y=8 ±0,0001, 0 korkeuserovaroitusta tälle pisteelle. false poistaa attribuutin vaikutuksen. Vanha numeromuoto: Y=lattiaY+0,1 ±0,0001. |
| 90 | Ei toteutusta ajettavaksi. Tulevan T.vaki-testin tavoite: 29 staattista hahmoa annetulle alueelle. | **Ei hyväksyttävissä tässä PR:ssä.** Tuleva raja: 29/29 paikassa, 0 Kettu-kopiota, 0 käynnissä olevaa humanoidiliikettä ja 0 nimiristiriitaa. |
| 93 | Aja A80.2 lavastekontaktin osuus. osa/ote-käsi-IK:ta ei voi vielä ajaa. | Raportointi: vähintään 1 todellinen käsi–kaide-pari. **Pintatuen tavoite ei täyty tässä PR:ssä:** tuleva raja käden/kyynärvarren pinta vähintään 0,02 nastaa kaiteen ulkopuolella koko 2 s otoksen ajan. |

## Kameran uudet toiminnot

Luo Editissä vapaaseen tilaan kaksi kameraosaa K1 ja K2 T.kamera-apurilla. Niiden välissä ei saa olla esteitä ensimmäisessä laskentakokeessa. Ota erillinen esteillä tehtävä kuva-arvio sen jälkeen. Mittauskokeissa kameraElo=0, kasivara=0 ja drift=false, paitsi drift-testissä. Kettu seisoo paikallaan, ellei kokeessa käsketä liikkua.

Demo_Elokuva4:n lopussa on seurannan, kaariajon, push/pullin, whip panin, rampin, dolly zoomin ja driftin esimerkkijakso. K1/K2-liukurivit ovat kommentoituja, koska Demo ei oleta niiden olemassaoloa. Luo osat ja aktivoi kolme kommenttiriviä In/Out/InOut-kokeeseen.

| Testi | Ajo | Mitattava hyväksymisraja |
|---|---|---|
| K1 seuranta | seuranta=Kettu,seurantaViive=0.18; siirrä hahmo testissä 2 nastaa, pidä uusi suunta samana. | Kameran tavoitevirhe noin 0,18 s jälkeen 36,8 % lähtövirheestä ±8 prosenttiyksikköä; 0,9 s jälkeen alle 2 %. Ei aloitusruudun hyppyä vanhasta kamerasta, kun otos alkaa leikkauksena. |
| K2 kaariajo | kaariajo=30,kesto=2; toista -30. | Kulmamuutos 30° ±0,5° oikeaan suuntaan; etäisyys keskipisteeseen muuttuu enintään 1 %. Katse kohteeseen: kulmavirhe enintään 0,5°. |
| K3 push-in | pushIn=0.2,kesto=1; alkuetäisyys tunnettu ja vapaa rata. | Loppuetäisyys 0,80 × alku ±1 %; FOV-muutos enintään 0,01°. |
| K4 pull-out | pullOut=0.3,kesto=1. | Loppuetäisyys 1,30 × alku ±1 %; FOV-muutos enintään 0,01°. |
| K5 whip pan | whipPan={alku=Kettu,loppu=Mia},kesto=0.25. | Kameran sijaintimuutos enintään 0,01 nastaa; loppukatseen kulmavirhe enintään 0,5° 0,27 s kohdalla. 0 ruutua kohti kameran omaa keskipistettä/NaN-arvoa. |
| K6 nopeusramppi | pushIn=0.25,kesto=2,tyyli=Linear,nopeusramppi={alku=0.2,loppu=2}. | Liikkeen puoliajassa kuljettu osuus 0,29545 ±0,02; loppuosuus 1 ±0,01. Ensimmäisen 0,2 s matka pienempi kuin viimeisen 0,2 s. |
| K7 dolly zoom | dollyZoom=1.5,kohde=Kettu,kesto=1.2; alku-FOV 70°, vältä FOV-rajoja. | Kameran etäisyys 1,5 × alku ±2 %; Ketun pään kuvakorkeus muuttuu enintään 3 %. Ei päätä peittävää turvarajakorjausta. |
| K8 drift ja oletus | 0,8 s ja 2,5 s otokset ilman liikekomentoa. Toista oletuksella, kameraElo=0, kameraElo=1, drift=false sekä vanhalla elavakamera=false. | 0,8 s otoksessa drift-siirto enintään 0,001 nastaa. Pitkässä oletusotoksessa yli 0,05 nastan muutos. Nollilla/false enintään 0,001 nastaa. Arvo 1 tuottaa suuremman liikkeen kuin 0.35. |
| K9 osien liuku ja kaari | K1→K2,liuku=2,tyyli=Quad, kaari=Vector3.new(0,1,0); suunta In/Out/InOut. Vertaa myös kaari=0. | Alkupiste ja loppupiste alle 0,001 nastan/0,01° virheessä. Easingin puoliajankohdassa etenemä 0,25/0,75/0,5 ±0,02. Kaari nostaa rataparametrin e=0,5 kohdalla 1 ±0,02 nastaa suoraan liukuun nähden. |
| K10 staattisuusvaroitus | KameraElo=0,kasivara=0; 2 s otos ilman liikettä ja kuvakohteet={Kettu}. Toinen otos samalla paikalla, mutta Kettu heiluttaa kättä. | Ensimmäiseen 1 varoitus 1,5–1,8 s paikallaanolon jälkeen; toisessa 0 varoitusta käden liikkuessa koko jakson. Kasvojen pelkkää tekstuurin vaihtoa ei mitata. |
| K11 kello ja uudelleenajo | Pysäytä kukin liike puolivälissä 1 s reaaliajaksi; jatka, vaihda nopeus 0.5 ja paina R. | Pysäytyksen kameraero enintään 0,001 nastaa/0,01°; jatko ei hypähdä yli yhden normaalin ruudun etenemän; R:n aloitus toistuu 0,01 nastan sisällä. |
| K12 esteet ja rajaus | Aja samat liikkeet seinän/tuolin lähellä, 9:16-kehyksessä. | 0 seinän sisällä olevaa renderöityä kameraa, 0 koko ruudun peittävää välähdystä; kasvojen/juoniesineen sovittu rajaus säilyy. Jos turvaraja pysäyttää ajon, varoitus näkyy ja otos suunnitellaan uudelleen. Tämä on visuaalinen hyväksyntä, ei lupaus automaattisesta reitinhausta. |

Nopeusramppi on kameran liikkeen rampitus, ei koko videon nopeutus. Motion blur ei kuulu toteutettuihin ominaisuuksiin. BlurEffectin näkyminen ei ole motion blur -testin hyväksyntä.

## Vanhojen kohtausten regressiot

Aja vähintään Demo_Elokuva4 sekä olemassa olevista kohtauksista Lentokone, Vuoristorata, Pari, Kaappi ja Backrooms, jos ne ovat käytössä testiplacessa. Älä nimeä puuttuvaa kohtausta läpäisseeksi. Jos jokin näistä on vain omassa placessa eikä repossa, käytä sen nykyistä lähdettä muuttamatta sitä.

1. T.tarkista jokaiselle: 0 uutta tuntemattoman avaimen/nimen virhettä pohjaan nähden.
2. Play alusta loppuun ja R kolme kertaa: 0 virhettä, 0 jumiutumista, 0 tuplana ajettua t=0-lisää.
3. Vertaa kiinteät kamerat kameraElo=0,kasivara=0: kameraosien CFrame ja FOV enintään 0,01 nastan/0,1° erossa ennen uutta liikettä. Uusi oletusdrift testataan erikseen.
4. Tarkista jokaisen t=0-siirron ja poosin ensimmäiset kolme renderöityä ruutua: 0 oletusasennon välähdystä.
5. Poosien osittainen säilytys on tarkoituksellinen muutos: jos vanha kohtaus odottaa käsien vapautusta, käytä sailyta=false uudessa tekijän versiossa. Tässä PR:ssä valmiita kohtauksia ei muutettu.
6. Aja aiemmat tools/testaa_studiokorjaukset.client.luau ja tarvittavat kamera-/poosi-/reititys-Studio-testit erillisissä puhtaissa ympäristöissä; 0 regressiota aiemmin hyväksyttyyn tulokseen.

## Testipöytäkirja omistajalle

Täytä vasta ajon jälkeen: Studio-versio, place/kopio, commit, hahmomitat/päätyyppi, FPS, testi-ID, mitatut luvut, kuvakaappauksen/tallenteen aikaleima ja hyväksytty/hylätty. Käyttäjän aiempi #95-tulos on **HYLÄTTY** ja #96 on **TOISTUNUT**. Tämän korjauksen uusintakokeet sekä aiemmat kamera-, käsi- ja istumiskokeet ovat **AJAMATTA**.

Älä siirrä parannuslistan kohtaa Korjatut-osioon ennen sen hyväksymisrajojen täyttymistä. Osittain toteutetuista kohdista hyväksy vain testattu osa ja jätä puuttuva vaatimus avoimeksi.
