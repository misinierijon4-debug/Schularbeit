-- Schreibt alle sichtbaren Teile aus spiel.rbxlx als Liste für karte/ansicht.py.
-- Start: lune run karte/ausgeben <Ziel.json> [Lobby]
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local serde = require("@lune/serde")
local process = require("@lune/process")
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace[process.args[2] or "Fabrik"]
local out = {}
local function rgb(c)
	return { c.R, c.G, c.B }
end
for _, p in map:GetDescendants() do
	if not p:IsA("BasePart") then
		continue
	end
	local room = p
	while room.Parent ~= map do
		room = room.Parent
	end
	local cf = p.CFrame
	local gruppe = p.Parent
	local v = {
		name = p.Name,
		raum = room.Name,
		klasse = p.ClassName,
		form = p:FindFirstChildOfClass("SpecialMesh") and "Ei" or (p.ClassName == "Part" and p.Shape.Name or "Block"),
		material = p.Material.Name,
		farbe = rgb(p.Color),
		durch = p.Transparency,
		wirft = p.CastShadow,
		spiegel = p.Reflectance,
		groesse = { p.Size.X, p.Size.Y, p.Size.Z },
		lage = { cf:GetComponents() },
		bauteil = gruppe:GetAttribute("Bauteil"),
		haut = p:GetAttribute("Bauteil"),
		lichter = {},
		schilder = {},
		flecken = {},
	}
	for _, c in p:GetChildren() do
		if c:IsA("Light") then
			local spot = c.ClassName == "SpotLight"
			table.insert(v.lichter, {
				art = c.ClassName,
				name = c.Name,
				an = c.Enabled,
				farbe = rgb(c.Color),
				weite = c.Range,
				hell = c.Brightness,
				schatten = c.Shadows,
				winkel = spot and c.Angle or nil,
				seite = spot and c.Face.Name or nil,
			})
		elseif c.ClassName == "Decal" then
			table.insert(v.flecken, { seite = c.Face.Name, farbe = rgb(c.Color3), durch = c.Transparency })
		elseif c:IsA("SurfaceGui") then
			table.insert(
				v.schilder,
				{ seite = c.Face.Name, text = c.Text.Text, farbe = rgb(c.Text.TextColor3), einfluss = c.LightInfluence }
			)
		end
	end
	table.insert(out, v)
end
fs.writeFile(process.args[1], serde.encode("json", out))
print(#out, "Teile ausgegeben.")
