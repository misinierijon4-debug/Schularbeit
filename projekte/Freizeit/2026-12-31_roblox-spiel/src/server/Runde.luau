local players = game:GetService("Players")
local tags = game:GetService("CollectionService")
local shared = game:GetService("ReplicatedStorage")
local cfg = require(shared.Shared.Config)
local rettung = require(script.Parent.Rettung)
local fundorte = require(script.Parent.Fundorte)
local hide = require(script.Parent.Versteck)
local monster = require(script.Parent.Monster)
local zusatz = require(script.Parent.Zusatz)
local tresor = require(script.Parent.Tresor)
local kurbeln = require(script.Parent.Kurbeln)
local besonderheit = require(script.Parent.Besonderheit)
local spieluhr = require(script.Parent.Spieluhr)
local schichtzettel = require(script.Parent.Schichtzettel)
local map = workspace:WaitForChild(cfg.Karte)
-- Die lokale Kopie bleibt auch beim letzten Fang verfügbar, wenn das echte Monster verschwindet.
local portrait = game:GetService("ServerStorage").Monster[cfg.Monster]:Clone()
portrait.Name = "Erscheinung"
for _, v in portrait:GetDescendants() do
	if v:IsA("Humanoid") or v:IsA("BaseScript") or v:IsA("Sound") then
		v:Destroy()
	elseif v:IsA("BasePart") then
		v.Anchored = v == portrait.PrimaryPart
		v.CanCollide = false
		v.CanTouch = false
		v.CanQuery = false
		v.CastShadow = false
	end
end
portrait.Parent = shared
local input = Instance.new("RemoteEvent")
input.Name = "Steuerung"
input.Parent = shared
local function tagged(tag)
	return tags:GetTagged(tag)
end
local starts = tagged("SpielerStart")
local box = tagged("Sicherungskasten")[1]
local lamps = tagged("Taschenlampe")
local held = {}
local flow = require(script.Parent.Ablauf)
local vorspann = require(script.Parent.Vorspann)
local gruppe = require(shared.Shared.Gruppe)
local Lauf = require(shared.Shared.Lauf)
local nachrunde = require(script.Parent.Nachrunde)
local speicher = require(script.Parent.Speicher)
local state = flow.neu(cfg)
flow.aktion(state, "Verloren") -- vor der ersten Runde (Vorspann) ist noch nichts benutzbar
local round, beast = 0, nil
local kettle = tagged("Kessel")[1]
local key = tagged("Schluessel")[1]
local gate = tagged("Ausgang")[1]
local outside = tagged("Flucht")[1]
local gateParts = tagged("TorTeil")
table.insert(gateParts, gate)
local homes = {}
for _, v in gateParts do
	homes[v] = v.CFrame
end
local function openGate(open)
	for _, v in gateParts do
		v.CFrame = homes[v] + Vector3.new(0, open and 10.1 or 0, 0)
		v.CanCollide = not open and (v == gate or v.Name == "Riegel")
		v.Transparency = open and 1 or 0
		local label = v:FindFirstChildOfClass("SurfaceGui")
		if label then
			label.Enabled = not open
		end
	end
end
local function showKey(visible)
	for _, p in tagged("Gold") do
		p.Transparency = visible and 0 or 1
	end
	key.Transparency = visible and 0 or 1
end
local solo = false
local imTresor -- diese Zutat gibt es nur im Tresor
local lieferung -- bei der offenen Lieferung: { name, raum } der Zutat auf dem Lieferschein
local kammerfund -- die Sicherung hinter dem Rolltor
local letzterEingang, weckenAb
local energy, statues, rescue, spawnAt = {}, {}, {}, {}
local seit, alleSeit = {}, nil -- seit wann ist jemand eine Statue, und seit wann sind es alle
-- So viele Sicherungen braucht diese Runde. Hängt von der Zahl der Spieler ab
local function ziel()
	return state.config.Ziel
end
-- Beim Fortschritt die noch offenen Funde erfassen. Kein Suchlauf pro Bild.
local function suchraum(gesucht)
	local raum
	for _, fund in tagged("Fund") do
		local name = fund:GetAttribute("Raum")
		if gesucht and fund.Name ~= gesucht then
			continue
		elseif name == "Eingang" then
			return name
		elseif fund ~= kammerfund then
			raum = raum or name
		end
	end
	return raum or (kammerfund and kammerfund.Parent and "Treppenhaus" or nil)
