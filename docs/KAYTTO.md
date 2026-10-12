<!-- Kopio Studio-puolen Claude-taidosta (roblox-elokuva). Kohtaustiedostojen ja Tyokalut-apurien käyttöohje. Pidä ajan tasalla, kun lisäät ominaisuuksia. -->


# Roblox Elokuva v4 – kohtaukset ja lavasteet

## Tarinakerronta: puhuja, insertti, meemikasvot ja sivulliset (2026-10-13)

**Toteutushaarassa `parannus/tarinakerronta`; odottaa omistajan Studio-testiä.**
Näitä uusia avaimia käytetään **vain erikseen valituissa riveissä**.
Vanhojen kohtauksien oletuksia ei ole muutettu. Tehtävän 30–60 sekunnin
Shorts-esimerkit, MP3:n käsittely ja kuvallinen hyväksyntä:
`docs/TARINAKERRONTA_TYONKULKU.md`; järjestyksellinen jatko:
`docs/TARINAKERRONTA_JATKOSUUNNITELMA_20261013.md`.

### 1. Puhujallinen MP3, Audacity ja Vegas-SRT

```bash
python3 tools/aanen_sanat.py testi.mp3 'KETTU: I was driving|NAINEN: He hit me' --audacity m.txt --srt m.srt
python3 tools/aanen_sanat.py testi.mp3 'KETTU: I was driving|NAINEN: He hit me' --json
```

Jos tekstin alussa on **isoin kirjaimin** `PUHUJA:` ennen repliikkiä,
työkalu kirjoittaa Audacityn `alku<TAB>loppu<TAB>Puhuja|teksti` ja
JSON-repliikille `puhuja`-kentän. Ilman etuliitettä puhujaa ei ole
eikä nykyinen teksti-/label-työnkulku muutu. `--srt TIEDOSTO`
tekee 2–3 sanan lohkot, joiden ajat jakautuvat **tasaisesti repliikin
ajalle**, eivät todellisen sanan tarkkaan aloituskohtaan. Kuuntele ja
tarkista automaattiset rajat Audacityssä ja Vegasissa.

Roblox Editissä:

```lua
local merkit = T.tuoMerkit("0\t1.5\tKettu|I was driving\n1.5\t2.5\tNainen|He hit me")
local runko = T.runko(merkit, {
    hahmo = "Kettu", kertoja = "Kettu",
    kohteet = { she = "Nainen", woman = "Nainen", cop = "Poliisi", dent = "Lommo" },
})
-- runko sisältää kamera-/suu-/ilmerivit MP3:n merkeissä.
```

`T.runko` ja `A.runko` valitsevat kameran kuvakohteen järjestyksessä:
**merkin hahmopuhuja**, sitten **ensimmäisen kokonaisen asiasanan
`opt.kohteet`-osuma**, lopuksi `opt.hahmo` (Kettu).
Kohteet-taulukon avaimet kirjoitetaan pienillä kirjaimilla.
Jos kohde on oikea BasePart/Model-esine, rungossa on `rajaus="insertti"`.
Kertoja `opt.kertoja` on oletuksena Kettu; hänen puheeseensa ei
lisätä suu-riviä, ellei `kertojaSuu=true`. Muut hahmot saavat
`suu=loppu-alku`-rivin omana `@merkki`-ajanhetkenään.
`opt.ilmeet=false` estää automaattiset ilmeet;
Kirjaston `AJOITUSSANAT.ilmeet` tunnistaa:
`angrily→raivo, angry→vihainen, confidently→omahyvainen,
shocked→shokki, scared→pelko, laughed→naurava,
confused→hammentynyt, smiled→virne`.
`opt.kohteet` ja `puhuja` ovat opt-in: ilman niitä tulos on sama
kuin aiemmassa versiossa. `opt.kameraliike=false` säilyttää vanhan
kameran muodon. Äänien ElevenLabs-toteutuksen tekee käyttäjä omissa
MP3-tiedostoissaan.

### 2. Esineinsertti, kuvakohteet ja laaja lähikuva

```lua
{ t = 5.2, kamera = { kohde = "Lommo", rajaus = "insertti" }, kuvakohteet = { "Lommo" } },
{ t = 6.5, kamera = { kohde = "Kettu", rajaus = "lahi", kulma = "laaja" } },
```

`kamera.kohde` ja `kuvakohteet` sallivat oikeat `BasePart`-
sekä `Model`-kohteet; Modelin kuvakoko perustuu `GetBoundingBox`-
mittoihin. `insertti` pyrkii näyttämään esineen noin **60 % kuvan
9:16-leveydestä**, hieman yläviistosta ja kevyellä syväterävyydellä.
Tuntematon nimi aiheuttaa `E.tarkista`-virheen eikä enää hiljaista
väärää kamerakohdetta. Kuvatarkastus raportoi esineen nimellä,
eikä väitä päähahmon puuttuvan silloin, kun kuvakohde on osa.
`kulma="laaja"` on **uusi FOV 95° -hahmokuva**. Rajaus `lahi` tai
`puoli` säilyy leveämmän FOV:n etäisyyttä muuttamalla, ja kamera
on noin rinnan korkeudella. Molemmat ovat valinnaisia.

### 3. Nimetyt meemikasvot, ilme ja punastuminen

`Kirjasto.KASVOT = {}` on tarkoituksella tyhjä. **Omistaja täyttää
vain omat, käyttöoikeudeltaan sopivat** asset-ID:t, esimerkiksi
`KASVOT.shokki = 123` (123 on vain havainnollistava numero).
Todellista ääni-/kuva-assetia ei tehdä siitä automaattisesti.

```lua
{ t = 8.0, hahmo = "Kettu", kasvot = "shokki" },
{ t = 8.2, hahmo = "Nainen", ilme = "raivo", punastu = 1, kesto = 0.8 },
{ t = 9.2, hahmo = "Nainen", punastu = false },
```

`kasvot="nimi"` hakee ID:n `KASVOT`-taulukosta,
tuntematon nimi antaa `VIRHE`. Vanha numero- ja
`rbxassetid://...`-arvo toimii ennallaan. `ilme="shokki"` vaihtaa
klassisen (ei FaceControls-dynaamista) pään nimettyyn tarraan, jos
`KASVOT.shokki` on asetettu; hahmon oma `ElokuvaIlmeet`-kartta
toimii edelleen. `punastu=0..1` värjää pään hetkeksi kohti
`Color3.fromRGB(255,70,60)`, `kesto` oletuksena 0.8 sekuntia,
ja palauttaa alkuperäisen värin. `punastu=false` palauttaa heti.
Kaikki poistetaan/palautetaan myös kohtauksen `palauta`-koukussa.

### 4. Vakioroolit ja sivullisten reaktiot

`Kirjasto.ROOLIT` saa `vastapuoli`, `poliisi`, `lapsi`,
`sivullinen`, joiden vastaavat R15-pohjat pitää lisätä
`ServerStorage.Hahmopohjat`-kansioon nimillä Vastapuoli,
Poliisi, Lapsi ja Sivullinen. Puuttuvan pohjan virhe kertoo nimen
ja täsmällisen sijoituspaikan. Älä arvaa hahmon asset-ID:tä.

```lua
-- Editissä: T.hahmoLavasteeseen("Nainen","vastapuoli")
{ t = 12.0, sivulliset = { "S1", "S2" }, reagoi = "nauraa", kesto = 1.2 },
{ t = 13.4, sivulliset = "Ryhma", reagoi = "kuvaa", kesto = 1 },
```

`sivulliset` hyväksyy hahmojen nimilistan tai Model/Folder-
ryhmän, jonka lapset ovat oikeita hahmoja. `reagoi` on
`nauraa|henkaisee|taputtaa|kuvaa`; jokainen viivästyy
satunnaisesti **0–0.25 sekuntia** ja saa sopivan ilmeen sekä eleen.
`kuvaa` käyttää puhelinta, jos sellainen on jo rekvisiittana;
ilman puhelinta ei luoda näkymätöntä puhelinta.
`siemen=42` voidaan antaa toistettavia reaktioita varten.
`T.aanilista` ehdottaa vastaavasti `crowd laughing`,
`audience gasp`, `crowd clapping` tai `phone camera shutter`.

### 5. Teksti hahmon paidassa

```lua
{ t = 19.0, hahmo = "Lapsi", paita = "Sorry ladies I have too much aura", vari = "valkoinen", koko = 56 },
{ t = 21.0, hahmo = "Lapsi", paita = false },
```

`paita` luo `UpperTorso`-/`Torso`-osan eteen `SurfaceGui`-
tekstin, jonka `LightInfluence=0`, `PixelsPerStud=200` (yli
vaaditun 150), oletusväri valkoinen ja `koko` on kirjasinkoon
yläraja (8–200). `paita=false` poistaa tämän tekstin. Kohtauksen
`palauta` myös poistaa sen. Tarkista tekstin luettavuus oikeasta
9:16-Studio-kuvasta.

**Demo:** `src/ReplicatedStorage/Kohtaukset/Demo_Elokuva4.luau` sisältää
yhden esimerkkirivin jokaisesta uudesta kentästä. Vanhojen kohtauksien
käyttö ilman näitä avaimia säilyy ennallaan.

## Kameramallit ja kuvarytmi (PR #23:n jatko; odottaa Studio-testiä)

`kameramalli = "nimi"` on **kamerarivin ylätason avain**. Kirjasto avaa
`Kirjasto.KAMERAMALLIT`-reseptin ennen ajoa ja tarkistusta; rivin oma
`pushIn`, `pullOut`, `kesto`, `suunta` jne. voittaa reseptin arvon.
`huippu = true` merkitsee tärkeän otoksen kuvarytmin laadunvarmistukseen.
Tuntematon kameramalli ja puuttuva `$kohde` tuottavat `VIRHE`-raportin.

```lua
asetukset = { tyylipohja = "foxblox" } -- oletus; vanha scene ei tarvitse tätä
tapahtumat = {
	{ t=0, kamera={kohde="Kettu",rajaus="puoli"}, kameramalli="koukku" },
	{ t=1.4, kamera={kohde="Kettu",rajaus="lahi"}, kameramalli="tajuaa", huippu=true },
	{ t=3, kamera={kohde="Ovi",rajaus="laaja"}, kameramalli="paljastus", kesto=1.1 },
	{ t=4.6, kamera={kohde="Kettu",rajaus="puoli"}, kameramalli="huono_uutinen" },
}
```

| `Kirjasto.KAMERAMALLIT`-nimi | Ylätason resepti kamerariville |
|---|---|
| `koukku` | `pushIn=0.25, kesto=0.6, suunta="Out"` |
| `tajuaa` | `pushIn=0.2, kesto=0.8, suunta="Out"` |
| `paljastus` | `pullOut=0.4, kesto=0.7, suunta="Out"` |
| `kaari` | `kaariajo=25, kesto=1.5, suunta="InOut"` |
| `nosto` | `liike="nosto", kesto=1.0` |
| `huono_uutinen` | `dollyZoom=1.5, kohde="$kohde", kesto=1.0` |
| `vauhti` | `liike="sivuliuku", kesto=1.2` |
| `rauhallinen` | `drift=0.3` |
| `valvonta` | `drift=false` |

`$kohde` tarkoittaa rivin `kohde`-avainta, `kamera.kohde`-arvoa tai
`kuvakohteet[1]`-arvoa, tässä järjestyksessä. Esimerkiksi
`{t=6,kamera={kohde="Kettu",rajaus="lahi"},kameramalli="huono_uutinen"}`
tekee `dollyZoom`-liikkeen Kettua kohti. Ilman kohdetta tulee VIRHE.
`seuranta`, `whipPan` ja kameraosien kaarisiirrot vaativat tarvittaessa
omat kohteet, joten ne voi yhä kirjoittaa suoraan riville.

`Kirjasto.TYYLIPOHJAT.foxblox` asettaa vain kuvarytmin raportin rajat:
`liikeOsuus=0.5`, `samaRajausMax=2`, `staattinenMax=3.0`,
`koukku=2.0` sekuntia ja `lyhytMediaani=1.0` sekuntia. `asetukset.tyylipohja`
valitsee pohjan, oletus `foxblox`. **Tämä ei muuta kameran ajoa tai
vanhojen kohtausten animointia.**

`return T.tarkistaTeksti("Demo_Elokuva4")` näyttää
**KUVARYTMI**-yhteenvedon: otosten lukumäärä, mediaanikesto ja
tarkoituksellisten kameraliikkeiden osuus. `VAROITUS`-rivit koskevat
liian alhaista liikeosuutta, yli 3 s liikkumatonta otosta (paitsi
`drift=false`), yli kahta samaa rajausta, liikkumatonta alkukoukkua sekä
`huippu=true`-otosta, joka toistaa naapurin rajauksen tai ei liiku.
`INFO`-rivit ehdottavat huolehtimaan liian tiukasta `erlahi`-alusta,
puuttuvasta huippuhetkestä ja alle 1 s otosmediaanista. INFO ei kasvata
virhelukua eikä varoituslukua; aiempi erillinen 1,5 s -varoitus säilyy.
`drift`, `kameraElo`, `kasivara`, `heilunta` ja zoomi-isku eivät yksin
ole tarkoituksellista kameraliikettä. Myös kohdetta seuraavan otoksen
hahmon `kavele`/`juokse`/`hyppaa` lasketaan liikkeeksi.

`T.runko({{alku=0,loppu=1,teksti="I was scared"},
{alku=1,loppu=2,teksti="But then"},
{alku=2,loppu=3,teksti="I ran"}})` tuottaa kamerariveille
`koukku`, `paljastus` ja `vauhti`. Tunnesanat ehdottavat `tajuaa`-mallia,
muut vuorottelevat `kaari` / `rauhallinen`. Kolmas saman rajauksen kuva
muuttuu viereiseen kokoluokkaan. `T.runko(merkit,{kameraliike=false})`
palauttaa vanhan kamera-tekstin ja ajoituksen.

`T.aanilista("Demo_Elokuva4", {whooshEnnen=0.02})` antaa
`whipPan`-liikkeelle **whoosh, fast swish** -vihjeen, dollyZoomille
ja vertigolle **riser, tension swell**, pullOutille **reveal sting**.
Whoosh alkaa oletuksena 0,02 sekuntia ennen rivin muutosaikaa;
`whooshEnnen=0` säilyttää vanhan ajankohdan. Huomio kertoo
kuvan muutoksen ja whooshin huipun ajan (`t+kesto/2`).
`T.aanilista` ei soita ääniä eikä muuta 5-sarakkeista VEGAS-CSV:tä
(`aika_s;kesto_s;nimi;hakusana_en;huomio`). Todellinen kuuntelu ja
Studio-Playn kameraliikkeet vaativat omistajan testin.

