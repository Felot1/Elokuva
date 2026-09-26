# Tyyliopas: Roblox-animaatioshortsit (tutkimus + käsikirjoituspohja)

Tämä on tausta-aineisto. Tiivis versio on `KAYTTO.md`:n kohdassa "Ohjaajan tyyliopas", eli Claude lukee vain sen. Tätä tiedostoa ei tarvitse ladata jokaiseen keskusteluun.

## Esikuvat ja mitä niistä kannattaa ottaa

| Kanava | Tyyli | Otettavaa |
|---|---|---|
| Hawks RBX (2,7 M tilaajaa, Thaimaa) | Meemi- ja trendianimaatiot (Skibidi Toilet, Sushi Monsters -klipit). "Roblox Animation Meme" keräsi 17 M katselua puolessa vuodessa. | Tunnettu meemiformaatti + ääni heti alussa, liioitellut ilmeet, lyhyt setup → punchline. |
| StreenMan | Nopeat taistelu- ja peliviittausanimaatiot (Forsaken, Ink Game). | Dynaamiset kamerat (whip-pan, zoomi-iskut, hidastus iskussa), anticipation-poosi ennen iskua. Tempo on nopeampi kuin tarvitset: ota kamerakikat, älä leikkaustahtia. |
| ToughCat Animation (Essence Animationin kanssa) | Tarinasarjat ("Roblox Liam Story"), tunne ja käänne. | Osat päättyvät cliffhangeriin, ja tekstitykset kantavat tarinan. Sarjaformaatti tuo katsojat takaisin. |
| ObliviousHD (3,7 M tilaajaa) | Tunteelliset tarinaelokuvat ("The Last Guest"). | Musiikki ja valaistus luovat tunnelman: hidas työntö (`ajo`), `filtteri = "muisto"`. |
| Zevireth | Animaatioklipit, keskimäärin noin 7 M katselua. | Kattavuuteen tähtäävä, selkeä yksi idea per video. |
| Pepe Roblox (1,75 M tilaajaa) | #robloxanimation-meemit. | Tunnistettavat hahmot ja toistuvat vitsiformaatit. |

## Käsikirjoituksen rakenne (0–60 s)

Tutkimusten yhteinen linja: katsoja päättää 1–2 sekunnissa, jatkaako hän katsomista. Perinteinen rakenne alusta loppuun ei toimi, joten video aloitetaan konfliktista tai kiinnostavimmasta hetkestä.

1. **0–2 s, koukku.** Paras hetki tai konflikti heti: lähikuva, ilme ja ääni-isku sekä otsikko, joka herättää kysymyksen ("POV: you forgot the homework 💀"). Payoff näkyy jo ensimmäisessä kuvassa.
2. **2–7 s, tilanne selväksi.** Katsoja tietää, kuka haluaa mitä ja mikä on ongelma. Yksi laaja kuva ja sitten olan yli.
3. **7–21 s, ensimmäinen käänne tai palkinto.** Paljastus, vitsi tai eskalaatio. Uusi kulma tai efekti 7–10 sekunnin välein (pattern interrupt).
4. **Eskalaatio.** Komediassa 4–6 punchlinea minuutissa. Jokainen reaktio on ilme, keho, merkki, ääni ja kamera (reaktiokombot).
5. **Loppu ja looppi.** Punchline tai käänne ja nopea loppu (pysäytyskuva, meemiloppu). Parasta on looppi: viimeinen kuva jatkuu luontevasti ensimmäiseen (sama kulma, tai lopun kysymykseen vastaa ensimmäinen repliikki). YouTube laskee jokaisen loopin katseluksi (maaliskuusta 2025 alkaen).

Rytmi: nopeakaan tempo ei tarkoita, että jokainen kuva on 0,5 s. Katsojan pitää ehtiä nähdä, mikä muuttui. Tälle kanavalle sopii 0,8–1,5 s per kuva ja reaktioissa 0,6 s.

## Visuaalinen tyyli (miten esikuvat näyttävät viimeistellyiltä)

