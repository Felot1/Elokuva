-- Lähdemuokkaus: tavallinen teksti ja tapahtumataulukon ylimmän tason rivit.
local M = {}

function M.korvaa(s, vanha, uusi)
	assert(type(vanha)=="string" and #vanha>0 and type(uusi)=="string", "korvaa: anna ei-tyhjä hakuteksti ja korvaus")
	local out, i, n = {}, 1, 0
	while true do
		local a,b = s:find(vanha,i,true)
		if not a then table.insert(out,s:sub(i)) break end
		table.insert(out,s:sub(i,a-1)) table.insert(out,uusi)
		i,n = b+1,n+1
	end
	return table.concat(out),n
end

-- Ohita myös pitkät merkkijonot ja kommentit; niiden aaltosulut eivät ole rivejä.
local function tokenit(s)
	local out,i = {},1
	while i<=#s do
		local a,c = i,s:sub(i,i)
		local kommentti = s:sub(i,i+1)=="--"
		if kommentti then i+=2 c=s:sub(i,i) end
		local eq = s:sub(i):match("^%[(=*)%[")
		if eq then
			local _,b=s:find("]"..eq.."]",i+#eq+2,true)
			assert(b,"Muokkaus: sulkematon pitkä merkkijono/kommentti")
			i=b+1
		elseif kommentti then i=(s:find("\n",i,true) or #s)+1
		elseif c=='"' or c=="'" then
			i+=1
			while i<=#s and s:sub(i,i)~=c do i+=s:sub(i,i)=="\\" and 2 or 1 end
			assert(i<=#s,"Muokkaus: sulkematon merkkijono") i+=1
		elseif c=="`" then error("Muokkaus: interpoloitu merkkijono ei ole tuettu; käytä tavallista kohtausdataa")
		elseif c:match("%s") then i+=1
		else
			local sana=s:sub(i):match("^[%a_][%w_]*")
			i+=sana and #sana or 1
			table.insert(out,{s=sana or c,a=a,b=i-1})
		end
	end
	return out
end

function M.rivit(s)
	local tok, alku = tokenit(s),nil
	for i,t in ipairs(tok) do
		if t.s=="tapahtumat" and tok[i+1] and tok[i+1].s=="=" and tok[i+2] and tok[i+2].s=="{" then
			assert(not alku,"Muokkaus: useita tapahtumat-taulukoita; muokkaa osio erikseen")
			alku=i+2
		end
	end
	assert(alku,"Muokkaus tarvitsee yhden suoran tapahtumat = {...} -taulukon")
	local rivit, syvyys, a = {},1,nil
	for i=alku+1,#tok do
		local t=tok[i]
		if syvyys==1 then
			if t.s=="}" then return rivit,t.a end
			assert(t.s=="{" or t.s=="," or t.s==";", "Muokkaus: tapahtumat saa sisältää vain suoria rivitaulukoita")
			if t.s=="{" then a=t.a end
		end
		if t.s=="{" then syvyys+=1 end
		if t.s=="}" then
			syvyys-=1
			if syvyys==1 then
				local b=t.b
				if tok[i+1] and (tok[i+1].s=="," or tok[i+1].s==";") then b=tok[i+1].b end
				table.insert(rivit,{a=a,b=b})
			end
		end
	end
	error("Muokkaus: tapahtumat-taulukko ei sulkeudu")
end

function M.poista(s, valitut)
	local rivit=M.rivit(s)
	for i=#rivit,1,-1 do
		if valitut[i] then local r=rivit[i] s=s:sub(1,r.a-1)..s:sub(r.b+1) end
	end
	return s
end

function M.lisaa(s, ennen, teksti)
	local rivit,loppu=M.rivit(s)
	assert(type(ennen)=="number" and ennen%1==0 and ennen>=1 and ennen<=#rivit+1,"lisaaRivit: ennen on rivin järjestysnumero 1..N+1")
	local a=rivit[ennen] and rivit[ennen].a or loppu
	-- Viimeinen alkuperäinen rivi saa olla ilman pilkkua.
	if ennen==#rivit+1 and #rivit>0 then
		local r=rivit[#rivit]
		if s:sub(r.b,r.b)=="}" then s=s:sub(1,r.b)..","..s:sub(r.b+1) a+=1 end
	end
	return s:sub(1,a-1)..teksti..s:sub(a)
end

function M.arvo(v)
	local t=typeof(v)
	if t=="string" then return string.format("%q",v) end
	if t=="boolean" then return tostring(v) end
	if t=="number" then assert(v==v and math.abs(v)<math.huge,"Muokkaus: ääretön/NaN") return tostring(v) end
	if t=="Vector3" then return ("Vector3.new(%.9g,%.9g,%.9g)"):format(v.X,v.Y,v.Z) end
	if t=="CFrame" then
		local a={v:GetComponents()} for i,n in ipairs(a) do a[i]=string.format("%.9g",n) end
		return "CFrame.new("..table.concat(a,",")..")"
	end
	if t=="Color3" then return ("Color3.new(%.9g,%.9g,%.9g)"):format(v.R,v.G,v.B) end
	if t=="EnumItem" then return tostring(v) end
	assert(t=="table","Muokkaus: tukematon arvo "..t)
	local out,keys={},{} for k in pairs(v) do table.insert(keys,k) end
	table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
	for _,k in ipairs(keys) do table.insert(out,"["..M.arvo(k).."]="..M.arvo(v[k])) end
	return "{"..table.concat(out,",").."}"
end

return M
