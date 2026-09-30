-- Kopioi StarterPlayerScriptsiin LocalScriptiksi ennen Playta.
-- Aja docs/E_ILMEET_LIIKKEET_TESTIT.md:n E_Paniikki_Uusinta (laatu=2).
-- Sama ModuleScript/VM kuin Ohjaajassa: tarkistaa myös todellisen C.data(m).liike-tilan.
local E=require(game:GetService("ReplicatedStorage"):WaitForChild("Elokuva"))
local C=E.C
local koe
local function tulos(s,virhe)
	workspace:SetAttribute("ElokuvaPaniikkiTesti",s)
	if virhe then warn(s) else print(s) end
end
local function hylkaa(s)
	koe=nil
	tulos("Paniikki VIRHE: "..s,true)
end
local function kulma(m,n)
	local j=m:FindFirstChild(n,true)
	if not j or not (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then return nil end
	local _,a=j.Transform:ToAxisAngle()
	return math.abs(math.deg(a))
end
C.kun("palauta",function()
	koe=nil
	tulos("Paniikki ODOTTAA: Kettu/paniikkijuoksu")
end)
C.kun("rivi",function(ev)
	if ev.hahmo~="Kettu" or ev.ele~="paniikkijuoksu" then return end
	local m=C.hahmo("Kettu")
	local l=m and C.data(m).liike
	if not l or not l.kesto then hylkaa("juoksu ei ole käynnissä eleen alkaessa") return end
	koe={m=m,loppu=l.alku+l.kesto,huippu=0,paivitykset=0}
	tulos(("Paniikki MITTAA: odotettu liikkeen loppu %.3f s"):format(koe.loppu))
end)
C.kun("paivitys",function()
	if not koe then return end
	koe.paivitykset+=1
	if not C.data(koe.m).liike and not koe.vapaa then koe.vapaa=C.aika() end
end)
C.kun("jalkisim",function()
	if not koe then return end
	local t=C.aika()
	local o,v=kulma(koe.m,"RightShoulder"),kulma(koe.m,"LeftShoulder")
	if not o or not v then hylkaa("molempia olkaniveliä ei löytynyt") return end
	if t<koe.loppu then koe.huippu=math.max(koe.huippu,o,v) return end
	if t<koe.loppu+0.3 then return end
	if not koe.mitattu then
		print(("Paniikki t=%.3f, loppu=%.3f, liike=nil: %s, vapaa=%s, olat=%.2f/%.2f°, päivityksiä=%d"):format(
			t,koe.loppu,tostring(C.data(koe.m).liike==nil),tostring(koe.vapaa),o,v,koe.paivitykset))
		if t>koe.loppu+0.4 then hylkaa("0.3 s mittaus ohitettiin; aja normaalinopeudella ilman kelausta") return end
		if koe.huippu<90 then hylkaa("paniikkiele ei noussut juoksussa yli 90°; koe ei kelpaa") return end
		koe.mitattu=true
	end
	if C.data(koe.m).liike or not koe.vapaa then hylkaa("liike jäi päälle keston jälkeen") return end
	if o>=30 or v>=30 then
		hylkaa(("t=%.3f olat %.2f/%.2f° (odotus molemmat <30°)"):format(t,o,v)) return
	end
	if t>=koe.loppu+1.8 then
		tulos(("Paniikki OK: molemmat olat <30° loppu+0.3…1.8 s; liike poistui %.3f s"):format(koe.vapaa))
		koe=nil
	end
end)
tulos("Paniikki ODOTTAA: käynnistä E_Paniikki_Uusinta; R nollaa mittauksen")