- **Valaistus**: `valaistus = "elokuva"` tai tunnelman mukaan, sekä `kasvovalot = true`. Hahmot irtoavat taustasta ja kasvot näkyvät.
- **Lavasteet täynnä yksityiskohtia**: kalusteet, julisteet, valaisimet, kasvit (`L:kaluste`). Tyhjä huone näyttää halvalta.
- **Kamera elää**: `kasivara = 0.25`, hidas `ajo` puheen aikana, zoomi-iskut reaktioihin, whip-pan (`siirtyma = "pyyhkaisy_oikea"`) kohtauksen vaihtoon.
- **Liikkeen kaari**: iso poosi `napakka = true` (ylilyönti), sitä ennen pieni vastaliike (anticipation), ja lopuksi pito (`pida = 0.6`). Elävöitys (hengitys) pitää hahmot elossa taukojen aikana.
- **Ilmeet liioitellaan**: reaktiossa vaihda ilme täysin (neutraali → shokki), älä hienovaraisesti. Puhuessa ilme tukee repliikkiä.
- **Teksti**: max 2–3 riviä, iso ja selkeä. Otsikko pysyy koko videon ajan. Kuplat pysyvät 9:16-kuvan sisällä automaattisesti.

## Miten esikuvat tekevät videonsa

- **Työkalut**: suurin osa ammattimaisista Roblox-animaattoreista käyttää Moon Animatoria (IK, omat easing-käyrät, useamman hahmon ja kameran animointi samalla aikajanalla). Osa tekee vaativat liikkeet Blenderissä ja tuo ne FBX:nä. Elokuva v4 korvaa tämän: poosit ja IK-kädet, eleet, easing-tyylit, suhteutetut kamerat ja aikajana ovat samat rakennuspalat koodina.
- **Pehmeys syntyy easingista**: sekä hahmon että kameran avainkohtiin kuuluu ease in/out. Kamera liikkuu harkiten ja pehmeästi, ja tärinää käytetään vain tarkoituksella (isku, POV-juoksu).
- **Valaistus**: Future-valaistus, hillitty Bloom (vain aidosti kirkkaat kohdat hehkuvat), SunRays 0,1–0,2, ColorCorrection Saturation −0,1…−0,2 ja Contrast noin 0,15, Atmosphere syvyyteen. "Vähemmän on enemmän": ylilyöty bloom näyttää amatöörimäiseltä. Tunnelmat (`valaistus = "elokuva"` jne.) on viritetty näiden arvojen mukaan.
- **Leikkaus**: jotain muuttuu 1,5–3 sekunnin välein (leikkaus, zoomi, tekstin vaihto, efekti tai ääni). Tekstitys 1–4 sanaa kerrallaan ja puhuttu sana korostettuna (`sanoittain = 3`). Poltetut tekstitykset nostavat katsojapysyvyyttä 15–25 %.
- **Aiheet**: samaistuttavat POV-koulutilanteet (päiväunet tunnilla, sijaisopettaja, "se yksi kovis joka nöyryytetään", kun vihdoin tajuat opettajan asian), meemitrendit (Skibidi, peliviittaukset kuten Forsaken ja Ink Game), sekä "Roblox sad story" (tunnemusiikki, tekstitys, draama ja käänne lopussa; Broblox teki formaatin tunnetuksi TikTokissa 2023).
- **Lisää esikuvia**: PMDamiann, OoferGuide, CodysTooBig, Xoaterz, Shadowmid, Zillgo (suurimpia Roblox-animaatiokanavia), Zevireth (~7 M keskikatselut), Broblox (sad story).

## Animaation 12 periaatetta → Elokuva-avaimet