end
local function running()
	return flow.aktiv(state)
end
local function publish()
	local p = state.phase
	local taskText = cfg.Ziele[p] or cfg.Start
	local raum
	local zutaten = 0
	if p == "Ankommen" or p == "Strom" then
		raum = suchraum("Sicherung")
		taskText = state.anzahl == ziel() and "Zum Kasten im Stromraum"
			or raum == "Eingang" and "Gelbe Sicherung am Empfang"
			or "Gelbe Sicherungen suchen"
	elseif p == "Rezept" then
		-- Was auf dem Lieferschein steht, kommt zuerst: Davon kennt ihr den Raum
		local schein = lieferung and not state.vorrat[lieferung.name] and lieferung or nil
		map:SetAttribute("Lieferschein", schein ~= nil)
		local naechste = schein and schein.name
		for _, name in cfg.Zutaten do
			if state.vorrat[name] then
				zutaten += 1
			elseif name ~= imTresor then
				naechste = naechste or name
			end
		end
		if imTresor and not state.vorrat[imTresor] then
			taskText = "Bilder im Labor → Tresor im Büro"
			-- Bis das Fach aufgeht, findet man die Bildfolge im Labor. Kein Tipp zu einer anderen Zutat.
			raum = suchraum(imTresor) or "Labor"
		elseif naechste then
			raum = suchraum(naechste)
			taskText = naechste .. " (" .. (schein and schein.raum or cfg.Orte[naechste]) .. ")"
		else
			taskText = "Oben in Kessel 13 füllen"
		end
		kettle:SetAttribute("Bereit", zutaten == #cfg.Zutaten)
	elseif p == "Flucht" and map:GetAttribute("TorStand") then
		taskText = cfg.Kurbeltext
	elseif p == "Sieg" then
		taskText = cfg.Ende
	elseif p == "Verloren" then
		taskText = cfg.Verloren
	end
	map:SetAttribute("TresorZiel", p == "Rezept" and imTresor ~= nil and not state.vorrat[imTresor])
	map:SetAttribute("Suchraum", raum)
	map:SetAttribute("Kammerfund", kammerfund ~= nil and kammerfund.Parent ~= nil)
	map:SetAttribute("Ziel", ziel())
	map:SetAttribute("Gefunden", state.anzahl)
	map:SetAttribute("Zutaten", zutaten)
	map:SetAttribute("Sicherungen", state.eingesetzt)
	map:SetAttribute("Einsetzbar", state.anzahl > state.eingesetzt)
	for _, l in tagged("Alarm") do
		l.Enabled = p == "Flucht" or p == "Tor"
	end
	map:SetAttribute("Phase", p)
	map:SetAttribute("Aufgabe", taskText)
end
local function near(a, b, radius)
	if (a.Position - b.Position).Magnitude > radius then
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { map }
	params.RespectCanCollide = true
	local origin = a.Position + Vector3.new(0, 1.4, 0)
	local hit = workspace:Raycast(origin, b.Position - origin, params)
	return not hit or hit.Instance == b
end
local function ready(p)
	local c = p.Character
	return c
		and c.PrimaryPart
		and c:FindFirstChildOfClass("Humanoid")
		and c.Humanoid.Health > 0
		and not p:GetAttribute("Statue")
		and not p:GetAttribute("Versteckt")
		and not p:GetAttribute("Griff")
end
local regie = require(script.Parent.Regie).neu(map, cfg.Gefahren, ready)
-- weite: nur für Hebel, die man im Vorbeirennen zieht. Sie gehen sofort und von weiter weg
local function prompt(part, name, action, fn, weite)
	local use = Instance.new("ProximityPrompt")
	use.ObjectText = name
	use.ActionText = action
	use.MaxActivationDistance = weite or 8
	use.RequiresLineOfSight = false
	use.HoldDuration = weite and 0 or 0.18
	use.Style = Enum.ProximityPromptStyle.Custom -- gezeichnet von client/Anzeige.luau
	use.Parent = part
	use.Triggered:Connect(function(p)
		if not running() or not use.Enabled or not ready(p) then
			return
		end
		local wurzel = p.Character.PrimaryPart
		-- Wer rennt, ist beim Server schon ein Stück weiter
		if weite and (wurzel.Position - part.Position).Magnitude < weite + 7 or near(wurzel, part, 8.5) then
			fn(p, use)
		end
	end)
end
local function restore(p)
	hide.exit(p)
	local statue = statues[p]
	if statue then
		for obj, props in statue.teile do
			if obj.Parent then
				for k, v in props do
					obj[k] = v
				end
			end
		end
		if statue.wurzel.Parent then
			statue.wurzel.Anchored = false
		end
		energy[p] = cfg.Ausdauer
	end
	statues[p], rescue[p], seit[p] = nil, nil, nil
	p:SetAttribute("FreiUm", nil)
	p:SetAttribute("Statue", false)
	rettung.ende(p)
	p:SetAttribute("Schutz", workspace:GetServerTimeNow() + cfg.Freischutz)
end
local function place(p)
	local c = p.Character
	if c and c.PrimaryPart then
		c:PivotTo(spawnAt[p].CFrame)
	end
end
-- Ist der Spieler im Gebäude? Dann ist über ihm eine Decke und unter ihm ein Boden.
local function drinnen(c)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { map }
	local ort = c.PrimaryPart.Position
	return workspace:Raycast(ort, Vector3.new(0, 90, 0), params) ~= nil
		and workspace:Raycast(ort, Vector3.new(0, -60, 0), params) ~= nil
end
-- Zwischen Schwelle und Fluchtmarke fehlt absichtlich die Decke. Nur der begehbare
-- Durchgang ist davon ausgenommen: Unter dem Boden/auf dem Dach ist niemand entkommen.
local function imTorweg(ort)
	return math.abs(ort.X - outside.Position.X) < 9
		and ort.Z >= gate.Position.Z - 3
		and ort.Z < outside.Position.Z + 12
		and ort.Y > outside.Position.Y - 3
		and ort.Y < outside.Position.Y + 7
end
local draussen = {}
-- Sicherheitsnetz: Wer außerhalb der Fabrik landet, kommt nach kurzer Zeit zurück an den Start
local function zurueckholen(p, dt)
	local c = p.Character
	if
		not c
		or not c.PrimaryPart
		or not spawnAt[p]
		or (state.phase == "Tor" and imTorweg(c.PrimaryPart.Position))
		or drinnen(c)
	then
		draussen[p] = nil
		return
	end
	draussen[p] = (draussen[p] or 0) + dt
	if draussen[p] > 0.6 then
		draussen[p] = nil
		c.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
		place(p)
	end
end
local function finish(outcome)
	if not running() then
		return
	end
	local zeile = schichtzettel.schluss(state, outcome == "Sieg")
	if not flow.aktion(state, outcome == "Sieg" and "Draussen" or "Verloren") then
		return
	end
	map:SetAttribute("Schichtzettel", zeile)
	regie.stop()
	zusatz.schluss()
	if beast then
		beast:Destroy()
		beast = nil
	end
	for _, p in players:GetPlayers() do
		hide.exit(p)
		if outcome == "Sieg" then
			speicher.geschafft(p, "Fabrik", true)
		end
	end
	publish()
end
local function legeZutat(name, lage, raum)
	if state.vorrat[name] then
		return
	end
	local item = Instance.new("Part")
	item.Name = name
	item.Size = Vector3.new(2, 2.4, 1.6)
	item.CFrame = lage
	item.Anchored = true
	item.CanCollide = false
	item.Color = Color3.fromRGB(table.unpack(cfg.Farben[name]))
	item:SetAttribute("Raum", raum)
	item:AddTag("Fund")
	local label = Instance.new("SurfaceGui")
	label.Face = Enum.NormalId.Back
	label.CanvasSize = Vector2.new(300, 360)
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 0.38)
	text.Position = UDim2.fromScale(0, 0.31)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.BackgroundColor3 = Color3.fromRGB(45, 29, 20)
	text.TextColor3 = Color3.fromRGB(255, 238, 190)
	text.Text = string.upper(name)
	text.Parent = label
	label.Parent = item
	local back = label:Clone()
	back.Face = Enum.NormalId.Front
	back.Parent = item
	local border = Instance.new("Highlight")
	border.FillTransparency = 0.87
	border.OutlineColor = item.Color
	border.DepthMode = Enum.HighlightDepthMode.Occluded
	border.Parent = item
	item.Parent = map
	prompt(item, name, "Einpacken", function(_, use)
		if not flow.aktion(state, "Zutat", name) then
			return
		end
		use.Enabled = false
		-- Allein und bei der offenen Lieferung liegt eine Zutat doppelt: am normalen Platz und im Tresor
		for _, rest in tagged("Fund") do
			if rest.Name == name then
				rest:Destroy()
			end
		end
		publish()
	end)
