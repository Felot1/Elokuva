-- Play-client Command Bar. Vaihe 1: PR #20 (2d9192f), ensimmäinen ajo pysäytetty t=10.
-- Tuloste on Lua-taulukko: säilytä se Stopin yli ja liitä VERTAILU-muuttujaan.
-- Vaihe 2: päivitetty PR #21, täsmälleen sama place/kohtaus/poosit, t=10.
-- Käytä erillistä vertailutaulukkoa Lentokoneelle ja Vuoristoradalle.
local VERTAILU = nil -- liitä PR #20:n tulostama taulukko tähän
local AJANKOHTA = 10
local NIMET = {"Kettu","Noah"}
local OSAT = {"LowerTorso","RightHand","LeftHand"}
local R = game:GetService("RunService")
assert(R:IsClient(), "Aja Playn clientissä")
local E = require(game:GetService("ReplicatedStorage").Elokuva)
local C = E.C
assert(math.abs(C.aika()-AJANKOHTA)<=0.001,
	"Pysäytä ensimmäinen automaattiajo täsmälleen aikaan 10; älä käytä R:ää vertailun luontiin")
local ennen=C.aika()
task.wait(0.1)
assert(C.aika()==ennen,"Kohtaus ei ole pysäytetty") -- toimii myös PR #20:ssä
local as = C.asetukset
for _,n in ipairs({"alkukuva","sailytaIstuminen","ikTurva","kameraTurva","kasivaraKello"}) do
	assert(as[n]~=true,"Vertailussa käytetään vanhoja oletuksia: "..n)
end
assert(as.poosiversio~=2 and as.istuinsovitus~=2,"Uudet poosi-/istuinvalinnat pois vertailusta")
R.PostSimulation:Wait()
local rivit = {"{"}
local suurin, n = 0, 0
for _,nimi in ipairs(NIMET) do
	local m = assert(workspace.Hahmot:FindFirstChild(nimi),"Hahmo puuttuu: "..nimi)
	table.insert(rivit, ("  [%q]={"):format(nimi))
	for _,osa in ipairs(OSAT) do
		local p = assert(m:FindFirstChild(osa),"Osa puuttuu: "..nimi.."."..osa).Position
		table.insert(rivit,("    [%q]={%.9f,%.9f,%.9f},"):format(osa,p.X,p.Y,p.Z))
		if VERTAILU then
			local a = assert(VERTAILU[nimi] and VERTAILU[nimi][osa],"PR20-vertailuarvo puuttuu")
			local ero = (p-Vector3.new(a[1],a[2],a[3])).Magnitude
			print(("#98 %s.%s: ero %.9f nastaa"):format(nimi,osa,ero))
			suurin = math.max(suurin,ero)
			assert(ero<=0.05,"PR20-paikkavertailu epäonnistui: "..nimi.."."..osa)
			n += 1
		end
	end
	table.insert(rivit,"  },")
end
table.insert(rivit,"}")
if VERTAILU then
	print(("POOSIVERTAILU98 OK: %d osaa, suurin ero %.9f nastaa"):format(n,suurin))
else
	print("PR20-VERTAILU (tallenna vain PR #20 commit 2d9192f:stä):\n"..table.concat(rivit,"\n"))
end
