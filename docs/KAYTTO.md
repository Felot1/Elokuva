<!-- Kopio Studio-puolen Claude-taidosta (roblox-elokuva). Kohtaustiedostojen ja Tyokalut-apurien käyttöohje. Pidä ajan tasalla, kun lisäät ominaisuuksia. -->


# Roblox Elokuva v4 – kohtaukset ja lavasteet

Käyttäjä tekee YouTube Shorts -videoita (9:16, englanniksi) Roblox-animaatioina. Studioon on asennettu Elokuva v4 -työkalu, joka ajaa kohtauksen aikajanalta. Puhu käyttäjälle suomea. Käyttäjä ei ole kokenut Studion käyttäjä: anna tarkat, lyhyet ohjeet. Tavoitetyyli: nopeat meemi-shortsit (lähikuvat, ilmeet, eleet, zoomit, efektit, äänet).

## Rakenne (älä asenna uudelleen, älä lue moduuleja turhaan)
- ReplicatedStorage > Elokuva (ydin: kello, tweenit, aikajana, jakelija, tarkistus) + lapsimoduulit:
  Kirjasto (KAIKKI nimetyt poosit, eleet, ilmeet, äänet, filtterit, tekstityylit, reaktiot, partikkelit, kombot, kansikuvatyylit – lisää uudet tänne),
  Ruutu (UI), Kamera, Keho (liike/fysiikka/rekvisiitta/joukot), Ilmaisu (poosit/IK/eleet/katse/ilmeet), Efektit, Aani, Lavaste, Kansikuva (thumbnail), Tyokalut (Edit-apurit, ei ladata pelissä).
- Varmuuskopio vanhasta v3:sta: ServerStorage > Elokuva_v3_varmuuskopio. Esimerkkikohtaus kaikista ominaisuuksista: Kohtaukset > Demo_Elokuva4.
- ReplicatedStorage > Kohtaukset > <Nimi> (ModuleScript, yksi per video). StarterPlayerScripts > Ohjaaja (LocalScript): `local KOHTAUS = "Nimi"`; R tai workspace-attribuutti ElokuvaUudelleen = alusta; K tai attribuutti ElokuvaKansikuva = hyppää kansikuvaan (thumbnail).
- Workspace > Hahmot (R15, uniikit nimet), Kamerat (Partit, kamera katsoo LookVectorin suuntaan), Pisteet (Partit lattialla), lavastemallit, Rekvisiitta.
- ServerStorage > Hahmopohjat > Kettu (käyttäjän vakiohahmo). Arkistoidut lavasteet: ServerStorage > Video_<nimi>.
- Käyttö: Play → klikkaa pelinäkymää → R = kohtaus alusta. Nauhoitus OBS:llä 9:16-rajauksella.

## Työtapa (Roblox Studio MCP -työkalut)
1. `list_roblox_studios` → studio_id. `get_studio_state`: muokkaukset vain Edit-tilassa (`multi_edit` ei toimi Playssä).
2. Apurit (Edit, `execute_luau`): `local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())` (Clone ohittaa require-välimuistin).
3. Tutustu lavasteeseen halvalla: `return T.yhteenveto()` (hahmot, pisteet, kamerat sijainteineen).
4. Kohtaus: `multi_edit` (uusi: className ModuleScript, ensimmäinen old_string "") tai `T.kohtaus(nimi, [==[ ... ]==])`; sitten `T.valitse(nimi)` ja `return T.tarkista(nimi)` → virhemäärä, viestit, pituus. Tarkistus huomaa kirjoitusvirheet (tuntematon avain/hahmo/poosi/ilme/kamera jne.). Korjaa vain virheelliset rivit.
5. Testaa vain tarvittaessa: `start_stop_play` → Client-`execute_luau`: `workspace:SetAttribute("ElokuvaUudelleen", os.clock())` käynnistää alusta (odota että ElokuvaAika < 0.5). Varoitukset: kuuntele `LogService.MessageOut` ja palauta lista. Kuva tietystä hetkestä: `workspace:SetAttribute("ElokuvaPysahdy", t)` jäädyttää kohdassa t, `ElokuvaJatka = true` jatkaa, `ElokuvaAika` = nykyinen aika; sitten `screen_capture`. Kansikuva: `workspace:SetAttribute("ElokuvaKansikuva", os.clock())` kelaa kansikuvaan, odota kunnes `ElokuvaKansikuvaValmis == true`, sitten `screen_capture`. Lopuksi `start_stop_play` pois. (Client-execute_luau on eri VM kuin peli → ohjaa attribuuteilla, älä requirea Elokuvaa sieltä.)
6. Pyydä käyttäjää tallentamaan (Ctrl+S).
7. Varatapa, jos Studio-MCP puuttuu: computer use. Command Bar on monirivinen (Enter = uusi rivi, ajo Run-painikkeella): klikkaa → ctrl+a → ctrl+v → Run. Kirjoita koodi suoraan leikepöydälle (computer_write_clipboard), ei ensin tiedostoon. Skriptin sisältö: `game.ReplicatedStorage.Kohtaukset.Nimi.Source = [==[ ... ]==]`. Output: Window > Output.

