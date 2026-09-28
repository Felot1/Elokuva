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
3. Tutustu lavasteeseen halvalla: `return T.yhteenveto()` (hahmot, pisteet, kamerat sijainteineen). Uusi lavaste: rakenna `T.rakentaja` + `L:huone` + `L:kaluste` ja aja `T.valaistus("elokuva")`.
4. Uusi video YHDELLÄ kutsulla (halvin tapa): `return T.uusiVideo("Video12", { lavaste = "luokka"|"makuuhuone"|"olohuone"|"keittio"|"vessa"|"toimisto"|"puisto"|"koulunpiha"|"katu", pohja = "pov_koulu"|"odotus_todellisuus"|"dialogi"|"sad_story"|"reaktio"|"haaste", hahmot = { {"Max", "Kettu"}, {"Opettaja", "Kettu"}, {"Leo", 123456} }, arkistoi = "Video11", otsikko = "POV: ...", tts = true })` → arkistoi vanhan, rakentaa lavasteen + pisteet, valaistuksen, hahmot oletuspaikoille (istumapaikoilla `istuu_rento`), kohtausrungon ja palauttaa yhteenvedon + tarkistuksen. Valinnaiset: `paikat = {"Paikka5","Taulu"}`, `valaistus`, `huone = {koko=...}`, `alue = {valot=true}`. Sitten muokkaa vain repliikit ja ajat.
   Pelkkä runko olemassa olevaan lavasteeseen: `T.pohja("pov_koulu"|"odotus_todellisuus"|"dialogi"|"sad_story"|"reaktio"|"haaste", nimi, { hahmot = {"Max","Opettaja","Kaveri"}, otsikko = "...", tts = true })` kirjoittaa valmiin rungon (koukku → tilanne → käänne → eskalaatio → punchline → loppu, automaattikamera, siansaksa ja turva-alue päällä; `tts = true` lisää oikean puheen); vaihda vain repliikit, pisteet ja ajat. `dialogi`-pohja on ajoitettu `jalkeen`-avaimilla, joten repliikkien pituutta voi muuttaa koskematta aikoihin. Muuten: `multi_edit` (uusi: className ModuleScript, ensimmäinen old_string "") tai `T.kohtaus(nimi, [==[ ... ]==])`; sitten `T.valitse(nimi)` ja `return T.tarkista(nimi)` → virhemäärä, viestit, pituus. Tarkistus huomaa kirjoitusvirheet (tuntematon avain/hahmo/poosi/ilme/kamera jne.), rivit joilla toinen päätoiminto jäisi pois (esim. `viestit = false` + `kamera` samalla rivillä, tai `kamera` hahmorivillä) ja mustan alun ilman avaavaa häivytystä. Korjaa vain virheelliset rivit.
   `T.tarkista` palauttaa myös `VAROITUS`-rivit: tekstit/otsikot/tekstitykset, jotka menevät 9:16-ruudun yli, ovat yli 3 riviä tai jäävät YouTube Shortsin alareunan tekstien alle, liian pitkät puhekuplat, päällekkäiset TTS-repliikit, reitit seinien läpi, `siirra` esineen sisään ja kameraosat seinän sisällä. Korjaa ne ennen testausta. `INFO: puheäänet` kertoo, minkä TTS-äänen kukin hahmo saa.
5. Ajonaikainen valvonta (oletus päällä, `asetukset.valvonta = false` pois): Output saa `Elokuva-tarkistus t=…`-varoituksen, kun hahmo on seinän/esineen sisällä, kaksi hahmoa on päällekkäin tai kamera on seinän sisällä; kaikki havainnot myös `workspace:GetAttribute("ElokuvaTarkistus")` (lue Client-execute_luaulla testiajon jälkeen, esim. `kelausnopeus = 3`).
6. Testaa vain tarvittaessa: `start_stop_play` → Client-`execute_luau`: `workspace:SetAttribute("ElokuvaUudelleen", os.clock())` käynnistää alusta (odota että ElokuvaAika < 0.5; TTS-kohtaus odottaa ensin puheiden latauksen, ks. Puhe ääneen). Varoitukset: kuuntele `LogService.MessageOut` ja palauta lista. Kuva tietystä hetkestä: `workspace:SetAttribute("ElokuvaPysahdy", t)` jäädyttää kohdassa t, `ElokuvaJatka = true` jatkaa, `ElokuvaAika` = nykyinen aika; sitten `screen_capture`. Lopuksi `start_stop_play` pois. (Client-execute_luau on eri VM kuin peli → ohjaa attribuuteilla, älä requirea Elokuvaa sieltä.)
7. Pyydä käyttäjää tallentamaan (Ctrl+S).
8. Varatapa, jos Studio-MCP puuttuu: computer use. Command Bar on monirivinen (Enter = uusi rivi, ajo Run-painikkeella): klikkaa → ctrl+a → ctrl+v → Run. Kirjoita koodi suoraan leikepöydälle (computer_write_clipboard), ei ensin tiedostoon. Skriptin sisältö: `game.ReplicatedStorage.Kohtaukset.Nimi.Source = [==[ ... ]==]`. Output: Window > Output.

## Kohtaustiedosto
```lua
return {
	asetukset = { pystyruutu = true, kellonaika = 12, aloitaMustasta = true, valaistus = "elokuva", kasvovalot = true, fov = 70, automaattinen = 2,
		idle = true, kasivara = 0.25, otsikko = "Caption <font color='#FF2B2B'>red</font>", otsikkotyyli = "tiktok",
		musiikki = nil, musiikkiVoimakkuus = 0.35, filtteri = nil, saa = nil, sumu = nil,
		rapytys = true, huulet = true, automaattitarkennus = true, siansaksa = true, kuuntelijat = true, alku = nil, pysahdy = nil, kelausnopeus = nil,
		laatu = 2, elavyys = 1, kansikuva = { teksti = "2-4 *WORDS*", emoji = "😱" } },
	tapahtumat = {
		{ t = 0, kamera = { kohde = "Kettu", rajaus = "puoli", kulma = "vino" } },
		{ t = 0.8, hahmo = "Kettu", poosi = "kadet_poskille", napakka = true, ilme = "shokki", reaktio = "!", kombo = "vineboom" },
	},
}
```
- t = sekunnit (kohtausaika; hidastuu hidastuksessa). Nimet ovat tarkkoja (isot kirjaimet).
- Suhteellinen aika (säästää uudelleenajoitukselta): `t = "+0.5"` / `"-0.2"` = edellisestä rivistä (tiedostojärjestyksessä), `t = "+0"` = samaan aikaan kuin edellinen. `jalkeen = 0.3` (t:n tilalle; `true` = 0.25) = kun kaikki edelliset repliikit (`puhu`/`kertoja`) ovat loppuneet, aikaisintaan edellisen rivin jälkeen. Repliikin pituus lasketaan tekstistä (TTS:llä oikean äänen pituus), joten repliikin muuttaminen siirtää perässä tulevat rivit automaattisesti. Dialogi: `{ jalkeen = 0.3, hahmo = "Leo", puhu = "What?!" }, { t = "+0", hahmo = "Leo", ilme = "shokki" }, { t = "+0.4", kombo = "vineboom" }`.
- Yksi päätoiminto per rivi. Samalle hahmoriville saa lisätä `ilme`, `katse`, `reaktio`, `aani` (lisät). `aani` ja `kombo` kulkevat minkä tahansa rivin mukana. Kameran avaimet (kamera, fov, zoomi, ajo, kasivara, kallistus, heilunta, tarkennus, siirtyma, liike) voi yhdistää. Jos rivillä on kaksi eri päätoimintoa, vain toinen tehdään (tarkistus kertoo, kumpi jää pois): tee toiselle oma rivi `t = "+0"`.
- `aloitaMustasta` on oletuksena päällä: kuva pysyy mustana, kunnes rivi `{ t = 0, haivytys = "auki", kesto = 0.5 }` avaa sen (tai `aloitaMustasta = false`). Tarkistus varoittaa, jos avaava häivytys puuttuu ensimmäiseltä 1.5 sekunnilta.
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
  - Ryhmäkuva: `kamera = { kohde = {"Max","Leo"} }` → kaikki kuvaan (oletuksena rajaus amerikkalainen, kulma vino; `rajaus`, `kulma`, `suunta`, `vali` toimivat). Kamera jää hahmojen välisen linjan sille puolelle, jota kohti hahmot katsovat. Kasvotusten seisovilla se jää sille puolelle, jolla kamera jo on (180°-sääntö), joten katseiden suunnat pysyvät samoina, kun leikataan olan yli -kuviin. Pystykuvassa kamera on silmien korkeudella ja päät pysyvät kuvan yläosassa, vaikka este toisi kameran lähemmäs (ei, jos `kulma` tai `korkeus` on annettu). Pidä ryhmän hahmot lähekkäin: huoneen vastakkaisissa päissä olevat eivät mahdu samaan pystykuvaan.
  - Yleiskuva tilasta (establishing shot, kohtauksen alkuun): `kamera = { tila = "Luokka", nurkka = "etu_oikea"|"etu_vasen"|"taka_oikea"|"taka_vasen" }` → huoneessa kamera nurkassa katon rajassa, katse huoneen poikki (koko tila kuvassa). Alueella (`tila = "Puisto"`, L:valmisAlue) ylhäältä vinosti (`korkeus` = astetta, oletus 30; `etaisyys`). Etu = huoneen −Z-seinä. Yhdistä liikkeeseen: `{ t = 0, kamera = { tila = "Luokka" }, liike = "veto", kesto = 3 }`.
  - Walk and talk: `kamera = { kohde = {"Max","Leo"}, seuraa = true }` + hahmoille `vierella` (ks. Hahmot) → kamera kulkee kävelevän parin edellä kasvot kohti. Puoli ei vaihdu, vaikka hahmot kävelisivät jonossa.