| Periaate | Miten tehdään |
|---|---|
| Ennakointi (anticipation) | `poosi = "…", ennakko = true` ennen isoa liikettä; hyppyyn `kyykky_kevyt` 0,1 s ennen `hyppaa` |
| Slow in / slow out | Oletukset hoitavat: poosit Quad/Sine, kamera Sine InOut, kävely kiihtyy ja hidastuu (`pehmeakavely`) |
| Jatkoliike (overlapping action) | Oletuksena päällä: kyynärät, ranteet ja pää seuraavat vartaloa viiveellä (`jatkoliike`) |
| Follow through / ylilyönti | `napakka = true` (Back-easing) + `pida = 0.6` (pito ennen vapautusta) |
| Liioittelu | Täydet ilmeet (neutraali → shokki), reaktiokombot, zoomi-iskut |
| Ajoitus | Pito ennen punchlinea (0,4–0,8 s hiljaisuus), reaktio 0,1–0,2 s tapahtuman jälkeen |
| Sivutoiminta (secondary action) | Puheen aikana `ele = "selittaa"`, kuulijan ilme ja katse (`kuuntelijat`), hengitys (`elavoitys`) |
| Kaaret | IK-kädet kulkevat kaaressa välipoosin kautta (eleet koostuvat 2–3 poosista) |
| Lavastus (staging) | Yksi selkeä asia per kuva: lähikuva reaktioon, laaja tilanteeseen, `sommittelu = "vasen"` jättää tilaa kuplalle |
| Vetovoima (appeal) | Siistit lavasteet (`L:valmisHuone`), kasvovalot, tunnelmavalaistus |

## Komiikan ajoitus (tutkimus)

- **Tauko ennen punchlinea**: "beat" eli hiljainen pito ennen punchlinea voi lisätä naurua jopa 30 %. Pidä reaktiokuva tavallista pidempään. Leikata voi aina, mutta reaktiota ei voi keksiä jälkikäteen.
- **Äänen viive**: iskuääni 3–5 ruutua (noin 0,12–0,2 s) visuaalisen iskun jälkeen tuntuu hauskemmalta. Katsoja näkee ensin, ja ääni vahvistaa. Laita editissä ääni hieman `T.aanilista`n ajan jälkeen.
- **Tilaa naurulle**: älä peitä punchlinea heti musiikkinousulla tai whip-panilla. Jätä noin 0,5 s ilmaa.
- **Rytmi**: 4–6 punchlinea minuutissa, jokainen oma selkeä hetki.

## Valmiit käsikirjoituspohjat (Shortsit 20–40 s)

**1. POV-koulu (samaistuttava)**
- 0,0 otsikko "POV: …", lähikuva päähenkilöön, tylsistynyt ilme, `sanoittain`-tekstitys.
- 1,5 laaja kuva luokasta (`L:valmisHuone("luokka")`), opettaja puhuu siansaksaa.
- 4 käänne: opettaja kysyy jotain (`puhu = "…?"`), zoomi päähenkilöön, `kombo = "kauhistuu"`.
- 6–15 eskalaatio: yritys selvitä (`ele = "raapii_paata"`, `sus`, kaverin kuiskaus), 2–3 punchlinea.
- 16 punchline ja reaktio (luokka nauraa: `ele = "nauraa"` joukolle).
- 18 loppu `meemiloppu` tai looppi alkukuvaan.

**2. Odotus vs. todellisuus / nöyryytys**
- 0 kovis esittelee itsensä (`ylpea`, `katse = "kamera"`, matala kamera `kulma = "ala"`).
- 3 itsevarma yritys (`juokse`, `hyppaa`, `ennakko = true`).
- 5 epäonnistuminen (`kombo = "kaatuminen"`, hidastus, pysäytyskuva + "Me:").
- 7 kaikkien reaktio (erlahi-kuvat 0,6 s välein), loppu.

**3. Sad story (tunne ja käänne)**
- `valaistus = "pilvinen"` tai `"ilta"`, `filtteri = "muisto"` takaumissa, hidas `ajo` puheeseen.
- Setup (kuka ja mitä hän haluaa) → menetys → yksinäisyys (`istuu_surullinen`, sade) → käänne (joku palaa, `helpotus`) → tunnekuva ja teksti.
- Tekstitys kantaa tarinan; musiikki editissä ("emotional piano", "sad violin").

## Koukkukirjasto (otsikko + ensimmäinen kuva)

Otsikko on 5–10 sanaa ja herättää kysymyksen. Ensimmäinen kuva näyttää jo lopputuloksen tai konfliktin.