## Kohtaustiedosto
```lua
return {
	asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = true, fov = 70, automaattinen = 2,
		idle = true, kasivara = 0.25, otsikko = "Caption <font color='#FF2B2B'>red</font>", otsikkotyyli = "tiktok",
		musiikki = nil, musiikkiVoimakkuus = 0.35, filtteri = nil, saa = nil, sumu = nil,
		rapytys = true, huulet = true, automaattitarkennus = true, alku = nil, pysahdy = nil, kelausnopeus = nil,
		laatu = 2, elavyys = 1, kansikuva = { teksti = "2-4 *WORDS*", emoji = "😱" } },
	tapahtumat = {
		{ t = 0, kamera = { kohde = "Kettu", rajaus = "puoli", kulma = "vino" } },
		{ t = 0.8, hahmo = "Kettu", poosi = "kadet_poskille", napakka = true, ilme = "shokki", reaktio = "!", kombo = "vineboom" },
	},
}
```
- t = sekunnit (kohtausaika; hidastuu hidastuksessa). Nimet ovat tarkkoja (isot kirjaimet).
- Yksi päätoiminto per rivi. Samalle hahmoriville saa lisätä `ilme`, `katse`, `reaktio`, `aani` (lisät). `aani` ja `kombo` kulkevat minkä tahansa rivin mukana. Kameran avaimet (kamera, fov, zoomi, ajo, kasivara, kallistus, heilunta, tarkennus, siirtyma) voi yhdistää.
- Testiajo: `alku = 12` aloittaa kohdasta 12 (pikakelaus äänettömänä), `pysahdy = 14.5` jäädyttää kuvan. Poista ennen nauhoitusta.
- Uusissa kohtauksissa aina `laatu = 2` (elävämpi animaatio, ks. Laatu 2) ja `kansikuva` (thumbnail videon loppuun, ks. Kansikuva).
- Hahmokohde: `hahmo = "Nimi"` | `{"A","B"}` | `"Zombi_*"` (etuliite; `porrastus = 0.1` porrastaa; ryhmä hajaantuu itsestään, `hajonta`).
- Paikat/kohteet: pisteen/hahmon/kameran/lavasteosan nimi tai Vector3; `"kamera"` = kameran paikka.
- UI-kestot (tekstit, kuplat, zoomin palaa, filtterin pois, pysayta, hidastuksen kesto) ovat reaaliaikaa.

