-- Lisää testiplacen StarterPlayerScriptsiin LocalScriptiksi ENNEN Playta.
-- Ohjaaja käynnistää Vuoristoradan automaattisesti. Ei asetukset.alku/pysahdy-
-- asetuksia, kuvasarjatilaa tai muita pysäytysrivejä tässä testissä.
-- Vertailuksi otetaan ensimmäinen automaattiajo, EI ylimääräistä uudelleenajoa.
local R = game:GetService("RunService")
assert(R:IsClient(), "Testi ajetaan clientissä")
local E = require(game:GetService("ReplicatedStorage"):WaitForChild("Elokuva"))
local C = E.C
assert(not C.kaynnissa, "Aloita uusi Play: ensimmäinen automaattiajo tarvitaan vertailuksi")
workspace:SetAttribute("ElokuvaPysahdy", 0.5)
local function odota(ehto, viesti, sekunnit)
	local raja = os.clock() + (sekunnit or 60)
	repeat R.Heartbeat:Wait() until ehto() or os.clock() > raja
	assert(ehto(), viesti)
	assert(not C.ajovirhe, C.ajovirhe)
end
local function pysahtyi(t)
	odota(function() return C.kaynnissa and C.kelloTila().skaala == 0 and math.abs(C.aika()-t) <= 0.001 end,
		("Ajo ei pysähtynyt kohtaan %.3f; aika %.3f"):format(t,C.aika()))
	R.PostSimulation:Wait() -- lue myös nivelsimulaation jälkeinen juuri
end
local function juuret()
	local out = {}
	for _,m in ipairs(workspace.Hahmot:GetChildren()) do
		local r = m:IsA("Model") and C.juuri(m)
		if r then out[m] = {osa=r, cf=r.CFrame} end
	end
	assert(next(out), "Hahmot-kansiossa ei ole juuria")
	return out
end
pysahtyi(0.5)
local vertailu = juuret()
local n, suurin, kierto = 0, 0, 0
for _,t in ipairs({0.5,10,22}) do
	if t > C.aika() then
		workspace:SetAttribute("ElokuvaPysahdy",t)
		workspace:SetAttribute("ElokuvaJatka",true)
		pysahtyi(t)
	end
	local id = C.ajoId
	workspace:SetAttribute("ElokuvaPysahdy",0.5)
	workspace:SetAttribute("ElokuvaUudelleen",("palautus97:%d:%.9f"):format(n,os.clock()))
	odota(function() return C.ajoId ~= id and C.kaynnissa end, "Ohjaaja ei käynnistänyt uudelleen")
	pysahtyi(0.5)
	local nykyiset = juuret()
	for m,a in pairs(vertailu) do
		assert(nykyiset[m] and nykyiset[m].osa == a.osa, "Vertailun hahmo/juuri katosi: "..m.Name)
		local b = nykyiset[m].cf
		local ero = (a.cf.Position-b.Position).Magnitude
		local _,kulma = a.cf:ToObjectSpace(b):ToAxisAngle()
		suurin, kierto = math.max(suurin,ero), math.max(kierto,math.abs(math.deg(kulma)))
		print(("#97 alku=%.1f, %s, paikkaero=%.9f nastaa, kiertoero=%.9f astetta"):format(t,m.Name,ero,math.deg(kulma)))
		assert(ero <= 0.01, "Juuren paikka poikkeaa: "..m.Name)
		assert(math.abs(kulma) <= math.rad(0.01), "Juuren kierto poikkeaa: "..m.Name)
	end
	for m in pairs(nykyiset) do assert(vertailu[m],"Uusi vertailematon hahmo: "..m.Name) end
	n += 1
end
print(("PALAUTUS97 OK: %d/3 ajoa; suurin paikkaero %.9f, kiertoero %.9f astetta"):format(n,suurin,kierto))
-- Jättää viimeisen kuvan pysäytetyksi 0,5 sekuntiin tarkastelua varten.