| Formaatti | Otsikko-esimerkki | Ensimmäinen kuva |
|---|---|---|
| POV | "POV: you forgot it's picture day" | lähikuva, `ilme = "jahmettynyt"` |
| Lopputulos ensin | "How did I end up like this? 💀" | lopputilanne + `valikortti = "5 MINUTES EARLIER"` (pohja `reaktio`) |
| Odotus vs. todellisuus | "Expectation vs reality" | itsevarma poosi, matala kamera |
| Haaste / panokset | "Only 1% can do this..." | haastaja osoittaa, laskuri `TRY 1 / 3` (pohja `haaste`) |
| "When…" -samaistuminen | "When the teacher says 'find a partner'" | yksinäinen hahmo, muut pareittain |
| Kielto | "Never do this at school 😭" | juuri se teko alkamassa |
| Kysymys katsojalle | "Would you help him?" | pulmatilanne, loppu jää auki (kommentit) |
| Tyyppiesittely | "Types of students in class" | `esittely = "THE SLEEPER"`, sitten seuraava tyyppi |

Loppu: joko punchline + `meemiloppu` tai looppi alkukuvaan (sama kulma ja ilme). Kysymysformaatissa jätä tarkoituksella keskeneräiseksi, jotta kommentteja kertyy.

## Nauhoitus pehmeäksi (60 fps)

- Studio: File → Studio Settings → Rendering: Framerate Manager / FPS-raja vähintään 60. Grafiikkataso korkeimmaksi (Edit Quality Level 21) ja Future-valaistus (`T.valaistus`).
- OBS: Video → FPS 60, Base ja Output 1920×1080 (rajaa 9:16 Crop/Pad-suodattimella) tai pystycanvas 1080×1920. Recording: CQP/CRF 16–20 (ei CBR). Näytön virkistystaajuus 60 Hz ja pelin FPS-raja 60, jolloin ruutuja ei muunneta.
- CapCut: vie 1080p 60 fps.
- Kuvaa ilman hidastusta: kohtauskello hoitaa hidastukset (`hidastus`), jolloin liike pysyy sulavana.

## Puhe ääneen (Robloxin TTS)

Roblox julkaisi tekstistä puheeksi -rajapinnan (`AudioTextToSpeech`) vuonna 2025: 11 englanninkielistä ääntä (brittiläinen, amerikkalainen ja australialainen mies ja nainen, kaksi retroääntä ja juontaja). Elokuva käyttää sitä `tts`-avaimella. Hyvä tietää:
- Ääni on hieman konemainen. Se sopii meemeihin (vrt. TikTokin TTS-ääni), mutta tunteikkaaseen sad storyyn oma voiceover editissä voi olla parempi.
- Hahmoäänet tehdään sävelellä ja tempolla: `sigma` (matala, hidas: itsevarma repliikki), `orava` (kimeä, nopea: nolous, paniikki), `hirvio`, `lapsi`, `vanhus`. Äänen vaihto kesken videon (`tts = "sigma"` yhdelle repliikille) on meemikeino sinänsä.
- Hidastus (`hidastus = 0.3`) madaltaa ja venyttää puhetta ("nooooo"-efekti).
- Puhelu: `suodin = "puhelin"` ja `viesti`-näkymä. Sisäinen ääni: `ajatus = true` (kaiku).
- Pidä repliikit lyhyinä (yksi ajatus). Kirjoita slangi kuplaan ja selkeä muoto `lausu`-avaimeen, jos TTS lukisi sen oudosti.
- Latausraja: Roblox sallii noin 1 + 6 × pelaajamäärä latausta minuutissa, joten pitkä dialogi latautuu Studiossa ensimmäisellä kerralla hitaasti.

## Äänet editissä (CapCut)

Hae äänet mieluiten näistä (lisenssi kunnossa Shortsissa):
- **CapCutin oma äänikirjasto** (Sounds → hakusana): valtaosa meemiäänistä löytyy täältä.
- **Pixabay Sound Effects** (pixabay.com/sound-effects): ilmainen, ei nimeämisvaatimusta.
- **YouTube Audio Library** (YouTube Studio → Audio Library): musiikki ja efektit.
- **Freesound** (freesound.org): käytä CC0-suodatinta.
- Varo: myinstants-tyyliset sivut ja elokuvien/TV:n äänet (esim. SpongeBobin aikakortit) voivat aiheuttaa tekijänoikeusvaateen.

`T.aanilista("Kohtaus")` tekee kohtauksesta valmiin taulukon (kohta, aika, hakusanat). Yleisimmät:

