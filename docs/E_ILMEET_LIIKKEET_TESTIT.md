# E – ilmeet ja liikkeet

Synkronoi Kirjasto, Keho, Ilmaisu ja Demo. Aja Vaihe1-testilavaste; V1_A:n pohjaksi kannattaa valita aurinkolasillinen Kettu. Dynaaminen pää tarvitaan kasvojen mittaukseen. Editissä:

```lua
local T=require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
T.piste("E_Alku",Vector3.new(0,1000,0),nil,1000)
T.piste("E_Kulma",Vector3.new(0,1000,6),nil,1000)
T.piste("E_Loppu",Vector3.new(6,1000,6),nil,1000)
T.kohtaus("E_Eloisuus", [==[
return {asetukset={aloitaMustasta=false,laatu=2,elavakamera=false,reitinhaku=false},tapahtumat={
    {t=0,hahmo="V1_A",siirra="E_Alku",persoona="hermostunut"},
    {t=0,hahmo="V1_B",persoona="rento"},
    {t=0,kamera={kohde={"V1_A","V1_B"},rajaus="koko"}},
    {t=2,hahmo="V1_A",ele="aivastus"},
    {t=4,hahmo="V1_A",ele="jahmettyy"},
    {t=5,hahmo="V1_A",ele=false},
    {t=6,hahmo="V1_A",ele="kurkistus"},
    {t=6,kamera={kohde="V1_A",rajaus="lahi",seuraa=true}},
    {t=7,hahmo="V1_A",ele=false},
    {t=8,hahmo="V1_A",ele="lasit_alas",ilme="yllattynyt"},
    {t=8.6,hahmo="V1_A",ele="lasit_alas"},
    {t=10,hahmo="V1_A",kavele={"E_Kulma","E_Loppu"},kesto=3,kaaret=1.2},
    {t=10,kamera={kohde="V1_A",rajaus="koko",kulma="sivulta",seuraa=true}},
    {t=14,hahmo="V1_A",juokse={"E_Kulma","E_Alku"},kesto=2},
    {t=14.01,hahmo="V1_A",ele="paniikkijuoksu"},
    {t=17,hahmo="V1_A",ele="sapsahdus_hyppy"},
    {t=19,hahmo="V1_A",ele="kompastuu"},
    {t=21,hahmo="V1_A",ele="syo_silmukka"},
    {t=24,hahmo="V1_A",ele=false},
} }
]==])
T.valitse("E_Eloisuus")
return T.tarkista("E_Eloisuus")
```

| Kohtaus / aika | Odotettu tulos |
|---|---|
| E_Eloisuus 0–2 s | Hermostuneella nopeampi painonsiirto ja vilkuilu, rennolla hitaampi. Hahmojen vaihe eroaa myös yhtä pitkillä nimillä. |
| 2–3.4 s | Aivastuksen nousu, nopea laukaisu noin 2.65 s ja palautus. |
| 4–5 s | Hahmo pysyy mallinukkena: nivelet, idle, kasvot ja kääntymistween eivät jatka. 5 s vapauttaa. |
| 6–7 s | Kurkistus siirtää vartaloa sivuun, pään roll ei kallistu. Lähikuva pysyy käyttökelpoisena. |
| 8–9 s | Lasit laskevat noin 0.22 nastaa, toinen kutsu ei laske lisää. Kulmakarvojen ja suun ilme vahvistuu (arvot enintään 1). |
| 10–13 s | Pehmeä lähtö, pyöristetty kulma ja pysähdys täsmälleen 13 s; askeltahti seuraa nopeutta. Mittaa HumanoidRootPart E_Lopussa. |
| 14–16.4 s | Juoksussa kädet heiluvat ylhäällä. Juoksu päättyy 16 s, kädet vapautuvat viimeistään seuraavan 0.3 s elejakson jälkeen. |
| 17–17.6 s | Säpsähdyksessä oikea 0.7 nastan juurihyppy ja alastulo. |
| 19–20.2 s | Kompastuminen pysäyttää etenemisen, horjahdus ja tasapainon palautus. |
| 21–24 s | Toistuva syömisliike; 24 s katkaisee eikä vanha viive käynnistä uutta kierrosta. |
| R | Lasit, persoona, eleet, ilmeet ja juuripaikka palautuvat. |

Reittiregressio: lisää este kulman sisäpuolelle ja aja uudelleen; esteellinen pehmennys hylätään. `kaaret=false` palauttaa alkuperäiset terävät välipisteet. `pehmea=false` poistaa lähtö-/pysähdyseasingin. Testaa myös hidastus ja kuvasarjan tauko: askelten pitää pysähtyä kohtauskellon mukana. `askelNopeus` on animaation nopeudella 1 etenemä nastaa/s; kalibroi erikoisanimaatio tai poikkeava hahmoskaala, jos jalat edelleen liukuvat. Oletus skaalataan R15-korkeudesta, mutta eri ladattujen animaatioiden askelpituutta ei voi varmistaa ilman Studio-kuvaa.

Lasien tunnistus: Accessory, jonka nimi sisältää lasit/glasses/shades, tai attribuutti ElokuvaLasit=true. Lasku käyttää Handle.AccessoryWeldin C1:tä; epäyhteensopiva lisävaruste tuottaa ilmoituksen. Varsinainen lasimeshin sijainti ja silmien paljastuminen on katsottava kuvasta.

Paikalliset regressiot: kaaren päätepiste ja estehylkäys, oikean Keho-moduulin etenemä ja askeltahti annetussa kestossa, ilmeen vahvistus ilman datan muuttamista, nimikohtainen vaihe, lasien toistuva lasku ja palautus. Animaatioiden ulkonäkö, eleiden anatomia ja jalan kontakti vaativat Clauden Studio-testin.
