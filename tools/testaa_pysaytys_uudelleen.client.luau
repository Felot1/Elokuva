-- #96: aja Playn CLIENT Command Barissa. Ohjaaja ja sen valitsema kohtaus ovat käytössä.
-- Poista kohtauksesta tämän testin ajaksi asetukset.pysahdy/alku ja erilliset pysayta-rivit.
local RS = game:GetService("ReplicatedStorage")
local R = game:GetService("RunService")
assert(R:IsClient(), "Aja Playn clientissä")
local E = require(RS.Elokuva)
local C = E.C
assert(C.kohtaus, "Ohjaajan kohtauksen on oltava käynnissä")
local nimet={"ElokuvaPysahdy","ElokuvaJatka"}
local vanhat={}
for _,n in ipairs(nimet) do vanhat[n]=workspace:GetAttribute(n) end
local ok,virhe=xpcall(function()
	local n=0
	for _,ensin in ipairs({true,false}) do
		for i=1,20 do
			-- Vanhan kellon pitää olla uuden tavoitteen yli: juuri tämä paljastaa kilpailun.
			workspace:SetAttribute("ElokuvaJatka",true)
			local deadline=os.clock()+15
			repeat R.Heartbeat:Wait() until C.aika()>=1.6 or os.clock()>deadline
			assert(C.aika()>=1.6,"Vanha ajo ei edennyt 1,6 s:iin")
			local id=C.ajoId
			local token=game:GetService("HttpService"):GenerateGUID(false)
			if ensin then workspace:SetAttribute("ElokuvaPysahdy",0.7) end
			workspace:SetAttribute("ElokuvaUudelleen",token)
			if not ensin then workspace:SetAttribute("ElokuvaPysahdy",0.7) end
			deadline=os.clock()+30 -- esilataukselle oma raja, ei vaadittu attribuuttiviive
			repeat R.Heartbeat:Wait() until C.ajoId~=id and C.kaynnissa or os.clock()>deadline
			assert(C.ajoId~=id and C.kaynnissa,"Ohjaaja ei käynnistänyt uutta ajoa")
			deadline=os.clock()+4
			repeat R.Heartbeat:Wait() until C.kelloTila().skaala==0 or os.clock()>deadline
			assert(math.abs(C.aika()-0.7)<=0.001 and C.kelloTila().skaala==0,
				("Pysäytys epäonnistui: järjestys=%s, aika=%.6f"):format(tostring(ensin),C.aika()))
			task.wait(0.3)
			assert(math.abs(C.aika()-0.7)<=0.001,"Pysäytys ei säilynyt")
			n+=1
		end
	end
	print(("PYSÄYTYS96 OK: %d/40 ajoa, molemmat järjestykset, enintään 0,001 s virhe"):format(n))
end,debug.traceback)
-- Uudelleen-attribuutin palautus on uusi käynnistyspyyntö: jätä viimeinen token voimaan.
workspace:SetAttribute("ElokuvaPysahdy",vanhat.ElokuvaPysahdy)
workspace:SetAttribute("ElokuvaJatka",vanhat.ElokuvaJatka)
if not ok then error(virhe,0) end
