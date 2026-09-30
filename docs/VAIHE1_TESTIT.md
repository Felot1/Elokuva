# Vaihe 1 – Studio-testit

Paikallisesti ajetaan ennen committia `bash tools/tarkista_syntaksi.sh` sekä `node tools/testaa_ajoitus.mjs /polku/luau` ja `node tools/testaa_ajoitus.mjs /polku/luau turvarajat`. Jälkimmäinen ajaa oikeaa ydinkoodia ja Kirjastoa palvelujen testituplilla: se tarkistaa kombot, ajoituksen, leikkausta odottavat siirrot ja uudelleenkäynnistyksen. Se ei simuloi Robloxin geometriaa, Animatorin toimintaa tai renderöintiä. Alla olevat Studio-testit on ajettava erikseen.

## Valmistelu

1. Synkronoi PR:n Elokuva-moduulit Studioon. Pidä vanhat kohtaukset ennallaan.
2. Aja Edit-tilan Command Barissa tiedoston `tools/vaihe1_testilavaste.luau` sisältö. Se luo `Vaihe1_Koe`-kohtauksen, kaksi R15-hahmon kopiota ja testiosat korkeudelle 1000. Nykyisiä hahmoja ei siirretä. Tarvitaan vähintään yksi R15-hahmo Hahmot-kansiossa, mieluiten Kettu dynaamisella päällä.
3. Valitse kohtaus Edit-tilassa: `require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone()).valitse("Vaihe1_Koe")`. Paina Play.
4. Testin virheelliset kameraosat kuuluvat erilliseen `Vaihe1_Kamerat`-tarkistuskohtaukseen. `T.tarkista("Vaihe1_Koe")` ei saa varoittaa niistä. `T.tarkista("Vaihe1_Kamerat")` varoittaa `V1_Sisalla`, `V1_Lahella`, `V1_KatonYlla` ja lievästi `V1_Lasissa`. Edit-tarkistus ei varoita takana olevasta katsekohteesta.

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
| 1. Varmuusraja | Vaihe1_Koe, 19–20 s | Tarkoituksellinen 150° vartalopoosi rajautuu 100 asteeseen samaan suuntaan, ei nollaan. Outputissa yksi 100°-rajan varoitus niveltä kohden, ei jokaiselta ruudulta. R sallii uuden varoituksen uudessa ajossa. |
| 2. Kombon lisät | Vaihe1_Koe, 3.3 s; Umpisuoli, 3.7 s ja 15.2 s | Shokki-ilme näkyy, dynaamisen pään FaceControls.JawDrop on yli 0. Testikohtauksessa myös ! ja ding; vineboom toimii samalla. Umpisuolen rivejä ei tarvitse erotella. |
| 3. Istumapohja | Vaihe1_Koe, 5.5 / 6.5 / 8.3 / 8.9 s | Ensin istuu_nojaa, sitten haukottelu. Lonkat/polvet pysyvät istuvina. Poosi=false palauttaa istumapohjan; pohja=false vapauttaa sen. Testaa myös vaihtamalla 8.5 s:n rivi kävelyksi tai juoksuksi: jalat vapautuvat. |
| 4. Istuimen pinta | Vaihe1_Koe, 9.7 ja 10.5 s | Lantion alapinta on sinisen istuimen yläpinnassa y=1002, polvet sen -Z-etureunassa. Jalat osoittavat jalkatuelle ja kädet ovat pään takana ennen elettä. Haukottelu säilyttää alavartalon. Nouse palauttaa lähtökorkeuden 11.6 s mennessä. |
| 4. Korkea istuin ja keskeytys | Nosta V1_Istuimen Y-arvoa Edit-tilassa 1 nastalla ja aja 9.7 s uudelleen; palauta sitten korkeus. Lisää testikohtauksen kopioon siirto 9.2 s:lle. | Lantio nousee saman verran. Kesken istuutumisen tehty siirto ei vedä hahmoa takaisin tuoliin seuraavilla ruuduilla. Testaa lisäksi `istu = true` ja Pisteet-kansion kohde: vanha korkeuden käsittely säilyy. |
| 5. Leikkaukseen sidottu siirto | Vaihe1_Koe, 12.1 s ja 12.5 s; aja väli myös normaalinopeudella | 12.1 s hahmo on vielä tuolin luona. Vasta mustan siirtymän leikkaus siirtää hänet V1_Siirtoon. Kamera ja siirto toteutuvat samassa ruudussa. Vaihda testikopiossa `siirtyma` pois: siirto tapahtuu 12.2 s. |
| 5. Näkyvän siirron varoitus | Poista testikopion 12 s:n riviltä `leikkauksessa` | Tarkistus varoittaa 0,2 s välistä. Ajossa näkyvästä lähtö- tai tulopaikasta tulee lisäksi kuva-alan ja raycastin perusteella varoitus. Saman t:n riveillä kamera suoritetaan ensin riippumatta tiedostojärjestyksestä. |
| 6. Kamerageometria | Edit: T.tarkista("Vaihe1_Koe"); Play: 16–18 s | Vain Vaihe1_Kamerat-kohtauksen neljän käytetyn testikameran ongelmat raportoidaan. Ryhmäkuva väistää ruskeaa seinää, päivittyy B:n kävellessä ja näyttää lopullisen ryhmän. Toista `sommittelu = "vasen"` sekä `seuraa = false`; jälkimmäinen lukitsee kuvan. |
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