end
local function normalerPlatz(name)
	local locations = {}
	for _, v in tagged("ZutatPlatz") do
		if v:GetAttribute("Zutat") == name then
			table.insert(locations, v)
		end
	end
	return #locations > 0 and locations[math.random(#locations)] or nil
end
local function power()
	map:SetAttribute("Strom", true)
	for _, l in tagged("Lampe") do
		-- Nach so vielen Jahren gehen nur noch wenige Lampen, jede Runde andere
		if math.random() < cfg.Lampen then
			l.Enabled = true
			l.Brightness = cfg.Stimmung.Lampe
			l.Parent.Material = Enum.Material.Neon
		end
	end
	for _, b in tagged("Band") do
		b.AssemblyLinearVelocity = Vector3.new(6, 0, 0)
	end
	local fach = tresor.fuelle(cfg.Zutaten, function(name, lage)
		legeZutat(name, lage, "Büro")
		publish()
	end)
	local offen = besonderheit.ist("Lieferung")
	imTresor = not solo and not offen and fach or nil
	for _, name in cfg.Zutaten do
		if name == imTresor then
			continue
		end
		local platz = assert(normalerPlatz(name), "Kein Zutatenplatz für " .. name)
		local raum = fundorte.raum(map, platz)
		legeZutat(name, platz.CFrame, raum)
		if offen and name == (fach or cfg.Zutaten[1]) then
			lieferung = { name = name, raum = raum }
		end
	end
