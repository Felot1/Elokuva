# Elokuva v4 – Roblox-kohtaustyökalu

Luau-koodi, joka ajaa Roblox Studiossa kohtauksia aikajanalta YouTube Shorts -videoita varten (pystykuva 9:16, videot englanniksi). Omistaja puhuu suomea: vastaa ja kirjoita commit-viestit ja PR-kuvaukset suomeksi. Koodin tunnisteet ovat suomea ilman ääkkösiä (`kaanny`, `aani`).

**Lue ensin `docs/KAYTTO.md`**: se kuvaa kohtaustiedostojen kaikki avaimet, poosit, ilmeet, kombot ja Tyokalut-apurit.

**Tarinavideoiden pysyvä lähdekartta:** kun käyttäjä pyytää
FoxBlox-/PurpleHat-tyylistä käsikirjoitusta tai antaa MP3:n, lue myös
`docs/TARINAKERRONTA_TYONKULKU.md` (mitkä lähteet, missä järjestyksessä,
ääniaikaleimat, kuvakohteet, Studio-testit) ja
`docs/TARINAKERRONTA_JATKOSUUNNITELMA_20261013.md` (vaiheittainen eteneminen).
`docs/TARINAKERRONTA_TYYLIOPAS_20261013.md` toimii omana käsikirjoitus-
ja kuvausmuistilistana, vaikka käyttäjän tutkimusliite ei olisi enää näkyvissä.
Nämä täydentävät `CLAUDE.md`- ja `KAYTTO.md`-ohjeita, eivät syrjäytä niitä.

## Rakenne (repo → Studio)

| Tiedosto | Studiossa | Sisältö |
|---|---|---|
| `src/ReplicatedStorage/Elokuva/init.luau` | ReplicatedStorage.Elokuva | Ydin: kohtauskello, tweenit, aikajana, jakelija, tarkistus |
| `…/Elokuva/Kirjasto.luau` | Elokuva.Kirjasto | KAIKKI nimetty data: poosit, eleet, ilmeet, äänet, filtterit, tekstityylit, reaktiot, partikkelit, kombot |
| `…/Elokuva/Ruutu.luau` | Elokuva.Ruutu | UI: tekstit, otsikot, kuplat, emojit, häivytykset |
| `…/Elokuva/Kamera.luau` | Elokuva.Kamera | Kameraosat, hahmoon suhteutettu kamera, zoomit, siirtymät |
| `…/Elokuva/Keho.luau` | Elokuva.Keho | Liike, fysiikka, rekvisiitta, joukot |
| `…/Elokuva/Ilmaisu.luau` | Elokuva.Ilmaisu | Poosit, IK, eleet, katse, ilmeet |
| `…/Elokuva/Efektit.luau`, `Aani.luau`, `Lavaste.luau` | Elokuva.* | Efektit/filtterit/sää, äänet/musiikki, lavasteosat/kyltit/valot |
| `…/Elokuva/Tyokalut.luau` | Elokuva.Tyokalut | Edit-tilan apurit (rakentaja, tarkista, yhteenveto); ei ladata pelissä |
| `src/ReplicatedStorage/Kohtaukset/*.luau` | ReplicatedStorage.Kohtaukset | Kohtaustiedostot, yksi per video. `Demo_Elokuva4` = esimerkki kaikista ominaisuuksista |
| `src/StarterPlayerScripts/Ohjaaja.client.luau` | StarterPlayer.StarterPlayerScripts.Ohjaaja | Käynnistää valitun kohtauksen (`local KOHTAUS = "Nimi"`) |

`default.project.json` on Rojo-projekti (valinnainen live-synkronointi).

## Arkkitehtuuri

- `C` on jaettu konteksti. Ydin lataa lapsimoduulit järjestyksessä `Kirjasto, Ruutu, Kamera, Keho, Ilmaisu, Efektit, Aani, Lavaste` ja kutsuu `mod.init(C)`. Kirjasto on `C.K`, muut `C.<Nimi>`.
- **Uusi kohtausavain** rekisteröidään moduulin `init`issä:
  - ylätason rivi: `C.rekisteroi(avaimet, function(ev, id, onLisa) … end, { lisa = true?, prio = n? })`
  - hahmorivi: `C.rekisteroiHahmo(avaimet, function(m, ev, id, i, maara, onLisa) … end, opt)`
  - `lisa = true` = saa kulkea toisen toiminnon mukana samalla rivillä (kuten `aani`, `ilme`).
  - Rekisteröinti tekee avaimesta tunnetun. Pelkät parametriavaimet (esim. `kesto`) ilmoitetaan `C.parametrit({...})`, muuten `E.tarkista` hylkää ne kirjoitusvirheinä.
  - Nimettyjen arvojen (poosi, ilme, kombo…) tarkistus: `C.tarkistaja(function(ev, v) … v("virheteksti") end)`.
