# F – äänilista ja VEGAS Pro 23

Synkronoi uusi Elokuva.Aanilista sekä init, Kirjasto, Tyokalut ja Demo. C#-tiedostoja ei siirretä Robloxiin. Täysi käyttöohje on docs/KAYTTO.md:n VEGAS-osiossa.

## Studio: F_Aanet

Aja Vaihe1-testilavaste. Edit-Command Bar:

```lua
local T=require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
T.kohtaus("F_Aanet", [==[
return {asetukset={merkit={Ding=1.125},aloitaMustasta=false},tapahtumat={
    {t=0,kamera="V1_Leikkaus"},
    {t="@Ding",aani="ding",pituus=0.5},
    {t=2,hahmo="V1_A",kavele="V1_Reitti",kesto=2},
    {t=4,hahmo="V1_A",juokse="V1_Siirto",kesto=1},
    {t=5,osa="V1_Lamppu",ravista=0.7},
    {t=6,osa="V1_Lamppu",sammuta=true},
    {t=7,osa="V1_Lamppu",sytyta=true},
    {t=8,osa="V1_Lamppu",pudota=true},
    {t=9,kamera="V1_Leikkaus",siirtyma="musta"},
    {t=10,zoomi=1.4,kesto=0.15},
    {osio="Loppu",t=11,tapahtumat={
        {t=0.125,aaniVihje='Kolikko; Kettu sanoi "ei"',aaniHaku="coin drop on tile",kesto=0.4},
    }},
} }
]==])
T.aanilista("F_Aanet")
```

| Kohtaus / aika | CSV:n odotettu tulos |
|---|---|
| F_Aanet 1.125 s | aani: ding, kesto 0.500, notification ding. |
| 2.000–4.000 s | Kävelyaskeleet, kesto 2.000. |
| 4.000–5.000 s | Juoksuaskeleet, kesto 1.000. |
| 5.000 s | Ravistus / door rattle, kesto 0.700. |
| 6.000 / 7.000 s | Light switch off / on. |
| 8.000 s | Putoamisen alku, thud-hakusana; osuman tarkka hetki sovitetaan kuvaan. |
| 9.000 / 10.000 s | Siirtymä ja kamera-isku mukana. |
| 11.125 s | Oman vihjeen coin drop on tile sekä huomion puolipiste ja lainaukset oikein suojattuina. |

Siirrä asetusten Ding-merkin ajaksi 1.325: vain kyseinen rivi seuraa sitä. Lisää toinen ääni 1.326 s: molemmat säilyvät millisekunnin erosta huolimatta. Puuttuvan merkin vienti keskeytyy selkeästi eikä vaihda aikaa nollaksi. `aaniVihje` yksin on kelvollinen rivi eikä soita ääntä.

## VEGAS: tyhjä testiprojekti

1. Tools > Scripting > Run Script → tools/vegas/Tuo_aanimerkit.cs. Valitse tools/vegas/esimerkki.csv, alkusiirto 10.000 s.
2. Aikajanalle: Marker 11.125 s (kesto tasan 0.5); Region 12.125–12.626 s (kesto 0.501); Marker 13.000 s, jossa molemmat samanaikaiset vihjeet. Äiti, puolipiste ja lainausmerkit säilyvät. Nimi on hakusana_en – huomio, samanaikaiset nimet erotetaan |:llä.
3. Aja sama tuonti uudelleen: samoihin aikoihin ei tule duplikaatteja eikä sama nimi monistu. Ctrl+Z peruu tuonnin. Tarkista myös olemassa oleva eri aikaan oleva merkki: se säilyy.
4. Tuo itse kopioitu F_Aanet-CSV alkusiirrolla 0 ja vertaa yllä olevaan taulukkoon.
5. Tuo tools/vegas/Tuo_repliikit.cs: valitse repliikit_esimerkki.txt ja alkusiirto 10.000. Odota alueet 10.125–11.625 ja 12.000–14.000, nimissä repliikit sellaisinaan.
6. Peruuta tiedoston valinta tai alkusiirto: projekti ei muutu. Rikkinäinen otsake, sulkematon lainaus, NaN, negatiivinen kesto tai alkusiirron vuoksi negatiivinen aikajana: ilmoitus rivinumerolla, koko tuonti jää tekemättä. Audacityn pistemerkki (alku=loppu) tarvitsee repliikille loppuajan; sitä ei muuteta arvattuun alueeseen.

VEGAS ei salli kaikkia päällekkäisiä merkkejä samassa kohdassa. Tuonti yhdistää saman tyypin samasta alkukohdasta nimilistaksi. Alueen kesto on tällöin pisin; yhteenveto kertoo yhdistämisten määrän. Eri alkukohdista alkavat päällekkäiset repliikit säilyvät erillisinä alueina. Skripti ei tuo tai lataa ääniä, siirrä videota tai tallenna projektia.

## Paikallinen tarkistus

## B:n ja E:n korjausten uusintatesti F-haarassa

CSV- ja VEGAS-toteutus säilyvät samoina. Synkronoi uusi Keho ja aja näiden ohjeiden kolmas Studio-kierros myös F-kärjellä:

| Kohtaus / aika | Odotettu mittaus |
|---|---|
| [E_Paniikki_Uusinta](E_ILMEET_LIIKKEET_TESTIT.md), 18–21.3 s | Keston 1.5 s jälkeen liike=nil. Testi-LocalScript mittaa molemmat olat <30° liikkeen loppu+0.3 s ja varmistaa, etteivät kädet nouse uudelleen ennen loppu+1.8 s. |
| [Mall-reitit](B_KUVATARKASTUS_TESTIT.md), Edit; ajossa 16.27 ja 48.48–48.58 s | Tarkistus käyttää ajon PFS-polkua ja E:n kaaria. Esteettömistä kierroista ei varoiteta; leikkaava tai puuttuva polku varoittaa. |
| F_Aanet 1.125–11.125 s | CSV:n ajat, kestot ja vihjeet vastaavat edelleen tämän ohjeen ensimmäistä taulukkoa. |

## Paikallinen tarkistus

`powershell -File tools/vegas/testaa.ps1` kääntää molemmat skriptit asennettua ScriptPortal.Vegas.dll:ää vasten ja ajaa 21 parseritarkistusta ilman Vegas-projektia. `-VegasDll` vaihtaa asennuspolun. Testit kattavat muun muassa 0.5/0.501-rajan, Unicode-tekstit, CSV-lainaukset, Label-tekstit, alkusiirron ja virheelliset tiedot. Kohtausajan CSV-vienti testataan Luau-ajoitustesteissä.

Tässä ympäristössä käännös ja parserit on ajettu VEGAS Pro 23:n todellista DLL:ää vasten. VEGASin käyttöliittymän tuontia, aikajanamerkkien näyttämistä ja Ctrl+Z:tä ei ole ajettu. Claude testaa Studio-osan; VEGAS-kohdat varmistetaan asennetussa ohjelmassa ennen yhdistämistä.
