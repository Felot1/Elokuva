-- Aja Studiossa (execute_luau, Edit-tila). Palauttaa samat summat kuin tools/tarkistussummat.py.
local function fnv(s)
	local h = 2166136261
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		h = (bit32.lshift(h, 24) + h * 403) % 4294967296
	end
	return h
end

local rivit = {}
local function kay(juuri, polku)
	if not juuri then
		return
	end
	local kohteet = { juuri }
	for _, d in ipairs(juuri:GetDescendants()) do
		table.insert(kohteet, d)
	end
	for _, s in ipairs(kohteet) do
		if s:IsA("LuaSourceContainer") then
			local nimi = polku .. string.sub(s:GetFullName(), #juuri:GetFullName() + 1)
			table.insert(rivit, string.format("%10d  %s", fnv(s.Source), nimi))
		end
	end
end

kay(game.ReplicatedStorage:FindFirstChild("Elokuva"), "ReplicatedStorage.Elokuva")
kay(game.ReplicatedStorage:FindFirstChild("Kohtaukset"), "ReplicatedStorage.Kohtaukset")
kay(game.StarterPlayer.StarterPlayerScripts:FindFirstChild("Ohjaaja"), "StarterPlayer.StarterPlayerScripts.Ohjaaja")
table.sort(rivit, function(a, b)
	return string.sub(a, 13) < string.sub(b, 13)
end)
return table.concat(rivit, "\n")
