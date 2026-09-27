# Elokuva v4 – Roblox-kohtaustyökalu

Luau-koodi, joka ajaa Roblox Studiossa kohtauksia aikajanalta YouTube Shorts -videoita varten (pystykuva 9:16, videot englanniksi). Omistaja puhuu suomea: vastaa ja kirjoita commit-viestit ja PR-kuvaukset suomeksi. Koodin tunnisteet ovat suomea ilman ääkkösiä (`kaanny`, `aani`).

**Lue ensin `docs/KAYTTO.md`**: se kuvaa kohtaustiedostojen kaikki avaimet, poosit, ilmeet, kombot ja Tyokalut-apurit. Käsikirjoituksen ja tyylin taustatutkimus: `docs/TYYLIOPAS.md` (lue vain tarvittaessa).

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
| `…/Elokuva/Lavasteet.luau` | Elokuva.Lavasteet | Valmiit lavasteet yhdellä kutsulla (`T.valmisLavaste`), valaistukset; Edit-tila, ei ladata pelissä |
| `…/Elokuva/Kansikuva.luau` | Elokuva.Kansikuva | Thumbnail-generaattori: paras reaktiohetki, lavastus, tausta, teksti, nuoli/ympyrä (`asetukset.kansikuva`) |
| `…/Elokuva/Tyokalut.luau` | Elokuva.Tyokalut | Edit-tilan apurit (rakentaja, tarkista, yhteenveto); ei ladata pelissä |
| `src/ReplicatedStorage/Kohtaukset/*.luau` | ReplicatedStorage.Kohtaukset | Kohtaustiedostot, yksi per video. `Demo_Elokuva4` = esimerkki kaikista ominaisuuksista |
| `src/StarterPlayerScripts/Ohjaaja.client.luau` | StarterPlayer.StarterPlayerScripts.Ohjaaja | Käynnistää valitun kohtauksen (`local KOHTAUS = "Nimi"`) |

`default.project.json` on Rojo-projekti (valinnainen live-synkronointi).

## Arkkitehtuuri

- `C` on jaettu konteksti. Ydin lataa lapsimoduulit järjestyksessä `Kirjasto, Ruutu, Kamera, Keho, Ilmaisu, Efektit, Aani, Lavaste, Kansikuva` ja kutsuu `mod.init(C)`. Kirjasto on `C.K`, muut `C.<Nimi>`.
- Moduuli voi ajaa rivin suoraan `C.suoritaRivi(ev, id)` ja lisätä kohtaukseen rivejä `C.lisaRivit(fn(kohtaus, lista))` (esim. `asetukset.kansikuva` videon loppuun).
- Animaation laatutaso: `C.laatu()` (asetukset.laatu, oletus 1) ja `C.elavyys()`. Uudet visuaaliset muutokset olemassa olevaan käytökseen tehdään `laatu >= 2` -ehdolla, jotta vanhat kohtaukset näyttävät samalta.
- **Uusi kohtausavain** rekisteröidään moduulin `init`issä:
  - ylätason rivi: `C.rekisteroi(avaimet, function(ev, id, onLisa) … end, { lisa = true?, prio = n? })`
  - hahmorivi: `C.rekisteroiHahmo(avaimet, function(m, ev, id, i, maara, onLisa) … end, opt)`
  - `lisa = true` = saa kulkea toisen toiminnon mukana samalla rivillä (kuten `aani`, `ilme`).
  - Rekisteröinti tekee avaimesta tunnetun. Pelkät parametriavaimet (esim. `kesto`) ilmoitetaan `C.parametrit({...})`, muuten `E.tarkista` hylkää ne kirjoitusvirheinä.
  - Nimettyjen arvojen (poosi, ilme, kombo…) tarkistus: `C.tarkistaja(function(ev, v) … v("virheteksti") end)`.