## Kamera
- Osat: `kamera = "K1"`, `liuku`, `tyyli` (Sine/Linear/Quad/Back/Bounce) | `katso = "X"` | `seuraa = "X", etaisyys = Vector3.new(0,3,10)` (−Z = edessä) | `kiertaa = "X", sade, korkeus, kierrokset, kesto`.
- Hahmoon suhteutettu (ei tarvitse kameraosia): `kamera = { kohde = "Kettu", rajaus = "lahi", kulma = "vino", seuraa = true, sommittelu = "vasen"|"oikea", suunta = 30, korkeus = 10, etaisyys = 4, vali = 1.2, pehmeys, tarkka = true, lapi = true }`
  - rajaus: erlahi (kasvot) | lahi | puoli | amerikkalainen | koko | laaja | erlaaja (sovitettu pystykuvan leveyteen).
  - kulma: edesta takaa oikea vasen sivulta vino vino_oikea vino_vasen takavino takavino_vasen yla/ylhaalta ala/alhaalta lintu sammakko; `suunta`/`korkeus` asteina ohittavat.
  - Kamera väistää seiniä ja muita hahmoja automaattisesti (kokeilee viereisiä kulmia). `tarkka = true` pitää kulman, `lapi = true` ohittaa seinät.
  - Olan yli: `kamera = { yli = "A", kohde = "B", puoli = "vasen" }`. POV: `kamera = { pov = "A", kohde = "B" }` (A:n pää piilotetaan).
  - Lähikuvat saavat syväterävyyden automaattisesti (`tarkennus = false` estää).
- Siirtymä kameravaihdon riville: `siirtyma = "pyyhkaisy_oikea|pyyhkaisy_vasen|pyyhkaisy_ylos|pyyhkaisy_alas|zoomi|pyorays|pyorays_vasen|valahdys|musta"`.
- `zoomi = 1.3, kesto = 0.08, palaa = 0.6` (zoomi-isku; kameravaihto nollaa) | `fov = 40, liuku = 1` | `ajo = 3` tai `Vector3(x, y, eteen), kesto = 2` (dolly) | `kasivara = 0.3` (0 pois) | `kallistus = 12, liuku` | `heilunta = 2, kesto = 0.4` | `pyyhkaisy = "oikea"` (whip ilman leikkausta) | `tarkennus = "Nimi", sumeus = 0.5` / `tarkennus = false`.

## Hahmot (`hahmo = "Nimi"`)
- Liike: `kavele`/`juokse` = kohde tai {"P1","P2"}, `nopeus` (8/16) tai `kesto`, `animaatio`, `lahelle = 3`, `maasto = true` | `kaanny = "X"|"kamera"|asteet (+ = oikealle)`, `kesto` | `siirra = "Piste"` (kerrosero korjataan) | `hyppaa = 3, kesto = 0.6, kohde = "Piste", poly = true` | `skaala = 2, kesto` | `piilota/nayta = true, kesto` (häivytys).
- Animaatiot: `anim = nimi|id, looppi, kesto, animnopeus` | `lopeta = "nimi"|"kaikki"`. Nimet: idle kavely juoksu hyppy putoaminen istu vilkutus osoitus hurraus nauru tanssi tanssi2 tanssi3.
- Poosi: `poosi = "nimi", kesto = 0.2, napakka = true (ylilyönti), tyyli, voima = 0.7, pida = 1.5 (pidä ja vapauta), dy = -0.3` | `poosi = false`. Poosi kerrostuu animaation päälle vain määritellyissä nivelissä (esim. `zombi_kadet` + `kavele`).
- Ele: `ele = "nimi", kerrat = 3, kesto, looppi = true, tempo = 1.5, pida = true` | `ele = false`.
- Ilme: `ilme = "nimi"|{JawDrop=0.5,...}, kesto`. Räpytys ja puheen suunliike ovat automaattisia; `suu = 2` liikuttaa suuta ilman kuplaa (voiceover).
- `katse = "X"|"kamera"|false` (pää seuraa; yli 70° kääntää myös vartaloa) | `vapina = 0.6, kesto` | `reaktio = "!"` | `puhu = "teksti", kesto, huuto = true | ajatus = true | tekstitys = true (+ nimi) | kirjoitus = true, koko`.
- Fysiikka/rekvisiitta: `ragdoll = true, isku = "Kettu"|Vector3, voima = 20` | `ragdoll = false` (nousee) | `pitele = "Esine", kasi = "vasen", siirto = CFrame` (esineeseen voi lisätä Attachmentin "Kahva") | `irrota = true` | `heita = "Kohde"|true|Vector3, voima = 30, esine`.
- Muut: `hohto = "punainen"|Color3|false, lapinakyvyys, kesto` | `muunnu = "Hahmo2", efekti = "savu"` | `kasvot = decalId|false` | `efekti = "nimi"` (hahmon kohdalla).
- Joukko: `{ joukko = "Zombi", maara = 10, paikka = "Piste", sade = 8, muoto = "satunnainen"|"ympyra"|"rivi"|"ruudukko", vali = 3, kohti = "Kettu", hajontakulma = 20, piilotapohja = true, siemen }` → kloonit Zombi_1… (`hahmo = "Zombi_*"`). Pohjan on oltava Hahmot-kansiossa.
- Kävely 8 nastaa/s, juoksu 16; kävely hahmoon pysähtyy 3 nastan päähän.

