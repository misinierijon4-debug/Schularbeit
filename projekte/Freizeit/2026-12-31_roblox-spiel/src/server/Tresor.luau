-- Der Tresor im Büro und die Tafel im Labor. Die vier Bilder werden jede Runde neu ausgelost.
-- Sie stehen nie in der Karte: Der Server schickt sie nur an Spieler, die gerade vor der Tafel stehen.
-- Allein merkt man sie sich und läuft. Zu zweit schickt einer die vier Bilder als Ganzes, der andere dreht.
local tags = game:GetService("CollectionService")
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config).Duo
local Duo = require(script.Parent.Duo)
local Monster = require(script.Parent.Monster)
local players = game:GetService("Players")
local M = {}
local LAENGE = 4
local umgebung, tresor, tafel, tuer, tuerlage, alan, phase
local code, sieht = {}, {}
local inhalt, lege -- was im Fach liegt und wie man es hinlegt
local runde = 0
local zuletzt = {} -- wann jemand seine letzte Bildreihe geschickt hat

local function losen()
	local topf = {}
	for i = 1, #cfg.Zeichen do
		topf[i] = i
	end
	for i = 1, LAENGE do
		code[i] = table.remove(topf, math.random(#topf))
	end
end
local function dreheTuer(winkel)
	-- Um die linke Kante, nach vorn auf
	local angel = tuerlage * CFrame.new(-cfg.Tresor.Breite / 2, 0, 0)
	tuer:PivotTo(angel * CFrame.Angles(0, math.rad(winkel), 0) * CFrame.new(cfg.Tresor.Breite / 2, 0, 0))
end
local function oeffne()
	tresor:SetAttribute("Offen", true)
	tuer.PrimaryPart.CanCollide = false
	local id = runde
	task.spawn(function()
		for i = 1, 14 do
			if id ~= runde then
				return
			end
			dreheTuer(105 * math.sin(i / 14 * math.pi / 2))
			task.wait(0.05)
		end
	end)
	if inhalt then
		lege(inhalt, CFrame.new(tresor.Position + Vector3.new(0, 0, cfg.Tresor.Fach)))
	end
end
function M.start(d)
	umgebung = d
	tresor, tafel, tuer =
		tags:GetTagged("Tresor")[1], tags:GetTagged("Zeichentafel")[1], tags:GetTagged("Tresortuer")[1]
	if not tresor or not tafel or not tuer then
		tresor = nil
		return
	end
	tuerlage = tuer:GetPivot()
	d.prompt(tresor, "Tresor", "Code eingeben", function(p)
		if phase == "Rezept" and not tresor:GetAttribute("Offen") then
			Duo.an(p, "Tresor")
		end
	end)
end
-- Der Strom ist an: Eine Zutat kommt in den Tresor. Liefert ihren Namen oder nil, wenn es keinen gibt
function M.fuelle(zutaten, legen)
	if not tresor then
		return nil
	end
	inhalt, lege = zutaten[math.random(#zutaten)], legen
	return inhalt
end
function M.runde()
	runde += 1
	inhalt, phase = nil, nil
	table.clear(zuletzt)
	losen()
	for p in table.clone(sieht) do
		M.gefangen(p)
	end
	if tresor then
		tresor:SetAttribute("Offen", false)
		tresor:SetAttribute("GesperrtBis", nil)
		tuer.PrimaryPart.CanCollide = true
		dreheTuer(0)
	end
end
function M.schritt(_, beast, jetzige)
	alan, phase = beast, jetzige
	if not tresor then
		return
	end
	for _, p in players:GetPlayers() do
		local da = umgebung.bereit(p) and umgebung.nah(p.Character.PrimaryPart, tafel, cfg.TafelWeite)
		if da and not sieht[p] then
			sieht[p] = true
			Duo.an(p, "Tafel", table.clone(code))
		elseif sieht[p] and not da then
			M.gefangen(p)
		end
	end
end
-- Vom Bildschirm kommen vier Nummern. Alles andere prallt ab
local function gueltig(wert)
	if type(wert) ~= "table" then
		return false
	end
	for i = 1, LAENGE do
		if type(wert[i]) ~= "number" then
			return false
		end
	end
	return true
end
-- Vier verschiedene Bilder, so wie sie auch auf der Tafel stehen
local function reihe(wert)
	if type(wert) ~= "table" or wert.runde ~= umgebung.map:GetAttribute("Runde") or not gueltig(wert.bilder) then
		return nil
	end
	local bilder = {}
	for i = 1, LAENGE do
		local nr = wert.bilder[i]
		if not cfg.Zeichen[nr] or table.find(bilder, nr) then
			return nil
		end
		bilder[i] = nr
	end
	return bilder
end
-- Eine Bildreihe geht als Ganzes an die Freunde. So können sich zwei Sender nie vermischen,
-- und der Vorrat an normalen Rufen (Rufe.luau) bleibt unberührt.
local function schicke(p, wert)
	local bilder = reihe(wert)
	local jetzt = os.clock()
	local andere = players:GetPlayers()
	local ok = bilder ~= nil
		and tresor ~= nil
		and phase ~= nil
		and #andere > 1
		and jetzt - (zuletzt[p] or -math.huge) >= cfg.Reihe.Pause
		and umgebung.bereit(p)
		and umgebung.nah(p.Character.PrimaryPart, tafel, cfg.TafelWeite)
	if ok then
		zuletzt[p] = jetzt
		for _, q in andere do
			if q ~= p then
				Duo.an(q, "Reihe", { bilder = bilder, von = p, ort = p.Character.PrimaryPart.Position })
			end
		end
	end
	Duo.an(p, "ReiheDa", ok)
end
function M.befehl(p, name, wert)
	if name == "Reihe" then
		schicke(p, wert)
		return true
	elseif name ~= "Tresor" then
		return false
	end
	local jetzt = workspace:GetServerTimeNow()
	if
		not tresor
		or phase ~= "Rezept"
		or tresor:GetAttribute("Offen")
		or (tresor:GetAttribute("GesperrtBis") or 0) > jetzt
		or not gueltig(wert)
		or not umgebung.bereit(p)
		or not umgebung.nah(p.Character.PrimaryPart, tresor, 10)
	then
		return true
	end
	for i = 1, LAENGE do
		if wert[i] ~= code[i] then
			-- Falsch: Der Tresor schrillt, und Alan hört es
			tresor:SetAttribute("GesperrtBis", jetzt + cfg.Tresor.Sperre)
			local ohr = alan and alan.Parent and alan.PrimaryPart
			if ohr and (ohr.Position - tresor.Position).Magnitude < cfg.Tresor.Hoerweite then
				Monster.laerm(tresor.Position)
			end
			return true
		end
	end
	oeffne()
	return true
end
local function verdecke(p)
	if sieht[p] then
		sieht[p] = nil
		if p.Parent then
			Duo.an(p, "Tafel")
		end
	end
end
function M.weg(p)
	verdecke(p)
	zuletzt[p] = nil
end
M.gefangen = verdecke
-- Die Runde ist zu Ende: Tafel leer, und es geht keine Bildreihe mehr hinaus
function M.schluss()
	phase = nil
	for p in table.clone(sieht) do
		verdecke(p)
	end
end
return M
