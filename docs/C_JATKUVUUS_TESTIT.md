# C – jatkuvuus ja istuinsovitus

## Toinen Studio-kierros: nousun etäisyys

**C_Jatkuvuus 8.5–9 s:** nouse päättyy viimeistään 8.45 s. Mittaa istuimen paikallisessa koordinaatistossa HumanoidRootPartin sivuetäisyys. Sen tulee olla vähintään istuimen puolileveys + UpperTorson puolileveys + RightUpperArmin leveys + 0.3 nastaa. GetPartsInPart ei saa löytää istuinosaa jaloista tai vartalosta nousun asetuttua. Toista hahmon skaalalla 1.5 ja 90° käännetyllä istuimella. Sama raja koskee eksplisiittistä istu-riviä sekä automaattista istuu-poosisovitusta; seisomakorkeus säilyy myös kahden peräkkäisen istumispoosin jälkeen.

**C_Jatkuvuus 8.7 s:** piilotettu C_Lamppu (LocalTransparencyModifier=1) ei tuota sisällä-havaintoa. Näkyvä erillinen törmäysosa tuottaa edelleen varoituksen. Korjaus periytyy PR #6:sta.

Synkronoi Keho, Ilmaisu, Kuvatarkastus ja Demo. Aja Vaihe1-testilavaste ensin (V1_A-pohja). Luo erillinen koe Edit-Command Barissa:

```lua
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local L = T.rakentaja("C_Lavaste")
L:osa("C_Lattia", Vector3.new(20,1,20), CFrame.new(50,999.5,0), "#bbbbbb")
L:osa("C_Istuin", Vector3.new(3,0.4,3), CFrame.new(50,1001.8,0), "#4488cc")
local l = L:osa("C_Lamppu", Vector3.new(0.4,0.4,1), CFrame.new(50,1001,4), "#333333")
L:valo(l,"piste",{255,255,220},2,12)
T.hahmo("C_A","V1_A",Vector3.new(50,1000,0))
T.hahmo("C_B","V1_A",Vector3.new(52,1000,0))
T.piste("C_Tuolille",Vector3.new(50,1000,0),nil,1000)
T.piste("Piilo_C",Vector3.new(52,1000,0),nil,1000)
T.kamera("C_Kuva",Vector3.new(51,1005,-13),Vector3.new(51,1003,0))
T.kohtaus("C_Jatkuvuus", [==[
return {asetukset={aloitaMustasta=false,idle=false,elavakamera=false,valvonta=true},tapahtumat={
    {t=0,kamera="C_Kuva",kuvakohteet={"C_A"}},
    {t=0,hahmo="C_A",siirra="C_Tuolille"},
    {t=0,hahmo="C_B",siirra="Piilo_C"},
    {t=0.1,hahmo="C_A",poosi="istuu_rento",kesto=0.4},
    {t=0.9,hahmo="C_A",poosi="istuu_nojaa",kesto=0.3},
    {t=1,hahmo="C_A",pitele="C_Lamppu"},
    {t=2,hahmo="C_A",irrota=true},
    {t=3,kamera="C_Kuva",kuvakohteet={"C_A"}},
    {t=4,hahmo="C_A",pitele="C_Lamppu"},
    {t=5,kamera="C_Kuva",kuvakohteet={"C_A"}},
    {t=6,hahmo="C_A",irrota=true,piilota=true,valo=false},
    {t=7,kamera="C_Kuva",kuvakohteet={"C_A"}},
    {t=8,hahmo="C_A",nouse=true},
} }
]==])
T.valitse("C_Jatkuvuus")
return T.tarkista("C_Jatkuvuus")
```

| Kohtaus / aika | Odotettu tulos |
|---|---|
| C_Jatkuvuus 0.5–1 s | Pelkkä istuu_rento sovittaa lantion C_Istuimen pintaan. Jalat säilyvät pohjassa; vartalon valvonta ei ilmoita istuimesta. |
| 0.3 s ja myöhemmät kuvat | Raportissa Piilo_C:n näkyvyys ja siinä odottava C_B. Siirrä Piilo_C seinän taakse ja C_B siihen: varoitusten pitää poistua. |
| 2–2.9 s | Irrotuksen oma kuva ei vielä varoita jatkuvuudesta. |
| 3.3 s | C_Lamppu näkyy myöhemmässä otoksessa ja valo on päällä. Clientissä siirrä lamppua 0.8 nastaa sivulle ennen 3 s: raportoi lisäksi siirtymän. |
| 5.3 s | Käteen uudelleen otettu lamppu ei ole irrotusseurannassa. |
| 7.3 s | Piilotettu ja sammutettu lamppu ei tuota jatkuvuusvaroitusta. |
| 8.5 s | Nouse palauttaa alkuperäisen seisomakorkeuden myös toisen istumapoosin jälkeen. R palauttaa lampun näkyvyyden, valon ja alkuasennon sekä tyhjentää raportin. |

Istuinregressiot: nosta C_Istuinta 0.5 nastaa ja toista 0.5 s; lantio nousee saman verran. Siirrä C_Tuolille vaakasuunnassa vähintään 1.5 nastan päähän istuimen keskestä: automaattisovitusta ei tehdä. Tavallinen istuu-poosi kaukana istuimista säilyy. `automaattiIstuin=false` poosirivillä estää sovituksen. Testaa vanha explicit `istu="V1_Lavaste/V1_Istuin"` Vaihe1_Koe 9.1–10.5 s edelleen.

Raportti on geometrinen varoitus: se ei voi päätellä, onko taustalle jätetty esine tarkoituksellinen. Silloin anna irrotusriville `jatkuvuus=false`. Tarkista lisäksi Mallin taskulamppu ja ruokapihan istumiset testikopiossa.

Paikalliset regressiot kattavat istuimen 1.5 nastan rajan, eri kerroksen poissulun, irrotus/nosto/piilotus-tilat, näkyvyyden, siirtyneen esineen ja palavan valon. Varsinainen R15-istuma ja raycast testataan Studiossa.