## Ruutu ja teksti
`teksti = "..", kesto, paikka = "ylin|yla|keski|ala|alin"|0.3, koko, tyyli, kirjoitus, pop, vari` (RichText toimii) | `otsikko = ".."` pysyvä yläteksti (`false` poistaa) | `valikortti = "2 HOURS LATER...", kesto, vari` | `emoji = "😐", paikka, koko = 0.35, kesto` | `kuva = id, paikka, koko, kesto` | `vauhtiviivat = true, kesto` | `haivytys = "auki|mustaan|valkoiseen|valahdys", kesto, vari` | `laskuri = "EXIT 1 / 3"|false, vari` | `korosta = "X", teksti, kesto`.
Tekstityylit: tiktok (oletus) meemi tekstitys iso kauhu kasin sarjakuva konekirjoitus uutinen.

## Efektit, filtterit, sää
- `efekti = "nimi", paikka = "X"|Vector3, koko = 1, kesto, vari, maara = 1`.
  Partikkelit: savu savupilvi poly tuli kipinat kaasu roiske konfetti aura kimallus pyorre. Erikois: rajahdys (tulipallo+savu+kipinät+rengas+tärähdys), shokkiaalto, salama, kyyneleet (hahmolle), valahdys, rewind, vinjetti, vinjetti_pois, iskuruutu (anime-tyylinen kontrastinen mustavalkoinen iskuruutu, `kesto = 0.14`, `vari`). Kelluvat emojit: hiki sydamet zzz tahdet nuotit raha kysymys vihainen.
- `rajahdys = "Piste", koko` (vanha Explosion; `rikas = true` = uusi näyttävä).
- `filtteri = "nimi"|false, kesto, pois = 1.5`: mustavalko sepia vanha punainen kylma lammin kauhu unelma muisto kirkas kontrasti yonako raivo aavemainen myrkky.
- `saa = "sade"|"lumi"|false, voima` | `sumu = 0.4|false, kesto, vari`.

## Ääni
`aani = "nimi"|id, voimakkuus, savel, alku, pituus` | `musiikki = id|"nimi"|false, voimakkuus, kesto (häivytys), looppi` | `musiikkivoimakkuus = 0.1, kesto` (duck). Kohtauksen äänet esiladataan.
Nimet (Robloxin omat, lisenssiturvalliset): ding tomahdys oof hyppy putoaminen loiskis klikkaus napsautus klik kytkin lasi litsahdys isku voitto boom laukaus raketti suhahdus whoosh viuh miekka haamu askeleet askeleet2 nousu uinti laskeutuminen auts paintball. Uusia: `search_asset` (Audio), suosi tekijää "Roblox", lisää Kirjasto.AANET:iin.

## Aika ja kombot
`hidastus = 0.3, kesto = 1.2, liuku = 0.2` | `pikakelaus = 2` | `pysayta = 1.5` (pysäytyskuva: kaikki jäätyy, UI jatkuu).
`kombo = "nimi"` (+ parametrit): vineboom, isku, jumpscare, dramaattinen (kesto), pysaytyskuva (kesto), meemiloppu (emoji, kesto), oof, paljastus, voitto (hahmo), muutos (hahmo), nolo (hahmo), vauhti (kesto), kauhu_paljastus, kaatuminen (hahmo, isku, voima), iskuruutu (kesto; anime-isku: hetken pysäytys eli hitstop + iskuruudut + zoomi + tärähdys + ääni – lyönteihin, törmäyksiin ja jumpscareihin). Uusi kombo = Kirjasto.KOMBOT-lista ({dt=0, ...}, parametri "$nimi|oletus").

