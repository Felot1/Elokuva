# D – lavastepaketit ja vakiohahmot

Synkronoi uusi Elokuva.Lavastepaketti sekä Lavasteet, Kirjasto, Tyokalut, Ilmaisu ja Demo. Käytä tyhjää testipaikkaa tai lavasteelle vapaata aluetta. Aiemmat valmiit lavasteet käyttävät yhteisiä vanhoja apunimiä; pakettilisäykset käyttävät etuliitettä.

## Kerran valmisteltavat hahmopohjat

ServerStorage.Hahmopohjat sisältää oman valmiiksi puetun R15-Ketun sekä roolipohjat Vartija, Opettaja ja Aiti. Näiden Head-osassa pitää olla toimiva FaceControls ja sitä vastaava dynaaminen mesh. Pelkkä FaceControls-instanssin lisääminen klassiseen päähän ei animoi sitä. Apuri tarkistaa pohjan ennen olemassa olevan hahmon korvaamista eikä hae satunnaisia vaate- tai kasvotunnisteita verkosta. Pohjat voi kopioida kerran jo hyväksytyistä Studio-hahmoista; niiden vaatteet ja lisävarusteet säilyvät.

Johtaja voi säilyttää klassiset kasvonsa. Lisää pohjan ElokuvaIlmeet-kansioon StringValue:t ilmeiden nimillä ja arvoksi kyseisen decal-kuvan `rbxassetid://...` tai `rbxasset://...`; myös Decal-lapset kelpaavat. `T.ilmekartta(pohjamalli,{hymy=omaKuva,shokki=omaToinenKuva})` tekee kartan. Käytä omia tai Robloxin lisenssiturvallisia kuvia. Puuttuva ilme raportoidaan, alkuperäinen face palautuu R:llä. Pohjan valmistelu on kertaluonteinen; se ei ole jokaisen videon työvaihe.

## Kohtaus ja testiajat

Edit-Command Bar (tarvitaan yllä mainitut Kettu ja Vartija):

```lua
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local p = T.lavastepaketti("kauppakeskus",{paikka=Vector3.new(0,1000,0)})
T.hahmoLavasteeseen("Kettu","paahenkilo")
T.hahmoLavasteeseen("Vartija","vartija")
T.kohtaus("D_Paketti", [==[
return {asetukset={aloitaMustasta=false,fov=70,idle=false,elavakamera=false},tapahtumat={
    {t=0,kamera="kauppakeskus_K_Laaja",kuvakohteet={"Kettu","Vartija"}},
    {t=0.1,hahmo="Kettu",ilme="hymy"},
    {t=1,kamera="kauppakeskus_K_Puoli",kuvakohteet={"Kettu"}},
    {t=2,kamera="kauppakeskus_K_OlanYli_A",kuvakohteet={"Vartija"}},
    {t=3,kamera="kauppakeskus_K_OlanYli_B",kuvakohteet={"Kettu"}},
    {t=4,hahmo="Kettu",siirra="kauppakeskus_Sisaan",leikkauksessa=true},
    {t=4,kamera="kauppakeskus_K_Sisaan",kuvakohteet={"Kettu"}},
    {t=5,hahmo="Kettu",istu="Lavaste/Lavaste_kauppakeskus/Ruokapiha_Tuoli_1/Istuin"},
    {t=6,kamera={kohde="Kettu",rajaus="koko",kulma="sivulta",seuraa=true}},
} }
]==])
T.valitse("D_Paketti")
return T.tarkista("D_Paketti")
```

| Kohtaus / aika | Odotettu tulos |
|---|---|
| Edit, pakettiluonti | Viisi kameran OK-riviä; pisteet A/B/Sisaan ja kaksi yksilöityä istuinpolkua. CurrentCameraan ei jää kyselyosaa. |
| D_Paketti 0.3 / 1.3 s | Molemmat päät laajassa, Kettu puolikuvassa. Dynaaminen hymy muuttaa kasvoja. |
| 2.3 / 3.3 s | Vastakkaiset olankulmat, toisen hahmon pää esteettä ja rajauksen sisällä. Tarkista erikokoisilla hahmoilla kuvasarjana. |
| 4.3 s | Sisäänkäyntikamera näyttää sisääntulopisteeseen siirtyneen Ketun. |
| 8–10 s | Kettu kävelee ruokapihan tuolille ja lantio asettuu istuimen pinnalle. |
| Uudelleenluonti Editissä | Sama määrä osia, pisteitä ja kameroita; nimet eivät monistu. |

Lisätestit: lisää betonikuutio puolikameran ympärille ja aja paketti uudelleen. Pieni este saa kameran siirtymään vapaaseen paikkaan, suuri este tuottaa VAROITUKSEN ja kameran ElokuvaGeometriaOK=false. Kamerat eivät saa väittää esteellistä kuvaa tarkistetuksi. Luontitarkistus käyttää 70° FOV:ia ja R15-testipäitä; oikeat hahmomitat sekä ilmeet testataan B:n kuvasarjalla.

Kokeile myös `T.lavastepaketti("makuuhuone",{paikka=Vector3.new(100,1000,0)})`. Aiempi kalustus ja kamerat säilyvät, paketti lisää viisi makuuhuone_-kameraa sekä kolme pistettä, luettelee istuimet ja kertoo mahdolliset ahtauden varoitukset. Tarkista raportti ennen käyttöä; eri huoneiden kalustus voi estää oletuskulman.

Roolien regressio: kutsu päähenkilöä kahdesti; workspace.Hahmot.Kettu on aina ServerStorage.Hahmopohjat.Kettu-kopio. Vaatteiden tunnisteet ja FaceControls säilyvät. Poista testikopiosta roolipohjan FaceControls: apuri keskeyttää selkeällä ilmoituksella ennen nykyisen hahmon korvaamista. Klassinen Johtaja: testikohtauksen t=1 ilme="hymy", t=2 ilme="shokki", R; oikea decal vaihtuu ja R palauttaa alkuperäisen.

Paikallisesti tarkistettu: paketin nimet, viisi kulmaa, toistettava luonti, umpikujan hylkäys ja klassisen ilmeen vaihto/palautus. Todellisia Studio-meshejä ja hahmopohjien vaatteita ei ole tässä ympäristössä tarkistettu.
