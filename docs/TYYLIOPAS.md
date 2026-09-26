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
| Puhe (jos ei siansaksaa) | gibberish talking sound, animal crossing voice |
| Taustat | classroom ambience, city ambience, office ambience, night crickets, rain ambience |
| Musiikki | funny background music no copyright, sneaky music, tension music |

## Lähteet

- [Hawks RBX – vidIQ-tilastot](https://vidiq.com/youtube-stats/channel/UCeWOkLIhGfUAGQPfBvaFmkQ/), [Famous Birthdays](https://www.famousbirthdays.com/people/hawks-rbx.html)
- [StreenMan – YouTube](https://www.youtube.com/@StreenMann)
- [ToughCat Animation – YouTube](https://www.youtube.com/channel/UCj_y1xYZOzO1h94SfN4na3A)
- [Top Roblox YouTube Channels 2025 – Influencer Marketing Hub](https://influencermarketinghub.com/roblox-youtube-channels/)
- [18 Viral Hooks for YouTube Shorts – vidIQ](https://vidiq.com/blog/post/viral-video-hooks-youtube-shorts/)
- [Looping Structure in Viral Shorts – virvid](https://virvid.ai/blog/looping-structure-shorts-retention-2026)
- [Short-Form Video Storytelling: 60-Second Arc – CapCut](https://www.capcut.com/create/short-form-video-storytelling-60-second-arc)
- [Short-Form Video Storytelling: 5 Structures – Shortzly](https://shortzly.com/blog/short-form-video-storytelling-structures)