Ohjaaja käynnistää kohtauksen oletuksena 2 sekuntia valmistelun jälkeen. `asetukset.automaattinen=false` jättää käynnistyksen R-näppäimelle; numero määrää viiveen sekunteina (0 = seuraava päivitys). Odotusaikana painettu R peruu vanhan automaattikäynnistyksen.

Käyttäjä tekee YouTube Shorts -videoita (9:16, englanniksi) Roblox-animaatioina. Studioon on asennettu Elokuva v4 -työkalu, joka ajaa kohtauksen aikajanalta. Puhu käyttäjälle suomea. Käyttäjä ei ole kokenut Studion käyttäjä: anna tarkat, lyhyet ohjeet. Tavoitetyyli: nopeat meemi-shortsit (lähikuvat, ilmeet, eleet, zoomit, efektit, äänet).

## Rakenne (älä asenna uudelleen, älä lue moduuleja turhaan)
- ReplicatedStorage > Elokuva (ydin: kello, tweenit, aikajana, jakelija, tarkistus) + lapsimoduulit:
  Kirjasto (KAIKKI nimetyt poosit, eleet, ilmeet, äänet, filtterit, tekstityylit, reaktiot, partikkelit, kombot – lisää uudet tänne),
  Ruutu (UI), Kamera, Keho (liike/fysiikka/rekvisiitta/joukot), Ilmaisu (poosit/IK/eleet/katse/ilmeet), Efektit, Aani, Lavaste, Tyokalut (Edit-apurit, ei ladata pelissä).
- Varmuuskopio vanhasta v3:sta: ServerStorage > Elokuva_v3_varmuuskopio. Esimerkkikohtaus kaikista ominaisuuksista: Kohtaukset > Demo_Elokuva4.
- ReplicatedStorage > Kohtaukset > <Nimi> (ModuleScript, yksi per video). StarterPlayerScripts > Ohjaaja (LocalScript): `local KOHTAUS = "Nimi"`; R tai workspace-attribuutti ElokuvaUudelleen = alusta.
- Workspace > Hahmot (R15, uniikit nimet), Kamerat (Partit, kamera katsoo LookVectorin suuntaan), Pisteet (Partit lattialla), lavastemallit, Rekvisiitta.
- ServerStorage > Hahmopohjat > Kettu (käyttäjän vakiohahmo). Arkistoidut lavasteet: ServerStorage > Video_<nimi>.
- Käyttö: Play → klikkaa pelinäkymää → R = kohtaus alusta. Nauhoitus OBS:llä 9:16-rajauksella.

## Työtapa (Roblox Studio MCP -työkalut)
1. `list_roblox_studios` → studio_id. `get_studio_state`: muokkaukset vain Edit-tilassa (`multi_edit` ei toimi Playssä).
2. Apurit (Edit, `execute_luau`): `local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())` (Clone ohittaa require-välimuistin).
3. Tutustu lavasteeseen halvalla: `return T.yhteenveto()` (hahmot, pisteet, kamerat sijainteineen).
4. Kohtaus: `multi_edit` (uusi: className ModuleScript, ensimmäinen old_string "") tai `T.kohtaus(nimi, [==[ ... ]==])`; sitten `T.valitse(nimi)` ja `return T.tarkistaTeksti(nimi)` → yksi teksti: virheet, varoitukset, pituus ja kaikki viestit (`T.tarkista` palauttaa useita arvoja, ja `execute_luau` näyttää vain ensimmäisen). Tarkistus huomaa kirjoitusvirheet (tuntematon avain/hahmo/poosi/ilme/kamera jne.) ja hahmorivin, jolla ei ole yhtään hahmotoimintoa (esim. `kaanna` → ehdottaa `kaanny`). Korjaa vain virheelliset rivit.
5. Testaa vain tarvittaessa: `start_stop_play` → Client-`execute_luau`: `workspace:SetAttribute("ElokuvaUudelleen", os.clock())` käynnistää alusta (odota että ElokuvaAika < 0.5). Varoitukset: kuuntele `LogService.MessageOut` ja palauta lista. Kuva tietystä hetkestä: `workspace:SetAttribute("ElokuvaHyppaa", t)` kelaa äänettömästi (tai taaksepäin: ajaa alusta) kohtaan t ja jäädyttää kuvan siihen; sitten `screen_capture`. Seuraava `ElokuvaHyppaa` siirtää toiseen hetkeen odottamatta, `ElokuvaJatka = true` jatkaa. Vanha tapa: `ElokuvaPysahdy = t` jäädyttää kohdassa t kun kohtaus ehtii sinne, `ElokuvaAika` = nykyinen aika. Lopuksi `start_stop_play` pois. (Client-execute_luau on eri VM kuin peli → ohjaa attribuuteilla, älä requirea Elokuvaa sieltä.)
6. Pyydä käyttäjää tallentamaan (Ctrl+S).
7. Varatapa, jos Studio-MCP puuttuu: computer use. Command Bar on monirivinen (Enter = uusi rivi, ajo Run-painikkeella): klikkaa → ctrl+a → ctrl+v → Run. Kirjoita koodi suoraan leikepöydälle (computer_write_clipboard), ei ensin tiedostoon. Skriptin sisältö: `game.ReplicatedStorage.Kohtaukset.Nimi.Source = [==[ ... ]==]`. Output: Window > Output.

## Kohtaustiedosto
```lua
return {
	asetukset = { pystyruutu = true, kellonaika = 12, valaistus = "aurinkoinen", aloitaMustasta = true, fov = 70, automaattinen = 2,
		idle = true, kasivara = 0.25, otsikko = "Caption <font color='#FF2B2B'>red</font>", otsikkotyyli = "tiktok",
		musiikki = nil, musiikkiVoimakkuus = 0.35, filtteri = nil, saa = nil, sumu = nil,
		rapytys = true, huulet = true, automaattitarkennus = true, alku = nil, pysahdy = nil, kelausnopeus = nil },
	tapahtumat = {
		{ t = 0, kamera = { kohde = "Kettu", rajaus = "puoli", kulma = "vino" } },
		{ t = 0.8, hahmo = "Kettu", poosi = "kadet_poskille", napakka = true, ilme = "shokki", reaktio = "!", kombo = "vineboom" },
	},
}
```
- t = sekunnit (kohtausaika; hidastuu hidastuksessa). Nimet ovat tarkkoja (isot kirjaimet).
- Yksi päätoiminto per rivi. Samalle hahmoriville saa lisätä `ilme`, `katse`, `reaktio`, `suu`, `aani` (lisät). `aani` ja `kombo` kulkevat minkä tahansa rivin mukana. Kameran avaimet (kamera, fov, zoomi, ajo, kasivara, kallistus, heilunta, tarkennus, siirtyma) voi yhdistää.
- Testiajo: `alku = 12` aloittaa kohdasta 12 (pikakelaus äänettömänä), `pysahdy = 14.5` jäädyttää kuvan. Poista ennen nauhoitusta.
- Hahmokohde: `hahmo = "Nimi"` | `{"A","B"}` | `"Zombi_*"` (etuliite; `porrastus = 0.1` porrastaa; ryhmä hajaantuu itsestään, `hajonta`).
- Paikat/kohteet: pisteen/hahmon/kameran/lavasteosan nimi tai Vector3; `"kamera"` = kameran paikka.
- UI-kestot (tekstit, kuplat, zoomin palaa, filtterin pois, pysayta, hidastuksen kesto) ovat reaaliaikaa.

## Kamera
- Piilota teleportti leikkaukseen: `{ t = 15.2, hahmo = "Kettu", siirra = "Piste", leikkauksessa = true }`. Rivi lisineen siirtyy seuraavan kameranvaihdon ajalle; siirtymäefektissä se odottaa varsinaista leikkausta. Saman ajan kamerarivit käsitellään ensin. Jos seuraavaa kameranvaihtoa ei ole, tarkistus ilmoittaa VIRHEEN ja siirtorivi ohitetaan. Alle 0,3 s ennen leikkausta olevasta tavallisesta siirrosta tulee ennakkovaroitus (Edit-tilassa hahmojen tulevaa näkyvyyttä ei vielä tunneta). Varoitus jätetään pois peittävän häivytyksen tai käynnissä olevan musta/valahdys-siirtymän aikana. Tuleva siirtymä ei peitä sitä edeltävää siirtoa.
- Osat: `kamera = "K1"`, `liuku`, `tyyli` (Sine/Linear/Quad/Back/Bounce) | `katso = "X"` | `seuraa = "X", etaisyys = Vector3.new(0,3,10)` (−Z = edessä) | `kiertaa = "X", sade, korkeus, kierrokset, kesto`.
- Hahmoon suhteutettu (ei tarvitse kameraosia): `kamera = { kohde = "Kettu", rajaus = "lahi", kulma = "vino", seuraa = true, sommittelu = "vasen"|"oikea", suunta = 30, korkeus = 10, etaisyys = 4, vali = 1.2, pehmeys, tarkka = true, lapi = true }`
  - rajaus: erlahi (kasvot) | lahi | puoli | amerikkalainen | koko | laaja | erlaaja (sovitettu pystykuvan leveyteen).
  - kulma: edesta takaa oikea vasen sivulta vino vino_oikea vino_vasen takavino takavino_vasen yla/ylhaalta ala/alhaalta lintu sammakko; `suunta`/`korkeus` asteina ohittavat.
  - Kamera väistää seiniä ja muita hahmoja automaattisesti (kokeilee viereisiä kulmia). `tarkka = true` pitää kulman, `lapi = true` sallii esteet kuvauslinjalla; lattiaraja ja osan sisään jäämisen esto säilyvät.
  - Olan yli: `kamera = { yli = "A", kohde = "B", puoli = "vasen" }`. POV: `kamera = { pov = "A", kohde = "B" }` (A:n pää piilotetaan).
  - Lähikuvat saavat syväterävyyden automaattisesti (`tarkennus = false` estää).
- Siirtymä kameravaihdon riville: `siirtyma = "pyyhkaisy_oikea|pyyhkaisy_vasen|pyyhkaisy_ylos|pyyhkaisy_alas|zoomi|pyorays|pyorays_vasen|valahdys|musta"`.
- `zoomi = 1.3, kesto = 0.08, palaa = 0.6` (zoomi-isku; kameravaihto nollaa) | `fov = 40, liuku = 1` | `ajo = 3` tai `Vector3(x, y, eteen), kesto = 2` (dolly) | `kasivara = 0.3` (0 pois) | `kallistus = 12, liuku` | `heilunta = 2, kesto = 0.4` | `pyyhkaisy = "oikea"` (whip ilman leikkausta) | `tarkennus = "Nimi", sumeus = 0.5` / `tarkennus = false`.

Tarkistus tutkii vain kohtauksessa kamera- tai rata-rivillä käytetyt kameraosat: sijainti geometrian sisällä, alle nastan etäisyys ensimmäiseen näkyvään pintaan ja sijainti katon yläpuolella. Katto tunnistetaan osan nimestä (`katto`/`roof`) tai `Katto = true` -attribuutista. Suhteutetun kameran lopullinen paikka tarkistetaan myös sommittelun jälkeen; jos sopivaa paikkaa ei löydy, nykyinen kuva säilyy ja tapahtuma varoittaa. Kameran paikka pysyy vähintään kohteen alta raycastatun lattian + 0.5 nastan korkeudella. Jos paikka on osan sisällä tai lattian alla, viimeinen tarkistettu toimiva CFrame säilyy myös liu'uissa ja kameraefekteissä. Transparency > 0.5 on läpinäkyvä osa: se ei estä sijoitusta, mutta sen leikkaamisesta annetaan lievä varoitus. Edit-tarkistus poistaa apuosansa heti.

Ryhmäkuva `kamera = { kohde = { "Kettu", "Vartija" } }` päivittyy hahmojen liikkuessa ja asettuu lopullisiin paikkoihin. `seuraa = false` lukitsee kuvan. Suhteutettu kuva lasketaan ensimmäisen kerran uudelleen saman ruudun siirtojen jälkeen.

## Hahmot (`hahmo = "Nimi"`)


- Liike: `kavele`/`juokse` = kohde tai {"P1","P2"}, `nopeus` (8/16) tai `kesto`, `animaatio`, `lahelle = 3`, `maasto = true` | `kaanny = "X"|"kamera"|asteet (+ = oikealle)`, `kesto` | `siirra = "Piste"` (kerrosero korjataan) | `hyppaa = 3, kesto = 0.6, kohde = "Piste", poly = true` | `skaala = 2, kesto` | `piilota/nayta = true, kesto` (häivytys).
- Animaatiot: `anim = nimi|id, looppi, kesto, animnopeus` | `lopeta = "nimi"|"kaikki"`. Nimet: idle kavely juoksu hyppy putoaminen istu vilkutus osoitus hurraus nauru tanssi tanssi2 tanssi3.
- Poosi: `poosi = "nimi", kesto = 0.2, napakka = true (ylilyönti), tyyli, voima = 0.7, pida = 1.5 (pidä ja vapauta), dy = -0.3` | `poosi = false`. Poosi kerrostuu animaation päälle vain määritellyissä nivelissä (esim. `zombi_kadet` + `kavele`).
- Ele: `ele = "nimi", kerrat = 3, kesto, looppi = true, tempo = 1.5, pida = true` | `ele = false`.
- Istumispoosit (`istu*`) sekä `koko = true, lantio.dy < 0` jäävät automaattisesti pohjaksi. Esimerkiksi `poosi = "istuu_nojaa"` → `ele = "haukottelee"` säilyttää jalat istuvina. `poosi = false` palaa pohjaan. `pohja = false` (myös omana hahmorivinään), `siirra`, `kavele` tai `juokse` poistaa pohjan. Rivin `pohja = false` estää myös sen poosin automaattisen pohjaksi asettamisen.
- Ilme: `ilme = "nimi"|{JawDrop=0.5,...}, kesto`. Räpytys ja puheen suunliike ovat automaattisia; `suu = 2` liikuttaa suuta ilman kuplaa (voiceover). Pelkkä suu muuttaa leuan/huulten puhekanavia, ei lisää puheen kulmakarvaliikettä. Silmien tila määräytyy ilmeestä ja normaalista räpytyksestä; animaattorin sulkemaa silmäkanavaa ei jätetä puheen ajaksi kiinni.
- `katse = "X"|"kamera"|false` (pää seuraa; yli 70° kääntää myös vartaloa) | `vapina = 0.6, kesto` | `reaktio = "!"` | `puhu = "teksti", kesto, huuto = true | ajatus = true | tekstitys = true (+ nimi) | kirjoitus = true, koko`.
- Fysiikka/rekvisiitta: `ragdoll = true, isku = "Kettu"|Vector3, voima = 20` | `ragdoll = false` (nousee) | `pitele = "Esine", kasi = "vasen", siirto = CFrame` (esineeseen voi lisätä Attachmentin "Kahva") | `irrota = true` | `heita = "Kohde"|true|Vector3, voima = 30, esine`.
- Muut: `hohto = "punainen"|Color3|false, lapinakyvyys, kesto` | `muunnu = "Hahmo2", efekti = "savu"` | `kasvot = decalId|false` | `efekti = "nimi"` (hahmon kohdalla).
- Joukko: `{ joukko = "Zombi", maara = 10, paikka = "Piste", sade = 8, muoto = "satunnainen"|"ympyra"|"rivi"|"ruudukko", vali = 3, kohti = "Kettu", hajontakulma = 20, piilotapohja = true, siemen }` → kloonit Zombi_1… (`hahmo = "Zombi_*"`). Pohjan on oltava Hahmot-kansiossa.
- Kävely 8 nastaa/s, juoksu 16; kävely hahmoon pysähtyy 3 nastan päähän.