- **Aika**: käytä `C.tween`, `C.viive(s, fn, reaali)`, `C.odota(s, reaali)`, `C.aika()`. Ne noudattavat kohtauskelloa (hidastus, pysäytys, pikakelaus, `alku`). UI-kestot ovat reaaliaikaa (`reaali = true`). Älä käytä `task.wait`ia tai TweenServiceä suoraan kohtausajassa.
- **Uudelleenkäynnistys (R)**: pitkissä toiminnoissa tarkista `if id ~= C.ajoId then return end`. Tila nollataan koukussa `C.kun("palauta", fn)`. Muut koukut: `paivitys`, `kamera`, `esisim`, `jalkisim`, `valmistele`, `aloita`, `skaala`, `esilataa` (saa odottaa ennen ajon alkua, esim. TTS-lataus; `fn(kohtaus, as, id)`).
- Kombot (`Kirjasto.KOMBOT`) avataan riveiksi ennen ajoa, parametrit muodossa `"$nimi|oletus"`.
- **Ajoitus**: `C.laajenna` ratkaisee ensin suhteelliset ajat (`C.ratkaiseAjat`: `t = "+0.5"`, `jalkeen`) ja avaa sitten kombot. Repliikin kesto tulee `C.puheKesto(ev)`:stä (Aani: TTS:n oikea pituus tai tavuarvio). Lue rivien ajat `C.laajenna`n tai `C.ratkaiseAjat`in kautta, älä suoraan `kohtaus.tapahtumat`ista.

## Säännöt

- **Robloxia ei voi ajaa pilvessä.** Omistaja testaa Studiossa. Aja ennen committia `bash tools/tarkista_syntaksi.sh` (luau-compile; tarkistaa vain syntaksin) ja `bash tools/tarkista_kirjasto.sh` (Kirjaston ristiviittaukset: eleiden poosit, kombot, ilmeiden FACS-nimet) sekä `bash tools/testit.sh` (ydin ja moduulit Roblox-tyngillä: ajoitus, TTS-äänet, avainten tarkistus, kaikki kohtaukset ja kombot, kameran laskenta oikealla Vector3/CFrame-matematiikalla `tools/roblox_mat.luau`, lavasteapurit ja pohjat kevyellä Instance-mallilla; lisää testi uudelle logiikalle). Robloxista riippumatonta logiikkaa voi testata `~/.cache/luau/luau`-tulkilla.
- Vanhojen kohtausten (`Kohtaukset/`) on toimittava edelleen: älä poista tai nimeä uudelleen olemassa olevia avaimia, poosien nimiä tai oletusarvoja. Tarkista käyttö `grep`illä.
- Älä muokkaa valmiita kohtaustiedostoja ominaisuustyössä. Poikkeus: lisää uudesta ominaisuudesta esimerkkirivi `Demo_Elokuva4.luau`:hun.
- Vain Robloxin omia API:ja, ei ulkoisia kirjastoja eikä HttpServiceä. Äänet ja assetit: vain lisenssiturvallisia (Robloxin omia).
- Pidä muutokset kohdennettuina ja nykyisen tyylin mukaisina (tabulaattorisisennys, suomenkieliset nimet, lyhyet kommentit). Älä muotoile kokonaisia tiedostoja uudelleen.
- Jokainen uusi ominaisuus: päivitä `docs/KAYTTO.md` (avain, parametrit, esimerkki) ja kirjoita PR-kuvaukseen **testiohje**, eli mitä omistajan pitää kokeilla Studiossa ja mitä sen pitäisi näyttää.
- Työskentele haarassa ja avaa PR. Omistaja yhdistää sen testauksen jälkeen.

## Synkronointi Studion kanssa

- Studio → repo: Studiossa ServerStorage.Elokuva_vienti tallennetaan `.rbxmx`-tiedostoksi, sitten `python3 tools/rbxmx_tiedostoiksi.py <tiedosto>` ja commit.
- Repo → Studio: `python3 tools/tiedostot_rbxmx.py --ulos Elokuva_tuonti.rbxmx` → Studiossa ServerStorage > Import Roblox Model → Claude kopioi Source-kentät oikeisiin skripteihin ja poistaa tuontikansion. Pienet muutokset voi kirjoittaa suoraan Studio-yhteyden kautta.
- Eroavat skriptit löytyvät vertaamalla tulosteita: `python3 tools/tarkistussummat.py` (repo) ja `tools/tarkistussummat.luau` (ajetaan Studiossa).