end
-- Verloren ist erst, wenn alle Statuen sind und niemand mehr ein Leben übrig hat
local function checkLoss()
	if not running() then
		return
	end
	for _, p in players:GetPlayers() do
		if not p:GetAttribute("Statue") or p:GetAttribute("Leben") > 1 then
			return
		end
	end
	for _, p in players:GetPlayers() do
		p:SetAttribute("Leben", 0)
	end
	finish("Verloren")
end
-- Statuen kommen von selbst wieder frei, das kostet ein Leben. Rettet einen ein Freund, kostet es keins.
-- Sind alle gefangen, geht es schon nach wenigen Sekunden am Eingang weiter
local function tickStatuen()
	local jetzt, alle = os.clock(), true
	for _, p in players:GetPlayers() do
		alle = alle and statues[p] ~= nil
	end
	alleSeit = alle and (alleSeit or jetzt) or nil
	for _, p in players:GetPlayers() do
		if not statues[p] then
			continue
		end
		local um = p:GetAttribute("Leben") > 1 and seit[p] + cfg.Selbstfrei or nil
		if um and alle then
			um = math.min(um, alleSeit + cfg.AlleStatuen)
		end
		-- Dauert es länger, weil gerade ein Freund hilft, nimmt ihm das nichts weg
		if um and jetzt >= um and not rescue[p] then
			p:SetAttribute("Leben", p:GetAttribute("Leben") - 1)
			restore(p)
			if alle then
				place(p)
			end
		else
			local frei = um and workspace:GetServerTimeNow() + um - jetzt
			local alt = p:GetAttribute("FreiUm")
			if not frei or not alt or math.abs(frei - alt) > 0.3 then
				p:SetAttribute("FreiUm", frei)
			end
		end
	end
