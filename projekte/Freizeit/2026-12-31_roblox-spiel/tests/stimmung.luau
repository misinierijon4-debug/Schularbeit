local logic = require("../src/client/Grusel")
local cfg = require("../src/shared/Level/Fabrik")
local a = logic.neu(cfg.Stimmung.Abstand)
local b = logic.neu(1)
a.ruhig = true
assert(not logic.beginnen(a, 1))
assert(logic.beginnen(b, 1))
assert(not logic.beginnen(b, 60.99))
assert(logic.beginnen(b, 61))
a.ruhig = false
assert(logic.beginnen(a, 61))
a.ruhig = true
assert(not logic.beginnen(a, 63))
a.ruhig = false
assert(not logic.beginnen(a, 120.99))
assert(logic.beginnen(a, 121))
assert(logic.staerke(true) < logic.staerke(false))
assert(logic.naehe(0) == 1 and logic.naehe(42) == 0)
for d = 6, 41 do
	local near, far = logic.naehe(d - 1), logic.naehe(d)
	assert(near > far and logic.puls(near) < logic.puls(far))
end
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local game = r.deserializePlace(fs.readFile("spiel.rbxlx"))
local client = game.StarterPlayer.StarterPlayerScripts.Client
for _, module in { "Schreck", "Stimmung", "Grusel", "Bewegung", "Ton" } do
	assert(client[module]:IsA("ModuleScript"))
end
local known = {
	["action_jump_land.mp3"] = true,
	["action_footsteps_plastic.mp3"] = true,
	["action_falling.ogg"] = true,
	["action_get_up.mp3"] = true,
	["impact_water.mp3"] = true,
	["impact_explosion_03.mp3"] = true,
}
for file in client.Ton.Source:gmatch('"([%w_]+%.[%a%d]+)"') do
	assert(known[file], "Ungeprüfte Tondatei " .. file)
	known[file] = nil
end
assert(not next(known))
local rooms = 0
for _, p in game.Workspace.Fabrik:GetDescendants() do
	if p:HasTag("Raum") then
		rooms += 1
		assert(cfg.Stimmung.Licht[p:GetAttribute("Klima")])
	elseif p:HasTag("Statue") then
		assert(#p:GetChildren() == 2 and p:FindFirstChild("Lid"))
	elseif p:HasTag("Spindtuer") then
		assert(p.PrimaryPart and p.Parent:HasTag("Versteck"))
		for _, v in p:GetChildren() do
			assert(not v.CanCollide)
		end
	elseif p:HasTag("Blut") then
		assert(p:IsA("BasePart") and not p.CanCollide)
	end
end
assert(rooms == 8)
print("Gruselmodus, Sperrzeit, Puls, Tonliste und bewegliche Teile geprüft.")
