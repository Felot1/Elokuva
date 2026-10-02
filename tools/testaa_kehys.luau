-- Puhtaan perspektiivirajan testi. Studio-koe mittaa CFramet ja oikeat rigiosat.
local K = (function()
-- KEHYS
end)()
local n = 0
local function tarkista(pisteet, fov, suhde, marginaali)
	local d = K.etaisyys(pisteet,fov,suhde,marginaali)
	for _, p in ipairs(pisteet) do
		assert(d-p.Z >= 0.5-1e-8, "Piste kameran takana")
		local y = (d-p.Z)*math.tan(math.rad(fov)/2)
		assert(math.abs(p.X)/(y*suhde) <= 1-marginaali+1e-8, "Vaakaraja ylittyy")
		assert(math.abs(p.Y)/y <= 1-marginaali+1e-8, "Pystyraja ylittyy")
		n += 3
	end
	return d
end
local p = {{X=-6,Y=-1,Z=-1},{X=6,Y=1,Z=1},{X=0,Y=7,Z=2}}
local pysty = tarkista(p,70,9/16,0.1)
local vaaka = tarkista(p,70,16/9,0.1)
assert(pysty > vaaka, "Pystykuva vaatii leveälle ryhmälle suuremman etäisyyden")
n += 1
tarkista({{X=0,Y=0,Z=0}},70,9/16,0.1)
tarkista({{X=-20,Y=-7,Z=15},{X=4,Y=20,Z=-8}},30,9/16,0.2)
assert(K.etaisyys(p,40,9/16,0.1) > pysty, "Kapeampi FOV vaatii lisäetäisyyden")
n += 1
print("Kehys OK (" .. n .. " perspektiivitarkistusta)")
