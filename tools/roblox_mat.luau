-- Robloxin Vector3- ja CFrame-matematiikka testejä varten (tools/testit.sh liittää tämän; Studioon tätä ei tuoda).
-- Kattaa vain Elokuvan käyttämät osat: laskutoimitukset, Magnitude/Unit/Dot/Cross/Lerp, CFrame.new/lookAt/Angles/fromAxisAngle,
-- CFrame*CFrame, CFrame*Vector3, +/- siirto, Position/LookVector/RightVector/UpVector/Rotation, Inverse, Lerp, ToAxisAngle.
local V = {}
local function vnew(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
V.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
	if k == "Unit" then
		local m = math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
		return vnew(v.X / m, v.Y / m, v.Z / m)
	end
	return rawget(V, k)
end
V.__add = function(a, b) return vnew(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return vnew(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__unm = function(a) return vnew(-a.X, -a.Y, -a.Z) end
V.__mul = function(a, b)
	if type(a) == "number" then return vnew(a * b.X, a * b.Y, a * b.Z) end
	if type(b) == "number" then return vnew(a.X * b, a.Y * b, a.Z * b) end
	return vnew(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V.__div = function(a, b)
	if type(b) == "number" then return vnew(a.X / b, a.Y / b, a.Z / b) end
	return vnew(a.X / b.X, a.Y / b.Y, a.Z / b.Z)
end
V.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V.__tostring = function(a) return ("%.3f, %.3f, %.3f"):format(a.X, a.Y, a.Z) end
function V.Dot(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
function V.Cross(a, b) return vnew(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end
function V.Lerp(a, b, t) return a + (b - a) * t end
function V.FuzzyEq(a, b, e) return (a - b).Magnitude <= (e or 1e-5) end

local Vector3 = { new = vnew, zero = vnew(0, 0, 0), one = vnew(1, 1, 1), xAxis = vnew(1, 0, 0), yAxis = vnew(0, 1, 0), zAxis = vnew(0, 0, 1) }

-- CFrame: p = paikka, m = 3x3-kiertomatriisi rivijärjestyksessä (sarakkeet: Right, Up, Back = -Look)
local CF = {}
local function cfnew(p, m) return setmetatable({ p = p, m = m }, CF) end
local I3 = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function mmul(a, b)
	local r = {}
	for i = 0, 2 do
		for j = 0, 2 do
			local s = 0
			for k = 0, 2 do s += a[i * 3 + k + 1] * b[k * 3 + j + 1] end
			r[i * 3 + j + 1] = s
		end
	end
	return r
end
local function mvec(a, v) return vnew(a[1] * v.X + a[2] * v.Y + a[3] * v.Z, a[4] * v.X + a[5] * v.Y + a[6] * v.Z, a[7] * v.X + a[8] * v.Y + a[9] * v.Z) end
local function tr(a) return { a[1], a[4], a[7], a[2], a[5], a[8], a[3], a[6], a[9] } end

CF.__index = function(c, k)
	if k == "Position" then return c.p end
	if k == "X" then return c.p.X end
	if k == "Y" then return c.p.Y end
	if k == "Z" then return c.p.Z end
	if k == "RightVector" then return vnew(c.m[1], c.m[4], c.m[7]) end
	if k == "UpVector" then return vnew(c.m[2], c.m[5], c.m[8]) end
	if k == "LookVector" then return vnew(-c.m[3], -c.m[6], -c.m[9]) end
	if k == "Rotation" then return cfnew(vnew(0, 0, 0), c.m) end
	return rawget(CF, k)
end
CF.__mul = function(a, b)
	if getmetatable(b) == CF then return cfnew(a.p + mvec(a.m, b.p), mmul(a.m, b.m)) end
	return a.p + mvec(a.m, b)
end
CF.__add = function(a, v) return cfnew(a.p + v, a.m) end
CF.__sub = function(a, v) return cfnew(a.p - v, a.m) end
CF.__tostring = function(c) return "CFrame(" .. tostring(c.p) .. ")" end
function CF.Inverse(c)
	local t = tr(c.m)
	return cfnew(-mvec(t, c.p), t)
end
function CF.PointToObjectSpace(c, v) return mvec(tr(c.m), v - c.p) end
function CF.PointToWorldSpace(c, v) return c.p + mvec(c.m, v) end
function CF.VectorToWorldSpace(c, v) return mvec(c.m, v) end
function CF.VectorToObjectSpace(c, v) return mvec(tr(c.m), v) end

-- kvaterniot (Lerp ja ToAxisAngle)
local function quat(m)
	local tra = m[1] + m[5] + m[9]
	local w, x, y, z
	if tra > 0 then
		local s = math.sqrt(tra + 1) * 2
		w, x, y, z = 0.25 * s, (m[8] - m[6]) / s, (m[3] - m[7]) / s, (m[4] - m[2]) / s
	elseif m[1] > m[5] and m[1] > m[9] then
		local s = math.sqrt(1 + m[1] - m[5] - m[9]) * 2
		w, x, y, z = (m[8] - m[6]) / s, 0.25 * s, (m[2] + m[4]) / s, (m[3] + m[7]) / s
	elseif m[5] > m[9] then
		local s = math.sqrt(1 + m[5] - m[1] - m[9]) * 2
		w, x, y, z = (m[3] - m[7]) / s, (m[2] + m[4]) / s, 0.25 * s, (m[6] + m[8]) / s
	else
		local s = math.sqrt(1 + m[9] - m[1] - m[5]) * 2
		w, x, y, z = (m[4] - m[2]) / s, (m[3] + m[7]) / s, (m[6] + m[8]) / s, 0.25 * s
	end
	return w, x, y, z
end
local function matriisi(w, x, y, z)
	return { 1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w),
		2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w),
		2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y) }
end
function CF.Lerp(a, b, t)
	local aw, ax, ay, az = quat(a.m)
	local bw, bx, by, bz = quat(b.m)
	local d = aw * bw + ax * bx + ay * by + az * bz
	if d < 0 then bw, bx, by, bz, d = -bw, -bx, -by, -bz, -d end
	local w, x, y, z
	if d > 0.9995 then
		w, x, y, z = aw + (bw - aw) * t, ax + (bx - ax) * t, ay + (by - ay) * t, az + (bz - az) * t
	else
		local th = math.acos(math.clamp(d, -1, 1))
		local s1, s2 = math.sin((1 - t) * th) / math.sin(th), math.sin(t * th) / math.sin(th)
		w, x, y, z = aw * s1 + bw * s2, ax * s1 + bx * s2, ay * s1 + by * s2, az * s1 + bz * s2
	end
	local n = math.sqrt(w * w + x * x + y * y + z * z)
	return cfnew(a.p + (b.p - a.p) * t, matriisi(w / n, x / n, y / n, z / n))
end
function CF.ToAxisAngle(c)
	local w, x, y, z = quat(c.m)
	local kulma = 2 * math.acos(math.clamp(w, -1, 1))
	local s = math.sqrt(math.max(0, 1 - w * w))
	if s < 1e-6 then return vnew(1, 0, 0), 0 end
	return vnew(x / s, y / s, z / s), kulma
end

local CFrame = {}
function CFrame.new(a, b, c, ...)
	if a == nil then return cfnew(vnew(0, 0, 0), I3) end
	if type(a) == "table" then
		if b ~= nil then return CFrame.lookAt(a, b) end
		return cfnew(vnew(a.X, a.Y, a.Z), I3)
	end
	local r = { ... }
	if #r == 9 then return cfnew(vnew(a, b, c), r) end
	return cfnew(vnew(a, b, c), I3)
end
function CFrame.lookAt(eye, kohde, ylos)
	local look = (kohde - eye).Unit
	local oikea = look:Cross(ylos or Vector3.yAxis).Unit
	local yla = oikea:Cross(look)
	return cfnew(vnew(eye.X, eye.Y, eye.Z), { oikea.X, yla.X, -look.X, oikea.Y, yla.Y, -look.Y, oikea.Z, yla.Z, -look.Z })
end
function CFrame.Angles(rx, ry, rz)
	local cx, sx, cy, sy, cz, sz = math.cos(rx), math.sin(rx), math.cos(ry), math.sin(ry), math.cos(rz), math.sin(rz)
	local Rx = { 1, 0, 0, 0, cx, -sx, 0, sx, cx }
	local Ry = { cy, 0, sy, 0, 1, 0, -sy, 0, cy }
	local Rz = { cz, -sz, 0, sz, cz, 0, 0, 0, 1 }
	return cfnew(vnew(0, 0, 0), mmul(mmul(Rx, Ry), Rz))
end
function CFrame.fromAxisAngle(ax, a)
	local u = ax.Unit
	local c, s = math.cos(a), math.sin(a)
	local t = 1 - c
	return cfnew(vnew(0, 0, 0), {
		t * u.X * u.X + c, t * u.X * u.Y - s * u.Z, t * u.X * u.Z + s * u.Y,
		t * u.X * u.Y + s * u.Z, t * u.Y * u.Y + c, t * u.Y * u.Z - s * u.X,
		t * u.X * u.Z - s * u.Y, t * u.Y * u.Z + s * u.X, t * u.Z * u.Z + c })
end
CFrame.identity = CFrame.new()

return { Vector3 = Vector3, CFrame = CFrame, V = V, CF = CF }
