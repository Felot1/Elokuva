# A – äänen ajoitus

Synkronoi myös uusi `Elokuva.Ajoitus`-ModuleScript. Olemassa olevat numeroajat, merkkijonoajat `+0.4` ja `jalkeen` toimivat edelleen. Aja paikallisesti syntaksitarkistus ja `node tools/testaa_ajoitus.mjs /polku/luau`.

## Merkit ja osiot Studiossa

Aja Edit-Command Barissa (tarvitaan Kettu):

```lua
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
T.kohtaus("A_Ajoitus", [==[
return {
    asetukset = { aloitaMustasta = false, automaattinen = 1, merkit = { Locked = 2, Run = 5 } },
    tapahtumat = {
        { t = 0, kamera = { kohde = "Kettu", rajaus = "puoli" } },
        { t = "@Locked", kamera = { kohde = "Kettu", rajaus = "lahi" } },
        { t = "@Locked+0.1", hahmo = "Kettu", ilme = "shokki", kombo = "vineboom" },
        { osio = "Takauma", t = "@Run", tapahtumat = {
            { t = 0, kamera = { kohde = "Kettu", rajaus = "laaja" } },
            { t = 0.3, hahmo = "Kettu", ele = "vilkuttaa" },
            { t = "+0.5", teksti = "0.8 seconds into the section" },
        } },
    },
}
]==])
T.valitse("A_Ajoitus")
return T.tarkista("A_Ajoitus")
```

| Kohtaus / aika | Odotettu tulos |
|---|---|
| A_Ajoitus 2 s / 2.1 s | Lähikuva, sitten shokki + vineboom. |
| A_Ajoitus 5 / 5.3 / 5.8 s | Laaja kuva, vilkutus ja teksti osion suhteellisilla ajoilla. |
| Muuta vain Locked=3 ja Run=7 | Ensimmäinen jakso siirtyy 3/3.1 s:lle, osio 7/7.3/7.8 s:lle. |
| Lisää osion sisään t="@Locked+0.2" | Merkki viittaa äänen absoluuttiseen aikaan (3.2 s), vaikka rivi on osiossa. |
| Vaihda merkki @Puuttuu | Tarkistus antaa VIRHEEN ja vain virheellinen rivi ohitetaan. |
| R kesken osion | Sama aikataulu alkaa alusta. ElokuvaPysahdy ja ElokuvaJatka toimivat. |

## Audacity ja runko

```lua
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local merkit, nimet = T.tuoMerkit("0\t1.5\tI was scared\r\n2\t3.5\tI ran\n4\t5\tI was scared\n")
print(table.concat(nimet, ", "))
T.kohtaus("A_Runko", T.runko(merkit))
T.valitse("A_Runko")
return T.tarkista("A_Runko")
```

- Kohtauksen lähteessä jokaisella repliikillä on kommenttiotsikko ja `@merkki`-kamerarivi. Merkit sisältävät alkuajan, loppuajan ja alkuperäisen tekstin.
- A_Runko 0 s: scared → Kettu lähikuvassa. 2 s: ran → laaja. 4 s: lähikuva. Samanniminen toinen teksti saa `_2`-päätteen.
- Muuta vain merkin alku: vastaava kamera siirtyy. Runko ei luo puheääntä automaattisesti; kameraehdotukset ovat muokattava lähtökohta.
- Väärä rivi kuten `2<TAB>1<TAB>Oops` antaa tuontivirheen rivinumerolla eikä muuta Studio-kohtausta.
- Testaa lopuksi Mall ja Umpisuoli ennallaan sekä kohtaus, jossa on `kansikuva`: nimettyjen merkkien on toimittava myös kansikuvan ajan valinnassa.

Studio-testiä ei ole ajettu tässä ympäristössä.
