-- Die Lobby: Hier läuft keine Runde. Der Server sieht 5-mal je Sekunde nach, wer in welchem Aufzug steht,
-- und schickt Gruppen los. Die Regeln stehen in shared/Portalregeln.luau, die Karte in karte/lobby.luau.
-- Welcher Aufzug wohin fährt, ob er offen ist und wer ihn freigeschaltet hat, steht in shared/Naechte.luau.
-- Am Modell „Lobby“ liest der Client je Aufzug „Zahl1“, „Ende1“ (Abfahrt), „Zurueck1“ (Rückkehr, Serverzeit)
-- und „GastFrei1“ (jemand mit freier Nacht steht im Aufzug).
-- Am Spieler stehen „Portal“, „PortalVoll“, „PortalHinweis“, „Geschafft“, „Stuecke“, „SpeicherKlemmt“, „SpeicherLaedt“.
local players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local regeln = require(shared:WaitForChild("Portalregeln"))
local Naechte = require(shared:WaitForChild("Naechte"))
local Reise = require(script.Parent.Reise)
local Speicher = require(script.Parent.Speicher)
local Stufenwahl = require(script.Parent.Stufenwahl)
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

local function listeAusSatz(satz)
	local liste = {}
	for k in satz or {} do
		table.insert(liste, k)
	end
	table.sort(liste)
	return table.concat(liste, ",")
end

local function spielerStand(p)
	if Speicher and type(Speicher.stand) == "function" then
		return Speicher.stand(p)
	end
	return { geschafft = {}, stuecke = {}, sieg = false, klemmt = false, laedt = false }
end

-- Hof-Aktivitäten beim Warten (Lichtschalter und Dose zum Kicken), für alle sichtbar
local function hofDinge(lobby)
	local schalterZeit = 0
	local doseOrt
	local tritt = 0
	for _, o in lobby:GetDescendants() do
		local r = o:GetAttribute("Rolle")
		if r == "Lichtschalter" then
			local griff = Instance.new("ProximityPrompt")
			griff.Name = "Schaltergriff"
			griff.ObjectText = "Lichtschalter"
			griff.ActionText = "Drücken"
			griff.MaxActivationDistance = 8
			griff.RequiresLineOfSight = false
			griff.HoldDuration = 0
			griff.Parent = o
			griff.Triggered:Connect(function()
				local jetzt = workspace:GetServerTimeNow()
				if jetzt < schalterZeit then
					return
				end
				schalterZeit = jetzt + 3
				lobby:SetAttribute("HofFlackern", jetzt + 2.2)
			end)
		elseif r == "Dose" then
			doseOrt = o.CFrame
			local griff = Instance.new("ProximityPrompt")
			griff.Name = "Dosengriff"
			griff.ObjectText = "Dose"
			griff.ActionText = "Kicken"
			griff.MaxActivationDistance = 7
			griff.RequiresLineOfSight = false
			griff.HoldDuration = 0
			griff.Parent = o
			griff.Triggered:Connect(function(p)
				local wurzel = p.Character and p.Character.PrimaryPart
				if not wurzel then
					return
				end
				-- Ein echter Tritt: Ab hier rechnet Roblox, die Dose fliegt, prallt ab und rollt aus
				local weg = (o.Position - wurzel.Position) * Vector3.new(1, 0, 1)
				local richtung = weg.Magnitude > 0.2 and weg.Unit or wurzel.CFrame.LookVector
				o.Anchored = false
				o:SetNetworkOwner(nil)
				o.AssemblyLinearVelocity = richtung * 42 + Vector3.new(0, 30, 0)
				o.AssemblyAngularVelocity = Vector3.new(richtung.Z, 0.3, -richtung.X) * 22
				lobby:SetAttribute("DoseTritt", (lobby:GetAttribute("DoseTritt") or 0) + 1)
				-- Über die Mauer oder in einen Aufzug gekickt: Nach ein paar Sekunden liegt sie wieder am alten Platz
				tritt += 1
				local dieser = tritt
				task.delay(6, function()
					local weit = o.Position - doseOrt.Position
					local imHof = math.abs(weit.X) < 35 and math.abs(weit.Y) < 4 and weit.Z > -27 and weit.Z < 20
					if tritt ~= dieser or imHof then
						return
					end
					o.Anchored = true
					o.CFrame = doseOrt
				end)
			end)
		end
	end
end