- Reaktiokamera (cutaway): `asetukset.reaktiokamera = true | { rajaus = "lahi", kesto = 1.1, palaa = true }` → reaktiomerkki (`reaktio = "!"`, myös reaktiokombot) leikkaa reagoijan lähikuvaan ja palaa `kesto` sekunnin jälkeen edelliseen kuvaan. Liike jatkuu kuin kuva olisi pyörinyt koko ajan.
  - Samalle hetkelle kirjoitettu leikkaus voittaa.
  - Jo lähikuvassa oleva reagoija ei saa insertiä.
  - Samaan aikaan reagoivat tulevat yhteiskuvaan.
  - Kombon zoomi-isku jatkuu insertissä.
  - Sopii dialogeihin ja reaktiovideoihin.
- Kameraliike kuvan sisällä: `liike = "kaari"|"kaari_vasen"|"nosto"|"lasku"|"tyonto"|"veto"|"sivuliuku"|"sivuliuku_vasen", kesto = 2.5, maara, kohde` → pehmeä liike (Sine), joka alkaa rivin hetkellä. Liike kiertää kuvan omaa kohdetta (ryhmäkuvassa hahmojen keskikohtaa) ja väistää seiniä, kalusteita ja muita hahmoja (sama koskee elävää kameraa). Väistö ei koske kuvaa, jossa `lapi = true`, eikä kuvaa, jonka perusasentokin katsoo tahallaan esteen, kuten lasin, läpi.
  - `kaari` kiertää kohdetta (`maara` astetta, oletus 30); tunnetta ja jännitettä.
  - `nosto` / `lasku`: kamera nousee tai laskee, katse pysyy kohteessa (18°); paljastus.
  - `tyonto` / `veto` ajaa eteen tai taakse (osuus etäisyydestä, 0.3).
  - `sivuliuku` liikkuu sivuttain ilman kääntöä (nastaa, 3).
  - Kohde on oletuksena tarkennettu hahmo tai kuvan keskipiste. Liike pysyy lopussa, kunnes seuraava leikkaus lopettaa sen (ellei sama rivi aloita uutta). Elävä kamera on tauolla liikkeen ajan. `liike = false` hyppää takaisin perusrajaukseen.
  - Esim. `{ t = 3, kamera = { kohde = {"Max","Leo"} }, liike = "kaari", kesto = 3 }`.
- Liukuva tarkennus (rack focus): `tarkennus = "Leo", liuku = 0.6` → terävyys siirtyy edellisestä kohteesta Leoon, kun syväterävyys on jo päällä (lähikuva tai edellinen `tarkennus`). Ohjaa katseen reagoijaan tai taustalla tapahtuvaan asiaan ilman leikkausta.
- Kamerarata: `rata = {"kamera", "K1", "K2"}, kesto = 4, tyyli = "Sine"` → kamera kulkee kameraosien kautta pehmeää käyrää pitkin, ja suunta liukuu osasta toiseen. `"kamera"` on nykyinen kuva. Tee osat `T.kamera(nimi, paikka, kohde)`:lla. Seuraava kamerarivi lopettaa radan.
- Elävä kamera: `asetukset.elavakamera = true` (tai nopeus, oletus 0.35) → jokaisessa kuvassa hidas liike leikkauksesta alkaen, vuorotellen työntö / sivuliuku / työntö / nosto / veto. Suositus kaikkiin videoihin; POV-kuvissa pois automaattisesti.
- Automaattikamera: `asetukset.automaattikamera = true` → kun hahmo alkaa puhua eikä samalle hetkelle ole kamerariviä, kamera leikkaa puhujaan (uusi puhuja: olan yli lähimmästä kuulijasta; sama puhuja: rajaus vaihtelee puoli/lahi). Dialogiin riittää pelkät `puhu`-rivit + reaktiot; käsin kirjoitettu kamera voittaa aina.
- Siirtymä kameravaihdon riville: `siirtyma = "pyyhkaisy_oikea|pyyhkaisy_vasen|pyyhkaisy_ylos|pyyhkaisy_alas|zoomi|pyorays|pyorays_vasen|valahdys|musta"`.
- Vertigo (dolly zoom, "tajuamisen" kuva): `vertigo = 1.8, kesto = 1.2, kohde = "Max"` → kamera ajaa taakse ja zoomaa niin, että kohde pysyy saman kokoisena ja tausta venyy (`0.6` = eteen + laajakulma, tausta pakenee). Kohde oletuksena tarkennettu hahmo (lähikuvat) tai kuvan keskipiste; seuraava leikkaus palauttaa FOV:n. Esim. `{ t = 5, kamera = { kohde = "Max", rajaus = "lahi" }, vertigo = 1.8, kesto = 1.4 }`.
- `zoomi = 1.3, kesto = 0.08, palaa = 0.6` (zoomi-isku; kameravaihto nollaa) | `fov = 40, liuku = 1` | `ajo = 3` tai `Vector3(x, y, eteen), kesto = 2` (dolly) | `kasivara = 0.3` (0 pois) | `kallistus = 12, liuku` | `heilunta = 2, kesto = 0.4` | `pyyhkaisy = "oikea"` (whip ilman leikkausta) | `tarkennus = "Nimi", sumeus = 0.5` / `tarkennus = false`.