Testin jälkeen Stop ja valitse alkuperäinen kohtaus takaisin T.valitse-komennolla. Testiosat ovat nimillä V1_* ja erilliset kohtaukset ovat Vaihe1_Koe sekä Vaihe1_Kamerat; ne voi poistaa testauksen jälkeen.

## Studio-palautteen uusintatesti (PR #6)

### Toinen Studio-kierros (30.9.)

| Korjaus | Kohtaus ja aika | Odotettu mittaus |
|---|---|---|
| Kääntymisen päänjohto | Vaihe1_Koe 21–22 s; Mall 2.45 s alkava kaanny + katse | Mittaa Neck.Transform:ToAxisAngle() jokaisessa PostSimulation-ruudussa: aktiivisen kaanny-tweenin aikana enintään 60.1°. Ei 110° piikkiä eikä palautusta nollaan. Käännöksen jälkeen tavallinen katse toimii edelleen. |
| Piilotettu esine | C_Jatkuvuus 8–9 s (C-haara), erityisesti 8.7 s; vaihtoehtoisesti Vaihe1_Koe 14.5 s jälkeen siirrä testikopiossa V1_A piilotetun lampun kohdalle | Lampun LocalTransparencyModifier=1, eikä lampusta tule sisällä-varoitusta. Toista näkyvällä lampulla samassa paikassa: varoituksen tulee palata. R palauttaa näkyvyyden. |

Paikallinen syntaksitesti ei mittaa moottorin nivelkulmia tai törmäyksiä; yllä olevat mittaukset tehdään Client-ajossa Studiossa.

Aiempi PR-versio testattiin käyttäjän Studio-yhteydellä: alkuperäiset korjaukset 1–5 ja 8 toimivat. Alla olevat jatkokorjaukset vaativat uuden Studio-ajon. Paikalliset palvelutuplat eivät korvaa näitä kuvia.

Aja päivitetty testilavasteskripti Edit-tilassa uudelleen. Se päivittää V1-lavasteen ja kirjoittaa testikohtaukset uudelleen; säilytä omat testimuunnokset eri nimellä. V1_Leikkaus siirtyy kohtaan (-6,1005,-5), seinän ulkopuolelle. Tuotantokohtauksia ei muuteta.