### Istuminen oikealle istuinosalle
`{ t = 4, hahmo = "Kettu", istu = "Tuoli_K/Istuin", asento = "lepotuoli" }` kävelee istuimen viereen ja istuutuu. Anna istuinosan BasePart-nimi tai polku: `Tuoli_K/Istuin`, `Lavaste_Mall/Tuoli_K/Istuin` tai `workspace/Lavaste_Mall/Tuoli_K/Istuin`. Lyhyen polun ensimmäinen nimi haetaan kuten vanha osanimi; loput kuljetaan suoraan lapsiin. Näin eri tuoleissa voi olla samanniminen Istuin. Osan LookVector osoittaa eteenpäin. Raycast etsii pinnan lantion alta; lantion alapinta asettuu sen päälle ja polvet osan etureunaan. `asento` on oletuksena `istuu_rento`; `lepotuoli` ojentaa jalat jalkatuelle ja nostaa kädet pään taakse. `kesto` säätää istuutumista, `nopeus` lähestymistä, `nouse = true` palauttaa aiemmalle korkeudelle. `istu = true`, Vector3 ja Pisteet-kansion kohteet säilyttävät aiemman toimintansa.

## Ruutu ja teksti

`teksti = "..", kesto, paikka = "ylin|yla|keski|ala|alin"|0.3, koko, tyyli, kirjoitus, pop, vari` (RichText toimii) | `otsikko = ".."` pysyvä yläteksti (`false` poistaa) | `valikortti = "2 HOURS LATER...", kesto, vari` | `emoji = "😐", paikka, koko = 0.35, kesto` | `kuva = id, paikka, koko, kesto` | `vauhtiviivat = true, kesto` | `haivytys = "auki|mustaan|valkoiseen|valahdys", kesto, vari` | `laskuri = "EXIT 1 / 3"|false, vari` | `korosta = "X", teksti, kesto`.
Tekstityylit: tiktok (oletus) meemi tekstitys iso kauhu kasin sarjakuva konekirjoitus uutinen.

## Efektit, filtterit, sää
- `efekti = "nimi", paikka = "X"|Vector3, koko = 1, kesto, vari, maara = 1`.
  Partikkelit: savu savupilvi poly tuli kipinat kaasu roiske konfetti aura kimallus pyorre. Erikois: rajahdys (tulipallo+savu+kipinät+rengas+tärähdys), shokkiaalto, salama, kyyneleet (hahmolle), valahdys, rewind, vinjetti, vinjetti_pois. Kelluvat emojit: hiki sydamet zzz tahdet nuotit raha kysymys vihainen.
- `rajahdys = "Piste", koko` (vanha Explosion; `rikas = true` = uusi näyttävä).
- `filtteri = "nimi"|false, kesto, pois = 1.5`: mustavalko sepia vanha punainen kylma lammin kauhu unelma muisto kirkas kontrasti yonako raivo aavemainen myrkky.
- `saa = "sade"|"lumi"|false, voima` | `sumu = 0.4|false, kesto, vari`.

## Ääni
`aani = "nimi"|id, voimakkuus, savel, alku, pituus` | `musiikki = id|"nimi"|false, voimakkuus, kesto (häivytys), looppi` | `musiikkivoimakkuus = 0.1, kesto` (duck). Kohtauksen äänet esiladataan.
Nimet (Robloxin omat, lisenssiturvalliset): ding tomahdys oof hyppy putoaminen loiskis klikkaus napsautus klik kytkin lasi litsahdys isku voitto boom laukaus raketti suhahdus whoosh viuh miekka haamu askeleet askeleet2 nousu uinti laskeutuminen auts paintball. Uusia: `search_asset` (Audio), suosi tekijää "Roblox", lisää Kirjasto.AANET:iin.

## Aika ja kombot
Komborivin omat toiminnot ja lisät suoritetaan samalla ajalla: esimerkiksi `{ t = 2.6, hahmo = "Max", kombo = "vineboom", ilme = "shokki", katse = "kamera", reaktio = "!", aani = "ding" }`. Kombon käyttämät parametrit säilyvät sen laajennuksessa; samaa lisää ei ajeta kahdesti, jos kombo jo tuottaa sen samalla hetkellä samalle hahmolle.

`hidastus = 0.3, kesto = 1.2, liuku = 0.2` | `pikakelaus = 2` | `pysayta = 1.5` (pysäytyskuva: kaikki jäätyy, UI jatkuu).
`kombo = "nimi"` (+ parametrit): vineboom, isku, jumpscare, dramaattinen (kesto), pysaytyskuva (kesto), meemiloppu (emoji, kesto), oof, paljastus, voitto (hahmo), muutos (hahmo), nolo (hahmo), vauhti (kesto), kauhu_paljastus, kaatuminen (hahmo, isku, voima). Uusi kombo = Kirjasto.KOMBOT-lista ({dt=0, ...}, parametri "$nimi|oletus").

## Lavasteosat
`{ t = 3, hahmo = "Kettu", irrota = true, piilota = true, valo = false }` irrottaa ja piilottaa pidellyt esineet sekä sammuttaa niiden Light-valot. Hahmo jää näkyviin. `irrota = "EsineenNimi"` rajaa toiminnon yhteen esineeseen; `valo = false` toimii myös ilman piilotusta. Pelkkä `irrota = true` säilyttää aiemman käytöksen. Uudelleenkäynnistys palauttaa lavaste-esineet ja valojen alkuperäiset tilat.

`osa = "Nimi"` + `nayta/piilota (kesto)`, `palauta`, `vari, kesto`, `kierra = astetta/s, akseli, kesto`, `skaala (+looppi)`, `liiku = Vector3, kesto`, `kaanna = astetta`, `ravista = s`, `pudota = true`, `heita = kohde|Vector3, voima` | `kyltti = "Nimi", teksti` | `valot = "Nimi"` + `valkkyy = s | sammuta | sytyta | vari | palauta`. Attribuutti Piilossa = true piilottaa osan alussa.

## Nimetyt poosit (Kirjasto.POOSIT; `_v` = peilattu vasemmalle kädelle)
neutraali seisoo neutraali_paa neutraali_kadet | pää: paa_alas paa_ylos paa_kallellaan paa_vasemmalle paa_oikealle paa_pudistus_a/b | yksi käsi (+_v): osoita osoita_ylos osoita_alas osoita_itseaan kasi_ylos vilkutus vilkutus_b tuuletus tuuletus_alas puhelin selfie facepalm miettii suu_kiinni kasi_sydamella lyonti kurkistaa potku_valmistelu potku dab polvi_maassa | kädet: kadet_ylos antautuu kadet_levalleen t_poosi kadet_lanteille ylpea kadet_ristissa kadet_poskille peittaa_silmat korvat_kiinni rukoilee taputus_auki taputus_kiinni nyrkit tahtaa kantaa halaus olankohautus nayttaa_lihaksia voitto naruto_kadet zombi_kadet paniikki_a paniikki_b | keho: kyykky kyykky_kevyt hiipii istuu istuu_maassa polvillaan epatoivo makaa_selallaan makaa_vatsallaan kumarrus nojaa_taakse nojaa_eteen hyppy_ilmassa ilohyppy lentaa_taakse superman juoksu_poosi pelkaa suru vihainen itku nauru_taakse nauru_eteen.
Uusi poosi Kirjastoon: nivelkulmat asteina {x,y,z} (olka x+ eteen/ylös, z+ oikea käsi ulos; kyynär x+ koukkuun; polvi x− koukkuun; vartalo x+ taakse, z+ kallistus vasemmalle, y+ kierto vasemmalle; kaula x+ ylös) tai käsi IK:lla `oKasi/vKasi = { kohde = "paa"|"rinta"|"lantio", siirto = Vector3(x oikealle, y ylös, −z eteen) }`; lisäksi `koko = true`, `maahan = true`, `ilme = "..."`. Tarkista kuvana: `T.esikatselePoosit("Max", {"nimi"})` + `screen_capture`, sitten `T.poistaEsikatselu()`.

## Eleet, ilmeet, reaktiot
Katseen vaakakierto rajoittuu noin 110 asteeseen (kaula enintään 70°, vartalo 40°). Yli 120° takana olevasta kohteesta varoitetaan vain ajossa kerran per hahmo. Edit-tilan alkuasentoa ei käytetä tulevan katseen arviointiin. Käännä tarvittaessa hahmo ensin `kaanny = "Kohde"`. Waist/Neck-nivelen yli 100° kokonaiskulma rajataan 100 asteeseen kiertoakseli ja sijainti säilyttäen. Poosin rajauksesta varoitetaan kerran per nivel ja ajo; aktiivinen katse rajataan pehmeästi ilman nivelen nollausta. `kaanny`-käännöksen aikana kaulan kokonaiskierto on enintään 60° myös samalla rivillä annetun katseen kanssa. Katse vaimentaa erillistä päänjohtoa, ja juuren kääntyminen huomioidaan siloituksessa.

Eleet: nyokkaa pudistaa vilkuttaa taputtaa tuulettaa hyppii_ilosta tuplatakki facepalm olankohautus kumartaa lyo lyo_sarja potkaisee paniikki nauraa itkee kaatuu_taakse nousee dab osoittaa ihmettelee selfie.
Ilmeet: normaali hymy virne naurava karmiva shokki yllattynyt pelko kauhu huuto paniikki vihainen raivo suru itku inho epaily hammentynyt tylsistynyt vasynyt silmat_kiinni iske omahyvainen pusu kieli miettii nolo tyytyvainen posket. (Toimii dynaamisilla päillä; klassisilla kasvoilla käytä `kasvot`.)
Reaktiot: ! !! ? ?! ... vihainen hiki sydan zzz idea tahdet kallo tuli nuotti raha silmat kauhu (tai mikä tahansa teksti/emoji).

## Lavasteiden rakentaminen (Tyokalut, Edit)
```lua
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local L = T.rakentaja("Lavaste_Vessa")
L:huone("Vessa", Vector3.new(0, 0, 0), Vector3.new(24, 10, 30), { katto = true, seinavari = {240,240,240},
	lattiamateriaali = "Marble", ovi = { seina = "etu", leveys = 4, korkeus = 7, siirto = 0 } })
local p = L:osa("Koppi1", Vector3.new(4, 7, 0.3), CFrame.new(5, 3.5, 2), "#cfd2d6", "SmoothPlastic", { ryhma = "Kopit" })
L:valo(p, "pinta", {255,245,230}, 2, 16, "Bottom") ; L:teksti(p, "WC", "Front")
T.hahmo("Kettu", "Kettu", Vector3.new(0, 0, -5), "Ovi")   -- lähde: "Kettu" | userId | HumanoidDescription; lattialle, katsoo kohti
T.piste("Ovi", Vector3.new(0, 0, -12), "Kettu") ; T.kamera("K_Ovi", Vector3.new(3, 5, -2), "Kettu")
return T.yhteenveto()
```
- huone: keski = lattian yläpinnan keskipiste, koko = (leveys, korkeus, syvyys); valinnat seinavari lattiavari kattovari seinamateriaali lattiamateriaali kattomateriaali paksuus katto ilmanSeinaa={"etu"} kierto ovi={seina="etu|taka|vasen|oikea"}.
- osa: cf = CFrame tai Vector3; valinnat ryhma, muoto ("pallo"|"sylinteri"|"kiila"|"kulmakiila"), lapinakyvyys, tormays=false, varjo=false, heijastus. Värit: nimi, "#hex", {r,g,b} tai Color3.
- Kaikki apurit ovat idempotentteja (ajo uudelleen päivittää eikä monista). Baseplaten yläpinta on y = 0.
- Valmiit mallit: `search_asset` (Model) → `T.lataaMalli(id, nimi, cf)` (poistaa skriptit, ankkuroi) tai `insert_asset` + `T.siivoa(malli)`. Rikasta lavaste pikkuesineillä (roskat, julisteet, valot) – esimerkkivideoissa lavasteet ovat täynnä yksityiskohtia.
- Uusi video: `T.arkistoi("VanhaNimi")` siirtää nykyiset lavasteet/hahmot/pisteet/kamerat ServerStorage.Video_*:iin; `T.palautaArkistosta(nimi)` tuo takaisin.
- Suhteutetut kamerat vähentävät kameraosien tarvetta: tee kameraosia vain erikoiskulmiin.
- Kerro rakentamisen jälkeen käyttäjälle lista hahmoista, kameroista (mitä kukin näyttää) ja pisteistä.