## Hahmot (`hahmo = "Nimi"`)
- Liike: `kavele`/`juokse` = kohde tai {"P1","P2"}, `nopeus` (8/16) tai `kesto`, `animaatio`, `lahelle = 3`, `maasto = true` | `kaanny = "X"|"kamera"|asteet (+ = oikealle)`, `kesto` | `siirra = "Piste"` (kerrosero korjataan) | `hyppaa = 3, kesto = 0.6, kohde = "Piste", poly = true, ennakko = true` (kyykistys ennen ponnistusta; laskeutuessa automaattinen jousto) | `skaala = 2, kesto` | `piilota/nayta = true, kesto` (häivytys).
- Animaatiot: `anim = nimi|id, looppi, kesto, animnopeus` | `lopeta = "nimi"|"kaikki"`. Nimet: idle kavely juoksu hyppy putoaminen istu vilkutus osoitus hurraus nauru tanssi tanssi2 tanssi3.
- Poosi: `poosi = "nimi", kesto = 0.2, napakka = true (ylilyönti), tyyli, voima = 0.7, pida = 1.5 (pidä ja vapauta), dy = -0.3, ennakko = true|0.12 (anticipation: lyhyt kyykistys ennen isoa poosia)` | `poosi = false`.
- Pehmeys (oletus päällä): jatkoliike = kyynärät, ranteet ja pää seuraavat vartaloa pienellä viiveellä poosivaihdoissa (`asetukset.jatkoliike = false` pois); kääntyessä (`kaanny`) pää johtaa ja vartalo seuraa; kävely kiihtyy ja hidastuu pehmeästi, animaation tahti seuraa (`asetukset.pehmeakavely = false` / rivillä `pehmea = false` pois). Istuva + ele: `poosi = "istuu", pohja = true` ja sitten `ele = "kirjoittaa"` (ele kerrostuu istunnan päälle). Poosi kerrostuu animaation päälle vain määritellyissä nivelissä (esim. `zombi_kadet` + `kavele`).
- Istuminen: `istu = "Luokka_Paikka3"|"Tuoli"|Vector3|true, asento = "istuu_rento", nopeus, kesto = 0.45` → hahmo kävelee istuimen viereen lähemmältä puolelta (reitinhaku toimii), kääntyy istuimen suuntaan (pisteen katsesuunta) ja liukuu istumaan. Asento jää pohjaksi, joten `ele`, puhe ja puhe-eleet toimivat istuessa. `true` = istuu siihen missä on. `kesto` on istuutumisen kesto; kävelyn tahdin määrää `nopeus`/`kavelytyyli`. Nousu: `nouse = true, kesto` → asento pois ja askel istuimen viereen. Valmiiden huoneiden tuoli-, penkki- ja sohvapisteet katsovat valmiiksi oikeaan suuntaan.
- Makaaminen: `makaa = "Makuuhuone_Sanky"|Vector3|true, asento = "makaa_selallaan"|"makaa_vatsallaan"|"makaa_kylki", kesto = 0.6` → hahmo kävelee sängyn viereen, nousee patjan korkeudelle ja käy makuulle pää tyynyn puolelle. Pisteen katse osoittaa jalkopäähän, kuten valmiissa huoneissa. `true` = makaa lattialla siinä missä on. `nouse = true` → ylös sängyn viereen lattiatasolle. Sopii aamu- ja yökohtauksiin ("POV: you wake up at 3am").
- Vierellä kävely (walk and talk): `hahmo = "Leo", vierella = "Max", puoli = "oikea"|"vasen"|"takana"|"takana_oikea"|"takana_vasen", vali = 2.5` → Leo pysyy Maxin vierellä ja kävelee (tai juoksee) samaa tahtia, kun Max kävelee. Hän pysähtyy Maxin viereen. Jos paikka on Maxin toisella puolella, Leo kiertää Maxin eikä kävele hänen lävitseen.
  - Ryhmä: `hahmo = {"Leo","Mia"}, vierella = "Max"` jakautuu itsestään (oikea, vasen, takana…).
  - Uusi liikerivi (`kavele`, `siirra`…) tai `vierella = false` lopettaa.
  - Ei väistä esteitä, joten käytä avoimilla reiteillä.
  - Esim. `{ t = 1, hahmo = "Max", kavele = "Kaytava_Loppu" }, { t = 1, hahmo = "Leo", vierella = "Max" }, { t = 1, kamera = { kohde = {"Max","Leo"}, seuraa = true } }`.
- Taustahahmot: `hahmo = "Oppilas_*", vaella = true | {"P1","P2","P3"}, sade = 10, tauko = {1, 4}, nopeus, kavelytyyli, siemen` → hahmot kävelevät satunnaisiin kohtiin (säteellä `sade` aloituspaikasta tai listan pisteisiin), pitävät taukoja ja jatkavat.
  - Kohteeseen pitää olla suora vapaa reitti.
  - Sama siemen = sama liike joka ajolla.
  - Uusi liikerivi tai `vaella = false` lopettaa.
  - Tee joukko (`joukko = "Oppilas", maara = 8`) ja anna sille `vaella`, niin käytävä tai ruokala elää.