## Laatu 2 (elävämpi animaatio)
`asetukset.laatu = 2` (+ valinnainen `elavyys = 0.5–1.5`, oletus 1) kytkee päälle:
- Poosit lomittuvat: liike alkaa lantiosta ja etenee vartaloon, olkiin, kyynärpäihin, ranteisiin ja päähän (follow-through). Tarkkoihin kosketuksiin (käsi kasvoilla) voi antaa riville `lomitus = false`.
- Hengitys ja mikroliike: vartalo, olat ja pää elävät pysyvissäkin poseissa (pysähtyy `pysayta`-kuvassa).
- Silmät: pienet katseenhypyt, `katse` kääntää ensin silmät ja pää seuraa perässä (katse kameraan = silmät linssiin), räpäytys ilmeen tai katseen vaihtuessa, kulmakarvat liikkuvat puhuessa, iso ilme ponnahtaa hieman yli ja asettuu.
- Kävely/juoksu kiihtyy ja jarruttaa pehmeästi (askeleet vauhdin tahdissa), `kesto` säilyy. Hyppy: kyykistys ennen ponnistusta ja pieni kyykky alastulossa.
- Hahmojen idlet eri tahdissa, `heilunta` on pehmeä kohinatärähdys (ei satunnaista nykimistä).
- Rivikohtaiset (toimivat myös laatu 1:ssä): `poosi = "..", ennakointi = true` (pieni vastaliike ennen poosia + ylilyönti, kesto oletus 0.35) ja `hyppaa = 3, ennakointi = true`.
- Vanhat kohtaukset ilman `laatu`-asetusta toimivat kuten ennen.

## Kansikuva (thumbnail)
Shortsin kansikuva valitaan YouTube-sovelluksessa videon ruuduista (Lataa → kansikuva/thumbnail → vedä ruutuun). Elokuva tekee videon loppuun pysäytetyn, suunnitellun kansikuvan: valitse se kansikuvaksi (viimeinen ruutu). YouTube Studion työpöytäversiossa voi myös ladata oman kuvan: ota kansikuvasta kuvakaappaus (K-näppäin).
- `asetukset.kansikuva = { teksti = "12AM *GAMER* 😱" }` → kansikuva automaattisesti videon loppuun (0.3 s viimeisen rivin jälkeen, tai `t = 16`). Kuva pysyy ruudussa: anna nauhoituksen jatkua 1–2 s. Vaihtoehtoisesti rivi `{ t = 16, kansikuva = {..} }` (esim. `kesto = 1` = kuva kestää 1 s ja video jatkuu; `kansikuva = false` lopettaa). `kansikuva = true` tai `"Max"` = pelkät oletukset.
- Automaattinen paras hetki: kohtauksen rivit pisteytetään (voimakas ilme + vineboom/jumpscare/iskuruutu/zoomi/tärähdys + reaktiomerkki + lähikuva hahmosta) ja voittaja lavastetaan uudelleen: sama hahmo, ilme (liioiteltu ×1.25), poosi, kamera ja reaktiomerkki, katse kameraan, ei räpytystä. Tarkista valinta Edit-tilassa: `return T.kansikuva("Nimi")`.
- Hahmo ja kamera: `hahmo`, `ilme`, `poosi`, `ilmevoima = 1.25`, `katse = "kamera"|"X"|false`, `hetki = 6.6` (käytä videon hetkeä 6.6 s), `muut = { { hahmo = "Janitor", ilme = "karmiva", poosi = "osoita", katse = "Max" } }`, `kamera = { kohde = "Max", rajaus = "lahi", kulma = "edesta" }` (oletus lähikuva edestä, tilaa tekstille), `fov = 50`, `kallistus = -8`, `efekti = "tuli"` (hahmon kohdalle).
- Teksti: `teksti` (2–4 sanaa, `*sana*` = korostusväri, `\n` = rivinvaihto, RichText käy), `tekstipaikka = "yla"|"keski"|"ala"|0.25`, `tekstikoko = 1`, `tekstivari`, `korostusvari`, `tekstireuna`, `fontti`, `tekstikulma = -4`, `isot = false`.
- Tyyli: `tyyli = "meemi"` (oletus: LuckiestGuy, valkoinen + keltainen korostus, sumea tausta, valkoinen ääriviiva) | `"sarjakuva"` (Bangers, oranssi-keltainen säteilevä taustalevy) | `"kauhu"` (tumma, punainen korostus ja ääriviiva, vahva vinjetti) | `"siisti"`. Kaikki tyylin arvot voi ohittaa: `tausta = "sumea"|"sateet"|"vari"|false`, `taustavari`, `taustavari2`, `reuna = "#FFFFFF"|false` (ääriviiva), `hehku = "punainen"` (täyttöväri), `sumeus = 0.8`, `vinjetti = 0.55`, `viivat = true` (mangan keskityslinjat), `kyllaisyys`, `kontrasti`, `kirkkaus`, `savy`.
- Huomiota ohjaavat: `nuoli = "Kello"` (punainen sarjakuvanuoli kohteeseen; `nuolisuunta = "vasen"|"oikea"|"yla"|"ala"`, `nuolivari`), `ympyra = "Kello"` (punainen ympyrä), `emoji = "😱"` tai `{ "😱", "💀" }` (isot emojit sivuille), `merkki = "!!"|false` (reaktiomerkki pään viereen; oletus hetken reaktio).
- Siirtymä: `siirtyma = "valahdys"` (oletus: valkoinen välähdys + kameran napsahdus peittää lavastuksen) | `"musta"` | `false`, `aani = false|"nimi"`.
- Hyvän kansikuvan säännöt (suosittujen kanavien ja MrBeast-analyysien mukaan): yksi iso, liioiteltu ilme (shokki/pelko toimii parhaiten), 2–4 sanan iso teksti joka täydentää otsikkoa eikä toista sitä, kirkkaat kontrastiset värit, hahmo erottuu taustasta, nuoli/ympyrä mysteeriin. Tärkeä sisältö ylä- ja keskiosaan: Shortsin alareunan ~25 % peittyy otsikolla ja napeilla, ja kuva näkyy syötteessä vain n. 130×230 px kokoisena.

