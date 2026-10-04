-- Ohjaaja: valitsee ja käynnistää kohtauksen. R = kohtaus alusta, K = hyppää kansikuvaan (thumbnail).
local KOHTAUS = "Mall"

local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Elokuva = require(RS:WaitForChild("Elokuva"))

local function hae()
	local mod = RS:WaitForChild("Kohtaukset"):FindFirstChild(KOHTAUS)
	if not mod then
		warn("Elokuva: kohtausta '" .. KOHTAUS .. "' ei löydy kansiosta Kohtaukset")
		return nil
	end
	local kopio = mod:Clone()
	kopio.Parent = mod.Parent
	local ok, tulos = pcall(require, kopio)
	kopio:Destroy()
	if not ok then warn("Elokuva: uusi kohtaus ei lataudu: " .. tostring(tulos)) return nil end
	return tulos
end

local kohtaus = hae()
local function uudelleen()
	local uusi = hae()
	if not uusi then return end
	kohtaus = uusi
	Elokuva.aja(kohtaus)
end
if not kohtaus then return end
task.wait(1)
Elokuva.valmistele(kohtaus)

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.R then
		uudelleen()
	elseif input.KeyCode == Enum.KeyCode.K then
		Elokuva.kansikuva(kohtaus)
	end
end)

-- kohtauksen voi käynnistää alusta myös attribuutilla (testaus): workspace:SetAttribute("ElokuvaUudelleen", os.clock())
workspace:GetAttributeChangedSignal("ElokuvaUudelleen"):Connect(function()
	uudelleen()
end)
-- kansikuvan esikatselu attribuutilla: workspace:SetAttribute("ElokuvaKansikuva", os.clock()); valmis kun ElokuvaKansikuvaValmis = true
workspace:GetAttributeChangedSignal("ElokuvaKansikuva"):Connect(function()
	Elokuva.kansikuva(kohtaus)
end)

local auto = kohtaus.asetukset and kohtaus.asetukset.automaattinen
if auto == nil then auto = 2 end
if auto ~= false then
	local id = Elokuva.C.ajoId
	Elokuva.C.viive(type(auto) == "number" and math.max(0,auto) or 2, function()
		if Elokuva.C.ajoId == id then Elokuva.aja(kohtaus) end
	end, true)
end
