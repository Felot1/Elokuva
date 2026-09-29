# Vaihe 1 – Studio-testit

Paikallisesti ajetaan ennen committia `bash tools/tarkista_syntaksi.sh` sekä `node tools/testaa_ajoitus.mjs /polku/luau`. Jälkimmäinen ajaa oikeaa ydinkoodia ja Kirjastoa palvelujen testituplilla: se tarkistaa kombot, ajoituksen, leikkausta odottavat siirrot ja uudelleenkäynnistyksen. Se ei simuloi Robloxin geometriaa, Animatorin toimintaa tai renderöintiä. Alla olevat Studio-testit on ajettava erikseen.

## Valmistelu

1. Synkronoi PR:n Elokuva-moduulit Studioon. Pidä vanhat kohtaukset ennallaan.
2. Aja Edit-tilan Command Barissa tiedoston `tools/vaihe1_testilavaste.luau` sisältö. Se luo `Vaihe1_Koe`-kohtauksen, kaksi R15-hahmon kopiota ja testiosat korkeudelle 1000. Nykyisiä hahmoja ei siirretä. Tarvitaan vähintään yksi R15-hahmo Hahmot-kansiossa, mieluiten Kettu dynaamisella päällä.
3. Valitse kohtaus Edit-tilassa: `require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone()).valitse("Vaihe1_Koe")`. Paina Play.
4. Testin kolme virheellistä kameraosaa ovat tarkoituksellisia: Outputin pitää varoittaa `V1_Sisalla`, `V1_Lahella` ja `V1_KatonYlla`. Myös takana oleva katsekohde varoittaa. Näitä kameroita ei käytetä aikajanalla.

Pysäytä haluttuun aikaan **Client**-Command Barista (aseta pysäytys ennen uudelleenkäynnistystä):

```lua
workspace:SetAttribute("ElokuvaPysahdy", 6.5) -- vaihda testin aika
workspace:SetAttribute("ElokuvaUudelleen", os.clock())
```

Jatka `workspace:SetAttribute("ElokuvaJatka", true)`. Uusi ajo alkaa R:llä. Älä requirea Elokuvaa Client-Command Barista ajon ohjaamiseen, koska se voi käyttää eri VM:ää. Attribuutit ohjaavat Ohjaajan käynnistämää ajoa.

## Tarkistukset

