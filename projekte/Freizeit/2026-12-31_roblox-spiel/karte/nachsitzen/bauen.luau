-- Baut die Karte „Roans Nachsitzen“ und speichert sie als karte/Nachsitzen.rbxm.
-- Start: lune run karte/nachsitzen/bauen
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local schulwerk = require("./schulwerk")
local rohbau = require("./rohbau")
local klasse1a = require("./klasse1a")
local flur_unten = require("./flur_unten")

local map = r.Instance.new("Model")
map.Name = "Nachsitzen"

local S = schulwerk(map)
rohbau(S, {
	klasse1a = klasse1a,
	flur_unten = flur_unten,
})

fs.writeFile("karte/Nachsitzen.rbxm", r.serializeModel({ map }))
local teile = 0
for _, p in map:GetDescendants() do
	if p:IsA("BasePart") then
		teile += 1
	end
end
print(`Nachsitzen.rbxm gebaut ({teile} Teile, {#map:GetChildren()} Räume).`)
