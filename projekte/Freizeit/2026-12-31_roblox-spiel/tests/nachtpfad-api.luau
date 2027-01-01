local r, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local V = r.Vector3.new
local zeit = 0
local berechnungen, abgeraeumt = 0, 0
local kaputt = false
local function sichtbar(a, b)
	if a.X == b.X then
		return true
	end
	local k = (4 - a.X) / (b.X - a.X)
	return k < 0 or k > 1 or a:Lerp(b, k).Z > 3
end
local welt = {
	Spherecast = function(_, a, _, d)
		return if sichtbar(a, a + d) then nil else {}
	end,
	Raycast = function(_, a, d)
		if a.Y >= 0 and a.Y + d.Y <= 0 then
			return { Position = V(a.X, 0, a.Z), Normal = r.Vector3.yAxis }
		end
		return nil
	end,
}
local pfade = {
	CreatePath = function(_, optionen)
		berechnungen += 1
		assert(optionen.AgentRadius % 1 == 0, "AgentRadius muss laut API ganzzahlig sein")
		return {
			Status = r.Enum.PathStatus.Success,
			ComputeAsync = function()
				if kaputt then
					error("Rechendienst abgebrochen")
				end
			end,
			-- Zwei verschiedene Höhen desselben bodennahen Weges: Der zweite Punkt
			-- kann bereits auf Wurzelhöhe liegen; ein zusätzliches +3 ist falsch.
			GetWaypoints = function()
				return {
					{ Position = V(0, 0, 0) },
					{ Position = V(0, 3, 5) },
					{ Position = V(8, 0, 5) },
					{
						Position = V(8, 3, 0),
					},
				}
			end,
			Destroy = function()
				abgeraeumt += 1
			end,
		}
	end,
}
local module = luau.load(fs.readFile("src/server/Nachtpfad.luau"), {
	environment = {
		game = {
			GetService = function(_, n)
				assert(n == "PathfindingService")
				return pfade
			end,
		},
		workspace = welt,
		task = {
			spawn = function(f)
				f()
			end,
		},
		os = {
			clock = function()
				return zeit
			end,
		},
		RaycastParams = {
			new = function()
				return {}
			end,
		},
		Enum = r.Enum,
		Vector3 = r.Vector3,
	},
})()
local ziel = V(8, 3, 0)
local weg = module.fuer({})
local p = V(0, 3, 0)
for _ = 1, 50 do
	local neu = weg.laufen(p, ziel, 1)
	assert(sichtbar(p, neu), "Mauer durchquert")
	p = neu
	zeit += 0.2
end
assert((ziel - p).Magnitude < 0.01, "Weg bleibt wegen falscher Wegpunkthöhe hängen")
assert(berechnungen > 0 and abgeraeumt == berechnungen, "Nicht alle Wege freigegeben")
weg.leeren()
kaputt = true
zeit += 2
local n = berechnungen
assert(weg.laufen(V(0, 3, 0), ziel, 1) == V(0, 3, 0))
assert(berechnungen == n + 1 and berechnungen == abgeraeumt, "Fehlgeschlagene Wege freigeben")
print("API-Adapter: AgentRadius, Höhenprojektion, Pfadende und Fehlerfreigabe geprüft.")

-- Zusätzlich die echten, von Lune und Rojo erzeugten Karten: Der bestehende
-- OBB-Geometrieprüfer kann statische Überlappungen und die Bodenlage erkennen.
-- Das ist kein Nachbau der Roblox-Engine und damit auch kein Studio-Pfadtest.
local g = require("./gelaende")
for _, name in { "Kirmes", "Nachsitzen" } do
	local karte = r.deserializeModel(fs.readFile("karte/" .. name .. ".rbxm"))[1]
	local teile = g.teile(karte)
	local n, kreide = 0, 0
	for _, o in karte:GetDescendants() do
		if
			not o:IsA("BasePart")
			or (not o:HasTag("MonsterStart") and not o:HasTag("MonsterWeg") and not o:HasTag("Kreideort"))
		then
			continue
		end
		n += 1
		local p = o.CFrame.Position
		if o:HasTag("Kreideort") then
			kreide += 1
			assert(p.Y < -50, "Kreidewelt muss physisch von der Schule getrennt sein")
		end
		local floor = -math.huge
		for _, t in teile do
			if math.abs(t.x - p.X) < t.wx + 0.76 and math.abs(t.z - p.Z) < t.wz + 0.76 then
				local lo, hi = g.schnitt(t, p.X, p.Z, 0)
				if lo and hi <= p.Y + 1.2 and hi >= p.Y - 4.6 then
					floor = math.max(floor, hi)
				end
				local l, h = g.schnitt(t, p.X, p.Z, 0.75)
				assert(
					not l or l >= p.Y + 0.75 or h <= p.Y - 0.75,
					"Monster-Marke überlappt festes Teil: " .. name .. "/" .. o.Name
				)
			end
		end
		assert(math.abs(floor + 3 - p.Y) <= 2.1, "Monster-Marke ohne erreichbaren Boden: " .. name .. "/" .. o.Name)
	end
	assert(n >= 30 and (name ~= "Nachsitzen" or kreide == 12))
	print(name, n, "echte Monster-Marken haben freie Wurzelposition und passende Bodenhöhe")
end