## Lavasteosat
`osa = "Nimi"` + `nayta/piilota (kesto)`, `palauta`, `vari, kesto`, `kierra = astetta/s, akseli, kesto`, `skaala (+looppi)`, `liiku = Vector3, kesto`, `kaanna = astetta`, `ravista = s`, `pudota = true`, `heita = kohde|Vector3, voima` | `kyltti = "Nimi", teksti` | `valot = "Nimi"` + `valkkyy = s | sammuta | sytyta | vari | palauta`. Attribuutti Piilossa = true piilottaa osan alussa.

## Nimetyt poosit (Kirjasto.POOSIT; `_v` = peilattu vasemmalle kädelle)
neutraali seisoo neutraali_paa neutraali_kadet | pää: paa_alas paa_ylos paa_kallellaan paa_vasemmalle paa_oikealle paa_pudistus_a/b | yksi käsi (+_v): osoita osoita_ylos osoita_alas osoita_itseaan kasi_ylos vilkutus vilkutus_b tuuletus tuuletus_alas puhelin selfie facepalm miettii suu_kiinni kasi_sydamella lyonti kurkistaa potku_valmistelu potku dab polvi_maassa | kädet: kadet_ylos antautuu kadet_levalleen t_poosi kadet_lanteille ylpea kadet_ristissa kadet_poskille peittaa_silmat korvat_kiinni rukoilee taputus_auki taputus_kiinni nyrkit tahtaa kantaa halaus olankohautus nayttaa_lihaksia voitto naruto_kadet zombi_kadet paniikki_a paniikki_b | keho: kyykky kyykky_kevyt hiipii istuu istuu_maassa polvillaan epatoivo makaa_selallaan makaa_vatsallaan kumarrus nojaa_taakse nojaa_eteen hyppy_ilmassa ilohyppy lentaa_taakse superman juoksu_poosi pelkaa suru vihainen itku nauru_taakse nauru_eteen.
Uusi poosi Kirjastoon: nivelkulmat asteina {x,y,z} (olka x+ eteen/ylös, z+ oikea käsi ulos; kyynär x+ koukkuun; polvi x− koukkuun; vartalo x+ taakse, z+ kallistus vasemmalle, y+ kierto vasemmalle; kaula x+ ylös) tai käsi IK:lla `oKasi/vKasi = { kohde = "paa"|"rinta"|"lantio", siirto = Vector3(x oikealle, y ylös, −z eteen) }`; lisäksi `koko = true`, `maahan = true`, `ilme = "..."`. Tarkista kuvana: `T.esikatselePoosit("Max", {"nimi"})` + `screen_capture`, sitten `T.poistaEsikatselu()`.