end
local function sockel()
	for i = 1, cfg.Gruppe.Sicherungen[#cfg.Gruppe.Sicherungen] do
		local s = box.Parent:FindFirstChild("Sockel" .. i)
		if s then
			s.Transparency = i > ziel() and 1 or 0
		end
	end
end
local function raeumeSicherungen()
	for _, rest in tagged("Fund") do
		if rest.Name == "Sicherung" then
			rest:Destroy()
		end
	end
end
-- Jemand ist gegangen: weniger Aufgaben, und wer allein übrig bleibt, spielt allein weiter
local function weniger()
	local liste = players:GetPlayers()
	if not running() or #liste == 0 then
		return
	end
	monster.anpassen(#liste)
	if state.phase == "Ankommen" or state.phase == "Strom" then
		state.config.Ziel = gruppe.weniger(cfg, #liste, ziel(), state.anzahl, state.eingesetzt)
		sockel()
		if state.anzahl == ziel() then
			raeumeSicherungen()
		end
	end
	if #liste == 1 and not solo then
		solo = true
		map:SetAttribute("Solo", true)
		if state.phase == "Rezept" and imTresor and not state.vorrat[imTresor] then
			-- Ein Freund ist gegangen, nachdem das Zweier-Rezept gezogen wurde. Wie bei
			-- einem Solostart gibt es dieselbe Zutat zusätzlich am normalen Fundort.
			local platz = normalerPlatz(imTresor)
			if platz then
				legeZutat(imTresor, platz.CFrame, fundorte.raum(map, platz))
				imTresor = nil
			end
		end
		local p = liste[1]
		if statues[p] then
			rettung.ende(p)
			rescue[p] = nil
			p:SetAttribute("Leben", math.max(2, p:GetAttribute("Leben"))) -- niemand kann mehr helfen
		end
	end
	publish()
end
-- Nur den Körper einfrieren. Fangnummer, Ursache, Hilfe und Zeit gehören zum Spieler
-- und bleiben dieselben, auch wenn Roblox nach „Charakter zurücksetzen“ den Körper ersetzt.
local function alsStatue(p, c, wurzel, lage)
	local teile = {}
	statues[p] = { teile = teile, wurzel = wurzel, lage = lage }
	wurzel.Anchored = true
	for _, v in c:GetDescendants() do
		if v:IsA("BasePart") and v.Transparency < 1 then
			local props = { Color = v.Color, Material = v.Material }
			if v:IsA("MeshPart") then
				props.TextureID = v.TextureID
				v.TextureID = ""
			end
			teile[v] = props
			v.Color = Color3.fromRGB(88, 42, 22)
			v.Material = Enum.Material.SmoothPlastic
		elseif v:IsA("Decal") then
			teile[v] = { Transparency = v.Transparency }
			v.Transparency = 1
		elseif v:IsA("Shirt") then
			teile[v] = { ShirtTemplate = v.ShirtTemplate }
			v.ShirtTemplate = ""
		elseif v:IsA("Pants") then
			teile[v] = { PantsTemplate = v.PantsTemplate }
			v.PantsTemplate = ""
		elseif v:IsA("SpecialMesh") then
			teile[v] = { TextureId = v.TextureId }
			v.TextureId = ""
		end
	end
end
local catch
-- sofort: ohne die Chance, sich loszureißen
function catch(p, cause, sofort)
	if not ready(p) or not running() then
		return
	end
	-- Beim ersten Mal kann man sich noch losreißen
	if not sofort and zusatz.faengt(p, cause, function()
		catch(p, cause, true)
	end) then
		return
	end
	zusatz.gefangen(p)
	local c = p.Character
	alsStatue(p, c, c.PrimaryPart, c:GetPivot())
	p:SetAttribute("Grund", cause or "Sicht")
	p:SetAttribute("TippBis", workspace:GetServerTimeNow() + cfg.Gefahren.Tippdauer)
	rettung.neu(p)
	p:SetAttribute("Statue", true)
	seit[p] = seit[p] or os.clock()
	-- Alan geht erst einmal weg, damit Freunde helfen können
	local alan = beast and beast.PrimaryPart
	if alan and (alan.Position - c.PrimaryPart.Position).Magnitude < 40 then
		monster.geh(c.PrimaryPart.Position, cfg.Abzug)
	end
	checkLoss()
end
local function spawnMonster(start)
	local id = round
	beast = monster.start(
		start or tagged("MonsterStart")[1],
		tagged("MonsterWeg"),
		function()
			return round == id and running()
		end,
		catch,
		function(p, cause) -- aus dem Spind ziehen
			hide.exit(p)
			catch(p, cause or "Spind")
		end,
		function()
			return state.phase
		end,
		key.Position
	)
end
local function wake()
	-- Nach dem ersten Fund ist die Suche schon aktiv. Während der Welle
	-- bleibt die alte Modellreferenz gesetzt, die Rückkehr gehört der Regie.
	if beast or not running() then
		return
	end
	if flow.aktion(state, "Wecken") then
		publish()
	end
	spawnMonster()
	-- Er streift zuerst weit weg vom Eingang
	monster.geh(tagged("SpielerStart")[1].Position, cfg.Anlauf)
end
local function reset(p)
	for _, a in { "GeistPause", "DunkelBis", "TippBis", "Grund" } do
		p:SetAttribute(a, nil)
	end
	restore(p)
	place(p)
	energy[p] = cfg.Ausdauer
	p:SetAttribute("Leben", cfg.Leben)
	p:SetAttribute("Lampe", false)
	p:SetAttribute("Tempo", "Schritt")
	p:SetAttribute("Rennwunsch", false)
	zusatz.zurueck(p)
end
local function begin()
	table.clear(held)
	round += 1
	map:SetAttribute("Herausforderung", nachrunde.ergebnis())
	weckenAb = os.clock() + cfg.Ruhe
	map:SetAttribute("ErsterFund", nil)
	map:SetAttribute("Schichtzettel", nil)
	map:SetAttribute("Lieferschein", nil)
	imTresor, lieferung = nil, nil
	schichtzettel.runde()
	map:SetAttribute("Besonderheit", besonderheit.ziehe())
	regie.begin()
	map:SetAttribute("Runde", round)
	map:SetAttribute("Strom", false)
	local spots, kammer = tagged("SicherungPlatz"), tagged("Kammerplatz")[1]
	local anzahl = #players:GetPlayers()
	-- Eigene Kopie der Regeln: Das Ziel kann sich in der Runde ändern
	local regeln = table.clone(cfg)
	regeln.Ziel = math.min(gruppe.fuer(cfg, anzahl).Ziel, #spots + (kammer and 1 or 0))
	state = flow.neu(regeln)
	monster.anpassen(anzahl)
	openGate(false)
	showKey(false)
	kettle:SetAttribute("Bereit", false)
	map:SetAttribute("GussBis", 0)
	solo = anzahl == 1
	map:SetAttribute("Solo", solo)
	for _, p in players:GetPlayers() do
		reset(p)
	end
	for _, l in tagged("Lampe") do
		l.Enabled = false
		l.Parent.Material = Enum.Material.Metal
	end
	for _, b in tagged("Band") do
		b.AssemblyLinearVelocity = Vector3.zero
	end
	for _, v in lamps do
		v.Transparency = 0
		v.Schimmer.Enabled = true
		v.ProximityPrompt.Enabled = true
	end
	sockel()
	for i = 1, ziel() do
		box.Parent["Sockel" .. i].Color = Color3.fromRGB(30, 29, 28)
		box.Parent["Sockel" .. i].Material = Enum.Material.Metal
	end
	for _, v in tagged("Fund") do
		v:Destroy()
	end
	local points
	points, letzterEingang = fundorte.sicherungen(map, spots, kammer, ziel(), solo, letzterEingang)
	kammerfund = nil
	local id = round
	for _, point in points do
		local fuse = Instance.new("Part")
		fuse.Name = "Sicherung"
		fuse.Shape = Enum.PartType.Cylinder
		fuse.Size = Vector3.new(2, 0.95, 0.95)
		fuse.CFrame = point.CFrame * CFrame.Angles(0, 0, math.pi / 2)
		fuse.Color = Color3.fromRGB(255, 187, 62)
		fuse.Anchored = true
		fuse.CanCollide = false
		fuse:SetAttribute("Raum", fundorte.raum(map, point))
		fuse:AddTag("Fund")
		fuse.Parent = map
		kammerfund = point == kammer and fuse or kammerfund
		prompt(fuse, "Sicherung", "Mitnehmen", function(_, use)
			if round ~= id or not fuse.Parent or not flow.aktion(state, "Finden") then
				return
			end
			local ort = fuse.Position
			use.Enabled = false
			fuse:Destroy()
			if state.anzahl == 1 then
				map:SetAttribute("ErsterFund", workspace:GetServerTimeNow())
			end
			if state.anzahl >= cfg.Weckfund or os.clock() >= weckenAb then
				wake()
			end
			if state.anzahl == ziel() then
				raeumeSicherungen()
			end
			if beast and beast.Parent then
				monster.laerm(ort)
			end
			publish()
		end)
	end
	zusatz.runde()
	publish()
	task.delay(math.max(0, weckenAb - os.clock()), function()
		if id == round then
			wake()
		end
	end)
end
local function join(p)
	local occupied = {}
	for _, point in spawnAt do
		occupied[point] = true
	end
	spawnAt[p] = starts[1]
	for _, point in starts do
		if not occupied[point] then
			spawnAt[p] = point
			break
		end
	end
	if #players:GetPlayers() > 1 then
		solo = false
		map:SetAttribute("Solo", false)
	end
	-- Wer mittendrin dazukommt, hat der Herausforderung nicht zugestimmt: Ab jetzt ist es eine normale Nacht
	if map:GetAttribute("Herausforderung") == "an" and not nachrunde.dafuer(p) then
		map:SetAttribute("Herausforderung", nil)
	end
	monster.anpassen(#players:GetPlayers())
	reset(p)
	local function spawned(c)
		local wurzel = c:WaitForChild("HumanoidRootPart")
		if not p.Parent or p.Character ~= c then
			return
		end
		hide.exit(p)
		local statue = statues[p]
		if statue then
			if statue.wurzel ~= wurzel then
				c:PivotTo(statue.lage)
				alsStatue(p, c, wurzel, statue.lage)
			end
		else
			place(p)
		end
	end
	p.CharacterAdded:Connect(spawned)
	if p.Character then
		task.spawn(spawned, p.Character)
	end
end
local function tickPlayer(p, dt)
	local c = p.Character
	if not c or not c.PrimaryPart or not c:FindFirstChild("Humanoid") or not energy[p] then
		return
	end
	if statues[p] and running() and not solo then
		local helper
		for _, q in players:GetPlayers() do
			if ready(q) and near(q.Character.PrimaryPart, c.PrimaryPart, 6) then
				helper = q
				break
			end
		end
		rescue[p] = helper
		if rettung.schritt(p, dt, helper ~= nil) then
			schichtzettel.zaehle("Rettungen")
			restore(p)
		end
	end
	local flucht = state.phase == "Flucht" or state.phase == "Tor"
	local rennt = p:GetAttribute("Tempo") == "Rennen"
		and ready(p)
		and c.PrimaryPart.AssemblyLinearVelocity.Magnitude > 3
	energy[p] = Lauf.kraft(cfg, energy[p], dt, rennt, flucht)
	local mode = Lauf.tempo(cfg, p:GetAttribute("Tempo"), p:GetAttribute("Rennwunsch"), energy[p])
	p:SetAttribute("Tempo", mode)
	c.Humanoid.WalkSpeed = cfg[mode]
	p:SetAttribute("Kraft", math.floor(energy[p] / cfg.Ausdauer * 100))
end
local M = {}
function M.start()
	zusatz.start({
		map = map,
		prompt = prompt,
		bereit = ready,
		kessel = kettle,
		nah = near,
		-- Losgerissen: Der Schreck gibt volle Kraft
		renne = function(p)
			energy[p] = cfg.Ausdauer
			p:SetAttribute("Rennwunsch", true)
			p:SetAttribute("Tempo", "Rennen")
		end,
	})
	for _, v in lamps do
		-- Ein schwacher Schein, damit man sie im Dunkeln findet
		local schimmer = Instance.new("PointLight")
		schimmer.Name = "Schimmer"
		schimmer.Color = Color3.fromRGB(255, 190, 110)
		schimmer.Brightness = 0.5
		schimmer.Range = 7
		schimmer.Parent = v
		prompt(v, "Taschenlampe", "Nehmen", function(p, use)
			if p:GetAttribute("Lampe") then
				return
			end
			held[p] = v
			p:SetAttribute("Lampe", true)
			use.Enabled = false
			v.Transparency = 1
			v.Schimmer.Enabled = false
		end)
	end
	for _, v in tagged("Versteck") do
		prompt(v, "Spind", "Verstecken", function(p)
			if p.Character.PrimaryPart.Position.Z > v.Position.Z + 1.8 then
				hide.enter(p, v)
			end
		end)
	end
	prompt(box, "Sicherungskasten", "Einsetzen", function()
		if not flow.aktion(state, "Einsetzen") then
			return
		end
		wake()
		local socket = box.Parent["Sockel" .. state.eingesetzt]
		socket.Color = Color3.fromRGB(227, 171, 80)
		socket.Material = Enum.Material.Neon
		monster.laerm(box.Position)
		if state.phase == "Rezept" then
			power()
		end
		publish()
	end)
	prompt(kettle, "Kessel 13", "Zutaten einfüllen", function(p)
		if p.Character.PrimaryPart.Position.Y < 14 then
			return
		elseif not flow.aktion(state, "Giessen") then
			spieluhr.ziehe(p, state.phase)
			return
		end
		spieluhr.gegossen()
		local id = round
		monster.laerm(kettle.Position)
		local dauer = besonderheit.ist("Guss") and cfg.Besonderheit.Kuehlzeit or cfg.Kuehlzeit
		map:SetAttribute("GussBis", workspace:GetServerTimeNow() + dauer)
		publish()
		task.delay(dauer, function()
			if id == round and flow.aktion(state, "Gekuehlt") then
				showKey(true)
				publish()
			end
		end)
	end)
	prompt(key, "Goldener Schlüssel", "Nehmen", function()
		if flow.aktion(state, "Nehmen") then
			regie.flucht()
			if not beast or not beast.Parent then
				spawnMonster()
			end
			showKey(false)
			publish()
		end
	end)
	local function toroffen()
		if flow.aktion(state, "Oeffnen") then
			openGate(true)
			publish()
		end
	end
	-- Beim Kurbeln hebt sich das Tor ein Stück. Hindurch kommt man erst ganz am Ende
	local function torheben(anteil)
		for _, v in gateParts do
			v.CFrame = homes[v] + Vector3.new(0, anteil * cfg.Duo.Kurbel.Hub, 0)
		end
	end
	prompt(gate, "Haupttor", "Aufschließen", function()
		if state.phase == "Flucht" and kurbeln.beginne(torheben, toroffen) then
			publish()
		else
			toroffen()
		end
	end)
	input.OnServerEvent:Connect(function(p, command, value)
		if command == "Klopfen" then
			if running() and not solo and statues[p] then
				rettung.klopfen(p, value)
			end
			return
		elseif zusatz.befehl(p, command, value) then
			return
		elseif command == "Licht" then
			regie.ziel(p, value)
		elseif command == "Raus" then
			hide.exit(p)
		elseif command == "Schritt" or command == "Schleichen" or command == "Rennen" then
			-- Der Wunsch bleibt, auch wenn die Puste gerade fehlt: Dann geht es gleich von selbst weiter
			p:SetAttribute("Rennwunsch", command == "Rennen")
			if command == "Rennen" and (energy[p] or 0) <= 1 then
				command = "Schritt"
			end
			p:SetAttribute("Tempo", command)
			-- Sofort und nicht erst beim nächsten Takt der Runde
			local mensch = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if mensch and energy[p] then
				mensch.WalkSpeed = cfg[command]
			end
		end
	end)
	players.PlayerAdded:Connect(join)
	players.PlayerRemoving:Connect(function(p)
		if held[p] then
			held[p].Transparency = 0
			held[p].Schimmer.Enabled = true
			held[p].ProximityPrompt.Enabled = true
			held[p] = nil
		end
		zusatz.weg(p)
		hide.exit(p)
		statues[p], rescue[p], spawnAt[p], energy[p], seit[p] = nil, nil, nil, nil, nil
		draussen[p] = nil
		task.defer(function()
			weniger()
			checkLoss()
		end)
	end)
	for _, p in players:GetPlayers() do
		join(p)
	end
	while true do
		repeat
			task.wait(0.2)
		until #players:GetPlayers() > 0
		vorspann.zeigen(input, reset)
		if #players:GetPlayers() == 0 then
			continue
		end
		begin()
		while running() do
			local dt = task.wait(0.15)
			if not running() then
				break
			end
			-- Erst die Ereignisse, dann Welle und Geist: Beide sehen, ob der andere gerade dran ist
			zusatz.schritt(dt, beast, state.phase)
			regie.tick(dt, state.phase, beast, catch, spawnMonster)
			if not running() then
				break
			end
			tickStatuen()
			for _, p in players:GetPlayers() do
				-- Der Spind schmilzt nicht weiter, solange Alan davor lauscht
				hide.tick(p, dt, map:GetAttribute("Welle") ~= nil or p:GetAttribute("Lauscht") == true)
				tickPlayer(p, dt)
				zurueckholen(p, dt)
				if
					state.phase == "Tor"
					and ready(p)
					and imTorweg(p.Character.PrimaryPart.Position)
					and p.Character.PrimaryPart.Position.Z > gate.Position.Z + 1.5
				then
					finish("Sieg")
					break
				end
			end
			if #players:GetPlayers() == 0 then
				finish("Verloren")
			end
		end
		nachrunde.warten(cfg.Pause)
	end
end
return M
