-- Aja Edit-Command Barissa ERILLISESSÄ tyhjässä testiplacessa.
-- Kopioi Elokuva-moduulit ja ServerStorage.Hahmopohjat.Kettu. Testi jättää lavasteen näkyviin.
assert(not game:GetService("RunService"):IsRunning(),"Aja Edit-tilassa")
for _,o in ipairs(workspace:GetDescendants()) do
	assert(not ((o:IsA("Model") or o:IsA("Folder")) and o.Name:match("^Lavaste_")),
		"Käytä tyhjää testiplacea; tämä testi muuttaa myös valaistusta tarkoituksella")
end
assert(not (workspace:FindFirstChild("Hahmot") and workspace.Hahmot:FindFirstChild("Kettu")),
	"Käytä testiplacea, jossa Kettu on vain ServerStorage.Hahmopohjat-kansiossa")
local RS,SS=game:GetService("ReplicatedStorage"),game:GetService("ServerStorage")
assert(SS:FindFirstChild("Hahmopohjat") and SS.Hahmopohjat:FindFirstChild("Kettu"),
	"Kopioi valmis dynaaminen R15-Kettu testiplacen ServerStorage.Hahmopohjat-kansioon")
local T=require(RS.Elokuva.Tyokalut:Clone())
local P=require(RS.Elokuva.Lavastepaketti:Clone())
local Lighting=game:GetService("Lighting")
local paikka=Vector3.new(0,1000,0)
Lighting.ClockTime=3.125
-- Ei palvelutuplia: rakenna -> T.valmisLavaste -> oikea Lavasteet.kauppakeskus.
local paketti=P.rakenna(T,"kauppakeskus",{paikka=paikka})
assert(#paketti.kamerat==5 and #paketti.pisteet==3,"Paketin kamerat/pisteet puuttuvat")
assert(#paketti.istuimet==2,"Oikeasta kauppakeskuksesta pitää löytyä kaksi istuinta")
local loydetyt={}
for _,polku in ipairs(paketti.istuimet) do
	local o=workspace
	for nimi in polku:gmatch("[^/]+") do o=assert(o:FindFirstChild(nimi),"Istuinpolku ei ratkea: "..polku) end
	assert(o:IsA("BasePart") and o.Name=="Istuin" and o:GetAttribute("ElokuvaIstuin")==true)
	assert(not loydetyt[o],"Sama istuin kahdesti")
	loydetyt[o]=true
end
assert(Lighting.ClockTime==12,"Tyhjän paikan oletusvalaistus ei tullut käyttöön")
print("D TESTI OK: oikea kauppakeskus, viisi kameraa, kolme pistettä, kaksi istuinpolkua")

Lighting.ClockTime=3.125
Lighting.Ambient=Color3.fromRGB(23,67,89)
local cc=Instance.new("ColorCorrectionEffect")
cc.Name,cc.TintColor,cc.Parent="D_OmaVarisaato",Color3.fromRGB(201,133,177),Lighting
local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Parent=Lighting
atmosphere.Density,atmosphere.Haze=0.37,1.23
local ominaisuudet={
	Lighting={"ClockTime","Brightness","Ambient","OutdoorAmbient","ExposureCompensation","GlobalShadows"},
	Atmosphere={"Density","Offset","Color","Decay","Glare","Haze"},
	ColorCorrectionEffect={"Enabled","TintColor","Brightness","Contrast","Saturation"},
	BloomEffect={"Enabled","Intensity","Size","Threshold"},
	SunRaysEffect={"Enabled","Intensity","Spread"},
}
local function kuva()
	local tulos={}
	for _,o in ipairs({Lighting,table.unpack(Lighting:GetChildren())}) do
		local arvot={}
		for _,k in ipairs(ominaisuudet[o.ClassName] or {}) do arvot[k]=o[k] end
		tulos[o]=arvot
	end
	return tulos
end
local function sama(ennen)
	local jalkeen=kuva()
	for o,arvot in pairs(ennen) do
		assert(jalkeen[o],"Lighting-efekti poistettiin: "..o.Name)
		for k,v in pairs(arvot) do assert(o[k]==v,"Valaistus muuttui: "..o.Name.."."..k) end
	end
	for o in pairs(jalkeen) do assert(ennen[o],"Lighting-efekti lisättiin: "..o.Name) end
end
local ennen=kuva()
local opt={paikka=paikka}
T.lavastepaketti("kauppakeskus",opt)
sama(ennen)
assert(opt.valaistus==nil,"Kutsujan taulukko muuttui")
T.lavastepaketti("kauppakeskus",{paikka=paikka,valaistus=false})
sama(ennen)
T.lavastepaketti("kauppakeskus",{paikka=paikka,valaistus="yo"})
assert(Lighting.ClockTime==0,"Nimetty valaistus ei tullut käyttöön")
print("D TESTI OK: Lighting säilyy; vain nimetty valaistus muuttaa sitä")

local hahmot=T.kansio("Hahmot")
local kettu=T.hahmoLavasteeseen("Kettu")
local pivot=kettu:GetPivot()
local ok,virhe=pcall(T.hahmoLavasteeseen,"Kettu")
assert(not ok and tostring(virhe):find("korvaa=true",1,true),"Korvaus ei vaatinut tietoista valintaa")
assert(hahmot.Kettu==kettu and kettu:GetPivot()==pivot,"Estetty korvaus muutti Ketun")
local uusi=T.hahmoLavasteeseen("Kettu","paahenkilo",{korvaa=true})
assert(uusi~=kettu and kettu.Parent==nil and hahmot.Kettu==uusi,"korvaa=true ei korvannut hahmoa")
print("D TESTI OK: Kettu säilyy oletuksena ja vaihtuu vain korvaa=true")
print("D-INTEGRAATIOTESTI OK. Testilavaste jätettiin tarkasteltavaksi.")