## Eleet, ilmeet, reaktiot
Eleet: nyokkaa pudistaa vilkuttaa taputtaa tuulettaa hyppii_ilosta tuplatakki facepalm olankohautus kumartaa lyo lyo_sarja potkaisee paniikki nauraa itkee kaatuu_taakse nousee dab osoittaa ihmettelee selfie.
Ilmeet: normaali hymy virne naurava karmiva shokki yllattynyt pelko kauhu huuto paniikki vihainen raivo suru itku inho epaily hammentynyt tylsistynyt vasynyt silmat_kiinni iske omahyvainen pusu kieli miettii nolo tyytyvainen posket. (Toimii dynaamisilla päillä; klassisilla kasvoilla käytä `kasvot`.)
Reaktiot: ! !! ? ?! ... vihainen hiki sydan zzz idea tahdet kallo tuli nuotti raha silmat kauhu (tai mikä tahansa teksti/emoji).

## Valmiit lavasteet (yksi kutsu – säästää tokeneita)
Käytä ensisijaisesti näitä: `return T.valmisLavaste("makuuhuone")` rakentaa huoneen, kalusteet, esineet, valot, näyttöjen/ikkunoiden kuvat, pisteet ja kamerat sekä valaistuksen, ja palauttaa lyhyen listan nimistä (ei tarvita `T.yhteenveto`a eikä kuvakaappausta). Arkistoi vanha lavaste ensin (`T.arkistoi`). Valinnat: `{ paikka = Vector3, valaistus = "ilta" | false }`. `return T.lavasteet()` listaa.
- `makuuhuone`: pelihuone yöllä (hehkuva näyttö, RGB-kone, LED, kuu ikkunassa, sänky, eteinen oven takana) – "12am"-videot.
- `olohuone`: olohuone + keittiö illalla (sohva, TV, kirjahylly, jääkaappi, ruokapöytä ja tuolit).
- `kaytava`: metrokäytävä, Exit 8 -tyyli (loisteputket, julisteet, EXIT-kyltti, ovet, automaatti, portaat pimeään).
- `katu`: katu päivällä (talot, puisto, puut, penkki, katuvalot, auto, suojatie, stop-merkki).
- `kellari`: kauhukellari (portaat katon aukosta oveen, heiluva hehkulamppu, kattila ja putket, hylly, laatikkopino piilopaikkana, lakanan peittämä sohva, nukke, vanha TV). `{ osa = "Ovi", kaanna = 100 }` avaa oven ja yläkerran valo tulvii portaisiin, `{ osa = "Nukke", kaanna = 180 }` kääntää nuken, `{ kyltti = "Tv", teksti = "RUN" }` vaihtaa TV:n tekstin ja `{ valot = "Ylakerta", sammuta = true }` tekee sähkökatkon.
- `kauppa`: 24/7-lähikauppa yöllä (hyllyrivit tuotteineen, kylmäkaapit, kassa, nakkigrilli, hilekone, parkkipaikka). Liukuovet avautuvat kahdella rivillä: `{ osa = "Liukuovi_1", liiku = Vector3.new(-2.9, 0, 0), kesto = 0.5 }` ja `{ osa = "Liukuovi_2", liiku = Vector3.new(2.9, 0, 0), kesto = 0.5 }`. `K_Valvonta` näyttää valvontakameran kuvan. Päiväkauppaan käytä `valaistus = "sisatila"`.
- `vessa`: koulun vessa (4 koppia, pöntöt, altaat ja peili, käsikuivain, käytävä oven takana). `{ osa = "Kopinovi_2", kaanna = -90 }` avaa kopin oven, ja pöntölle istutaan pisteestä `Koppi_1..4`. Peiliin ilmestyy teksti avaimella `{ kyltti = "Peiliteksti", teksti = "BEHIND YOU" }`; `K_Koppi` kuvaa kopin yli ylhäältä.
- `metsa`: metsä yöllä (nuotio tulen ja savun kanssa, teltta, kolme istumatukkia, lyhty, polku pimeään, tulikärpäset, kuuset ja lehtipuut). Istu tukille: `{ hahmo = "Max", siirra = "Tukki_1" }`. Pisteet `Polku` ja `Metsa` sopivat pimeästä tulijalle.
- Valaistus: `T.valaistus("paiva"|"ilta"|"yo"|"kauhu"|"sisatila")`; laita kohtaukseen sama `kellonaika` (paiva 14, ilta 17.9, yo 0, kauhu 0, sisatila 12).
- Istuminen (istuimet 1.1 korkeudella): `{ hahmo = "Max", siirra = "Tuoli" }, { hahmo = "Max", poosi = "istuu_rento", pohja = true, kesto = 0 }`. Ovi: `{ osa = "Ovi", kaanna = -100, kesto = 0.6 }` avaa sisään, `palauta = true` sulkee. Auto: `{ osa = "Auto", liiku = Vector3.new(30, 0, 0), kesto = 3 }`.
- Valot ja kyltit toimivat avaimilla `valot` (esim. `"Kattovalo", sytyta = true`, `"Loisteputket", valkkyy = 1`) ja `kyltti` (esim. `"Heratys", teksti = "3:00"`).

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
- `return T.kansikuva("Nimi")` kertoo, mitä kansikuva näyttää (aika, hahmo, ilme, poosi, kamera, teksti) ennen testiajoa.
- Suhteutetut kamerat vähentävät kameraosien tarvetta: tee kameraosia vain erikoiskulmiin.
- Kerro rakentamisen jälkeen käyttäjälle lista hahmoista, kameroista (mitä kukin näyttää) ja pisteistä.