- **Aika**: käytä `C.tween`, `C.viive(s, fn, reaali)`, `C.odota(s, reaali)`, `C.aika()`. Ne noudattavat kohtauskelloa (hidastus, pysäytys, pikakelaus, `alku`). UI-kestot ovat reaaliaikaa (`reaali = true`). Älä käytä `task.wait`ia tai TweenServiceä suoraan kohtausajassa.
- **Uudelleenkäynnistys (R)**: pitkissä toiminnoissa tarkista `if id ~= C.ajoId then return end`. Tila nollataan koukussa `C.kun("palauta", fn)`. Muut koukut: `paivitys`, `kamera`, `esisim`, `jalkisim`, `valmistele`, `aloita`, `skaala`.
- Kombot (`Kirjasto.KOMBOT`) avataan riveiksi ennen ajoa, parametrit muodossa `"$nimi|oletus"`.

## Säännöt

- **Parannuslista:** kesken videon huomattu vika korjataan heti siihen videoon (kiertotie kohtauksessa), mutta työkalun varsinainen syy kirjataan listaan, jotta se voidaan myöhemmin korjata työkalusta eikä toistu. Kirjaa myös kaikki videon teossa syntyvät parannusideat (puuttuvat eleet, hitaat työvaiheet, toistuva käsityö), vaikka mitään ei olisi rikki. Kun videon teossa tai testauksessa huomataan työkalun vika tai parannusidea, jota ei korjata heti, lisää se tiedostoon `docs/PARANNUSLISTA.md` (päivämäärä, prioriteetti, toisto/mittaus, ehdotus). Kun omistaja kysyy, miten työkalua parannetaan, aloita tästä listasta. Siirrä korjatut kohdat Korjatut-osioon vasta Studio-testin jälkeen.

- **Robloxia ei voi ajaa pilvessä.** Omistaja testaa Studiossa. Aja ennen committia `bash tools/tarkista_syntaksi.sh` (luau-compile; tarkistaa vain syntaksin).
- Vanhojen kohtausten (`Kohtaukset/`) on toimittava edelleen: älä poista tai nimeä uudelleen olemassa olevia avaimia, poosien nimiä tai oletusarvoja. Tarkista käyttö `grep`illä.
- Älä muokkaa valmiita kohtaustiedostoja ominaisuustyössä. Poikkeus: lisää uudesta ominaisuudesta esimerkkirivi `Demo_Elokuva4.luau`:hun.
- Vain Robloxin omia API:ja, ei ulkoisia kirjastoja eikä HttpServiceä. Äänet ja assetit: vain lisenssiturvallisia (Robloxin omia).
- Pidä muutokset kohdennettuina ja nykyisen tyylin mukaisina (tabulaattorisisennys, suomenkieliset nimet, lyhyet kommentit). Älä muotoile kokonaisia tiedostoja uudelleen.
- Jokainen uusi ominaisuus: päivitä `docs/KAYTTO.md` (avain, parametrit, esimerkki) ja kirjoita PR-kuvaukseen **testiohje**, eli mitä omistajan pitää kokeilla Studiossa ja mitä sen pitäisi näyttää.
- Työskentele haarassa ja avaa PR. Omistaja yhdistää sen testauksen jälkeen.

## Synkronointi Studion kanssa

- Studio → repo: Studiossa ServerStorage.Elokuva_vienti tallennetaan `.rbxmx`-tiedostoksi, sitten `python3 tools/rbxmx_tiedostoiksi.py <tiedosto>` ja commit.
- Repo → Studio: Claude kirjoittaa muuttuneet tiedostot Studio-yhteyden kautta skriptien `Source`-kenttään.
- Eroavat skriptit löytyvät vertaamalla tulosteita: `python3 tools/tarkistussummat.py` (repo) ja `tools/tarkistussummat.luau` (ajetaan Studiossa).
