# B – kuvatarkastus ja kuvasarja

Synkronoi myös uusi `Elokuva.Kuvatarkastus`. Aja ensin Vaihe1-testilavaste, jotta V1_A ja V1_B ovat olemassa. Aja sitten Edit-Command Barissa:

```lua
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local L = T.rakentaja("B_Lavaste")
L:osa("B_Pylvas", Vector3.new(1,3,0.5), CFrame.new(0,1005,-3), "#665544")
L:osa("B_Kasvi", Vector3.new(1,4,1), CFrame.new(1.2,1002,4), "#338833")
T.piste("B_Reitti", Vector3.new(0,1000,8), nil, 1000)
T.kamera("B_Pari", Vector3.new(-1,1005,-12), Vector3.new(-1,1005,0))
T.kamera("B_Rajaus", Vector3.new(-1,1005,-2), Vector3.new(-1,1005,0))
T.kohtaus("B_Kuvat", [==[
return { asetukset = { aloitaMustasta=false, automaattinen=1, idle=false, kasivara=0,
    elavakamera=false, kuuntelijat=false, valvonta=false }, tapahtumat = {
    { t=0, osa="B_Pylvas", piilota=true },
    { t=0, kamera="B_Pari", kuvakohteet={"V1_A","V1_B"} },
    { t=1, osa="B_Pylvas", nayta=true },
    { t=1, kamera="B_Pari", kuvakohteet={"V1_A","V1_B"} },
    { t=2, osa="B_Pylvas", piilota=true },
    { t=2, kamera="B_Rajaus", kuvakohteet={"V1_A","V1_B"} },
    { t=3, kamera="B_Pari", kuvakohteet={"V1_A","V1_B"} },
    { t=3, hahmo="V1_A", kaanny=180, kesto=0, ilme="shokki" },
    { t=4, kamera="B_Pari", kuvakohteet={"V1_A"} },
    { t=4.1, kamera="B_Rajaus", kuvakohteet={"V1_A"} },
    { t=4.2, kamera="B_Pari", kuvakohteet={"V1_A"} },
    { t=6, hahmo="V1_A", kavele="B_Reitti" },
} }
]==])
T.valitse("B_Kuvat")
return T.tarkista("B_Kuvat")
```

## Normaali ajo

| Kohtaus / aika | Odotettu raportti |
|---|---|
| B_Kuvat Edit-tarkistus | V1_A:n reitti leikkaa B_Kasvin hahmon leveyden vuoksi; ehdotetaan tarkistettua kiertopistettä tai ilmoitetaan, ettei yhtä vapaata pistettä löytynyt. Keskilinja yksin kulkisi ohi. |
| B_Kuvat 0.3 s | Molempien nimet raportissa; päät mahtuvat 9:16-kuvaan ja näkyvyys on esteetön. |
| B_Kuvat 1.3 s | V1_A:n päätä peittää B_Pylvas. |
| B_Kuvat 2.3 s | Lähietäisyyden rajaus leikkaa päätä tai asettaa sen reunaan. |
| B_Kuvat 3.3 s | V1_A:n shokki-ilme ei näy, koska kasvot ovat poispäin. |
| B_Kuvat 4–4.5 s | Lyhyet kuvat tarkistetaan ennen seuraavaa leikkausta ja merkitään alle 0.3 s kuviksi. |

Lue Client-Command Barissa `print(workspace:GetAttribute("ElokuvaKuvaraportti"))`. Se on markdown-taulukko: kuvan numero, leikkauksen todellinen kohtausaika, tarkistushetki, kamera, kohteet ja tulos. Tarkistus ei väitä näkevänsä pikseleitä; se käyttää pään kulmapisteitä, kamerageometriaa ja raycastia. Nimetylle kameralle annettu kuvakohteet poistaa kohteen arvauksen.

## Kuvasarja ulkoiselle testaajalle

Client-Command Bar:

```lua
workspace:SetAttribute("ElokuvaKuvasarja", true)
workspace:SetAttribute("ElokuvaUudelleen", os.clock())
```

Kuva pysähtyy ensimmäisen todellisen leikkauksen +0.3 s kohdalla. Lue `ElokuvaKuvaNumero`, `ElokuvaKuvaAika` ja `ElokuvaKuvaraportti`, ota kuvakaappaus ja jatka:

```lua
workspace:SetAttribute("ElokuvaKuvasarjaSeuraava", true)
```

Jokainen kuittaus vapauttaa seuraavan otoksen. Testaa erityisesti B_Kuvat 4 / 4.1 / 4.2 s: myös lyhyet otokset tulevat näkyviin yksitellen, koska kuvasarjatila lykkää seuraavaa leikkausta tarkistuksen ja kuittauksen yli. Kuvasarja on tarkistustila, ei ääneen synkronoitu tallennusajo. Tavallinen toisto pysyy alkuperäisissä ajoissa.

Viimeisen kuvan kohdalla `ElokuvaKuvasarjaValmis=true`. Poista tila `ElokuvaKuvasarja=false`; ajo jatkuu. R tyhjentää raportin ja aloittaa numeroinnin yhdestä. Tarkista myös musta-siirtymä: +0.3 s lasketaan sen varsinaisesta leikkauksesta, ei siirtymän aloituksesta.

## Mall-regressiot

- Aja Mall kuvasarjana ja ota jokaisesta otoksesta kuva. Tarkista pylvään peittämä vartija, kurkistuskuvan oma pää ja K_K_Kaksi.
- Suhteutetun kameran kohde tulee kamera-taulukosta. Kameraosien kohteet päätellään kahdesta lähimmästä kuvasuunnan hahmosta, ellei rivillä ole kuvakohteet-listaa. Lisää testikopion K_K_Kaksi-riville `kuvakohteet={"Kettu","Vartija"}` varmistaaksesi molempien aiottujen päiden tarkistuksen myös täysin kuvan ulkopuolelta.
- Reittiarvio käyttää lavasteen nykyistä geometriaa ja aiempien siirtojen/reittien päätepisteitä. Samanaikaiset liikkeet ja liikkuvat esteet on yhä katsottava ajossa.

Paikalliset testit kattavat kuvasarjan kellon/jonon, lyhyet otokset, projektion, rajautuvan pään, näkyvyysesteen ja leveän reitin. Studio-kuvia ei ole otettu tässä ympäristössä.