-- Kehrt nur in Studio zurück. Dort geht der Wechsel des Servers nicht, also beginnt die Nacht gleich hier.
-- Ergebnis: Schlüssel der gewählten Nacht und die gewählte Schwierigkeit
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
	pcall(hofDinge, lobby)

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
	local warGastIn = {} -- Spieler -> Aufzugnummer, wenn er als Gast drin stand
	local gastRausBis = {} -- Spieler -> Serverzeit, bis wann der Ausstiegshinweis bleibt
	players.PlayerRemoving:Connect(function(p)
		gescheitert[p] = nil
		warGastIn[p] = nil
		gastRausBis[p] = nil
	end)

	while true do
		local anwesend = {}
		local staende = {}
		for i = 1, #Naechte.LISTE do
			anwesend[i] = {}
		end
		for _, p in players:GetPlayers() do
			local st = spielerStand(p)
			staende[p] = st
			p:SetAttribute("Geschafft", listeAusSatz(st.geschafft))
			p:SetAttribute("Stuecke", listeAusSatz(st.stuecke))
			p:SetAttribute("SpeicherKlemmt", st.klemmt == true)
			p:SetAttribute("SpeicherLaedt", st.laedt == true)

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
				if
					math.abs(lokal.Y) <= feld.Size.Y / 2
					and regeln.imFeld(lokal.X, lokal.Z, feld.Size.X / 2, feld.Size.Z / 2, warDrin)
				then
					table.insert(anwesend[i], p)
					break
				end
			end
		end

		local jetzt = workspace:GetServerTimeNow()
		-- Freischaltprüfung je Aufzug: Server entscheidet beim Einsteigen und vor der Abfahrt
		local erlaubt, gastgeber = {}, {}
		local hinweis = {}
		local neuerGast = {}
		for i = 1, #Naechte.LISTE do
			local freiFn = function(p)
				local st = staende[p]
				return Naechte.frei(i, st and st.geschafft)
			end
			local okListe, hatFrei, abgewiesen = Naechte.erlaubt(i, anwesend[i], freiFn)
			erlaubt[i] = okListe
			if hatFrei and Naechte.MITNEHMEN and i >= 2 and not Naechte.tuer(i) then
				gastgeber[i] = freiFn
			end
			lobby:SetAttribute("GastFrei" .. i, hatFrei and Naechte.MITNEHMEN and i >= 2 and not Naechte.tuer(i))
			for _, p in okListe do
				gastRausBis[p] = nil
				if not freiFn(p) then
					neuerGast[p] = i
				end
			end
			for _, p in abgewiesen do
				local st = staende[p]
				if warGastIn[p] == i then
					-- Der Einzige mit freier Nacht ist ausgestiegen: Gäste steigen mit Hinweis aus
					hinweis[p] = "GastRaus"
					gastRausBis[p] = jetzt + 3.5
					local feld = felder[i]
					if feld and p.Character and p.Character.PrimaryPart then
						local vor = feld.CFrame.Position + Vector3.new(0, 0, feld.Size.Z / 2 + 4)
						p.Character:PivotTo(CFrame.new(vor.X, mitte.Y + 3.2, vor.Z))
					end
				elseif st and (st.klemmt or st.laedt) then
					hinweis[p] = "Laedt"
				else
					local fehlt = Naechte.fehlt(i, st and st.geschafft) or 1
					hinweis[p] = "Gesperrt:" .. fehlt
				end
			end
		end
		warGastIn = neuerGast

		local abfahrt = regeln.schritt(stand, jetzt, erlaubt, gastgeber)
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
			local aktivHinweis = hinweis[p]
			if not aktivHinweis and gastRausBis[p] and jetzt < gastRausBis[p] then
				aktivHinweis = "GastRaus"
			end
			p:SetAttribute("PortalHinweis", aktivHinweis)
		end
		for _, a in abfahrt do
			-- Zweite Prüfung unmittelbar vor der Abfahrt: ohne Spieler mit freier Nacht keine Fahrt
			local gruppe = Naechte.erlaubt(a.portal, a.gruppe, function(p)
				local st = staende[p]
				return p.Parent == players and Naechte.frei(a.portal, st and st.geschafft)
			end)
			if #gruppe == 0 then
				continue
			end
			local nacht = Naechte.LISTE[a.portal].schluessel
			local stufe = Stufenwahl.fuer(gruppe)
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
				return nacht, stufe -- Karten.luau stellt alle auf die Startpunkte
			end
			Reise.schicke(gruppe, "Spiel", nacht, stufe, function(liste)
				local nochErlaubt = Naechte.erlaubt(a.portal, liste, function(p)
					return p.Parent == players and Naechte.frei(a.portal, spielerStand(p).geschafft)
				end)
				return #nochErlaubt == #liste
			end)
		end
		task.wait(0.2)
	end
end

return M