| Korjaus | Kohtaus ja aika | Odotettu tulos |
|---|---|---|
| 1. Nivelkerrokset | Vaihe1_Koe, 0–5 s, lisäksi pysäytys 4 s ja jatko | Idle on pois, vapina ja katse päällä. Waist/Neck eivät kierry lisää ruutu ruudulta eikä hahmo lysähdä. Sama tulos `laatu = 1` ja `laatu = 2`. |
| 1. Varmuusraja | Vaihe1_Koe, 19–20 s | Tarkoituksellinen 150° vartalopoosi palautuu turvalliseksi. Outputissa yksi 100°-rajan varoitus niveltä kohden, ei jokaiselta ruudulta. R sallii uuden varoituksen uudessa ajossa. |
| 2. Kombon lisät | Vaihe1_Koe, 3.3 s; Umpisuoli, 3.7 s ja 15.2 s | Shokki-ilme näkyy, dynaamisen pään FaceControls.JawDrop on yli 0. Testikohtauksessa myös ! ja ding; vineboom toimii samalla. Umpisuolen rivejä ei tarvitse erotella. |
| 3. Istumapohja | Vaihe1_Koe, 5.5 / 6.5 / 8.3 / 8.9 s | Ensin istuu_nojaa, sitten haukottelu. Lonkat/polvet pysyvät istuvina. Poosi=false palauttaa istumapohjan; pohja=false vapauttaa sen. Testaa myös vaihtamalla 8.5 s:n rivi kävelyksi tai juoksuksi: jalat vapautuvat. |
| 4. Istuimen pinta | Vaihe1_Koe, 9.7 ja 10.5 s | Lantion alapinta on sinisen istuimen yläpinnassa y=1002, polvet sen -Z-etureunassa. Jalat osoittavat jalkatuelle ja kädet ovat pään takana ennen elettä. Haukottelu säilyttää alavartalon. Nouse palauttaa lähtökorkeuden 11.6 s mennessä. |
| 4. Korkea istuin ja keskeytys | Nosta V1_Istuimen Y-arvoa Edit-tilassa 1 nastalla ja aja 9.7 s uudelleen; palauta sitten korkeus. Lisää testikohtauksen kopioon siirto 9.2 s:lle. | Lantio nousee saman verran. Kesken istuutumisen tehty siirto ei vedä hahmoa takaisin tuoliin seuraavilla ruuduilla. Testaa lisäksi `istu = true` ja Pisteet-kansion kohde: vanha korkeuden käsittely säilyy. |
| 5. Leikkaukseen sidottu siirto | Vaihe1_Koe, 12.1 s ja 12.5 s; aja väli myös normaalinopeudella | 12.1 s hahmo on vielä tuolin luona. Vasta mustan siirtymän leikkaus siirtää hänet V1_Siirtoon. Kamera ja siirto toteutuvat samassa ruudussa. Vaihda testikopiossa `siirtyma` pois: siirto tapahtuu 12.2 s. |
| 5. Näkyvän siirron varoitus | Poista testikopion 12 s:n riviltä `leikkauksessa` | Tarkistus varoittaa 0,2 s välistä. Ajossa näkyvästä lähtö- tai tulopaikasta tulee lisäksi kuva-alan ja raycastin perusteella varoitus. Saman t:n riveillä kamera suoritetaan ensin riippumatta tiedostojärjestyksestä. |
| 6. Kamerageometria | Edit: T.tarkista("Vaihe1_Koe"); Play: 16–18 s | Kolmen testikameran ongelmat raportoidaan. Ryhmäkuva väistää ruskeaa seinää, päivittyy B:n kävellessä ja näyttää lopullisen ryhmän. Toista `sommittelu = "vasen"` sekä `seuraa = false`; jälkimmäinen lukitsee kuvan. |
| 7. Katse taakse | Vaihe1_Koe, 0–5 s | Takana oleva kohde aiheuttaa yhden ajonaikaisen katsevaroituksen. Katse rajoittuu noin 110°:een; kaula ei yritä täyttä 180° käännöstä. Kaanny kohteeseen sallii normaalin katseen. |
| 8. Irrotus ja valo | Vaihe1_Koe, 13.5 / 14.5 s; sitten R | Lamppu on kädessä ja valaisee. Irrotus piilottaa lampun ja sammuttaa valon; hahmo pysyy näkyvissä. R palauttaa lampun. Testaa kopiossa myös pelkkä valo=false (esine näkyy) sekä pelkkä irrota=true (aiempi toiminta). |

Nivelkulman voi lukea pysäytetystä ajosta ilman Elokuva-requirea:

```lua
local m = workspace.Hahmot.V1_A
for _, nimi in ipairs({ "Waist", "Neck" }) do
	local j = m:FindFirstChild(nimi, true)
	local _, a = j.Transform:ToAxisAngle()
	print(nimi, math.deg(a))
end
```

Suorita lopuksi muuttamattomat **Mall** (4–11 s, 14.55 s, ryhmäkuvat), **Umpisuoli** (3.5 s, 6.5–8.8 s, 15.02 s) sekä **Demo_Elokuva4** (2.6 s, 17.7–17.8 s). Testaa R myös kesken siirtymän ja istuutumisen. Visuaalinen hyväksyntä tehdään Studiossa.

Testin jälkeen Stop ja valitse alkuperäinen kohtaus takaisin T.valitse-komennolla. Testiosat ovat nimillä V1_* ja erillinen kohtaus on Vaihe1_Koe; ne voi poistaa testauksen jälkeen.