## Ohjaajan tyyliopas (meemi-shortsit)
- Koukku ensimmäisessä sekunnissa: otsikko (`asetukset.otsikko`), lähikuva, äänellinen isku.
- Kuvat 0.6–1.5 s; vaihda kulmaa ja rajausta usein (erlahi/lahi reaktioihin, koko/laaja tilanteen näyttämiseen, olan yli dialogiin).
- Reaktio = ilme + poosi/ele + reaktiomerkki + ääni + zoomi-isku (`kombo = "vineboom"`). `katse = "kamera"` rikkoo neljännen seinän.
- Eloa: `kasivara = 0.2–0.35` asetuksiin, `napakka = true` isoihin poseihin, eleet puheen aikana, `ajo` hitaaseen työntöön.
- Loppu: `kombo = "meemiloppu"` / `"pysaytyskuva"` / `pysayta` + teksti, tai `valikortti`. Aivan loppuun kansikuva (`asetukset.kansikuva`).
- Iskut: `kombo = "iskuruutu"` (hitstop + iskuruudut) lyönteihin ja törmäyksiin; isoihin poseihin `ennakointi = true`.
- Äänet ja musiikin voi lisätä myös editoinnissa (CapCut), mutta kohtauksen omat äänet ovat aina synkronissa.

## Tokenien säästäminen (tärkeää)
- Aloita valmiilla lavasteella (`T.valmisLavaste`) ja sen kameroilla/pisteillä; rakenna itse vain puuttuvat erikoisosat.
- Älä lue Elokuva-moduuleja; tämä ohje riittää. Jos jotain pitää muuttaa, etsi kohta `script_grep`illä ja muokkaa vain sitä (`multi_edit`).
- Käytä Tyokalut-apureita ja hahmoon suhteutettuja kameroita pitkien skriptien sijaan.
- Aja aina `T.tarkista` ennen testausta. Kuvakaappauksia vain kun visuaalinen tarkistus on oikeasti tarpeen (uusi poosi, kuvakulma) tai käyttäjä pyytää.
- Pienet muutokset: muuta vain tarvittavat rivit.
- Ehdota uutta keskustelua jokaiselle uudelle videolle.