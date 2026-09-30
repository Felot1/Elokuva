# E – ilmeet ja liikkeet

Synkronoi Kirjasto, Keho, Ilmaisu ja Demo. Aja Vaihe1-testilavaste; V1_A:n pohjaksi kannattaa valita aurinkolasillinen Kettu. Dynaaminen pää tarvitaan kasvojen mittaukseen. Editissä:

```lua
local T=require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
T.piste("E_Alku",Vector3.new(0,1000,0),nil,1000)
T.piste("E_Kulma",Vector3.new(0,1000,6),nil,1000)
T.piste("E_Loppu",Vector3.new(6,1000,6),nil,1000)
T.kohtaus("E_Eloisuus", [==[
return {asetukset={aloitaMustasta=false,laatu=2,elavakamera=false,reitinhaku=false},tapahtumat={
    {t=0,hahmo="V1_A",siirra="E_Alku",persoona="hermostunut"},
    {t=0,hahmo="V1_B",persoona="rento"},
    {t=0,kamera={kohde={"V1_A","V1_B"},rajaus="koko"}},
    {t=2,hahmo="V1_A",ele="aivastus"},
    {t=4,hahmo="V1_A",ele="jahmettyy"},
    {t=5,hahmo="V1_A",ele=false},
    {t=6,hahmo="V1_A",ele="kurkistus"},
    {t=6,kamera={kohde="V1_A",rajaus="lahi",seuraa=true}},
    {t=7,hahmo="V1_A",ele=false},
    {t=8,hahmo="V1_A",ele="lasit_alas",ilme="yllattynyt"},
    {t=8.6,hahmo="V1_A",ele="lasit_alas"},
    {t=10,hahmo="V1_A",kavele={"E_Kulma","E_Loppu"},kesto=3,kaaret=1.2},
    {t=10,kamera={kohde="V1_A",rajaus="koko",kulma="sivulta",seuraa=true}},
    {t=14,hahmo="V1_A",juokse={"E_Kulma","E_Alku"},kesto=2},
    {t=14.01,hahmo="V1_A",ele="paniikkijuoksu"},
    {t=17,hahmo="V1_A",ele="sapsahdus_hyppy"},
    {t=19,hahmo="V1_A",ele="kompastuu"},
    {t=21,hahmo="V1_A",ele="syo_silmukka"},
    {t=24,hahmo="V1_A",ele=false},
} }
]==])
T.valitse("E_Eloisuus")
return T.tarkista("E_Eloisuus")
```

| Kohtaus / aika | Odotettu tulos |
|---|---|
| E_Eloisuus 0–2 s | Hermostuneella nopeampi painonsiirto ja vilkuilu, rennolla hitaampi. Hahmojen vaihe eroaa myös yhtä pitkillä nimillä. |
| 2–3.4 s | Aivastuksen nousu, nopea laukaisu noin 2.65 s ja palautus. |
| 4–5 s | Hahmo pysyy mallinukkena: nivelet, idle, kasvot ja kääntymistween eivät jatka. 5 s vapauttaa. |
| 6–7 s | Kurkistus siirtää vartaloa sivuun, pään roll ei kallistu. Lähikuva pysyy käyttökelpoisena. |
| 8–9 s | Lasit laskevat noin 0.22 nastaa, toinen kutsu ei laske lisää. Kulmakarvojen ja suun ilme vahvistuu (arvot enintään 1). |
| 10–13 s | Pehmeä lähtö, pyöristetty kulma ja pysähdys täsmälleen 13 s; askeltahti seuraa nopeutta. Mittaa HumanoidRootPart E_Lopussa. |
| 14–16.3 s | Juoksussa kädet heiluvat ylhäällä. Juoksu päättyy 16 s; eleen paino poistuu 0.2 s vapautuksella heti seuraavasta päivityksestä. Kädet ovat vapaat viimeistään 16.3 s. |
| 17–17.6 s | Säpsähdyksessä oikea 0.7 nastan juurihyppy ja alastulo. |
| 19–20.2 s | Kompastuminen pysäyttää etenemisen, horjahdus ja tasapainon palautus. |
| 21–24 s | Toistuva syömisliike; 24 s katkaisee eikä vanha viive käynnistä uutta kierrosta. |
| R | Lasit, persoona, eleet, ilmeet ja juuripaikka palautuvat. |

Reittiregressio: lisää este kulman sisäpuolelle ja aja uudelleen; esteellinen pehmennys hylätään. `kaaret=false` palauttaa alkuperäiset terävät välipisteet. `pehmea=false` poistaa lähtö-/pysähdyseasingin. Testaa myös hidastus ja kuvasarjan tauko: askelten pitää pysähtyä kohtauskellon mukana. `askelNopeus` on animaation nopeudella 1 etenemä nastaa/s; kalibroi erikoisanimaatio tai poikkeava hahmoskaala, jos jalat edelleen liukuvat. Oletus skaalataan R15-korkeudesta, mutta eri ladattujen animaatioiden askelpituutta ei voi varmistaa ilman Studio-kuvaa.