- Ele: `ele = "nimi", kerrat = 3, kesto, looppi = true, tempo = 1.5, pida = true` | `ele = false`.
- Ilme: `ilme = "nimi"|{JawDrop=0.5,...}, kesto`. Räpytys ja puheen suunliike ovat automaattisia; `suu = 2` liikuttaa suuta ilman kuplaa (voiceover).
- `katse = "X"|"kamera"|false` (pää seuraa; yli 70° kääntää myös vartaloa) | `vapina = 0.6, kesto` | `reaktio = "!", puoli = "vasen"|"oikea", koko` | `puhu = "teksti", kesto, huuto = true | ajatus = true | tekstitys = true (+ nimi) | tekstitys = "sanoittain" | kirjoitus = true, koko, tempo = 1, siansaksa = "nimi"|false, vari, tekstivari` + TTS: `tts, lausu, suodin` (ks. Puhe ääneen).
- Puhe: teksti tavutetaan → suu aukeaa tavuittain vokaalin muotoon (a/o/e), pää nyökkää painotuksille (`!`, ISOT sanat) ja kallistuu kysymyksissä, kulmat nousevat. `kirjoitus = true` paljastaa tekstin puheen tahdissa. Ilman `kesto`a kupla kestää puheen verran (väh. 2 s); `kesto` tiivistää puheen mahtumaan. `tempo = 1.3` = nopeampi.
- Kuplat ja reaktiomerkit piirretään 9:16-kuvan sisään: ne seuraavat päätä, pysyvät reunojen ja otsikon/laskurin sisäpuolella, eivät mene päällekkäin, ja häntä osoittaa puhujaa (piiloutuu, jos puhuja on kuvan ulkopuolella). Reaktio tulee pään viereen ruudun keskustan puolelle.
- Siansaksa (TTS:n tilalle): `asetukset.siansaksa = true` (tai puheäänen nimi) → jokainen tavu soittaa lyhyen äänen, jokainen hahmo kuulostaa omalta. Äänet: piippi matala lapsi mumina hirvio robotti haamu. Hahmokohtaisesti `asetukset.puheaanet = { Kettu = "lapsi", Max = { aani = 1234567, savel = 1.2, alku = {0, 0.3}, pituus = 0.09 } }`, voimakkuus `asetukset.puhevoimakkuus = 1`. Rivillä `siansaksa = false` vaientaa.
- Puhe-eleet: `asetukset.puhe_eleet = true` → yli 1.3 s repliikeissä kädet elehtivät (selittaa / puhuu_kasilla vuorotellen), jos hahmolla ei ole omaa poosia tai rivillä `ele`. Pohjat (`T.pohja`) laittavat tämän, elävän kameran ja automaattikameran päälle.
- Elävöitys (oletuksena päällä, `asetukset.elavoitys = false` pois): hahmot hengittävät, ylävartalo huojuu hieman, silmät tekevät pieniä sakkadeja ja räpäyttävät katseen kääntyessä, ja hahmot joilla ei ole katsetta eivätkä puhu vilkuilevat hitaasti ympärilleen. `asetukset.kuuntelijat = true`: lähellä olevat hahmot kääntävät katseen puhujaan puheen ajaksi (jos niiden katse on vapaa).
- Fysiikka/rekvisiitta: `ragdoll = true, isku = "Kettu"|Vector3, voima = 20` | `ragdoll = false` (nousee) | `pitele = "Esine", kasi = "vasen", siirto = CFrame` (esineeseen voi lisätä Attachmentin "Kahva") | `irrota = true` | `heita = "Kohde"|true|Vector3, voima = 30, esine`.
- Kosketus (IK maailman pisteeseen): `hahmo = "A", kosketa = "B"|"Osa"|Vector3, kohta = "olka"|"paa"|"kasi"|"keski"|"yla"|"selka", kasi = "oikea"|"vasen"|"molemmat", kesto = 0.3, pida = 1` (pida = vapautus). Kombot kahdelle (`hahmo` + `toinen`, 2.5–3.5 nastan päässä kasvotusten): ylavitonen, kattely (kesto), olalle (kesto), halaa (kesto).
- Esine käteen ilman rakentamista: `ota = "muki", kasi = "vasen", koko = 1, vari, siirto = CFrame` | `ota = false` poistaa. Esineet: puhelin muki limsa kirja paperi (punainen arvosana) laukku pizza pizzapala (kolmio, pepperonit) pallo jaatelo lahja kyltti miekka maila pesapallomaila (pyöreä, paksu pää) taskulamppu (valaisee). Pystyesineet pysyvät pystyssä käden kohdalla; miekka/maila/pesapallomaila/taskulamppu seuraavat kämmentä. `heita = true` heittää luodunkin esineen, `irrota = true` pudottaa seuraamisen.
- Hahmoesittely: `hahmo = "Max", esittely = "MAX"|true, teksti = "the class clown", kesto = 1.6, vari, paikka = 0.66, pysayta = false` → pysäytyskuva + nimikortti liukuu sisään + nuoli hahmoon (Shortsien "this is Max" -intro).
- Ääriviivat (sarjakuvamainen reunaviiva): `asetukset.aariviivat = true` (musta, kaikille hahmoille) tai väri (`"valkoinen"`, `{ vari = "#FFD400", lapinakyvyys = 0.3 }`); rivillä `hahmo = "Max", aariviiva = "punainen"|false` (lisä, kulkee muiden mukana). Enintään 25 hahmoa. Sopii `valaistus = "sarjakuva"`:n kanssa.
- Muut: `hohto = "punainen"|Color3|false, lapinakyvyys, kesto` | `muunnu = "Hahmo2", efekti = "savu"` | `kasvot = decalId|false` | `efekti = "nimi"` (hahmon kohdalla).
- Joukko: `{ joukko = "Zombi", maara = 10, paikka = "Piste", sade = 8, muoto = "satunnainen"|"ympyra"|"rivi"|"ruudukko", vali = 3, kohti = "Kettu", hajontakulma = 20, piilotapohja = true, siemen }` → kloonit Zombi_1… (`hahmo = "Zombi_*"`). Pohjan on oltava Hahmot-kansiossa.
- Kävely 8 nastaa/s, juoksu 16; kävely hahmoon pysähtyy 3 nastan päähän.
- Kävelytyyli: `kavele = "P1", kavelytyyli = "hiipii"|"ylpea"|"surullinen"|"kiire"|"reipas"|"zombi"` → ylävartalon asento kävelyn ajan (+ sopiva nopeus, ellei `nopeus`/`kesto`), vapautuu perillä.
- Reitinhaku: jos `kavele`/`juokse`-välin suoralla on seinä/esine, hahmo kiertää sen automaattisesti (PathfindingService). Pois: `reitinhaku = false` rivillä tai `asetukset.reitinhaku = false`.

## Ruutu ja teksti
Sanoittain (retention-tekstitys, 1–4 sanaa kerrallaan, nykyinen sana korostettuna): `teksti = "When the teacher says...", sanoittain = 3, tahti = 0.3 (s/sana) tai kesto, korostus = "#FFE14D", tyyli = "meemi", paikka` | `teksti = "..", kesto, paikka = "ylin|yla|keski|ala|alin"|0.3, koko, tyyli, kirjoitus, pop, vari` (RichText toimii) | `viesti = "where are you??", lahettaja = "Mom", oma = true (oikealle sinisenä), paikka = "yla"|"keski"` puhelimen viestinäkymä (viestit pinoutuvat; `viesti = "..."` = kirjoittaa-pallot; `viestit = false` piilottaa) | `otsikko = ".."` pysyvä yläteksti (`false` poistaa) | `valikortti = "2 HOURS LATER...", kesto, vari` | `emoji = "😐", paikka, koko = 0.35, kesto` | `kuva = id, paikka, koko, kesto` | `vauhtiviivat = true, kesto` | `haivytys = "auki|mustaan|valkoiseen|valahdys", kesto, vari` | `laskuri = "EXIT 1 / 3"|false, vari` | `valvonta = "04:02 AM"|"23:10:05"|false, nimi = "CAM 1"` valvontakameran kehys (vilkkuva REC-piste, kohtausajassa juokseva kello, kameran nimi, kulmakehykset ja juovat; uusi rivi vaihtaa kellonajan eli "seuraavan tallenteen", `false` poistaa; yhdistä `filtteri = "valvonta"` tai `"yonako"` yökuvaan) | `korosta = "X", teksti, kesto`.
Tekstityylit: tiktok (oletus) meemi tekstitys iso kauhu kasin sarjakuva konekirjoitus uutinen.
- Kertoja: `kertoja = "Every day he waited...", tts = "juontaja"` → kertojan ääni (jos TTS käytössä) + sanoittainen tekstitys äänen tahdissa (`sanoittain = 3, paikka, koko, tyyli, korostus`; `tekstitys = false` = vain ääni). Ilman TTS:ää pelkkä tekstitys lukunopeudella.
- Repliikit tekstityksenä: `tekstitys = "sanoittain"` puhu-rivillä tai `asetukset.tekstitys = "sanoittain"` → kuplan sijaan TikTok-tyylinen tekstitys, sanat vaihtuvat puheen tahdissa.
- Elokuvakaistat (letterbox): `kaistat = true | 0.14 (korkeus osuutena ruudusta, oletus 0.11) | false, liuku = 0.35, kesto` → mustat palkit liukuvat ylä- ja alareunaan ("cinematic bars" -meemi: arkinen hetki muuttuu eeppiseksi). `kesto` (reaaliaikaa) poistaa ne itsestään. Kuplat pysyvät palkkien välissä. Palkit peittävät reunimmaiset tekstit (`ylin`/`alin`), joten käytä silloin `yla`/`keski`/`ala`. Valmiina: `kombo = "eepos"` ja `"sigma"`.
- Turva-alue: `asetukset.turvaalue = true` → tekstit, kuplat, reaktiot ja viestinäkymä pysyvät YouTube Shortsin painikkeiden ja tekstien ulkopuolella (alareuna ~20 %, oikea reuna, yläreuna; `ala` = 0.7, `alin` = 0.76, tekstit kapeammat). `"nayta"` näyttää peitetyt alueet punaisina testiajossa (poista ennen nauhoitusta). Pohjat laittavat `turvaalue = true`.

## Efektit, filtterit, sää
- `efekti = "nimi", paikka = "X"|Vector3, koko = 1, kesto, vari, maara = 1`.
  Partikkelit: polyhiukkaset (valossa leijuva pöly, 24×10×24 alue, 30 s; `koko` skaalaa) lehdet (putoavat syyslehdet) savu savupilvi poly tuli kipinat kaasu roiske konfetti aura kimallus pyorre. Erikois: iskuruutu (impact frame: 0.14 s mustavalko-/punaväläys + tärähdys + vauhtiviivat iskuun; `kesto`, `vari`, `voima`), rajahdys (tulipallo+savu+kipinät+rengas+tärähdys), shokkiaalto, salama, kyyneleet (hahmolle), valahdys, rewind, vinjetti, vinjetti_pois, glitch (digitaalinen häiriö: siirtyvät värikaistaleet, värivälähdykset ja tärinä; `kesto = 0.45`, `voima = 1`; anomalia-, kauhu- ja "system error" -hetkiin). Kelluvat emojit: hiki sydamet zzz tahdet nuotit raha kysymys vihainen.