| Havainto | Kohtaus / aika / toimenpide | Odotettu tulos |
|---|---|---|
| Ryhmäkuva lattian alla | Vaihe1_Koe 16–17.4 s, normaalinopeus ja pysäytys 17.4 s | CurrentCamera.CFrame.Position.Y >= 1000.5 jokaisessa ruudussa; ryhmä näkyy, ei mustaa kuvaa eikä Kamera-assertia. Toista sommittelu="vasen" ja kameraan ajo/liuku. |
| Varakuva | Testikohtauksen kopio: t=18 kamera V1_Sisalla, t=18.5 kamera V1_Leikkaus | Osan sisällä oleva kamera hylätään. Kuva säilyy edellisessä toimivassa CFramessa ja vaihtuu taas kelvolliseen kameraan. |
| Katse ja kääntyminen | Mall 2.45–3.2 s sekä Vaihe1_Koe 21–22 s | Pää seuraa kääntymistä tasaisesti. Ei Neck-palautusvaroitusta eikä nollaan nykäisyä. |
| Kulmaraja | Vaihe1_Koe pysäytys 19.5 s, tulosta Waist.Transform:ToAxisAngle() | Kulma noin 100°, suunta sama kuin 150° poosissa; yksi rajausvaroitus. |
| Väärät Edit-hälytykset | T.tarkista("Mall") ja T.tarkista("Vaihe1_Koe") | Ei alkuasennon takakatsomisvaroituksia eikä käyttämättömien V1-kameroiden havaintoja. Kamerageometrian ja siirtoajoituksen havainnot ovat VAROITUKSIA, eivät ohitettavia rivejä. |
| Peitetty siirto | Mall 8.72–9.1 s; koekohtaus: häivytys mustaan t=0.5/kesto=0.1, siirto t=1, kamera t=1.2 | Ei siirtoajoituksen varoitusta peitetystä siirrosta. Toista valkoiseen sekä jo käynnissä olevalla musta/valahdys-siirtymällä. Pelkkä vasta myöhemmin alkava siirtymä ei vaimenna varoitusta. |
| Virhe vs varoitus | Testikopioon t=22.5, kamera="V1_Leikkaus", kirjoitusvirhe=true; lisäksi kamerarivi ilman t:tä | Kaksi VIRHE-havaintoa ja nämä rivit todella ohitetaan. Kelvolliset rivit ja varoituksen saaneet rivit ajetaan. |
| Istuimen läpikulkuvaroitus | Mall 4.1–5 s ja Vaihe1_Koe 9.1–10.8 s, asetukset.valvonta=true | Ei istuinosan väärää läpikulkuilmoitusta liikkeen aikana tai istumisen asetuttua. Erillinen seinä vartalon sisällä ilmoitetaan edelleen. |
| Lasi | Edit: T.tarkista("Vaihe1_Kamerat") | V1_Lasissa saa lievän läpinäkyvyyshuomion, ei kiinteän esteen ilmoitusta. V1_Sisalla raportoi betonin. |
| Edit-apuosa | Tarkista edellinen kahdesti; katso CurrentCamera Explorerissa | ElokuvaKamerakysely-osaa ei jää tarkistuksen jälkeen. Vanhan version jättämä samanniminen osa siivotaan moduulin alustuksessa. |
| Istuimen polku | Vaihe1_Koe 9.1–10.5 s käyttää V1_Lavaste/V1_Istuin. Luo kaksi mallia Tuoli_A ja Tuoli_B, kummassakin Istuin, ja vaihda testikopion kohteeksi Tuoli_B/Istuin | Oikea istuin valitaan samannimisistä osista. Puuttuva polku antaa VIRHEEN; yksittäinen vanha osanimi toimii edelleen. |

Kameran lattiarajaa voi mitata Client-Command Barissa ilman Elokuva-requirea:

~~~lua
local rs = game:GetService("RunService")
local alin = math.huge
local yhteys
yhteys = rs.RenderStepped:Connect(function()
    local t = workspace:GetAttribute("ElokuvaAika") or 0
    if t >= 16 and t <= 17.4 then alin = math.min(alin, workspace.CurrentCamera.CFrame.Y) end
    if t > 17.4 then print("Ryhmäkuvan alin Y:", alin); yhteys:Disconnect() end
end)
workspace:SetAttribute("ElokuvaUudelleen", os.clock())
~~~