Lasien tunnistus: Accessory, jonka nimi sisältää lasit/glasses/shades, tai attribuutti ElokuvaLasit=true. Lasku tukee Handle.AccessoryWeldin C1:tä sekä AccessoryRigidConstraintin Handlessa olevaa Attachment0/1-kiinnityspistettä (Ketulla FaceCenterAttachment). Vain Handlen kiinnitystä siirretään, pään attachment säilyy. Varsinainen lasimeshin sijainti ja silmien paljastuminen on katsottava kuvasta.

## Toinen Studio-kierros: kolme regressiomittausta

| Kohtaus / aika | Odotettu mittaus |
|---|---|
| E_Eloisuus 7.9 vs 8.5 s, Black Sunglasses | Handlen sijainti pään paikallisessa koordinaatistossa muuttuu noin Y=-0.22, Z=-0.08 nastaa. Handlen FaceCenterAttachment.CFrame muuttuu, pään vastaava attachment ei. Ei AccessoryWeld-varoitusta. |
| 8.5 vs 9.1 s; sitten R / 0–1 s | Toinen lasit_alas ei lisää siirtymää. R palauttaa attachmentin koko CFramen (sijainti ja kierto) alkuperäiseksi. Toista AccessoryWeld-lasipohjalla: vanha tuki säilyy. |
| 3.8 / 4.2 / 4.8 / 5.05 / 5.5 / 9.5 / 24.5 s | Animator:GetPlayingAnimationTracks: idle Speed=0 vain 4–5 s. 5.05 s alkaen Speed palautuu 3.8 s lähtöarvoon (laatu=2 voi käyttää hieman eri arvoa kuin 1). TimePosition etenee jälleen. Parent=nil ei estä palautusta. |
| 16.0–16.3 s | Mittaa RightShoulder.Transform:ToAxisAngle() ja vasen olka PostSimulation-vaiheessa. 16.3 s ei enää 135° paniikkipoosia; sama idle-alue kuin vertailuajossa ilman paniikkijuoksu-riviä (noin 5° toleranssi). 16.5 s ei uutta piikkiä jonoon jääneestä eleestä. |
| Testikopio: ele=false 15 s tai uusi ele 15 s | Paniikkisilmukka ei palaa myöhemmästä viiveestä. Uutta elettä ei vapauteta vanhan juoksun päättyessä. |

Idle-mittaus Client-Command Barissa, kuvasarja pois ja normaalinopeus. Tämä lukee moottorin soivat raidat suoraan; se ei requirea Elokuvaa toisessa VM:ssä. R käynnistää mittauksen alusta:

```lua
local ajat={3.8,4.2,4.8,5.05,5.5,9.5,16.3,24.5}
local i,alkanut=1,false
local yhteys
yhteys=game:GetService("RunService").PostSimulation:Connect(function()
    local t=workspace:GetAttribute("ElokuvaAika") or 0
    if not alkanut then if t<0.5 then alkanut=true else return end end
    if t<ajat[i] then return end
    local m=workspace.Hahmot.V1_A
    local animator=m:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
    for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
        if track.Priority==Enum.AnimationPriority.Idle then
            print(("t=%.3f idle=%s Speed=%.4f TimePosition=%.4f Parent=%s"):format(
                t,track.Animation.AnimationId,track.Speed,track.TimePosition,tostring(track.Parent)))
        end
    end
    local shoulder=m:FindFirstChild("RightShoulder",true)
    if shoulder then local _,a=shoulder.Transform:ToAxisAngle() print("RightShoulder",math.deg(a)) end
    i+=1
    if i>#ajat then yhteys:Disconnect() end
end)
workspace:SetAttribute("ElokuvaKuvasarja",false)
workspace:SetAttribute("ElokuvaUudelleen",os.clock())
```

Toista jäädytys/vapautus hidastuksella 0.5: vapautetun raidan nopeus on puolet lähtöarvosta. Pysäytetyn kohtauskellon aikana Speed=0 on odotettu, joten älä mittaa vapautusta ElokuvaPysahdy-tauossa.

Paikalliset regressiot: kaaren päätepiste ja estehylkäys, oikean Keho-moduulin etenemä ja askeltahti annetussa kestossa, ilmeen vahvistus ilman datan muuttamista, nimikohtainen vaihe, lasien toistuva lasku ja palautus. Animaatioiden ulkonäkö, eleiden anatomia ja jalan kontakti vaativat Clauden Studio-testin.

## Kolmas Studio-kierros: paniikkijuoksun todellinen päättyminen