- `rajahdys = "Piste", koko` (vanha Explosion; `rikas = true` = uusi näyttävä).
- `filtteri = "nimi"|false, kesto, pois = 1.5`: mustavalko sepia vanha punainen kylma lammin kauhu unelma muisto kirkas kontrasti yonako raivo aavemainen myrkky valvonta (viileä yökuva valvontakameraan).
- `saa = "sade"|"lumi"|false, voima` | `sumu = 0.4|false, kesto, vari`.
- Valaistus (tee aina): `asetukset.valaistus = "elokuva"` (tunnelma alusta; `kellonaika` ohittaa sen kellonajan) | rivillä `valaistus = "yo", kesto = 2` (liukuva vaihto). Tunnelmat: elokuva aurinkoinen ilta (kultainen tunti) yo sisatila studio pilvinen kauhu neon sarjakuva (kirkas, pehmeät varjot, vahvat värit, Adopt Me -tyyli; parhaimmillaan `aariviivat = true` kanssa) liminaali (kellertävä loisteputkivalo ja utu; backrooms, anomaliat). Sisältää Lighting-arvot, atmosfäärin, bloomin, auringonsäteet ja värisävyn; palautuu R:llä.
- Tunnelmaan kuuluu elokuvamainen reunojen tummennus (vinjetti), joka vaihtuu tunnelman mukana.
- Kasvovalot: `asetukset.kasvovalot = true` (kaikille) tai `hahmo = "X", kasvovalo = true|false|{ kirkkaus = 0.8, vari, reuna = false, reunakirkkaus = 1.2, reunavari }` → pehmeä täytevalo kasvoille + viileä reunavalo takaa (hahmo irtoaa taustasta, kasvot eivät jää varjoon sisätiloissa).
- Edit-tilassa `T.valaistus("elokuva")` asettaa tunnelman pysyvästi + Future-valaistuksen (paremmat varjot) – tee tämä lavasteen rakentamisen yhteydessä.

## Ääni
`aani = "nimi"|id, voimakkuus, savel, alku, pituus` | `musiikki = id|"nimi"|false, voimakkuus, kesto (häivytys), looppi` | `musiikkivoimakkuus = 0.1, kesto` (duck). Kohtauksen äänet esiladataan.
Nimet (Robloxin omat, lisenssiturvalliset): ding tomahdys oof hyppy putoaminen loiskis klikkaus napsautus klik kytkin lasi litsahdys isku voitto boom laukaus raketti suhahdus whoosh viuh miekka haamu askeleet askeleet2 nousu uinti laskeutuminen auts paintball. Uusia: `search_asset` (Audio), suosi tekijää "Roblox", lisää Kirjasto.AANET:iin.

## Puhe ääneen (TTS, Robloxin AudioTextToSpeech)
- `asetukset.tts = true` → hahmot puhuvat repliikit englanniksi oikealla äänellä; jokainen hahmo saa oman äänen (`T.tarkista` kertoo mikä). Kuplat, suu, nyökkäykset ja `kirjoitus` seuraavat äänen pituutta, suu aukeaa äänen voimakkuuden mukaan, hidastus madaltaa ja hidastaa puhetta, `pysayta` pysäyttää sen. Siansaksa jää varalle, jos lataus epäonnistuu.
- Äänet hahmoille: `asetukset.tts = { Max = "poika", Mom = { aani = "us_nainen", savel = 2, nopeus = 1.1, voimakkuus = 1, suodin = "puhelin" }, kertoja = "juontaja" }` (muut saavat automaattisesti eri äänet). Kaikille sama: `tts = "us_mies"`. Äänet: brit_mies brit_nainen us_mies us_nainen us_mies2 us_nainen2 aus_mies aus_nainen retro retro2 juontaja | hahmoäänet: lapsi poika tytto vanhus sigma (syvä) orava (kimeä) hirvio robotti | tai Robloxin VoiceId-numero. `savel` = puolisävelaskelia (−12…12), `nopeus` 0.5–2.
- Rivillä: `tts = "sigma"` (vain tämä repliikki, toimii ilman asetusta), `tts = false` (ei ääntä), `lausu = "you are so dumb"` (ääneen luettava teksti, kun kuplassa on slangia/emojeja; emojit ja tagit poistetaan muutenkin, `lausu = false` = hiljaa), `suodin = "puhelin"|"radio"|"megafoni"|"kaiku"|"halli"|"robotti"`. `huuto = true` nostaa ääntä ja säveltä, `tempo = 1.3` nopeuttaa, `ajatus = true` puhuu kaiulla (sisäinen ääni). Yli 3 hahmon kuoro puhuu ensimmäisen äänellä. Max 300 merkkiä per repliikki.
- Lataus: Play aloittaa latauksen heti, ja kohtaus (R) odottaa, kunnes puheet ovat valmiit (vasemmassa yläkulmassa "Ladataan puheita 3/12", pystyruudussa mustan reunan päällä, ei näy rajatussa videossa). Roblox rajoittaa latauksia (Studiossa n. 7/min), joten ensimmäinen käynnistys voi kestää; R:n jälkeen ladatut ovat valmiina. Jos lataus ei onnistu (Output: "puheen lataus epäonnistui"), repliikki toimii siansaksalla tai äänettömänä. Testiajoissa `tts = false` asetuksiin nopeuttaa.
- Käytä `jalkeen`-ajoitusta TTS-dialogissa: oikea ääni on hitaampi kuin siansaksa, ja `T.tarkista` varoittaa päällekkäisistä repliikeistä.

## Aika ja kombot
`hidastus = 0.3, kesto = 1.2, liuku = 0.2` | `pikakelaus = 2` | `pysayta = 1.5` (pysäytyskuva: kaikki jäätyy, UI jatkuu).
`kombo = "nimi"` (+ parametrit): vineboom, isku, jumpscare, dramaattinen (kesto), pysaytyskuva (kesto), meemiloppu (emoji, kesto), oof, paljastus, voitto (hahmo), muutos (hahmo), nolo (hahmo), vauhti (kesto), kauhu_paljastus, kaatuminen (hahmo, isku, voima). Reaktiopaketit (ilme + keho + merkki + kamera, ei ääntä → lisää editissä), kaikki `hahmo`-parametrilla: tajuaa, hammennys, raivostuu (kesto), rakastuu, sus (kesto), kauhistuu, helpotus, juoni.
Komiikka ja meemit:
- `tuplakatse` (hahmo, kohde): double take. Katse kohteeseen, 0.5 s pois, sitten äkkiä takaisin, shokki, säpsähdys, `?!` ja zoomi-isku.
- `kameraan` (hahmo, kesto|0.9, ilme|bruh): The Office -katse kameraan ja hidas zoomi.
- `sigma` (hahmo, kesto|3): kaistat, mustavalko, hidastus 0.5, katse kameraan ja omahyvainen ilme. Phonk lisätään editissä.
- `eepos` (kesto|2.5): kaistat, hidastus 0.35 ja hidas zoomi.
- `tajuaa_hitaasti` (hahmo, kohde|kamera, kesto|1.6): viivästynyt reaktio (slow burn). Ilmeetön pito ja hidas työntö, sitten shokki kerralla: `!!`, säpsähdys ja zoomi-isku.

Uusi kombo = Kirjasto.KOMBOT-lista ({dt=0, ...}, parametri "$nimi|oletus"; myös `dt = "$kesto|1.6"`).

