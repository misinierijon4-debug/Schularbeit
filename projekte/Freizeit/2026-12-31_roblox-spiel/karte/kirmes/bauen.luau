-- Baut die komplette Karte „Hasans Kirmes“ nach karte/Kirmes.rbxm.
-- Start: lune run karte/kirmes/bauen
local fs = require("@lune/fs")
local r = require("@lune/roblox")

local map = r.Instance.new("Model")
map.Name = "Kirmes"

local k = require("./werk")(map)
require("./platz")(k)
require("./karussell")(k)
require("./eingang")(k)
require("./hallen")(k)
require("./gassen")(k)
require("./marken")(k)

fs.writeFile("karte/Kirmes.rbxm", r.serializeModel({ map }))
print("Kirmes.rbxm gebaut.")