| Hetki | Hakusanat |
|---|---|
| Koukku / isku | vine boom, bass boom meme |
| Tajuaminen (!) | anime wow, realization ding |
| Epäily / sus | sus sound effect, suspicious pizzicato |
| Hämmennys (?) | huh sound, confused sound effect |
| Nolous / cringe | awkward cricket, bruh sound effect |
| Kaatuminen / isku | bonk, cartoon fall, punch impact, roblox oof |
| Kauhu | horror sting, jumpscare scream, suspense violin |
| Suru | sad violin meme, sad piano |
| Voitto / ilo | victory fanfare, crowd cheer, sparkle |
| Vauhti / siirtymä | whoosh, cartoon zoom, whoosh transition |
| Pahis / juoni | evil laugh, villain music sting |
| Rakastuminen | romantic harp, heartbeat |
| Pysäytyskuva / loppu | record scratch freeze frame |
| Aikahyppy | time skip transition sound |
| Puhe (jos ei siansaksaa eikä TTS:ää) | gibberish talking sound, animal crossing voice |
| Taustat | classroom ambience, city ambience, office ambience, night crickets, rain ambience |
| Musiikki | funny background music no copyright, sneaky music, tension music |

## Lähteet
- [Moon Animator vs Blender – Roblox DevForum](https://devforum.roblox.com/t/making-animation-videos-moon-animator-or-blender/2588304), [Moon Animator vs Animation Editor – Kitsblox](https://kitsblox.com/blog/moon-animator-vs-roblox-animation-editor)
- [12 principles in video games – Game Developer](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games), [Game Anim](https://www.gameanim.com/2019/05/15/the-12-principles-of-animation-in-video-games/)
- [Post-processing effects – Roblox Creator Hub](https://create.roblox.com/docs/environment/post-processing-effects), [Roblox Lighting & Atmosphere – Simplified Media](https://simplified.media/guides/roblox-lighting-atmosphere)
- [Sound effects timing in comedy – SFX Engine](https://sfxengine.com/blog/sound-effects-timing-in-comedy-videos), [Comedy timing mistakes – Tuberflix](https://tuberflix.com/blog/comedy-timing-common-mistakes-and-how-to-fix-them)
- [YouTube Shorts editing tips – Schedulala](https://schedulala.com/blog/youtube-shorts-editing-tips-pro-techniques), [Shorts retention curve – Aibrify](https://aibrify.com/blog/youtube-shorts-retention-curve-playbook)
- [Roblox Sad Story – Know Your Meme](https://knowyourmeme.com/memes/roblox-sad-story), [Roblox school meme – TikTok](https://www.tiktok.com/discover/roblox-school-meme)
- [OBS: Settings to record Roblox](https://obsproject.com/forum/threads/settings-to-record-roblox-with-obs.182210/), [Moon Animator smooth camera – DevForum](https://devforum.roblox.com/t/how-do-i-get-smooth-camera-movements-in-moon-animator/4097717)

- [Hawks RBX – vidIQ-tilastot](https://vidiq.com/youtube-stats/channel/UCeWOkLIhGfUAGQPfBvaFmkQ/), [Famous Birthdays](https://www.famousbirthdays.com/people/hawks-rbx.html)
- [StreenMan – YouTube](https://www.youtube.com/@StreenMann)
- [ToughCat Animation – YouTube](https://www.youtube.com/channel/UCj_y1xYZOzO1h94SfN4na3A)
- [Top Roblox YouTube Channels 2025 – Influencer Marketing Hub](https://influencermarketinghub.com/roblox-youtube-channels/)
- [18 Viral Hooks for YouTube Shorts – vidIQ](https://vidiq.com/blog/post/viral-video-hooks-youtube-shorts/)
- [Looping Structure in Viral Shorts – virvid](https://virvid.ai/blog/looping-structure-shorts-retention-2026)
- [Short-Form Video Storytelling: 60-Second Arc – CapCut](https://www.capcut.com/create/short-form-video-storytelling-60-second-arc)
- [Short-Form Video Storytelling: 5 Structures – Shortzly](https://shortzly.com/blog/short-form-video-storytelling-structures)