## Laatu 2 (elävämpi animaatio)
`asetukset.laatu = 2` (+ valinnainen `elavyys = 0.5–1.5`, oletus 1) kytkee päälle:
- Poosit lomittuvat: liike alkaa lantiosta ja etenee vartaloon, olkiin, kyynärpäihin, ranteisiin ja päähän (follow-through). Tarkkoihin kosketuksiin (käsi kasvoilla) voi antaa riville `lomitus = false`.
- Hengitys ja mikroliike: vartalo, olat ja pää elävät pysyvissäkin poseissa (pysähtyy `pysayta`-kuvassa).
- Silmät: pienet katseenhypyt, `katse` kääntää ensin silmät ja pää seuraa perässä (katse kameraan = silmät linssiin), räpäytys ilmeen tai katseen vaihtuessa, kulmakarvat liikkuvat puhuessa, iso ilme ponnahtaa hieman yli ja asettuu.
- Kävelyn pehmeä lähtö ja pysähdys on aina päällä (`pehmeakavely`), myös laatu 1:ssä. Hyppy: kyykistys ennen ponnistusta ja pieni kyykky alastulossa.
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
neutraali seisoo neutraali_paa neutraali_kadet | pää: paa_alas paa_ylos paa_kallellaan paa_vasemmalle paa_oikealle paa_pudistus_a/b | yksi käsi (+_v): osoita osoita_ylos osoita_alas osoita_itseaan kasi_ylos vilkutus vilkutus_b tuuletus tuuletus_alas puhelin selfie facepalm miettii suu_kiinni kasi_sydamella lyonti kurkistaa potku_valmistelu potku dab polvi_maassa | kädet: kadet_ylos antautuu kadet_levalleen t_poosi kadet_lanteille ylpea kadet_ristissa kadet_poskille peittaa_silmat korvat_kiinni rukoilee taputus_auki taputus_kiinni nyrkit tahtaa kantaa halaus olankohautus nayttaa_lihaksia voitto naruto_kadet zombi_kadet paniikki_a paniikki_b | keho: kyykky kyykky_kevyt hiipii istuu istuu_maassa polvillaan epatoivo makaa_selallaan makaa_vatsallaan kumarrus nojaa_taakse nojaa_eteen hyppy_ilmassa ilohyppy lentaa_taakse superman juoksu_poosi pelkaa suru vihainen itku nauru_taakse nauru_eteen | arki (v4.2): ennakko kadet_taskuissa kadet_paan_takana venyttely haukottelu henkaisee kutsuu_a/b torjuu_a/b koputtaa_a/b kirjoittaa_a/b syo_suu syo_alas juo raapii_paata_a/b hengastyy_a/b tervehtii katsoo_kauas peukku sapsahdys kurottaa_alas tanssi_a disco_a makaa_kylki istuu_nojaa istuu_surullinen puhuu_kasilla laskee_sormilla hiipii_kadet (+_v peilatut) | eleiden osat: selittaa_a/b kadet_hieroo_a/b.
Uusi poosi Kirjastoon: nivelkulmat asteina {x,y,z} (olka x+ eteen/ylös, z+ oikea käsi ulos; kyynär x+ koukkuun; polvi x− koukkuun; vartalo x+ taakse, z+ kallistus vasemmalle, y+ kierto vasemmalle; kaula x+ ylös) tai käsi IK:lla `oKasi/vKasi = { kohde = "paa"|"rinta"|"lantio", siirto = Vector3(x oikealle, y ylös, −z eteen) }`; lisäksi `koko = true`, `maahan = true`, `ilme = "..."`. Tarkista kuvana: `T.esikatselePoosit("Max", {"nimi"})` + `screen_capture`, sitten `T.poistaEsikatselu()`.

## Eleet, ilmeet, reaktiot
Eleet: kutsuu torjuu koputtaa kirjoittaa syo juo raapii_paata hengastyy haukottelee venyttelee tervehtii peukku sapsahtaa henkaisee etsii tanssii disco kaatuu_eteen puhuu_kasilla laskee selittaa (puhe-ele) hieroo_kasia (juoni) hermostuu nyokkaa pudistaa vilkuttaa taputtaa tuulettaa hyppii_ilosta tuplatakki facepalm olankohautus kumartaa lyo lyo_sarja potkaisee paniikki nauraa itkee kaatuu_taakse nousee dab osoittaa ihmettelee selfie.
Ilmeet: normaali hymy virne naurava karmiva shokki yllattynyt pelko kauhu huuto paniikki vihainen raivo suru itku inho epaily hammentynyt tylsistynyt vasynyt silmat_kiinni iske omahyvainen pusu kieli miettii nolo tyytyvainen posket | meemit: irvistys (yikes) hermostunut ilkea bruh sivusilma sivusilma_b rakastunut pettynyt helpottunut innoissaan keskittynyt viaton kiusaantunut hammasta_purren kuolaa jahmettynyt haukotus. (Toimii dynaamisilla päillä; klassisilla kasvoilla käytä `kasvot`.)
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
- Kalusteet: `L:kaluste(tyyppi, nimi, paikka, { kierto = 90, skaala = 1, vari, vari2 })` (lattiakohta, katsoo −Z; ryhmä Kalusteet). Tyypit: poyta pulpetti tuoli sanky sohva hylly (kirjoineen) kaappi lipasto lamppu (valo) kattovalo (korkeus) ikkuna (leveys, korkeus, alareuna, taivas; seinän sisäpintaan, −Z huoneeseen, valaisee huonetta) ovi matto (leveys, syvyys) taulu liitutaulu tietokone tv jaakaappi liesi wc lavuaari kasvi puu (korkeus) pensas katulamppu penkki roskis aita (pituus) auto. Esim. `L:kaluste("pulpetti", "Pulpetti1", Vector3.new(-6, 0, 4), { kierto = 180 })`.
  Lisää (v4.2): sohvapoyta pyoreapoyta toimistotuoli keittiotaso (leveys, allas) mikro suihku kylpyamme pesukone kerrossanky lokerikko (maara) koripallokori tiski (kassa) kauppahylly seinakello (korkeus) liikennevalo (vaihe = punainen|keltainen|vihrea) bussipysakki postilaatikko paloposti kivi (koko) kukkapenkki aurinkovarjo grilli. `korotus = 3.3` nostaa kalusteen (esim. tietokone pöydälle).
  Lisää (v4.6): bussipenkki (leveys, vari) ratti (kojelauta + ratti) hissipaneeli (seinälle) kaide (pituus, korkeus; seinälle) loisteputki (korkeus = katto) nuotio (oikea Fire-liekki ja lämmin valo; koko, kirkkaus) teltta (pituus, korkeus, leveys; ovi −Z) tukki (pituus; istuttava) kanto. `ikkuna` + `nakyma = "kaupunki"|"kaupunki_yo"|"puut", siemen` = maalattu näkymä lasiin.
  Lisää (v4.5): verho (leveys, korkeus) tippateline sairaalasanky palkintokaappi puntit penkkipunnerrus automaatti (juoma-automaatti, hehkuva ikkuna) ruokalinja (leveys) tarjotin ilmoitustaulu (leveys, korkeus, alareuna, maara lappuja; seinälle kuten taulu).