Edellisen kärjen fab6fb7 vika toistui paikallisesti oikealla Keho-moduulilla: matkabudjetti pyöristyi nollaan, mutta viimeiseen pisteeseen jäi noin 10^-15 nastaa. Liike-tila ei poistunut, joten Ilmaisun liikeEle-koukku ei päässyt vapauttamaan elettä. Nyt keston täyttyminen asettaa tarkan päätepisteen ja päättää liikkeen. Eleen aiempi 0.2 s vapautus pääsee tapahtumaan normaalisti.

Synkronoi uusi Keho. B:n reittimuutos sisältyy myös E:hen ja F:ään. Kopioi lisäksi [testaa_paniikkijuoksu_studiossa.client.luau](../tools/testaa_paniikkijuoksu_studiossa.client.luau) tilapäiseksi LocalScriptiksi StarterPlayerScriptsiin **ennen Playta**. Se requireaa saman Elokuva-moduulin kuin Ohjaaja, seuraa oikeaa liike-tilaa ja mittaa molempien olkien Transform-kulmat PostSimulation-vaiheessa. Testi ei muuta hahmon liikettä tai elettä.

Käytä videoplacen olemassa olevaa Kettua ja kauppakeskus_A-pistettä. Älä luo lavastetta tai korvaa Kettua uudelleen. Tee vain erillinen testikohtaus Editissä:

```lua
local T=require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
T.kohtaus("E_Paniikki_Uusinta", [==[
local a=workspace.Pisteet.kauppakeskus_A.Position
return {asetukset={aloitaMustasta=false,laatu=2,valvonta=true,
    elavakamera=false,reitinhaku=false},tapahtumat={
    {t=0,hahmo="Kettu",siirra=Vector3.new(a.X+4.137,a.Y,a.Z+2.71828)},
    {t=0,kamera={kohde="Kettu",rajaus="koko",seuraa=true}},
    {t=18,hahmo="Kettu",juokse="kauppakeskus_A",kesto=1.5},
    {t=18.01,hahmo="Kettu",ele="paniikkijuoksu"},
    {t=22,teksti="Mittaus valmis"},
}}
]==])
T.valitse("E_Paniikki_Uusinta")
workspace:SetAttribute("ElokuvaKuvasarja",false)
workspace:SetAttribute("ElokuvaPysahdy",nil)
return T.tarkista("E_Paniikki_Uusinta")
```

Varmista testireitin vapaa tila. Aja normaalinopeudella ilman kelausta; R nollaa myös mittauksen. Kohtausaika voi poiketa enintään päivityksen verran annetusta riviajasta, joten skripti käyttää liikkeen todellista alkua + kestoa.

| Kohtaus / aika | Odotettu mittaus |
|---|---|
| E_Paniikki_Uusinta 18.01–19.5 s | Paniikkiele näkyy: vähintään toinen olka käy yli 90°. Testi hylkää ajon, jos ele ei koskaan käynnistynyt. |
| 19.5 s, ensimmäinen päivitys keston täytyttyä | HumanoidRootPart saavuttaa kauppakeskus_A:n X/Z:n. C.data(Kettu).liike=nil ja liikeNopeus=0. Output ilmoittaa tarkan vapautumisajan. |
| 19.8 s (liikkeen loppu +0.3 s) | **RightShoulder ja LeftShoulder molemmat <30°**, liike=nil. Output tulostaa molemmat kulmat, vapautumisajan ja havaittujen päivitysten määrän. |
| 19.8–21.3 s | Molemmat olat pysyvät <30° jokaisessa mitatussa PostSimulation-ruudussa. Ei uutta paniikki_a/b-kierrosta. Lopuksi ElokuvaPaniikkiTesti alkaa tekstillä Paniikki OK. |
| R, sama koe uudestaan | Sama tulos; aiemman ajon ajastukset eivät käynnistä elettä. |
| Testikopio: juokse-riville pehmea=false | Sama päättyminen ja <30° mittaus. |
| E_Eloisuus 14–16.3 s sekä B:n Mall-reitit | Monipisteinen/kaareva reitti päättyy myös ajallaan. Edit-tarkistuksen polku sisältää samat kaaret kuin ajossa; B:n kolmannen kierroksen odotukset säilyvät. |

Tallenna Outputin 19.8 s kulmarivi ja lopputulos. Paniikki VIRHE on epäonnistuminen; ODOTTAA tai MITTAA ei tarkoita läpäisyä. Poista mittaus-LocalScript testin jälkeen ja valitse alkuperäinen kohtaus takaisin.

Paikallinen testi ajaa nyt oikeaa juokse-käsittelijää 60 Hz:llä viidellä desimaalireitillä sekä pehmeällä että tasaisella nopeudella. Se ei nollaa liike-tilaa käsin: Keho ja Ilmaisu päivitetään ytimen järjestyksessä, ja tarkistetaan vapautuksen ajankohta, päätepiste, yksi perillä-kutsu sekä ettei poosisilmukka palaudu 21.3 s mennessä. Robloxin todelliset olkakulmat varmistetaan yllä olevalla Studio-testillä.
