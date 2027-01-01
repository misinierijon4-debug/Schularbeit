-- Die Lobby: Hier läuft keine Runde. Der Server sieht 5-mal je Sekunde nach, wer in welchem Aufzug steht,
-- und schickt Gruppen los. Die Regeln stehen in shared/Portalregeln.luau, die Karte in karte/lobby.luau.
-- Welcher Aufzug wohin fährt und ob er offen ist, steht in shared/Naechte.luau. Geschlossene nehmen niemanden mit.
-- Am Modell „Lobby“ liest der Client je Aufzug „Zahl1“, „Ende1“ (Abfahrt) und „Zurueck1“ (Rückkehr, Serverzeit),
-- am Spieler „Portal“ (Nummer) und „PortalVoll“ (kein Platz mehr).
local players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local regeln = require(shared:WaitForChild("Portalregeln"))
local Naechte = require(shared:WaitForChild("Naechte"))
local Reise = require(script.Parent.Reise)
local M = {}

local function hinstellen(p, ziele)
	local c = p.Character
	if c and c.PrimaryPart and #ziele > 0 then
		c.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
		c:PivotTo(ziele[math.random(#ziele)].CFrame + Vector3.new(0, 3.2, 0))
	end
end

local function startpunkte(modell)
	local liste = {}
	for _, o in modell:GetDescendants() do
		if o:IsA("SpawnLocation") then
			table.insert(liste, o)
		end
	end
	return liste
end

-- Kehrt nur in Studio zurück. Dort geht der Wechsel des Servers nicht, also beginnt die Nacht gleich hier.
-- Ergebnis: Schlüssel der gewählten Nacht
function M.start(studio)
	local lobby = workspace:WaitForChild("Lobby")
	local fabrik = workspace:WaitForChild("Fabrik")
	local starts = startpunkte(lobby)
	local fabrikstarts = startpunkte(fabrik)
	if studio then
		for _, s in fabrikstarts do
			s.Enabled = false
		end
	else
		fabrik:Destroy() -- so lädt die Lobby auf dem Handy viel schneller
	end
	task.spawn(require(script.Parent.Ausstattung).laden, lobby)

	local felder = {}
	for _, o in lobby:GetDescendants() do
		local nr = o:GetAttribute("Portal")
		if nr and Naechte.offen(nr) then
			felder[nr] = o
		end
	end
	local mitte = starts[1].CFrame.Position
	local stand = regeln.neu(#Naechte.LISTE)
	local gescheitert = {} -- wer nach einem Fehler schon zurückgestellt wurde
	players.PlayerRemoving:Connect(function(p)
		gescheitert[p] = nil
	end)

	while true do
		local anwesend = {}
		for i = 1, #Naechte.LISTE do
			anwesend[i] = {}
		end
		for _, p in players:GetPlayers() do
			local c = p.Character
			local mensch = c and c:FindFirstChildOfClass("Humanoid")
			local wurzel = c and c.PrimaryPart
			if not wurzel or not mensch or mensch.Health <= 0 then
				continue
			end
			local ort = wurzel.Position
			local abstand = ort - mitte
			-- Sicherheitsnetz: Wer aus der Lobby fällt, steht gleich wieder am Start
			if abstand.Y < -15 or Vector3.new(abstand.X, 0, abstand.Z).Magnitude > 120 then
				hinstellen(p, starts)
				continue
			end
			-- Nach einem gescheiterten Wechsel aus dem Aufzug holen, sonst zählt er sofort wieder herunter
			local fehler = p:GetAttribute("Reise") == "fehler"
			if fehler and not gescheitert[p] then
				hinstellen(p, starts)
			end
			gescheitert[p] = fehler or nil
			if fehler or Reise.unterwegs(p) or not p:GetAttribute("Sprache") then
				continue
			end
			for i, feld in felder do
				local lokal = feld.CFrame:PointToObjectSpace(ort)
				local warDrin = p:GetAttribute("Portal") == i or p:GetAttribute("PortalVoll") == i
				if regeln.imFeld(lokal.X, lokal.Z, feld.Size.X / 2, feld.Size.Z / 2, warDrin) then
					table.insert(anwesend[i], p)
					break
				end
			end
		end
		local jetzt = workspace:GetServerTimeNow()
		local abfahrt = regeln.schritt(stand, jetzt, anwesend)
		local dabei, voll = {}, {}
		for i, portal in stand do
			lobby:SetAttribute("Zahl" .. i, #portal.dabei)
			lobby:SetAttribute("Ende" .. i, portal.ende)
			lobby:SetAttribute("Zurueck" .. i, portal.zurueck)
			for _, p in portal.dabei do
				dabei[p] = i
			end
			for _, p in portal.voll do
				voll[p] = i
			end
		end
		for _, p in players:GetPlayers() do
			p:SetAttribute("Portal", dabei[p])
			p:SetAttribute("PortalVoll", voll[p])
		end
		for _, a in abfahrt do
			local nacht = Naechte.LISTE[a.portal].schluessel
			if studio then
				for _, p in players:GetPlayers() do
					p:SetAttribute("Reise", "los")
					p:SetAttribute("Portal", nil)
					p:SetAttribute("PortalVoll", nil)
				end
				task.wait(1)
				for _, s in fabrikstarts do
					s.Enabled = true
				end
				return nacht -- Karten.luau stellt alle auf die Startpunkte
			end
			Reise.schicke(a.gruppe, "Spiel", nacht)
		end
		task.wait(0.2)
	end
end

return M