- Valmis teemahuone yhdellä rivillä: `L:valmisHuone("luokka"|"makuuhuone"|"olohuone"|"keittio"|"vessa"|"toimisto", "Nimi", Vector3.new(0, 0, 0), { koko, kierto, ovi, ilmanSeinaa = {"etu"} })` → huone + kalusteet + ikkunat + kattovalot (ryhmä Nimi_Kalusteet) + nimetyt pisteet: `Nimi_Keski`, `Nimi_Ovi` ja teeman mukaan luokka: `_Taulu _Opettaja _Paikka1…9` (tuolien kohdat, katse taululle) | makuuhuone: `_Sanky _Poyta` | olohuone: `_Sohva _TV` | keittio: `_Tuoli1…4 _Liesi _Jaakaappi` | vessa: `_WC _Peili` | toimisto: `_Tuoli1…4`. Istumaan: `istu = "Luokka_Paikka3"` (kävelee ja istuutuu) tai `siirra` + `poosi = "istuu_rento", pohja = true`. Säädä yksittäisiä kalusteita samalla nimellä.
  - Lisää tiloja (v4.5):
    - `"kaytava"`: koulun käytävä: kaapit molemmilla seinillä, luokkien ovet, ilmoitustaulu, palkintokaappi ja automaatti. Pisteet `_Alku _Loppu _Kaappi1 _Kaappi2`.
    - `"ruokala"`: ruokalinja, kaksi pöytäriviä penkkeineen, tarjottimet. Pisteet `_Jono _Tiski _Paikka1…8`.
    - `"kahvila"`: tiiliseinät, tiski ja liitutaulumenu, pyöreät pöydät tuoleineen. Pisteet `_Tiski _Barista _Tuoli1…6`.
    - `"kauppa"`: hyllyrivit, kassa ovella, kylmäkaapit. Pisteet `_Hylly1 _Hylly2 _Kassa _Myyja`.
    - `"sairaala"`: sairaalasänky, tippateline, verho, vierailijan tuoli, monitori. Pisteet `_Sanky _Tuoli`.
    - `"kuntosali"`: peiliseinä, käsipainot, penkkipunnerrukset, matot. Pisteet `_Peili _Penkki1 _Penkki2`.
  - Lisää tiloja (v4.6):
    - `"bussi"`: koulubussi (story-pelien klassinen aloitus): kuljettaja ja kojelauta edessä vasemmalla, 9 penkkiriviä, ikkunat sivuilla, tuulilasi, ovi oikealla edessä. Pisteet `_Kuljettaja _Paikka1…18 _Kaytava _Taka` (parittomat vasemmalla, parilliset oikealla, käytävän puolella).
    - `"hissi"`: nappipaneeli, peili, kaiteet ja liukuovet `<nimi>_OviV`/`_OviO`. Ovet aukeavat riveillä `{ osa = "Hissi_OviV", liiku = Vector3.new(-2, 0, 0), kesto = 0.8 }` ja `_OviO` +2. Pisteet `_Vasen _Oikea _Taka _Ovi`. Sopii kiusallinen hiljaisuus -meemeihin.
    - `"kirjasto"`: hyllyrivit, lukupöydät tuoleineen, lainaustiski. Pisteet `_Tuoli1…4 _Tiski _Kirjastonhoitaja _Hylly1 _Hylly2`.
    - `"backrooms"`: keltaiset tapetit, kostea matto, loisteputket, väliseinät ja pilarit. Pisteet `_Alku _Kaytava1 _Kaytava2 _Kulma`. Käytä `valaistus = "liminaali"`.
  - Ikkunanäkymät: `ikkunanakyma = "kaupunki"|"kaupunki_yo"|"puut"` → maalattu tausta kaikkiin tilan ikkunoihin (siluetit lasin päällä, kuten elokuvien translight). Yöllä `"kaupunki_yo"`: tumma taivas, kuu ja valaistut ikkunat. `T.uusiVideo` käyttää oletuksena `"kaupunki"` (`ikkunanakyma = false` pois).
  - Seinissä on rappauspinta (Plaster), märkätiloissa laatat.
  - `sisusta = true` ajaa perään `L:sisusta` (ks. alla). `T.uusiVideo` tekee tämän oletuksena (`sisusta = false` pois).
- Automaattinen sisustus: `L:sisusta("Luokka", { siemen = 1, tiheys = 1, listat = true, taulut = true, kasvit = true, poydat = true, pistorasiat = true })` → huone näyttää asutulta:
  - jalkalistat seinien alareunaan
  - julisteet ja kehystetyt taulut vapaille seinäkohdille (ei ikkunan, oven tai kalusteen päälle)
  - kasvit vapaisiin nurkkiin
  - pikkuesineet pöydille (kirjat, paperit, muki, kynä, omena)
  - pistorasiat
  - `sotku = 0..1` (oletus 0): lattialle paperitolloja, tölkkejä, vaatteita, sukkia ja reppuja vapaisiin kohtiin (teinin huone, bileiden jälkeen).

  Bussi, hissi ja backrooms eivät saa sisustusta. Sama `siemen` = sama tulos; vaihda `siemen`, jos jokin osuu huonosti. Toimii myös `L:huone`-huoneille. Ajo uudelleen korvaa edellisen sisustuksen (ryhmä `<nimi>_Sisustus`).
- Valmis ulkoalue: `L:valmisAlue("puisto"|"koulunpiha"|"katu"|"metsa", "Nimi", Vector3.new(0, 0, 0), { kierto, valot = true (katu: ikkunat hehkuvat), vaihe, pilvet = 0.55 | false, siemen })`. Alue lisää taivaalle pilvet (Terrain.Clouds, peitto 0–1).
  - `"metsa"` (99 Nights -tyyli): aukio, nuotio (oikea liekki ja valo), 4 tukkia istumiseen, teltta, kannot, tiheä metsä ja polku kameran suunnasta. Pisteet `_Nuotio` (tulen keskellä, efekteille), `_Paikka1…4` (tukit, katse tuleen), `_Teltta _Keski _Polku _Metsa`. Käytä `valaistus = "yo"` ja `kasvovalot = true`. Puisto: nurmi, polut, suihkulähde, puut, penkit, lamput, kukat (pisteet `_Keski _Alku _Penkki1…4`). Koulunpiha: koulurakennus, korit, aidat, penkit (`_Ovi _Keski _Portti _Kori`). Katu: tie, 6 taloa, lamput, pysäkki, liikennevalo, autot (`_Alku _Loppu _Pysakki _Keski`).
- Talo: `L:talo("Talo1", Vector3.new(0, 0, 60), { leveys = 24, syvyys = 20, kerrokset = 2, katto = "harja"|"tasa", vari, kattovari, valot = true (ikkunat hehkuvat yöllä), kierto })` (julkisivu −Z, ovi, lippa ja ovilamppu). Katu: `L:katu("Katu1", Vector3.new(-100,0,30), Vector3.new(100,0,30), { leveys = 18, jalkakaytava = 7 })`. Portaat: `L:portaat("Portaat1", paikka, { askelmat = 10, nousu = 1, syvyys = 1.6, leveys = 6, kaide = true, kierto })` (nousee −Z).
- huone: keski = lattian yläpinnan keskipiste, koko = (leveys, korkeus, syvyys); valinnat seinavari lattiavari kattovari seinamateriaali lattiamateriaali kattomateriaali paksuus katto ilmanSeinaa={"etu"} kierto ovi={seina="etu|taka|vasen|oikea"}.
- osa: cf = CFrame tai Vector3; valinnat ryhma, muoto ("pallo"|"sylinteri"|"kiila"|"kulmakiila"), lapinakyvyys, tormays=false, varjo=false, heijastus. Värit: nimi, "#hex", {r,g,b} tai Color3.
- Kaikki apurit ovat idempotentteja (ajo uudelleen päivittää eikä monista). Baseplaten yläpinta on y = 0.
- Valmiit mallit: `search_asset` (Model) → `T.lataaMalli(id, nimi, cf)` (poistaa skriptit, ankkuroi) tai `insert_asset` + `T.siivoa(malli)`. Rikasta lavaste pikkuesineillä (roskat, julisteet, valot) – esimerkkivideoissa lavasteet ovat täynnä yksityiskohtia.
- Uusi video: `T.arkistoi("VanhaNimi")` siirtää nykyiset lavasteet/hahmot/pisteet/kamerat ServerStorage.Video_*:iin; `T.palautaArkistosta(nimi)` tuo takaisin.
- `return T.kansikuva("Nimi")` kertoo, mitä kansikuva näyttää (aika, hahmo, ilme, poosi, kamera, teksti) ennen testiajoa.
- Suhteutetut kamerat vähentävät kameraosien tarvetta: tee kameraosia vain erikoiskulmiin.
- Kerro rakentamisen jälkeen käyttäjälle lista hahmoista, kameroista (mitä kukin näyttää) ja pisteistä.