## Ohjaajan tyyliopas (meemi-shortsit)
Pohjana [kilpailijatutkimus](TUTKIMUS_KILPAILIJAT_2026_10.md) ja OpenMontagen Shorts-ohjeet (parannuslista #109–#112).
- Koukku 0–2 s: näytä ongelma heti, eli esine tai uhka ja Ketun reaktio samassa kuvassa. Ensimmäisessä ruudussa on jo liikettä (kamera tai hahmo) ja äänellinen isku; otsikko `asetukset.otsikko`. Älä aloita tilanteesta irrallisella `erlahi`-kasvokuvalla tai suljetulla ovella.
- Rytmi: kuva muuttuu 1–3 s välein, ja muutos voi olla leikkaus tai kameraliike. FoxBlox leikkaa jo vertailukanavia nopeammin (otosmediaani noin 1,24 s vs 1,85 s), joten älä lisää leikkauksia samanarvoisten puhuvien päiden välille, vaan liikuta kameraa, kun tieto muuttuu. Ei yli 3 s otosta ilman tarkoituksellista kameraliikettä.
- Kameraliike tarkoituksella, vähintään joka toisessa otoksessa: tajuaminen → `pushIn = 0.2` (0,7–1 s, `suunta = "Out"`), paljastus takaa → `pullOut = 0.4`, juoksu → `seuranta`, itsevarma suunnitelma → `kaariajo = 25`, esine ↔ kasvot → `whipPan`, huono uutinen → `dollyZoom = 1.5`. Rauhallisiin selostuskuviin `kameraElo` tai `drift`; valvonta- ja esinevertailukuviin `drift = false`. Yksi liiketapa per rivi. Reseptit: kilpailijatutkimuksen kohta B.
- Rajaus: sama rajaus korkeintaan kahdesti peräkkäin (erlahi/lahi reaktioihin, puoli/laaja tilanteeseen, olan yli dialogiin). Suurin käänne (huippuhetki) eri rajauksella ja liikkeellä kuin viereiset kuvat.
- Reaktio = ilme + poosi/ele + ääni + zoomi-isku (`kombo = "vineboom"`). Ei reaktiomerkkejä (`reaktio = "!"`, hiki) eikä hikipisaroita (#19). `katse = "kamera"` rikkoo neljännen seinän.
- Puhelimen rajaus: Shortsin painikkeet ja kuvaus peittävät alimman noin 15 % (noin 300 px / 1920) ja oikean reunan noin 5 %. Pidä kasvot ja juonen esine näiden yläpuolella ja otsikon alapuolella.
- Eloa: `napakka = true` isoihin poseihin, eleet puheen aikana. `kasivara` vain kevyesti (0,2–0,35); se ei korvaa tarkoituksellista liikettä.
- Loppu: `kombo = "meemiloppu"` / `"pysaytyskuva"` / `pysayta` + teksti, `valikortti` tai paluu alkukuvaan (looppi).
- Äänet ja musiikin voi lisätä myös editoinnissa VEGAS Pro 23:ssa; T.aanilista tuottaa tuontia varten CSV:n. Whoosh alkaa 10–20 ms ennen kuvan muutosta, ja sen huippu osuu suurimpaan muutokseen.

## Tokenien säästäminen (tärkeää)
- Älä lue Elokuva-moduuleja; tämä ohje riittää. Jos jotain pitää muuttaa, etsi kohta `script_grep`illä ja muokkaa vain sitä (`multi_edit`).
- Käytä Tyokalut-apureita ja hahmoon suhteutettuja kameroita pitkien skriptien sijaan.
- Aja aina `T.tarkista` ennen testausta. Kuvakaappauksia vain kun visuaalinen tarkistus on oikeasti tarpeen (uusi poosi, kuvakulma) tai käyttäjä pyytää.
- Pienet muutokset: muuta vain tarvittavat rivit.
- Ehdota uutta keskustelua jokaiselle uudelle videolle.

## Kameran kehystys (erä 2)

Uusi `kamera.kehys=true` sovittaa kuvan todellisten Head-osien kahdeksaan kulmaan:
`{t=0,kamera={kohde="Kettu",rajaus="lahi",kehys=true}}`. Hahmon istuminen ja käsipoosin
vaikutus päähän huomioidaan joka kuvassa ilman `seuraa`-valintaa. Sovitus säilyttää vähintään
rajauksen laskeman etäisyyden, keskittää kohteet ja kasvattaa etäisyyttä tarvittaessa.
Vanha kuvaus ilman kehys-valintaa säilyy. Kehys voi siten muuttaa tarkoituksellista erittäin tiukkaa
lähikuvaa; käytä valintaa uusiin otoksiin ja tarkista kuva.

`kehys={"Kettu","Aiti","Lavaste/Monitori"}` antaa erillisen mukaan mahtuvan kohdelistan.
Hahmosta käytetään päätä, muusta mallista GetBoundingBoxia, osasta sen kulmia.
`marginaali=0.1` jättää 10 % puolikkaasta kuva-alasta reunoille; sallittu 0…0.45.
Hahmorivin `kaanny`, joka alkaa enintään 0.2 s ennen/jälkeen leikkausta, määrää uuden kehyksen
loppusuunnan. Kuvan suunta lukitaan tähän käännökseen, jolloin kamera ei kierrä hahmon mukana.
Ruutukohtainen pään liike ja aktiivisen hypyn alku/loppu sekä kaaren korkeus mahtuvat kehykseen.
`tarkka=true` pitää valitun kuvakulman; muuten kokeillaan myös ±15/30/60° sivukulmia.

```lua
-- Edit: luo tai päivitä kameraosa kahdelle hahmolle.
local kamera, raportti = T.kameraKehys("K_Kaksi", {"Kettu","Aiti"},
	{paikka=Vector3.new(0,5,-12), fov=70, marginaali=0.1})
-- Sama olemassa olevan kamera-apurin valintana:
T.kamera("K_Kaksi", Vector3.new(0,5,-12), "Kettu", {kehys={"Kettu","Aiti"}})
-- Kohtaus: FOV:n pitää vastata Edit-sovitusta.
-- asetukset = {fov=70}
-- {t=4,kamera={kohde="Kettu",kehys={"Kettu","Aiti"},tarkka=true}}
```

`T.kameraKehys(nimi,kohteet,opt)` käyttää 9:16-kuvaa ja oletus-FOV:ta 70°.
Ilman paikkaa se käyttää vanhan kameraosan katselusuuntaa kohteisiin, tai uusille kameroille
suuntaa 12 nastaa kohdekeskipisteen +Z-puolelta. `vaista=false` estää sivukulmien kokeilun.
Apuri palauttaa kameraosan ja tekstiraportin (etäisyys, paikka, FOV, peittyneet päät).
Jos vapaata paikkaa ei löydy, se palauttaa nil + varoituksen eikä muuta kameraosaa.
Osan ElokuvaKehysFov-attribuutti muistuttaa käytetystä arvosta; se ei vaihda kohtauksen FOV:ta.

Sekä Edit- että ajonaikainen sovitus tarkistaa pään keskipisteen ja kasvojen neljä kulmaa.
Osittainen peitto raportoidaan erikseen. Kamera ei saa jäädä osan sisään; jos vapaa mutta
peittynyt kuva on ainoa vaihtoehto, palautetaan kuva ja VAROITUS. Meshien collision-muoto,
hiukset ja liikkuva lavaste on tarkistettava myös kuvasta. Ohuet esteet huomioidaan
pään viidellä säteellä sekä kameran tarkalla sisälläolokyselyllä.

`T.tarkista` raportoi käytetyistä kameraosista ja kohteen sisältävistä suhteutetuista kameroista
myös kasvojen peiton. Kameraosariville anna `kuvakohteet`. Edit-arvio käyttää lavasteen ja
hahmojen nykyasentoja ja merkitsee sen viestiin; myöhempi siirto voi tehdä havainnosta aiheettoman.
Ajossa kuvaraportti tarkistaa todellisen tilanteen.

Kameraosan turvanosto antaa nyt varoituksen vanhasta/uudesta Y:stä ja noston määrästä.
Ajossa turvarajan aiheuttama korkeusmuutos raportoidaan kerran leikkausta kohti. Automaattinen
turvaraja säilyy voimassa. Testit: [ERA2_KAMERA_TESTIT.md](ERA2_KAMERA_TESTIT.md).

## Pinnat, poosit ja törmäykset (erä 1)

`T.tarkistaPinnat(kansiot, opt)` tarkistaa akselinsuuntaiset suorakulmaiset Part-osat (myös 90° käännetyt).
`kansiot` voi olla Instance, Workspacen lapsen nimi tai lista niistä; ilman argumenttia mukana ovat
Workspacen `Lavaste*`, `Rekvisiitta` ja `Anomaliat`. Kahden osan saman puolen min/min- tai max/max-pinnan
ero alle 0.005 nastaa ja positiivinen päällekkäisyys molemmilla muilla akseleilla tuottaa VAROITUKSEN.
Lattian päällä oleva osa ja pelkkä reunan kosketus eivät varoita. Piilossa-attribuutti ja vähintään 0.95
Transparency/LocalTransparencyModifier ohitetaan. Kiiloja, MeshParteja tai vinoja pintoja ei arvioida rajalaatikosta.

```lua
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local teksti, pinnat, siirrot = T.tarkistaPinnat({"Lavaste_Piha", "Lavaste_Koti"})
-- Vain Editissä, tarkoituksella valitulle lavasteelle:
T.tarkistaPinnat(workspace.Lavaste_Koti, {korjaa = true})
```

Raportti nimeää osat, akselin, puolen ja tason. `korjaa=true` siirtää tilavuudeltaan pienempää osaa 0.02
nastaa ulospäin kullakin osuneella akselilla. Tasakokoisista siirtyy nimijärjestyksessä jälkimmäinen.
Sama osa siirtyy kullakin akselilla vain kerran; jos molemmat puolet täsmäävät, max-puoli voittaa.
Paluuarvot ovat teksti, **ennen korjausta** löydetyt pinnat ja tehdyt siirrot. Tarkista uudelleen ja katso
kuva korjauksen jälkeen: kyse on paikallisesta syvyyserosta, ei koko lavasteen törmäysten ratkaisusta.
`hiljaa=true` estää apurin print-tulostuksen.

`T.rakentaja` ja `L:osa` kokoavat automaattisen pintavaroituksen saman rakennuskutsujakson loppuun.
Automaattinen tarkistus koskee rakennettua mallia; `T.tarkista("Kohtaus")` lisää myös yllä lueteltujen
lavastekansioiden pintavaroitukset kokonaisraporttiin. Ne eivät ohita kohtausrivejä.
Uusien osien automaattinen erottelu on valinnainen, jotta aiempia lavasteita ei siirretä vahingossa:

```lua
local L = T.rakentaja("Lavaste_Uusi", nil, {erotaPinnat = true})
L:osa("Seina", Vector3.new(10,8,1), CFrame.new(0,4,0))
L:osa("Paneeli", Vector3.new(3,4,1), CFrame.new(0,4,0))
-- Valinta myös yksittäiselle osalle: L:osa(nimi, koko, cf, vari, materiaali, {erotaPinnat=true})
-- Talon julkisivun sisäiselle rakentajalle: L:talo(nimi, paikka, {erotaPinnat=true})
```

Rakentaja siirtää vain juuri luotua/päivitettyä osaa, jos se on parin pienempi osa. Vanhempaa suurempaa
seinää ei siirretä. Valinta ei ole oletuksena päällä vanhoissa rakennuskutsuissa.

**Ovet:** `L:huone(..., {ovi={seina="etu", turvallinen=true}})` tekee oletuksena 5.2 nastan
kulkuaukon, 7 nastan korkuisen oven ja karmit molemmille seinäpinnoille. Karmien pinnat erotetaan
seinästä 0.02–0.03 nastalla. Ilman `turvallinen=true`-valintaa vanha aukon 4 nastan oletus ja pelkkä
aukko säilyvät. Annetut `leveys`, `korkeus` ja `siirto` säilyvät käytettävissä.

```lua
local L = T.rakentaja("Lavaste_Ovet")
local huone = L:huone("Huone", Vector3.new(0,0,0), Vector3.new(16,10,16),
	{ovi={seina="etu", turvallinen=true, nimi="Ovi"}})
T.ovenKaanto(huone.Ovi, {-110, 110})
-- Kohtauksen tapahtumarivi: {t=0, osa="Lavaste_Ovet/Huone/Ovi", kaanna=-110, kesto=0.3}
```

`L:ovi(nimi, aukko, opt)` tekee oven myös erikseen. `aukko` on aukon lattiatason keskipisteen
CFrame (tai Vector3); paikallinen +Z osoittaa huoneeseen. Valinnat: `leveys=5.2`, `korkeus=7`,
`seinapaksuus=1`, `paksuus=0.2`, `sarana="vasen"` / `"oikea"`, `vari`, `karmivari`, `ryhma`.
Palauttaa ovimallin ja erillisen `nimi_Karmit`-mallin. Pivot on levyn huoneenpuoleisessa saranakulmassa;
vasen sarana avautuu huoneeseen negatiivisella kulmalla, oikea positiivisella. Varmista tila omassa
lavasteessa apurilla. `T.ovenKaanto(osaTaiPolku, kulmaTaiLista)` palauttaa tekstin ja osumat:
geometriakopio tutkitaan lähtöasennosta tavoitekulmaan enintään 3° välein ja poistetaan käytön jälkeen.
Alkuperäistä ovea ei siirretä. Hyvin ohut este näytteiden välissä voi jäädä havaitsematta.

**Reittien aikajana:** ennakkotarkistus käyttää `hyppaa + kohde` -rivin loppupistettä seuraavien
liikkeiden lähtönä. Tarkistus ei kirjoita alkuperäisten hahmojen tai lavasteiden CFrameja, pivoteja,
törmäyslippuja eikä näkyvyyttä. `osa + kaanna/liiku/piilota/nayta/palauta` arvioidaan numeerisessa tilassa.
PathfindingService näkee oikean Workspacen: jos lavaste on aikajanalla muuttunut, myöhempi reitti ja
kaanna-pyyhkäisy ohitetaan yhdellä selittävällä varoituksella. Tarkista nämä Playssa törmäysvahdilla.
Alkuperäisessä tilassa oven pyyhkäisy käyttää tuhottavia osakopioita; alkuperäistä ovea ei käännetä.
Käynnissä olevan kohtauksen reittitarkistus ohitetaan. Staattisen lavasteen reitinhaku säilyy.
Piilotettujen alkuperäisten osien fyysisiä lippuja ei vaihdeta PFS:ää varten, joten se voi kiertää myös
Editissä törmäävän näkymättömän osan. Kesken hypyn alkava liike, fysiikka ja jatkuva kierra/ravista
vaativat testiajon. Tämä rajaus korvaa aiemman tilapäisen lavastesiirron (vika #95).

**Poosit:** `T.esikatselePoosit("Kettu", {"antautuu", "antautuu_valja", "kadet_poskille", "kadet_poskien_viereen"})`
raportoi jokaiselle esikatselukloonille poosin, hahmon, klassisen/dynaamisen päätyypin sekä käden/käsivarren
osumat päähän, vartaloon ja toiseen käteen. Olkapään, kyynärpään ja ranteen suorat nivelnaapurit ohitetaan.
Kolmas paluuarvo ja `workspace.PoosiEsikatselu.ElokuvaPoosiraportti`-attribuutti sisältävät tekstin.
Kysely käyttää GetPartsInPartia myös CanQuery=false-kehonosiin; meshien collision-geometria ei ole
tarkka näkyvä iho. Accessory-korvat ja vaatteiden ulkonevat pinnat pitää tarkistaa kuvasta.
Uudet väljät poosit ovat `antautuu_valja` ja `kadet_poskien_viereen`; vanhojen poosien kulmia ei muuteta.
Testaa molemmat päätyypit ennen käyttöä — vaihtoehtoja ei ole vielä hyväksytty Studiossa.

**Ajonaikainen testivahti:** `asetukset.tormaysvahti=true` tai Clientin
`workspace:SetAttribute("ElokuvaTormaysvahti", true)` käynnistää todellisten kehonosien ja
näkyvien lavasteosien GetPartsInPart-tarkistuksen noin 0.1 kohtaussekunnin välein PostSimulationissa.
Oletus on pois päältä. Lavasteen CanCollide=false-osat ohitetaan;
hahmot, apukansiot, kamera, piilotetut osat ja aktiivinen istuinosa ohitetaan. Vahti ei odota poosin
asettumista, joten myös liikkeen aikaiset läpimenot löytyvät. Ragdoll ohitetaan.
Kun vahti on päällä ajon alussa, jo silloin leikkaavat osaparit tallennetaan ja ohitetaan koko ajon ajan.
Saman parin toistot yhdistetään: ensimmäinen ja viimeinen aika sekä näytemäärä. Outputiin enintään 10 ensivaroitusta;
täysi koonti (enintään 500 paria) on `ElokuvaTormaysraportti`-attribuutissa. R aloittaa uuden mittauksen.

**Hahmojen väliset osumat:** Playn clientissä `T.tarkistaOsumat("Lentokone")` ajaa kohtauksen
ja mittaa näkyvien kehonosien osumat GetPartsInPartilla 0.1 kohtaussekunnin välein. Mukana ovat
myös CanCollide=false-kehonosat; HRP ja accessoryt ohitetaan. Rajattu koe:
`T.tarkistaOsumat("Lentokone",{alku=4,loppu=6})`. Oletusloppu on viimeinen rivi + sen kesto (ilman kestoa +1 s);
anna loppu erikseen, jos viimeisen rivin liike jatkuu pidempään. Apuri tulostaa ja palauttaa parit, ajat ja näytemäärät,
tallentaa ne `ElokuvaHahmoOsumat`-attribuuttiin ja jättää loppukuvan pysäytetyksi.
Mittaus koskee myös kuvan ulkopuolisia hahmoja. Näyteväli voi ohittaa alle 0.1 s läpimenon.

Output ja `workspace:GetAttribute("ElokuvaTormaysraportti")` antavat esimerkiksi
`t=6.55 Kettu.Head ↔ Lavaste_Koti.KaappiOviV.Levy`. Jatkuvasta samasta kontaktista tulee yksi rivi,
uudesta kontaktista uusi rivi; attribuuttiin säilytetään ensimmäiset 500 havaintoa. R nollaa raportin.
Vahti seuraa kohtauskelloa: tauko pysäyttää näytteet. Se on näytteistys, joten alle 0.1 s läpimeno voi
jäädä väliin. Tee lopullinen mittaus normaalinopeudella, älä pikakelauksessa.
Studio-testit ja tarkat ajat: [ERA1_PINNAT_TORMAYKSET_TESTIT.md](ERA1_PINNAT_TORMAYKSET_TESTIT.md).

## Tarkistuksen tulokset

`E.tarkista` palauttaa virhemäärän, viestit ja varoitusmäärän. `T.tarkista` säilyttää vanhat kolme paluuarvoaan (virheet, viestit, pituus) ja lisää neljänneksi varoitusmäärän. VIRHE tarkoittaa ohitettavaa riviä (esimerkiksi puuttuva t, tuntematon avain tai puuttuva kohde). VAROITUS on arvioitava havainto, joka ei estä rivin ajoa. Kamerageometria, ajoitusheuristiikka ja alun musta kuva ovat varoituksia.

Ajonaikainen läpikulkutarkistus odottaa poosin asettumista. Istumapohjan aikana se tarkistaa vartalon todelliset osat ja ohittaa nimetyn istuinosan; vanhalla pohja=true-poosilla tukiosa tunnistetaan lantion alta. Muut esteet tarkistetaan edelleen.

## Äänen ajoitus: merkit, osiot ja runko

Ajoitus käyttää myös Elokuva.Ajoitus-moduulia. Lisää asetuksiin `merkit = { Locked = 14.53, Deal = 40.77 }`. Rivillä `t = "@Locked"`, `"@Locked+0.1"` tai `"@Deal-0.2"` seuraa nimettyä merkkiä. Merkin nimi on kirjain/numero/alaviiva; puuttuva merkki on VIRHE ja rivi ohitetaan. Merkin arvo voi olla numero tai `{ alku = 14.53, loppu = 16, teksti = "Locked" }`.

`{ osio = "Takauma", t = 4, tapahtumat = { { t = 0, kamera = { kohde = "Kettu" } }, { t = 0.3, hahmo = "Kettu", ilme = "shokki" } } }` siirtää sisäiset numeroajat osion alkuun. Osiot voivat olla sisäkkäisiä (enintään 8); `+0.4` jatkuu edellisestä rivistä. Osion jälkeen suhteellinen aika jatkuu sen viimeisestä lapsirivistä. `@merkki` on aina äänen absoluuttinen aika, myös osion sisällä. Näin äänen avainsana pysyy paikallaan vaikka muu jakso siirtyy.

**Mittaa puhe ennen ajoitusta:** `python3 tools/aanen_sanat.py ääni.mp3 "Repliikki 1|Repliikki 2" --audacity merkit.txt` mittaa ääniraidan sanojen alut ja loput energiasta (10 ms RMS, kynnys huipusta −32 dB, alle 120 ms aukot yhdistetään; sama menetelmä kuin parannuslistan kohdassa #30). Tuloste näyttää segmentit, repliikkien alut ja valmiin `merkit = { ... }` -taulukon; `--audacity` kirjoittaa labelit, jotka `T.tuoMerkit` lukee suoraan. Pelkät tauot eivät kelpaa arvioon: ne siirsivät kuvia jopa 1.3 s. Ilman repliikkejä tulostuu vain segmenttilista (`--json` koneluettavana).

Edit-apuri `local merkit, nimet = T.tuoMerkit(teksti)` lukee Audacity Label-viennin (alku TAB loppu TAB teksti), säilyttää tekstit ja aikavälit ja palauttaa lisäksi nimien alkuperäisen järjestyksen. Välilyönnit vaihtuvat nimissä alaviivoiksi, toistuvat nimet saavat _2 jne. Virheellinen aikaväli keskeyttää tuonnin rivinumerolla.

`T.runko(merkit, { hahmo = "Kettu" })` palauttaa muokattavan Luau-lähteen: repliikkikommentti ja kamera joka merkille. Tunteikas sana ehdottaa lähikuvaa, toiminta laajaa, muu repliikki puolikuvaa. Sanalistat ovat Kirjasto.AJOITUSSANAT-taulukossa. Tunteen ehdotus voittaa, jos sama repliikki sisältää kumpaakin. Oletushahmo on Kettu. Kirjoita kohtaus `T.kohtaus("Uusi", T.runko(merkit))`; runko ei tuota puheääntä tai muuta lavastetta. Esimerkit ja testiajat: docs/A_AJOITUS_TESTIT.md.

## Kuvantarkistus ja kuvasarja

Elokuva.Kuvatarkastus kirjoittaa joka otoksesta tarkistuksen 0.3 s todellisen leikkauksen jälkeen attribuuttiin `ElokuvaKuvaraportti` (markdown). Tarkistus huomaa pään rajautumisen 9:16-kuvasta, reunaan osumisen ja näkyvyysesteet keskikohdan sekä kasvojen neljän kulmapisteen säteillä. Osa peitetyistä pisteistä tuottaa ilmoituksen "osittain peitossa". Poispäin olevista kasvoista varoitetaan vain, kun ilme on annettu otoksen aikana tai enintään sekunti ennen leikkausta. Ryhmäkuvasta tarkistetaan jokaisen kohteen pää. `asetukset.kuvatarkastus=false` poistaa normaalin otosraportoinnin.

Kameraosariville voi antaa `kuvakohteet={"Kettu","Vartija"}`. Ilman sitä kohteet päätellään viimeisen kahden sekunnin aikana hahmorivin saaneista kuvasuunnan hahmoista (enintään kaksi) ja merkitään raporttiin päätellyiksi. Täysin kuvan ulkopuolella olevan tarkoitetun kohteen luotettava tarkistus vaatii kuvakohteet-listan. Suhteutettu kamera käyttää kohde-listaansa.

`workspace:SetAttribute("ElokuvaKuvasarja", true)` ennen uudelleenkäynnistystä pysäyttää joka otoksen +0.3 s kohdalla. Testaaja lukee ElokuvaKuvaNumero/ElokuvaKuvaAika, ottaa kuvan ja asettaa `ElokuvaKuvasarjaSeuraava=true`. Seuraava leikkaus odottaa kuittausta myös alle 0.3 s otoksissa; tarkistustilan aikataulu pitenee tällöin. Normaalin tallennuksen aikataulu ei muutu. Viimeinen otos asettaa ElokuvaKuvasarjaValmis=true. Tilan poisto jatkaa ajoa, R tyhjentää raportin.

Ennakkotarkistus suunnittelee kävely-/juoksureitin samalla funktiolla kuin ajo: kohteen lähestymisetäisyys, ryhmän hajonta ja kierra/PathfindingService käyttävät samoja arvoja (AgentRadius=1.4, AgentHeight=5, AgentCanJump=false, WaypointSpacing=3). Vasta palautetun polun koko leveys tarkistetaan enintään 0.2 nastan sädevälein polven ja rinnan korkeudelta. Onnistuneesta esteettömästä kierrosta ei varoiteta; VAROITUS tulee, jos polkua ei löydy tai laskettu polku leikkaa osan hahmon leveydellä. Reitinhaku=false tarkistaa suoran reitin. Mukaan otetaan ajon mahdollinen kaarisovitus. Esteestä etsitään tarkistettu kiertopiste. Arvio ei simuloi samanaikaisia liikkeitä tai tulevaa liikkuvaa lavastetta, ja alle näytevälin levyinen este voi jäädä väliin. Tarkat Studio-testit: docs/B_KUVATARKASTUS_TESTIT.md.

## Jatkuvuus ja automaattinen istuminen

`nouse` asettaa hahmon istuimen sivulle niin, että istuimen reunan jälkeen jää hahmon puolileveys + 0.3 nastaa tilaa. Tämä koskee sekä `istu`-toimintoa että automaattisesti sovitettuja istumispooseja ja säilyttää alkuperäisen seisomakorkeuden.

`irrota` ilman `piilota` seuraa esinettä myöhemmissä otoksissa. Kuvaraportti kertoo näkyvän irrotetun esineen, yli 0.5 nastan siirtymän sekä päälle jääneen valon. `pitele` poistaa esineen irrotusseurannasta, samoin uudelleenkäynnistys. Tarkoituksella taustalle jätettävä esine: `{t=4,hahmo="Kettu",irrota=true,jatkuvuus=false}`. `asetukset.jatkuvuus=false` poistaa nämä ja Piilo-varoitukset. Ilmoitus on VAROITUS, ei automaattinen piilotus.

Pisteet-kansion `Piilo*`-pisteiden näkyvyys tarkistetaan 9:16-kuvasta ja raycastilla. Myös alle 1.5 nastan vaakaetäisyydellä odottavan hahmon pää tarkistetaan erikseen. Hahmon piilottaminen ei tee näkyvästä piilopisteestä hyvää odotuspaikkaa.

`poosi="istuu*"` sovittaa lantion automaattisesti lähellä olevan istuimen pintaan samalla R15-laskennalla kuin `istu="Tuoli/Istuin"`. Istuimen keskuksen vaakaetäisyyden on oltava alle 1.5 ja korkeuseron alle 4 nastaa; lähin valitaan. Istuimeksi kelpaa Seat/VehicleSeat, nimessä istuin tai attribuutti ElokuvaIstuin=true. Sovitus toimii poosirivin hetkellä; anna ensin erillinen siirra-rivi istumapisteeseen. `automaattiIstuin=false` rivillä tai asetuksissa säilyttää käsin säädetyn paikan; myös pohja=false estää sovituksen. Ilman läheistä istuinta vanha poosi säilyy. `nouse` ja liikkeelle lähtö vapauttavat istumisen. Studio-koe: docs/C_JATKUVUUS_TESTIT.md.

## Lavastepaketti ja roolihahmot

Paketin valaistus muuttuu oletuksena vain, kun Workspacessa ei vielä ole Lavaste_*-kansiota tai -mallia. Olemassa olevassa videossa anna muutos tietoisesti: `T.lavastepaketti("kauppakeskus",{valaistus="sisatila"})`. `valaistus=false` säilyttää valaistuksen aina. Output luettelee päivitetyn lavasteen, kamerat, pisteet, istuimet ja valaistusvalinnan.

`T.hahmoLavasteeseen("Kettu")` antaa virheen ja ohjeen, jos Kettu on jo olemassa. Korvaaminen vaatii `T.hahmoLavasteeseen("Kettu","paahenkilo",{korvaa=true})` (tai `T.hahmoLavasteeseen("Kettu",{korvaa=true})`). Sama suoja koskee muita roolihahmoja. Output kertoo luodun tai korvatun hahmon, pohjan, roolin ja sijoituspisteen.

Editissä `local p=T.lavastepaketti("kauppakeskus",{paikka=Vector3.new(0,1000,0)})` rakentaa aulan liikkeineen ja ruokapihan tuoleineen. Kaikki aiemmat T.valmisLavaste-nimet kelpaavat myös paketille. Paluuarvossa ovat pisteet, kamerat, istuimet (yksilölliset polut) ja raportti. Paketti lisää nimi_-etuliitteellä A-, B- ja Sisaan-pisteet sekä K_Laaja, K_Puoli, K_OlanYli_A, K_OlanYli_B ja K_Sisaan. Luonti on toistettava. Käytä uuden videon tyhjää lavastealuetta: aiempien valmiiden lavasteiden apunimet ovat edelleen yhteisiä.

Kameran paikka, näkölinja ja 9:16-testipäät tarkistetaan 70° FOV:lla. Pientä estettä väistetään; epäonnistuminen tuottaa VAROITUKSEN ja ElokuvaGeometriaOK=false, jolloin kuva pitää korjata. Kamerageometriatarkistus ajetaan myös lopuksi. Todelliset hahmokoot varmennetaan kuvasarjalla. Istuinosat saavat ElokuvaIstuin=true-attribuutin.

`T.hahmoLavasteeseen("Kettu","paahenkilo")` luo vakio-Ketun aina ServerStorage.Hahmopohjat.Kettu-pohjasta paketin A-pisteeseen. `T.hahmoLavasteeseen("Vartija","vartija")` luo puetun roolipohjan B-pisteeseen; roolit ovat vartija, opettaja, aiti (myös äiti), johtaja ja paahenkilo/kettu. Kartta on Kirjasto.ROOLIT. Säilytä hyväksytyt R15-vaatteet, lisävarusteet ja toimiva dynaaminen pää kerran näissä pohjissa. Apuri tarkistaa FaceControlsin eikä lataa ulkopuolisia vaatteita. Puuttuva pohja tai pää ilmoitetaan ennen nykyisen hahmon korvaamista.

Klassinen Johtaja käyttää mallin ElokuvaIlmeet-kansiota: ilmeen niminen StringValue sisältötunnisteella tai Decal sen Texture-arvolla. `T.ilmekartta(malli,{hymy=omaKuva,shokki=omaToinenKuva})` tekee kartan omista/Robloxin kuvista. Ajossa ilme vaihtaa Headin decalin, R palauttaa alkuperäisen. Puuttuvasta kartta-arvosta varoitetaan. Valmis testi ja pohjien kertavalmistelu: docs/D_LAVASTEPAKETIT_TESTIT.md.

## Uudet eleet ja liikkeen eloisuus

Uudet eleet: aivastus (nousu/laukaisu), jahmettyy (mallinukeksi), paniikkijuoksu (ylhäällä heiluvat kädet), kurkistus (pää suorassa), syo_silmukka, sapsahdus_hyppy ja kompastuu. `ele=false` tai uusi poosi/ele vapauttaa; syömissilmukka jatkuu oletuksena kunnes se katkaistaan. Paniikkijuoksu annetaan omalla rivillä heti juokse-rivin jälkeen, ja käsien silmukka loppuu liikkeen päättyessä. Kompastuminen pysäyttää reitin. Jähmettyminen jää voimaan vapautukseen, myös kasvot ja idle pysähtyvät. Vanhoja eleitä ei nimetty uudelleen.

`ele="lasit_alas"` laskee nimellä lasit/glasses/shades tai attribuutilla ElokuvaLasit=true tunnistetun Accessoryn lasit nenälle 0.35 s:ssa (kesto muutettavissa). Tuetut kiinnitykset: Handle.AccessoryWeld sekä AccessoryRigidConstraintin Handlessa oleva Attachment0/1, kuten FaceCenterAttachment. Pään kiinnityspistettä ei muuteta. Toistuva kutsu ei kumuloi siirtoa, R palauttaa lähtöasennon. Lasillisen hahmon dynaamisessa ilmeessä suun ja kulmakarvojen arvoja vahvistetaan 1.4-kertaisiksi, enintään 1; muiden hahmojen ilmedata säilyy.

Paniikkijuoksun käsiele vapautuu liikkeen päättyessä 0.2 sekunnin häivytyksellä; jäljellä olevat eleajastukset peruuntuvat. Annetun keston täyttyminen päättää liikkeen myös desimaalikoordinaateissa: hyvin pieni matkan pyöristysjäännös ei jätä juoksua ja käsielettä päälle. Jähmettymisen vapautus palauttaa animaatioiden tallennetut nopeudet nykyisellä kohtauskellon skaalalla, myös silloin kun soivan AnimationTrackin Parent on nil.

Kävelyn ja juoksun animaation tahti seuraa ruudun aikana toteutunutta matkaa. Oletus sovitetaan R15-korkeuteen; erikoisanimaatiolle `askelNopeus=10` tarkoittaa, että animaatio kulkee nopeudella 1 kymmenen nastaa/s. Annettu `kesto` sisältää nyt myös pehmeän lähdön ja pysähdyksen, joten päätepiste saavutetaan ajallaan. Usean pisteen reitti pyöristyy oletuksena enintään 1.2 nastan säteellä. Kaari hyväksytään vain hahmon leveydellä tarkistettuna; `kaaret=false` poistaa sen, numero määrää säteen. `pehmea=false` poistaa nopeuden easingin. Reittipisteen kautta ei pyöristyksessä kuljeta täsmälleen: tarkan kosketuskohdan kanssa käytä kaaret=false tai jaa liike erillisiksi riveiksi.

`{t=0,hahmo="Kettu",persoona="hermostunut"}` tai persoona="rento" muuttaa idle-painonsiirron ja vilkuilun tahtia. persoona=false palauttaa oletuksen. Nimen sisältö antaa oman vaiheen myös yhtä pitkille nimille; istuessa ei lisätä lantion sivusiirtoa. Testikohtaus E_Eloisuus ja tarkat ajat: docs/E_ILMEET_LIIKKEET_TESTIT.md.

## VEGAS Pro 23: äänimerkit ja repliikit

Edit-Command Barissa aja `local T=require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone()); T.aanilista("Mall")`. Uusi Elokuva.Aanilista-moduuli tarvitaan myös Studiossa. Apuri tulostaa CSV:n yhdellä print-kutsulla ja palauttaa saman tekstin. Otsake on täsmälleen:

```text
aika_s;kesto_s;nimi;hakusana_en;huomio
1.125;0.500;aani: ding;notification ding;kuva
```

Kopioi Outputista vain CSV-teksti otsakkeesta viimeiseen riviin (ei aikaleimaa, Source-/Context-tietoja eikä muita tulosteita). Tallenna Muistiossa UTF-8-tiedostoksi, esimerkiksi Mall_aanet.csv. Sekunneissa käytetään desimaalipistettä ja kolmea desimaalia; erotin on puolipiste. Puolipisteen/lainauksen sisältävä kenttä lainataan, sisäinen lainaus kahdennetaan. Vihjeen rivinvaihdot muutetaan välilyönneiksi.

Mukana ovat kaikki aani-rivit (myös avatuista komboista), kävelyn/juoksun askelalueet, ravista, sammuta/sytyta, pudota/heita/ragdoll, siirtymät, zoomi-iskut ja kameran heilunta sekä nimetyt ele-/reaktiovihjeet. Ajat ovat kohtausaikoja: nimetyt merkit ja osiot ratkaistaan ennen vientiä. Äänen kesto tulee pituus-avaimesta; ilman sitä kesto on 0 ja huomio kertoo puuttuvasta kestosta. Kävelyn kesto tulee kesto-avaimesta tai reitin/nopeuden arviosta. Keskeyttävä siirto/liike katkaisee askelalueen. Dynaaminen reitinhaku ja putoamisen osuma pitää sovittaa lopulliseen kuvaan; arvio merkitään huomioon. Aikajanan hidastusta ei muunneta tallenneajaksi: nämä ovat pyydetysti kohtausaikoja.

Oma rivi: `{t=7.125,aaniVihje="Kolikko putoaa; Kettu säikähtää",aaniHaku="coin drop on tile",kesto=0.4}`. aaniVihje toimii yksin tai muun toiminnon lisänä eikä soita ääntä. aaniHaku antaa täsmälliset englanninkieliset hakusanat. Automaattisilla vihjeillä on englanninkieliset haut Kirjastossa; vapaalla vihjeellä oletus on foley sound effect, jos aaniHaku puuttuu.

VEGASissa valitse **Tools > Scripting > Run Script**, avaa repon **tools/vegas/Tuo_aanimerkit.cs**, valitse CSV ja anna videon **alkusiirto sekunteina** (0 jos video alkaa aikajanan nollasta). Skripti luo Marker-merkin nimellä `hakusana_en – huomio`. Jos kesto on yli 0.5 s, luodaan Region, jonka pituus tulee CSV:stä. Tasan 0.5 s on Marker. Tuo sama tiedosto uudelleen samalla siirrolla: olemassa olevat samat nimet eivät monistu. Tuonti ei lataa ääniä eikä tallenna projektia; Ctrl+Z peruu sen.

Samanaikaiset saman tyypin merkit yhdistetään samaan alkukohtaan: nimet säilyvät ` | `-eroteltuina, alue kattaa pisimmän keston. Näin VEGASin saman kohdan merkkirajoitus ei hukkaa vihjeitä tai siirrä niiden aikaa. Yhteenveto kertoo yhdistämisten määrän. Jos alkukohdassa oli oma merkki, sen nimi säilyy mukana. Koko tiedosto tarkistetaan ennen aikajanamuutoksia; virhe ilmoitetaan rivinumerolla.

Repliikeille vie Audacitystä Label-tekstit (alku TAB loppu TAB teksti). Aja samalla tavalla **tools/vegas/Tuo_repliikit.cs**, valitse .txt ja sama alkusiirto. Jokainen aikaväli tulee Regioniksi repliikin tekstillä. Repliikillä pitää olla loppu > alku; pelkälle pistemerkille ei arvata puheen kestoa. Eri alkuhetkillä päällekkäiset repliikit säilyvät erillisinä. Samasta alusta alkavat yhdistetään edellä kuvatusti.

C#-skriptit ajetaan vain VEGASissa. Ne käyttävät ScriptPortal.Vegas-rajapintaa ja .NETin vakiokirjastoja; asennuksia tai ulkoisia paketteja ei tarvita. Parserit ja käännös voidaan testata `powershell -File tools/vegas/testaa.ps1`. Toteutus on käännetty paikallisen VEGAS Pro 23:n DLL:ää vasten; Marker/Region-perusta kuvataan myös [valmistajan API-ohjeessa](https://help.magix-hub.com/video/vegas/22/en/content/topics/external/vegasscriptapi.html). Studio- ja VEGAS-testin tarkat ajat: docs/F_VEGAS_TESTIT.md.


## Keho- ja rakentaja-apurit (erä 3)

Uudet liikevalinnat ovat valinnaisia. Vanha kävelyn askelmitta säilyy; `asetukset.askelNopeus = 8` tai rivin `askelNopeus = 8` sovittaa animaation toteutuneeseen nopeuteen / 8. Kävely yli 10 nastaa/s varoittaa tarkistuksessa. Animaatio käynnistetään ennen paikan muuttamista.

```lua
{ t = 0, hahmo = "Kettu", kavele = "Ovi", esteet = true, kadet = "rauhallinen", askelNopeus = 8 },
{ t = 2, hahmo = "Kettu", pitele = "Rekvisiitta/Torni", asento = "vyotaro", kasi = "auto" },
{ t = 3, hahmo = "Kettu", irrota = true, pudota = true },
{ t = 4, osa = "Rekvisiitta/Torni", paikkaan = "Kettu.Kasi", kaari = 2, kesto = 0.8 },
```

`esteet=true` pakottaa saman reitinhaun myös asetuksella `reitinhaku=false`. `T.reitti(alku, loppu, {hahmo="Kettu"})` palauttaa reittipisteet ja tekstiraportin; tarkista ehdotus lavasteessa. `kadet="rauhallinen"` pitää käsivarsissa hillityn poosin ja vapauttaa sen liikkeen jälkeen; se ei vaihda hahmon animaatioassetia.

`pitele.asento` on `vyotaro`, `kainalo` tai `olka`: vartaloon suhteutettu kantopaikka. `kasi="auto"` valitsee aloitushetkellä kamerasta kauemman käden. Isolle esineelle ei voida taata vapaita kasvoja: tarkista kuvaraportti. `pudota=true` irrotuksessa tekee fysiikkakloonin ja piilottaa alkuperäisen; R palauttaa alkuperäisen. Tavallinen `irrota` säilyy paikalleen jättävänä ja varoittaa leijumisesta.

`paikkaan` on absoluuttinen Vector3, CFrame, osapolku tai `Kettu.RightHand` / `Kettu.Kasi`. String-kohdetta seurataan liikkeen ajan. `kaari` on lisänousu nastoina kaaren keskellä; vanha `liiku` pysyy suhteellisena. Edit-reittitarkistus arvioi liikkuvan kohteen Edit-paikasta ja kertoo rajoituksen.

`T.piste` ohittaa Piilossa-, näkymättömät, CanCollide=false- ja Sotku/Rekvisiitta-osat lattiakorkeudessa. Anna erikseen `lattiaY`, jos tarvitset poikkeavan tason. Paljas toistuva osa-/kyltti-/katsenimi varoittaa; käytä yksilöllistä nimeä tai slash-polkua kuten `Lavaste/Sotku/Tyyny`.

`T.arkistoi("Video")` siirtää kaikki workspace-tason Lavaste-alkuiset kansiot/mallit sekä tavalliset arkistoryhmät. `T.palautaArkistosta("Video")` palauttaa myös käsin arkistoidut lapset. Kohteen nimiristiriita keskeyttää ennen ensimmäistä siirtoa. Valikoiva palautus:

```lua
T.palautaArkistosta("Video", {lavasteet={"Lavaste_Piha"}, hahmot={"Kettu"}})
```

Muut valinnat: `pisteet`, `kamerat`, `rekvisiitta` (ryhmän lasten nimet). Valitsemattomat jäävät arkistoon; arkisto poistetaan vain tyhjänä. Olemassa oleva ei-tyhjä kohde ei korvaudu. Studio-testit: `docs/ERA3_KEHO_TESTIT.md`.


## Testaus- ja muokkausapurit (erä 4)

Playn **clientissä** (LocalScript tai Client Command Bar): `T.testiajo("Mall", {0.3, 16.3, 48.5})` ajaa jokaisen näytteen alusta pikakelaten ja palauttaa yhden tekstin: kameran XYZ/FOV, hahmojen XYZ ja lattiakorkeus, pään 9:16-rajautuminen, säteen näkyvyys sekä osakohtaiset lavasteosumat. Viimeinen näyte jää pysäytetyksi. Aika 0 näytteistetään 0.01 s kohdalla. Pikakelaus ei vastaa reaaliaikaista fysiikkatestiä. Kuvasarjatila pitää ensin poistaa; muut pysäytykset voivat estää testin. Uusi R keskeyttää vanhan testin.

`T.tormaysvahti("Mall", 48, 49)` kelaa alkuun ja mittaa varsinaisen välin normaalilla kellolla noin 0.1 s välein (raportissa uudet kontaktit, enintään 500). Palauttaa yhden tekstin ja jättää loppukuvan pysäytetyksi. Käytä tätä fysiikan arviointiin. `T.pisteet()` palauttaa pisteiden korkeudet ja toisena arvona poikkeamavaroitukset; `T.nimet("Mall")` palauttaa epäselvien osa-/kyltti-/katseviitteiden täydet polut. Pisteiden ja nimien kevyt tarkistus kuuluu myös `T.tarkista`:an. `T.ovenKaanto` on erän 1 apuri.

Ohjaajan R ja `ElokuvaUudelleen` lukevat nyt kohtausmoduulin tuoreesta kloonista. Päivitä **clientissä näkyvän** kohtausmoduulin Source Studio-editorilla tai Studio-oikeuksin toimivalla yhteydellä ja paina R. Tavallinen peliskripti ei saa kirjoittaa Sourcea. Serveriin tehty Source-muutos ei kaikissa Studio-työtavoissa välity käynnissä olevaan clientiin: varmista clientin sisältö. Työkalumoduulien ja lavasteen päivitykset vaativat edelleen Playn uudelleenkäynnistyksen. Rikkinäinen uusi kohtaus jättää vanhan ajon rauhaan ja varoittaa.

Edit / Command Bar, omat dataa palauttavat kohtausmoduulit:

```lua
T.korvaa("Koe", 'kesto = 0.5', 'kesto = 0.8') -- tavallinen teksti, kaikki osumat
T.poistaRivit("Koe", function(ev, i) return ev.t == 2 end)
T.lisaaRivit("Koe", 2, {{t=1.5, hahmo="Kettu", ilme="shokki"}})
```

`ennen` on tapahtuman järjestysnumero; N+1 lisää loppuun. Poisto ja lisäys säilyttävät muun lähteen ja korjaavat tarvittavan pilkun. Ne tukevat yhtä suoraa `tapahtumat = { {...}, {...} }` -taulukkoa; laskennalliset rivit, sisäkkäiset osiot ja interpoloidut merkkijonot hylätään selityksellä. Lisättävät rivit ovat Lua-taulukoita, eivät lähdetekstiä. Uusi lähde ladataan väliaikaisena moduulina ennen tallennusta. Tämä **suorittaa moduulin** eikä ole pelkkä kääntäjä: käytä vain omia sivuvaikutuksettomia datakohtauksia. Virheessä alkuperäinen Source säilyy; onnistumisteksti kertoo osumamäärän. Se ei korvaa `T.tarkista`:n semanttisia tarkistuksia.

`T.runko({{alku=0,loppu=2,teksti="Hello"}, {alku=2,loppu=2.5,teksti="Oh"}}, {yhdistaLyhyet=true})` ottaa repliikkiajat suoraan. `T.runko("Koe", ajat, opt)` tallentaa rungon Kohtaukset-kansioon. `yhdistaLyhyet=true` jättää alle 1.2 s repliikin edelliseen kuvaan; kommentti ja nimetty merkki säilyvät. Ilman valintaa vanha yksi kamera per merkki -käytös säilyy.


## Viimeistely ja raporttien tarkennukset (erä 5)

Kuvatarkastus valitsee päätellyksi kohteeksi yhden keskellä olevan äskettäin aktiivisen hahmon. Ilman aktiivisia hahmoja käytetään näkyvää edellistä kohdetta tai lähintä näkyvää hahmoa. Pääteltyjen kohteiden huomiot ovat **INFO**; anna `kuvakohteet={"Kettu","Aiti"}` saadaksesi molempien varsinaiset varoitukset. Profiili ei enää tuota ilmevaroitusta: kasvot–kamera-pistetulon raja on −0.1. Jatkuvuushavainnot ovat edelleen varoituksia.

Reittitarkistus merkitsee leveysarvion osumat `VARTALO` (torso) tai `KÄSI` (vain ulompi leveys). Tämä on ennakkoarvio; toteutunut kehonosa näkyy `T.tormaysvahti`:ssa. `T.tarkista` varoittaa myös kameraosien 180°-puolenvaihdosta saman liikkeen aikana sekä nopeista poosinvaihdoista. Suhteutetun/liikkuvan kameran ja kaarevan reitin ruutusuunta on tarkistettava kuvasta. Pidä alle 2 s otoksessa enintään yksi käsipoosin vaihto; käytä napakkaa vain isoon reaktioon.

`asetukset.katseNopeus=180` rajoittaa lopullisen kaulakierron muutosta 180 asteeseen kohtaussekunnissa, myös johto- ja idle-kerrosten jälkeen. Ilman valintaa aiempi nopeus säilyy. Saman rivin `kaanny` ja `katse` samaan kohteeseen eivät tuota taakse katsomisen varoitusta käännöksen aikana.

`T.aanilista("Mall")` yhdistää oletuksena 0.1 s sisällä alkavat vihjeet: ensimmäinen aika, viimeisin loppu, kaikki nimet/hakusanat/huomiot. Ikkuna lasketaan ryhmän ensimmäisestä ajasta, ei ketjuttamalla. Ilme ei tee lisävihjettä riville, jolla on ääni tai oma äänivihje. CSV-rakenne ja VEGAS-tuonti säilyvät. `T.aanilista("Mall", {yhdista=false})` säilyttää erilliset vihjerivit.

```lua
local L = T.rakentaja("Lavaste_Uusi")
L:teksti(naytto, "12:34", {vari={255,255,255}, fontti="GothamBold", hehku=true})
-- Valintataulukko: oletuksena kontrastiväri ja PixelsPerStud=150; pikselit= voi muuttaa.
-- Vanha positional-kutsu säilyttää aiemman 50:n ja värin.
L:osa("Taivas", Vector3.new(40,22,0.2), CFrame.new(0,11,20), {20,20,30}, nil, {tausta=true})
T.taustat(false, L.malli) -- piilottaa Tausta=true-osat; true palauttaa tämän T-instanssin muistamat liput
L:julkisivu("Talo", Vector3.new(0,0,0), {koko=Vector3.new(24,10,20)})
```

`julkisivu` tekee ohuet ulkoseinät, lattian, katon ja 5.2 nastan kulkuaukon karmeineen. Se ei korjaa vanhan arkiston taloa automaattisesti. Merkitse vanha Taivas-seinä `Tausta=true` ennen piilotusta. `T.taustat` ei poista osia; palautus käyttää saman ladatun Tyokalut-moduulin muistia (tallenna place ennen Edit-muutoksia).

```lua
{t=0, hahmo="Kettu", poosi="katsoo_puhelinta"},
{t=1, hahmo="Kettu", reaktio="hiki", reaktiotyyli="sarjakuva2d"},
{t=3, lumivyory="Lavaste/Kaappi/Irtotavarat", kohde="Aiti", kesto=1.2, kaari=3},
-- Sama nimettynä kombona:
{t=3, kombo="lumivyory", osa="Lavaste/Kaappi/Irtotavarat", kohde="Aiti", kesto=1.2},
```

Puhelinpoosi pitää käden rinnalla ja katseen alaspäin. 2D-tyyli käyttää pään vieressä selkeitä typografisia !/?-merkkejä ja sinisiä vinoviivoja hikipisaran sijaan; aiemmat reaktiot/efektit säilyvät. **Älä lisää reaktioita ilman pyyntöä.** Uusi tyyli vaatii käyttäjän kuva-arvion ennen tuotantokäyttöä.

Lumivyöryn lähde on 1–40 erillisestä esineestä koostuva kansio/malli, ei kaapin runko. Se tekee porrastetut, pyörivät lennot kohteen ympärille ja lattialle jäävän kasan. Lennot ovat ohjattuja ja ilman fysiikkatörmäyksiä; ne voivat kulkea muiden lavasteosien läpi. Valitse avoin lentoreitti ja tarkista kuva. Alkuperäiset piilotetaan; R palauttaa ne ja poistaa kloonit. Kesto koskee yhtä lentoa, viimeinen alkaa 0.04*(N−1) s myöhemmin.

`T.runko(ajat, {elava=true})` lisää yli 1.5 s repliikkikuvaan pienen nyökkäyseleen ja vapautuksen. Se on muokattava ehdotus, ei jokaiselle repliikille sopiva lopullinen ohjaus. Ilman valintaa vanha runko säilyy. `T.ilmetuki("Aiti")` antaa ilmeittäin FaceControls/decal/ei tukea -taulukon; FaceControlsin olemassaolo ei takaa näkyvää ilmettä kaikilla päillä. Tarkistus varoittaa puuttuvasta klassisen pään decal-kartasta; käytä `T.ilmekartta`-apuria hyväksytyillä omilla kuvilla.

```lua
local osat, kansio = T.rekvisiitta("tietokone", CFrame.new(0,1,0), {nimi="PC"})
-- osat.Torni ja osat.Monitori ovat erillisiä malleja; kummassakin Kahva-attachment.
local irrotetut = T.jaaMalli(malli, {"Torni"})
```

Pohjat: `tietokone`, `kuulokkeet`, `laukku`, `puhelin`, `laatikko`, `pelikonsoli`. Ne ovat nimettyjä Roblox-perusosista tehtyjä pohjia ilman ulkoisia assetteja. `opt.nimi` erottaa kopiot; nimiristiriita ei korvaa vanhaa. `jaaMalli` siirtää valitut suorat lapset sisarusmalleiksi, säilyttää maailman CFramet ja lisää osalle Kahvan. Kohdenimiristiriita tai osien välinen weld/constraint estää jaon ennen siirtoja; irrota liitos tietoisesti ensin.

## Studio-korjaukset 2026-10-04

Uusintatestit: [12 korjauksen kohtaukset, ajat ja mittausrajat](STUDIO_2026_10_04_TESTIT.md).
Havainnot odottavat Studio-hyväksyntää parannuslistassa.

- `T.testiajo`: reaaliaikainen odotus jatkuu aikaisintaan seuraavalla päivityskierroksella.
  Esikelaus ja apurin odotus katkeavat viimeistään 3000 päivityksen jälkeen selkeään ilmoitukseen.
- PFS-agentin säde on hahmon torso+käsi-puolileveys +0.25, ylöspäin kokonaisluvuksi pyöristettynä.
  Sekä ajon että ennakkotarkistuksen polku säilyttävät PFS:n viimeisen välipisteen; kaarisovituksessakin tarkistetaan sama leveys.
- Pintatarkistus ohittaa kokonaan toisen laatikon sisään jäävät pintalaikut. Raportti ryhmitellään mallin mukaan,
  enintään 10 ryhmää ja yhteenveto; täydellinen havaintotaulukko säilyy. Kierrettyjen laatikoiden/meshien peitosta ei tehdä varmaa päätelmää.
- Nimetty kameraosa leikataan myös esteen sisällä, ja siitä varoitetaan ajossa. Pistetarkistuksen toleranssi on 0.005 nastaa.
  Lattian +0.5 turvaraja säilyy. Istuvan hahmon suhteutettu lähikuva käyttää automaattisesti todellisten päänkulmien kehystä;
  `kehys=false` poistaa tämän. Jos turvallista kehystä ei löydy, varoitus neuvoo kameraosan käyttöön.
- Lähekkäisten hahmojen kasvo- ja reunavalojen kirkkaus jaetaan lähistöllä olevien kasvovalollisten hahmojen määrällä.
  Yksittäisen hahmon arvot säilyvät. Valot päivittyvät 0.1 s välein; vähintään viiden hahmon ryhmästä tulee yksi huomio.
- `valot + valkkyy` käyttää kohtauskelloa ja palauttaa välkyntää edeltäneen tilan.
  Myöhempi samojen valojen komento voittaa. Samalla rivillä `sammuta`/`sytyta` voittaa välkynnän.

## Kamera ja Studio-korjaukset 2026-10-05

Käyttäjän 71f4e7c-kokeessa #95 läpäisi (2632 osaa, 0 muutosta), mutta uudelleenajo ja vanhojen poosien ulkoasu hylättiin (#97–98). Tämän kierroksen korjausten [Studio-testit ja hyväksymisrajat](STUDIO_2026_10_05_TESTIT.md) ovat ajamatta.
[Kilpailijatutkimus](TUTKIMUS_KILPAILIJAT_2026_10.md) erottaa kuvanäytehavainnot automaattisista arvioista ja puuttuvista äänimittauksista.

### Helpot kameraliikkeet

Alla olevat kameraliikkeiden kestot käyttävät kohtauskelloa. Vanha käsivaravärinä säilyy reaaliaikaisena; sen sitominen kelloon vaatii kasivaraKello=true.
Uusi kameranvaihto lopettaa edellisen otoksen liikkeen. Käytä yhtä varsinaista liiketapaa per rivi.

| Avain | Arvo, yksikkö ja oletus | Esimerkki |
|---|---|---|
| asetukset.kameraElo | 0…1, oletus 0; hidas elo yli 1 s otoksissa vain erikseen valittuna | kameraElo=0.25 |
| drift | Rivin ohitus: false tai 0…1. Pysyy seuraavaan leikkaukseen. | drift=false valvontakameraan |
| seuranta | Hahmon nimi, uusi pehmeä seuraaminen | seuranta="Kettu" |
| seurantaViive | Positiivinen aikavakio sekunteina, oletus 0.18; noin 63 % korjauksesta yhdessä aikavakiossa | seurantaViive=0.15 |
| etaisyys seurannassa | Vector3 hahmon juuren paikallisessa suunnassa; oletus (0,3,10) nastaa | etaisyys=Vector3.new(2,3,9) |
| kaariajo | Astetta kohteen ympäri; negatiivinen toiseen suuntaan | kaariajo=-25 |
| pushIn | Etäisyyden vähennysosuus, 0 < arvo < 1 | pushIn=0.2 |
| pullOut | Etäisyyden lisäysosuus, positiivinen | pullOut=0.3 |
| whipPan | {alku="Kettu", loppu="Isa"}; kesto oletus 0.25 s | whipPan={alku="Kettu",loppu="Isa"} |
| dollyZoom | Etäisyyden kerroin, positiivinen; uusi, renderissä alustettava vertigo-muunnelma | dollyZoom=1.5, kohde="Kettu" |
| nopeusramppi | {alku=0.2,loppu=2}; suhteelliset positiiviset nopeudet | Liike kiihtyy ja päättyy silti samassa kohdassa/kestossa. |
| suunta | "In", "Out" tai "InOut", kameralla oletus InOut | tyyli="Quad", suunta="Out" |
| kaari kameraosan liu'ussa | Luku = nousu tai Vector3 = sivu/nousu/syvyys alkukameran suunnassa, nastoina | kaari=Vector3.new(1,0.5,0) |
| liuku kameraosalle | Siirtymän kesto sekunteina | kamera="K2", liuku=1.2 |

```lua
asetukset = { kameraElo=0.25, kasivara=0 },
tapahtumat = {
    {t=0, kamera={kohde="Kettu",rajaus="puoli"}, pushIn=0.2, kesto=1.2, suunta="Out"},
    {t=1.4, seuranta="Kettu", seurantaViive=0.18, etaisyys=Vector3.new(2,3,9), drift=false},
    {t=1.4, hahmo="Kettu", kavele="Ovi", kesto=2},
    {t=3.6, kamera={kohde="Kettu",rajaus="puoli"}, kaariajo=25, kesto=1.5},
    {t=5.3, kamera={kohde="Kettu",rajaus="lahi"}, pullOut=0.35, kesto=0.8},
    {t=6.3, whipPan={alku="Kettu",loppu="Isa"}, kesto=0.25, drift=false},
    {t=7, kamera={kohde="Kettu",rajaus="puoli"}, pushIn=0.25, kesto=2,
        tyyli="Linear", nopeusramppi={alku=0.2,loppu=2}},
    {t=9.2, kamera={kohde="Kettu",rajaus="puoli"}, dollyZoom=1.5, kohde="Kettu", kesto=1.2},
    {t=10.6, kamera="K2", liuku=1.2, tyyli="Sine", suunta="InOut", kaari=Vector3.new(1,0.5,0)},
}
```

Push/pull/kaariajo ovat olemassa olevan liike-toiminnon helppoja avaimia; vanhat liike/maara-rivit säilyvät.
dollyZoom laskee lähtöetäisyyden renderissä saman hetken siirtojen jälkeen. Vanha vertigo säilyttää PR #20:n tapahtumahetken etäisyysmittauksen ja tween-ajoituksen. Se pitää kohteen kuvakoon likimain samana muuttamalla etäisyyttä ja FOV:ia; kertoimen 0.25…4 ja dollyn FOV:n 4…115° rajat rajoittavat äärimmäisiä arvoja.
Whip pan kääntää kameraa paikallaan ja seuraa molempien kohteiden nykyisiä pisteitä. Sijoita lähtökamera niin, etteivät kohteet ole sen keskipisteessä.
Nopeusramppi toimii nimetyssä liikkeessä, kameraradassa, dolly zoomissa, whip panissa ja kameraosan liu'ussa. Se integroi lineaarisesti muuttuvan nopeuden, normalisoi päätepisteen ja käyttää sen jälkeen easingia; käytä tyyli="Linear", jos haluat pelkän nopeusrampin. Se ei muuta äänen tai hahmoanimaation nopeutta eikä seurannan viivettä.

Drift ei kerrostu nimettyyn liike-ajoon, dolly zoomiin eikä hahmon pään POV-kuvaan. Muihin moodeihin, esimerkiksi seurantaan, se voi kerrostua; käytä drift=false täsmälliseen mittaukseen. Viimeisen otoksen päättymistä ilman seuraavaa leikkausta ei aina tiedetä, joten sitä käsitellään pitkäkestoisena. Drift on hidas siirto, ei rajattomasti paikallaan värisevä kamera: pitkän otoksen lopputulos pitää tarkistaa.
Vanha kohtaus säilyttää kameransa ilman lisäasetuksia: uuden kameraElo-asetuksen oletus on 0. Aiemmin kirjoitettu elavakamera=true/luku säilyttää vanhan liikkeen myös lyhyissä otoksissa ja vertigon kanssa. kameraElo ja rivin drift ohittavat sen; uusi drift rajautuu yli 1 s otoksiin ja väistyy dollyn ajaksi. kasivara säilyttää vanhan reaaliaikaisen kohinansa. Uusi asetukset.kasivaraKello=true sitoo sen kohtauskelloon (myös pysäytykseen).

Kameraosien liuku tukee kaarta ja kaikkia kolmea easing-suuntaa. Suhteellisen kamera-taulukon vanha liuku säilyttää aiemman InOut-käytöksen; käytä nimettyjä osia kaarevaan siirtymään.
Kaari ei ole reitinhaku: tarkista seinät ja kuvakohteen peitto. Nykyinen BlurEffect ei ole aito motion blur.

T.tarkista(nimi) arvioi yli 1,5 s otokset, joilta puuttuvat kameraelo ja nimetyn kohteen liike. Ajossa vertaillaan 0,2 s välein toteutunutta kameraa, FOV:ia sekä nimetyn hahmon juurta, päätä, käsiä ja vartaloa. Yksi varoitus per paikallaan oleva otos. Kameraosalle anna kuvakohteet={"Kettu"}, jotta kohteen eleet tunnetaan. Edit-varoitus on heuristiikka: se ei simuloi ilmeitä tai kaikkia animaatioita.

### Vanhojen kohtausten oletukset ja uudet valinnat

PR #20:n poosit ja istumiskorkeus säilyvät ilman muutoksia kohtausdataan. Uudet valinnat ovat toisistaan riippumattomia:

| Avain | Oletus | Uusi toiminta |
|---|---|---|
| asetukset.istuinsovitus | 1 | 2: sovita reisien alapinnat; tunnista myös näkymätön ElokuvaIstuin=true-osa. |
| asetukset.poosiversio | 1 | 2: väljemmät ylpea, osoita_itseaan (myös _v), kadet_poskille, nayttaa_lihaksia, kadet_lanteille sekä istuu/istuu_rento-käsien IK reisille. |
| asetukset.ikTurva | false | true: lisää käden koon huomioiva torso-/pääväistö ja rinnan edessä alhaalla olevaa kyynärpäätä suosiva kustannus. |
| asetukset.sailytaIstuminen | false | true: leikkauksessa=true-siirto säilyttää istuu-alkuisen pohjan ja sovittaa uuteen istuimeen siirron jälkeen. Jos tukea ei löydy tai pohja=false, pohja vapautuu. |
| asetukset.alkukuva | false | true: ajossa t=0-siirrot ennen pooseja, kesto=0, kumpikin kerran. Nivelet asetetaan Transformilla; osien CFrameja ei kirjoiteta. |
| rivin sailyta | false | true: osittainen poosi säilyttää edellisen poosin muut nivelten tavoitteet. koko=true määrittelee koko poosin. |
| asetukset.kameraTurva | false | true: kameraosan kuvakohteet osallistuvat myös ajon turvakohteen valintaan. |
| asetukset.kasivaraKello | false | true: käsivaravärinä seuraa kohtauskelloa. |

Uudelleenkäynnistys palauttaa juuret absoluuttisesti ensimmäisessä valmistelussa/ajossa talletettuihin CFrameihin vanhojen liikkeiden, poosien ja skaalan purun jälkeen. Vasta sitten valmistellaan kamera ja käsitellään uuden ajon rivit. E.valmistele ei aja t=0-rivejä. alkukuva=false säilyttää vanhan aikajanan järjestyksen ja poosien kestot; alkukuva=true esiasettaa nivelet ennen esilatausta. Motor6D:n ensimmäisen näkyvän ruudun toteutuminen pitää tarkistaa Studiossa.

Istumapohja säilyy normaalisti osittaisen poosin alla kuten PR #20:ssä. sailyta=true voi säilyttää myös aiemman vartalokierron ja rannetaivutuksen: tällöin samat olka- ja kyynärkulmat eivät tarkoita samaa käden maailmansijaintia. poosi=false vapauttaa poosin.

kohde="paa"-IK:n siirto on UpperTorson suunnassa kuten PR #20:ssä. kyynarpaa="alas" tai "ulos" on uusi tietoinen valinta. IK:n turvakustannus ei takaa törmäyksettömyyttä kaikilla avatar-mitoilla. Versiossa 2 näkymättömän istuimen pitää olla CanQuery=true; reisien ja pinnan väliin jää 0,03 nastan vara. Monimutkainen mesh/kalteva istuin tarvitsee kuva-arvion. Seisovan hahmon istuinläpäisystä annettava varoitus ei muuta hahmon paikkaa.

```lua
asetukset = {istuinsovitus=2, poosiversio=2, ikTurva=true,
    sailytaIstuminen=true, alkukuva=true, kameraElo=0.25},
tapahtumat = {
    {t=0, hahmo="Kettu", siirra="Istumapaikka", taso=true},
    {t=0, hahmo="Kettu", poosi="istuu"},
    {t=1, hahmo="Kettu", poosi={paa={15,0,0}}, sailyta=true},
    {t=1.5, hahmo="Kettu", katse="Isa", raja=45, vartalo=false},
    {t=2, hahmo="Kettu", poosi={oKasi={kohde="paa",siirto=Vector3.new(1.4,-0.35,-0.8),kyynarpaa="alas"}}},
}
```

Katseen uusi raja on 0…110 astetta. Ilman raja-avainta vanhat kääntymisen aikaiset rajat säilyvät. vartalo=false estää katseen automaattisen vartalokäännön; se ei peru erillistä vartalopoosia, hengitystä tai kaanny-toimintoa. Takana olevan katsekohteen Edit-varoitus on arvio.

### Ajoneuvo, Edit-tarkistus ja apurit

```lua
{t=0, hahmo="Kettu", kyydissa="Lavaste/Vaunu"},
{t=1, osa="Lavaste/Vaunu", liiku=Vector3.new(0,5,-20), kesto=3, tyyli="Quad", suunta="In"},
{t=4.5, hahmo="Kettu", kyydissa=false},
```

Kyydissä hahmon juuri säilyttää suhteensa mallin/osaan koko pivot-CFrameen, myös kallistukseen. Irrota kyydistä ennen omaa kävelyä, hyppyä tai nousua: kiinnitys voittaa juuren muun liikkeen. siirra ja uudelleenkäynnistys vapauttavat kiinnityksen. Jos malli poistuu, kiinnitys loppuu. Osa-liikkeen vanha easing-oletus Out säilyy; uusi suunta="In" antaa kiihtyvän liikkeen.

Editin kameratarkistus käyttää ajoitettua siirra-kohdetta ennen otosta. Jos hahmon paikkaa ei voida päätellä kävelyn, istuutumisen tai kyydin vuoksi, se jättää kyseisen hahmon peittovaroituksen tekemättä. Se ei laske täydellistä Play-asentoa. Tarkistus laskee juuren ja pään CFrame-arvot kirjoittamatta niitä Instanceihin, myös virhepolussa. Siirrettyjen hahmojen keskinäistä peittoa ei arvioida niiden vanhoista Edit-rungoista; varmista se Playssa.
Kaanna-raportti yhdistää saman mallin havainnot, kertoo aikavälin ja määrän ja ohittaa jo lähtöasennossa koskettavat parit. Pintaraportti on edelleen enintään kymmenen ryhmää ja yhteenveto; tärkeät viestit lajitellaan ennen pintaryhmiä.

```lua
-- Playn clientissä:
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut)
local teksti, parit = T.tarkistaOsumat("Vuoristorata", {alku=0,loppu=5})
T.kameraKoe("K_Koe", Vector3.new(0,6,10), "Kettu")

-- Editissä:
T.piste("Roikkuu", Vector3.new(0,8,0), Vector3.new(0,8,-1), {ilmassa=true})
```

T.tarkistaOsumat mittaa normaalilla kohtauskellolla 0,1 s välein ja raportoi täydet osapolut ryhmissä HAHMOT, OMA ja LAVASTE. OMA sisältää saman hahmon käsi–vartalo/pää/olkavarsi-osumat; LAVASTE sisältää käsien ja käsivarsien osumat myös CanCollide=false-koristeisiin. Saman parin toistot yhdistetään; raportin aikaväli voi sisältää välissä osumattomia hetkiä. Lyhyemmät kuin 0,1 s kontaktit voivat jäädä väliin.

Apuri tallentaa kellon, pysäytys-/kuvasarja-attribuutit ja asetukset. Se palauttaa käynnissä olleen kohtauksen aiempaan aikaan uudelleenajolla ja sen jälkeen kellotilan. Satunnaiset/fysiikkaan perustuvat tapahtumat eivät välttämättä toistu identtisinä; tämä palautus on osittainen eikä täydellinen fysiikkatilan tilannekuva. Uudempi R-ajo keskeyttää palautuksen. Testaa pysäytys ja jatko apurin jälkeen ennen nauhoitusta.

T.kameraKoe siirtää kameraosan Play-clientissä, vaihtaa näkymän siihen, pysäyttää kellon ja tulostaa T.kamera-rivin Edit-tilaan kopioitavaksi. Se ei tallenna Play-muutosta pysyvästi. T.pisteen neljäs argumentti hyväksyy uuden taulukon tai vanhan numeerisen lattiaY:n; ilmassa=true säilyttää annetun Y:n ja hiljentää korkeuserovaroituksen. ilmassa=false poistaa merkin.

### Tarkistuksen suoja ja pysäytys/uudelleenajo (#95–96)

`T.tarkista` ja `T.tarkistaTeksti` eivät siirrä alkuperäisiä osia edes väliaikaisesti. Käytä sivuvaikutuksettomia dataa palauttavia kohtausmoduuleja: tarkistus lataa kohtausmoduulin require-kutsulla, joka ei ole mielivaltaisen koodin hiekkalaatikko. Tarkka muuttumattomuuskoe: [tools/testaa_edit_muuttumattomuus_studiossa.luau](../tools/testaa_edit_muuttumattomuus_studiossa.luau).

Ajo hylkää Hahmot-kansion juuren, jonka etäisyys origosta on yli 100000 nastaa tai CFrame sisältää NaN/Inf-arvon. Tarkistus tehdään ennen valmistelua, rivin suoritusta sekä renderöinti-/simulaatiopäivityksissä. VIRHE jää Outputiin ja `E.C.ajovirhe`-kenttään; kello jäätyy, jonot ja tweenit peruuntuvat. Jatka-komento ei vapauta virhetilaa. Korjaa tai luo vioittunut hahmo uudelleen Editissä ja aloita uusi ajo; suoja ei yritä rekonstruoida jo rikkoutunutta geometriaa.

Playn clientissä nämä voi asettaa samassa kutsussa kummassa järjestyksessä tahansa, ilman odotusta:

```lua
workspace:SetAttribute("ElokuvaPysahdy", 0.7)
workspace:SetAttribute("ElokuvaUudelleen", os.clock())
```

Uudelleen-attribuutin arvon on vaihduttava jokaisella pyynnöllä. Ohjaajan on oltava käytössä. Ydin lukee tavoitteen ajon alussa ja estää vanhaa renderöintikierrosta kuluttamasta uuden ajon pysäytystä ennen Ohjaajan callbackia. Ruutu rajataan tavoiteaikaan; esilataus ei kuluta pyyntöä. `ElokuvaJatka=true` jatkaa normaalisti. Testi: [tools/testaa_pysaytys_uudelleen.client.luau](../tools/testaa_pysaytys_uudelleen.client.luau).
