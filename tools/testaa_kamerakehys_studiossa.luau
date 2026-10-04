-- Siivoa vain tässä ajossa luodut testiosat, myös assert-virheen jälkeen.
local ennen={} for _,o in ipairs(workspace:GetDescendants()) do ennen[o]=true end
local onnistui,virhe=xpcall(function()
-- Edit Command Bar, erillinen testiplace.
assert(not game:GetService("RunService"):IsRunning(), "Aja Editissä")
local T = require(game.ReplicatedStorage.Elokuva.Tyokalut:Clone())
local E = T.elokuva()
local K = require(game.ReplicatedStorage.Elokuva.Kehys)
local Q = E.C.Kuvatarkastus
local hahmot = T.kansio("Hahmot")
assert(not hahmot:FindFirstChild("KehysA") and not hahmot:FindFirstChild("KehysB"), "Poista aiemmat KehysA/B-testihahmot")
assert(not workspace:FindFirstChild("Lavaste_Kehyskoe"), "Poista aiempi Lavaste_Kehyskoe")
local L = T.rakentaja("Lavaste_Kehyskoe")
local A, B
for i, n in ipairs({"KehysA","KehysB"}) do
	local m = Instance.new("Model")
	m.Name, m.Parent = n, hahmot
	local head = Instance.new("Part")
	head.Name, head.Size, head.CFrame = "Head", Vector3.new(2,2,2), CFrame.new((i-1)*10,1005,0)
	head.Anchored, head.Parent = true, m
	local root = Instance.new("Part")
	root.Name, root.Size, root.CFrame = "HumanoidRootPart", Vector3.new(2,2,1), head.CFrame-Vector3.new(0,2,0)
	root.Transparency, root.Anchored, root.Parent = 1,true,m
	m.PrimaryPart = root
	if i == 1 then A = m else B = m end
end
L:osa("Lattia",Vector3.new(50,1,50),CFrame.new(5,999.5,0))
local cam = assert(T.kameraKehys("K_Kehyskoe",{"KehysA","KehysB"},{paikka=Vector3.new(5,1005,-12),vaista=false}))
assert(Q.paaKuvassa(A.Head,cam.CFrame,70) and Q.paaKuvassa(B.Head,cam.CFrame,70), "Molempien päiden kulmat eivät mahdu 9:16-kuvaan")
local alku = A.Head.CFrame
A.Head.CFrame -= Vector3.new(0,2,0)
E.C.data(A).istuin = {osa=L.malli.Lattia}
local cf = E.C.Kamera.laske({kohde="KehysA",rajaus="lahi"})
assert(cf and Q.paaKuvassa(A.Head,cf,70), "Istuvan pään todellinen korkeus ei mahdu kehykseen")
A.Head.CFrame = alku
E.C.data(A).istuin = nil
local pylvas = L:osa("OhutPylvas",Vector3.new(0.1,5,0.3),CFrame.new(A.Head.Position:Lerp(cam.Position,0.5)))
local _, _, paat = K.kohteet(E.C,{"KehysA"})
local h = K.peitto(E.C,cam.CFrame,paat)
assert(#h > 0 and h[1].este == pylvas, "Ohut pään keskilinjan este jäi huomaamatta")
local uusi, peitto = K.laske(E.C,cam.CFrame,{"KehysA","KehysB"},{fov=70})
assert(uusi and #peitto == 0, "Sivusuunnan pitäisi kiertää kapea pylväs")
assert(Q.paaKuvassa(A.Head,uusi,70) and Q.paaKuvassa(B.Head,uusi,70), "Väistö rajasi pään pois")
assert(not E.C.Kamera.sisalla(uusi.Position,{A,B}), "Väistö päätyi esteeseen")
print("KAMERAKEHYS EDIT OK: kaksi päätä, istumakorkeus, ohut este ja väistö. Katso myös kuva.")

end,debug.traceback)
for _,o in ipairs(workspace:GetDescendants()) do if not ennen[o] and o.Parent then o:Destroy() end end
if not onnistui then error(virhe,0) end
