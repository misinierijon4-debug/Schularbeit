-- Führt den sichtbaren Ausschnitt des Original-Raumbauers mit einem Exportadapter aus.
local function quelle(name)
	local f = assert(io.open("karte/nachsitzen/" .. name .. ".luau"))
	local s = f:read("*a")
	f:close()
	return s
end
local mt = {}
local function cf(x, y, z, a)
	return setmetatable({ x, y, z, a or 0 }, mt)
end
function mt.__mul(p, q)
	return cf(
		p[1] + q[1] * math.cos(p[4]) + q[3] * math.sin(p[4]),
		p[2] + q[2],
		p[3] + q[3] * math.cos(p[4]) - q[1] * math.sin(p[4]),
		p[4] + q[4]
	)
end
local C = {
	new = cf,
	Angles = function(_, a)
		return cf(0, 0, 0, a)
	end,
}
local parts = {}
local function rgb(r, g, b)
	return { r, g, b }
end
local function part(name, x, y, z, w, h, d, c)
	local p = { name, w, h, d, table.unpack(c) }
	p.CFrame = cf(x, y, z)
	parts[#parts + 1] = p
	return p
end
local function pipe(x, y, z, h, d, axis, c)
	return part("Rohr", x, y, z, d, h, d, c)
end
local function skip()
	return {}
end
local S = {
	b = { part = part, pipe = pipe, sign = skip },
	w = {
		schmutz = skip,
		strecke = skip,
		zufall = function(a, b)
			return (a + b) / 2
		end,
		ton = function(c)
			return c
		end,
	},
	marke = skip,
	leuchte = skip,
	stuhl = skip,
}
local werk = quelle("schulwerk")
for k, v in werk:gmatch("([%u_]+) = rgb%(([%d, ]+)%)") do
	S[k] = assert(load("return {" .. v .. "}"))()
end
local tafel = werk:match("(function S%.tafel.-\n%s*return blatt%s*end)")
tafel = tafel:gsub("blatt:AddTag.-\n", ""):gsub("blatt:SetAttribute.-\n", "")
assert(load(tafel, "tafel", "t", { S = S, C = C, part = part, sign = skip, rgb = rgb }))()
local zimmer = quelle("klasse1a"):match("(return function%(S%).-)%-%- 5%.")
zimmer = zimmer:gsub("in ({.-}) do", "in ipairs(%1) do"):gsub("([%w%.]+) %*=", "%1 = %1 *")
assert(
	load(
		zimmer .. "end",
		"klasse",
		"t",
		setmetatable({ C = C, rgb = rgb, pi = math.pi, E = { Material = {} } }, { __index = _G })
	)
)()(S)
local file = io.open("raum.txt", "w")
for _, p in ipairs(parts) do
	file:write(table.concat(p, " ") .. " " .. table.concat(p.CFrame, " ") .. "\n")
end
file:close()
