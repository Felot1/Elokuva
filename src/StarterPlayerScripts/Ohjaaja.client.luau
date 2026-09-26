-- Ohjaaja: valitsee ja käynnistää kohtauksen. R = kohtaus alusta.
local KOHTAUS = "Pari"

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
	end
end)

-- kohtauksen voi käynnistää alusta myös attribuutilla (testaus): workspace:SetAttribute("ElokuvaUudelleen", os.clock())
workspace:GetAttributeChangedSignal("ElokuvaUudelleen"):Connect(function()
	Elokuva.aja(kohtaus)
end)

local auto = kohtaus.asetukset and kohtaus.asetukset.automaattinen
if auto then
	task.wait(auto)
	Elokuva.aja(kohtaus)
end
