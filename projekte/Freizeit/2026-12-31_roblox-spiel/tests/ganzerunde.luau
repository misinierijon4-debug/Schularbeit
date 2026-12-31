-- Spielt mit dem echten Runde.luau, Monster.luau und allen Zusatzregeln eine Runde in der nachgebauten Welt.
-- Der Spieler läuft herum, versteckt sich vor Alan, hält die Luft an, wirft Dosen und wechselt Batterien.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local welt = require("./attrappe").neu()
local neu = welt.neu
local karte = neu("Model", { Name = "Fabrik" })
karte.Parent = welt.workspace
local function teil(tag, x, y, z)
	local p = neu("Part", { Name = tag, CFrame = r.CFrame.new(x, y, z), Size = r.Vector3.new(1, 1, 1) }, { tag })
	p.Parent = karte
	return p
end
for i = 1, 4 do
	teil("SpielerStart", i * 5, 3, 20)
	teil("SicherungPlatz", i * 30, 1, -30)
	local lampe = teil("Taschenlampe", i * 5, 4, 10)
	lampe.Transparency = 0
end
for i = 1, 3 do
	neu("Part", { Name = "Sockel" .. i }).Parent = karte
end
for i = 0, 11 do
	teil("MonsterWeg", (i % 4) * 40, 3, -math.floor(i / 4) * 40)
	teil("DosenPlatz", (i % 4) * 40 + 9, 0.5, -math.floor(i / 4) * 40)
	teil("BatteriePlatz", (i % 4) * 40 + 15, 0.5, -math.floor(i / 4) * 40)
end
local spinde = {}
for i = 0, 5 do
	spinde[i + 1] = teil("Versteck", (i % 3) * 50, 3.9, -math.floor(i / 3) * 60 - 10)
end
teil("Sicherungskasten", 80, 3, 0)
teil("Kessel", 0, 17, -100)
teil("Schluessel", 300, 4, -45)
teil("Ausgang", 0, 5, 200)
teil("Flucht", 0, 3, 210)
teil("MonsterStart", 100, 3, -80)
welt.alanVorlage()
welt.dienste.Players.PlayerAdded = { Connect = function() end }
local gegangen = {}
welt.dienste.Players.PlayerRemoving = {
	Connect = function(_, f)
		table.insert(gegangen, f)
	end,
}
-- Decke bei 12 und Boden bei 0. Dazu Wände: Weiter als 30 Studs sieht Alan nie.
welt.blockiert = function(von, weg)
	local ort = von + weg
	if ort.Y > 12 then
		return { Position = r.Vector3.new(von.X, 12, von.Z), Instance = karte }
	elseif ort.Y < 0 then
		return { Position = von + weg * (von.Y / -weg.Y), Instance = karte }
	elseif weg.Magnitude > 30 then
		return { Position = von + weg.Unit * 30, Instance = karte }
	end
	return nil
end
local p = welt.spieler("A", 5, 20)
p.CharacterAdded = { Connect = function() end }
neu("Part", { Name = "LeftHand", CFrame = r.CFrame.new() }).Parent = p.Character
local wurzel = p.Character.PrimaryPart
local runde = welt.lade("src/server/Runde")
welt.task.spawn(runde.start)
local steuerung = welt.shared.Steuerung.OnServerEvent
local function benutze(tag, name)
	for _, o in karte:GetChildren() do
		if o.tags[tag] and (not name or o == name) and (o.Position - wurzel.Position).Magnitude < 9 then
			o.ProximityPrompt.Triggered.feuere(p)
			return true
		end
	end
	return false
end
-- Lampe holen, das weckt Alan
wurzel.CFrame = r.CFrame.new(5, 3, 14)
assert(benutze("Taschenlampe") and p:GetAttribute("Lampe") and p:GetAttribute("Batterie") == 100)
steuerung.feuere(p, "Licht", true)
local zaehler = { gelauscht = 0, wuerfe = 0, batterien = 0, gefangen = 0, runden = 1 }
local zufall, ziel, haelt, war, drinSeit = 7, nil, false, false, 0
local function wuerfel()
	zufall = zufall * 16807 % 2147483647
	return zufall / 2147483647