## Ohjaajan tyyliopas (meemi-shortsit; tausta: docs/TYYLIOPAS.md)
- Rakenne: 0–2 s koukku (konflikti/paras hetki heti + otsikko-kysymys + isku), 2–7 s tilanne selväksi, 7–21 s ensimmäinen käänne, eskalaatio (4–6 punchlinea/min, kuvakulma tai efekti 7–10 s välein), loppu nopeasti. Tee looppi: viimeinen kuva jatkuu ensimmäiseen (sama kulma / lopun kysymykseen vastaa ensimmäinen repliikki).
- Kuvat 0.8–1.5 s, reaktiot 0.6 s; vaihda kulmaa ja rajausta usein (erlahi/lahi reaktioihin, koko/laaja tilanteeseen, olan yli dialogiin). Kuvakattavuus: aloita ryhmäkuvalla (`kohde = {"A","B"}`) → puolilähi → lähi tunteen noustessa, ja näytä myös kuulijan reaktio. Liike tunteen mukaan: `liike = "kaari"` jännitteeseen, `"nosto"` paljastukseen, `"tyonto"` tajuamiseen. `tarkennus = "B", liuku = 0.6` siirtää katseen reagoijaan ilman leikkausta.
- Reaktio = reaktiokombo (`tajuaa`, `sus`, `kauhistuu`…) tai ilme + poosi/ele + merkki + zoomi-isku. Liioittele ilmeet (neutraali → shokki). Puheen aikana `ele = "selittaa"`, kuulija reagoi ilmeellä.
- Liike: anticipation (pieni vastaliike) → iso poosi `napakka = true` → pito (`pida`). Käytä `katse` ja `kaanny` ennen kävelyä.
- Viimeistely: aina `valaistus` + `kasvovalot = true`, `kasivara = 0.25`, lavaste täynnä kalusteita (`L:kaluste`) ja sisustettu (`sisusta = true` / `L:sisusta`: asuttu tila, ei lavastettu), esine etualalla syvyyteen, hidas `ajo` puheeseen, `siirtyma` kohtausvaihtoihin. Sarjakuvailme: `valaistus = "sarjakuva"` + `aariviivat = true`.
- Jotain muuttuu 1.5–3 s välein (kuva, zoomi, teksti, efekti). Pito ennen punchlinea (0.4–0.8 s), reaktio 0.1–0.2 s tapahtuman jälkeen, 0.5 s ilmaa punchlinen jälkeen. Isoihin liikkeisiin `ennakko = true`. Pohjat: POV-koulu, odotus vs. todellisuus, dialogi, sad story, reaktio (lopputulos ensin), haaste (3 yritystä), tyypit ("types of students", kolmen sääntö), sarja (osa 1 + cliffhanger, YouTuben Shorts-sarjat), kysymys (A vai B? → kommentit), anomalia ("spot the anomaly": sama kuva kahdesti, muutos väliin, loppu kysyy kommentteihin; `T.pohja("anomalia", nimi, { tila = "Backrooms" })`), rikas_koyha (kolme vertailua ja tunteellinen käänne). Koukkulauseet: docs/TYYLIOPAS.md › Koukkukirjasto.
- Teksti max 2–3 riviä; kertojan teksti `sanoittain = 3` tai `kertoja = "..."` (ääni + tekstitys); repliikit lyhyiksi (yksi ajatus per kupla). Puhe: `tts = true` (oikeat englanninkieliset äänet, dialogi `jalkeen`-ajoituksella) tai `siansaksa = true` + kuplat. Meemiäänet: `tts = "sigma"` itsevarmaan repliikkiin, `"orava"` nolouteen, `suodin = "puhelin"` puheluun. Aina `turvaalue = true`.
- Loppu: `kombo = "meemiloppu"` / `"pysaytyskuva"` / `pysayta` + teksti, tai `valikortti`. Aivan loppuun kansikuva (`asetukset.kansikuva`).
- Iskut: `kombo = "iskuruutu"` (hitstop + iskuruudut) lyönteihin ja törmäyksiin; isoihin poseihin `ennakointi = true`.
- Tutkimus 2026 (docs/TYYLIOPAS.md › Tutkimus 2026):
  - Kommentit painavat algoritmissa nyt enemmän kuin tykkäykset. Kysy tarinan sisällä yksi tarkka kysymys ("A or B?"), älä yleistä "what do you think".
  - Sarjoissa jokaisen osan loppu vastaa yhteen kysymykseen ja avaa uuden.
  - Komiikan perusliikkeet: `kombo = "tuplakatse"` (double take), `"kameraan"` (katse kameraan), kolmen sääntö. Meemikuvat: `"eepos"`, `"sigma"`.
  - Anomalia- tai kauhuhetkiin `efekti = "glitch"`.
- Tutkimus 2026, osa 2:
  - Aloita kohtaus yleiskuvalla (`kamera = { tila = … }`) ja näytä taustaelämää (`vaella`).
  - Selittävä dialogi kävellen: `vierella` + ryhmäkuva `seuraa = true`.
  - Punchlinen jälkeen reaktiokuva (`reaktiokamera`) tai viivästynyt reaktio (`tajuaa_hitaasti`).
  - Istuta yksityiskohta, jonka huomaa toisella katsomisella. Anomaliavideo rakentuu kokonaan tämän varaan.
  - Trendit syyskuu 2026: Steal An Egg, Brookhaven, Grow a Garden, 99 Nights (`metsa`) ja anomalia- ja backrooms-kauhu.
- Äänet tekee käyttäjä editissä (CapCut); neuvo sijoittamaan iskuäänet 3–5 ruutua (0.12–0.2 s) visuaalisen iskun jälkeen. Älä lisää `aani`-rivejä, ellei pyydetä. Kohtauksen valmistuttua anna äänilista: `return T.aanilista(nimi)` → taulukko `Kohta videossa | Aika | Hakusanat`. Täydennä se tarvittaessa ja kerro lähteet: CapCutin äänikirjasto, Pixabay Sound Effects, YouTube Audio Library, Freesound (CC0).

## Tokenien säästäminen (tärkeää)
- Aloita valmiilla lavasteella (`T.valmisLavaste`) ja sen kameroilla/pisteillä; rakenna itse vain puuttuvat erikoisosat.
- Älä lue Elokuva-moduuleja; tämä ohje riittää. Jos jotain pitää muuttaa, etsi kohta `script_grep`illä ja muokkaa vain sitä (`multi_edit`).
- Käytä Tyokalut-apureita ja hahmoon suhteutettuja kameroita pitkien skriptien sijaan.
- Aja aina `T.tarkista` ennen testausta. Kuvakaappauksia vain kun visuaalinen tarkistus on oikeasti tarpeen (uusi poosi, kuvakulma) tai käyttäjä pyytää.
- Pienet muutokset: muuta vain tarvittavat rivit. Dialogi `jalkeen`/`t = "+x"`-ajoituksella: repliikin lisääminen tai pidentäminen ei vaadi muiden aikojen muuttamista.
- Ehdota uutta keskustelua jokaiselle uudelle videolle.
- Käytä valmiita paketteja rivien sijaan: reaktiokombot, `L:kaluste`, `L:sisusta`, `istu`, `makaa`, `vierella`, `vaella`, `kamera = { tila }`, `T.valaistus`, `asetukset.valaistus/kasvovalot/siansaksa`. Yksi kombo-rivi korvaa 4–6 riviä.
- `T.tarkista` löytää asettelu- ja reittiongelmat ilman Play-testiä ja kuvakaappauksia; äänilista tulee `T.aanilista`lla eikä sitä tarvitse kirjoittaa itse.