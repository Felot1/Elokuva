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
	return require(mod)
end

local kohtaus = hae()
if not kohtaus then return end
task.wait(1)
Elokuva.valmistele(kohtaus)

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.R then
		Elokuva.aja(kohtaus)
	elseif input.KeyCode == Enum.KeyCode.K then
		Elokuva.kansikuva(kohtaus)
	end
end)

-- kohtauksen voi käynnistää alusta myös attribuutilla (testaus): workspace:SetAttribute("ElokuvaUudelleen", os.clock())
workspace:GetAttributeChangedSignal("ElokuvaUudelleen"):Connect(function()
	Elokuva.aja(kohtaus)
end)
-- kansikuvan esikatselu attribuutilla: workspace:SetAttribute("ElokuvaKansikuva", os.clock()); valmis kun ElokuvaKansikuvaValmis = true
workspace:GetAttributeChangedSignal("ElokuvaKansikuva"):Connect(function()
	Elokuva.kansikuva(kohtaus)
end)

local auto = kohtaus.asetukset and kohtaus.asetukset.automaattinen
if auto then
	task.wait(auto)
	Elokuva.aja(kohtaus)
end