end
welt.laufe(1500, function()
	if karte:GetAttribute("Runde") ~= zaehler.runden then
		zaehler.runden = karte:GetAttribute("Runde")
		wurzel.CFrame = r.CFrame.new(5, 3, 14)
		benutze("Taschenlampe")
	end
	local alan = welt.workspace.ChocoAlan
	local statue = p:GetAttribute("Statue")
	if statue and not war then
		zaehler.gefangen += 1
	end
	war = statue
	local lauscht = p:GetAttribute("Lauscht") == true
	if lauscht and not haelt then
		zaehler.gelauscht += 1
		steuerung.feuere(p, "Luft", true)
	elseif haelt and not lauscht then
		steuerung.feuere(p, "Luft", false)
	end
	haelt = lauscht
	if statue or not alan then
		return false
	end
	local nah = (alan.PrimaryPart.Position - wurzel.Position).Magnitude
	if p:GetAttribute("Versteckt") then
		if not lauscht and welt.zeit - drinSeit > 18 then
			steuerung.feuere(p, "Raus")
		end
		return false
	end
	-- Herumlaufen, bei Gefahr zum nächsten Spind
	if not ziel or (ziel - wurzel.Position).Magnitude < 1 then
		ziel = r.Vector3.new(math.floor(wuerfel() * 4) * 40 + 12, 3, -math.floor(wuerfel() * 3) * 40)
	end
	if nah < 45 then
		for _, s in spinde do
			local davor = r.Vector3.new(s.Position.X, 3, s.Position.Z + 4.5)
			if (davor - wurzel.Position).Magnitude < 45 then
				ziel = davor
				if (davor - wurzel.Position).Magnitude < 2 and benutze("Versteck", s) then
					drinSeit = welt.zeit
				end
				break
			end
		end
	end
	local weg = ziel - wurzel.Position
	if weg.Magnitude > 0.5 and not wurzel.Anchored then
		wurzel.CFrame = r.CFrame.new(wurzel.Position + weg.Unit * math.min(weg.Magnitude, 0.03 * 12))
		wurzel.AssemblyLinearVelocity = weg.Unit * 12
	else
		wurzel.AssemblyLinearVelocity = r.Vector3.zero
	end
	benutze("Dose")
	if p:GetAttribute("Batterie") < 80 and benutze("Batterie") then
		zaehler.batterien += 1
	end
	if p:GetAttribute("Dose") and wuerfel() < 0.002 then
		zaehler.wuerfe += 1
		steuerung.feuere(p, "Werfen", r.Vector3.new(0, 0, -1))
	end
	return false
end)
local arten = {}
for _, e in welt.gesendet do
	arten[e.name] = (arten[e.name] or 0) + 1
end
local ereignisse = 0
for name, anzahl in arten do
	if name ~= "Ende" and name ~= "Gehoert" and name ~= "Dosenwurf" then
		ereignisse += anzahl
	end
end
assert(ereignisse > 10, "Zu wenige Ereignisse: " .. ereignisse)
assert(zaehler.gelauscht > 0, "Alan hat nie am Spind gelauscht")
assert(zaehler.wuerfe > 0 and arten.Dosenwurf == zaehler.wuerfe)
assert(zaehler.batterien > 0)
-- Wer das Spiel verlässt, hinterlässt nichts
for _, f in gegangen do
	f(p)
end
assert(cfg.Leben == 2)
print(
	`25 Minuten: {ereignisse} Ereignisse, {zaehler.gelauscht} mal gelauscht, {zaehler.wuerfe} Würfe,`
		.. ` {zaehler.batterien} Batterien, {zaehler.gefangen} mal gefangen, {zaehler.runden} Runden.`
)
