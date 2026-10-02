# Erä 4: testaus ja ajan säästö

Toteutettu haarassa, odottaa Studio-testiä: #9, #42–46. Pohjana erät 1–3.
Asenna uusi KohtausMuokkaus-moduuli sekä muuttuneet Ajoitus, Tyokalut, Keho ja Ohjaaja.

| Koe / kohtaus | Aika | Odotettu tulos |
|---|---|---|
| tools/testaa_testiapurit_studiossa.luau Edit Command Barissa | 0 s | Kirjaimellinen a.* korvautuu kerran; syntaksivirhe hylätään ja Source säilyy täsmälleen. Poisto/lisäys tuottaa kolme riviä oikeassa järjestyksessä ja Vector3 säilyy. |
| Sama, Era4_Koe-runko | 0 ja 2 s | Kahdella repliikkiajalla yksi kamera, lyhyen Rivi_2-merkki säilyy ajassa 2. |
| tools/testaa_testiajo_studiossa.client.luau oikealla Ketulla, Ohjaaja pois | 0.3, 1.3, 3.3 s | Yksi teksti sisältää kolme näytettä, XYZ/korkeus/paa9:16/näkyvyys, kello jää 3.3 ±0.01 s. |
| Sama, tormaysvahti | 0–3.5 s | Mittaus etenee normaalinopeudella ja pysähtyy 3.5 ±0.05 s. Lisää testikopiossa näkyvä ankkuroitu seinä Ketun käden sisään: raportissa oikea kehonosa ja seinän nimi. |
| R-uudelleenlataus: Ohjaaja valitsemaan Era4_R, lähde return {asetukset={aloitaMustasta=false},tapahtumat={{t=0,teksti="VERSIO A"}}} | 0 s | R näyttää A:n. Muuta clientissä näkyvässä moduulissa A→B ja R: B näkyy ilman Playn uudelleenkäynnistystä. |
| Sama, riko moduulin syntaksi Studio-editorissa ja R | 0 s | Outputissa latausvirhe; vanhaa kohtausta ei korvata rikkinäisellä. Korjaa Source ja R: ajo palautuu. |
| T.pisteet / T.tarkista, nosta testipistettä 1 nasta | Edit | Pisteen Y ja lattia sekä yli 0.5 poikkeama näkyvät varoituksena. |
| T.nimet, kaksi Tyyny-osaa, kohtauksen osa="Tyyny" | Edit | Molempien täydet polut raportissa. Polkuviite poistaa epäselvyyden. |
| Mall-kopio ja T.tormaysvahti("MallKopio",48,49) | 48–49 s | Johtajan todellinen Kasvi1_Ruukku-kontakti nimetään, jos se toistuu nykyisellä lavasteella. Vertaa Studio GetPartsInPart -mittaukseen. |

Testiajo ja vahti vaativat clientin, eivät Server Command Baria. Tavallisten skriptien Source-oikeudet eivät muutu.
Pikakelauskuvat eivät todista fysiikan oikeellisuutta. Poista kuvasarjatila ja testin kanssa kilpailevat pysäytykset.
Nollasta poikkeavan alkuajan vahti ei raportoi ennen mittausväliä syntyneitä esikelauksen kontakteja.
