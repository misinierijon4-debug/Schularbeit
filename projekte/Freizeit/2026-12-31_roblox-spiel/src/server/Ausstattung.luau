-- Holt die 3D-Teile der Karte aus dem Roblox-Konto und tauscht sie gegen die einfachen Ersatzteile.
-- Klappt das nicht oder fehlt ein Teil, bleibt an der Stelle das Ersatzteil stehen.
-- Jede GLB-Datei ist ein eigenes Modell. Neue Dateien bekommen hier eine eigene Zeile.
local MODELLE = {
	92884062319673, -- modelle_fabrik/Fabrikteile.glb
	72393836301042, -- modelle_fabrik/Raumteile.glb
	76757535549671, -- modelle_fabrik/Museumsteile.glb
}
local KIRMES_MODELLE = {
	122754233720534, -- modelle_kirmes/Autoscooter.glb
	126333840751848, -- modelle_kirmes/Pferde.glb
	129716347680254, -- modelle_kirmes/Masken.glb
	139795088776760, -- modelle_kirmes/Karussellbau.glb
	120589025922427, -- modelle_kirmes/Karussellmitte.glb
	106539757831687, -- modelle_kirmes/Karusselldach.glb
	113521835955665, -- modelle_kirmes/Platzboden.glb
	95076816343592, -- modelle_kirmes/Platzsachen.glb
	117197035798752, -- modelle_kirmes/Bausatz.glb
	140358019377209, -- modelle_kirmes/Puppen.glb
	87783897922803, -- modelle_kirmes/Tafeln.glb
	92272694031064, -- modelle_kirmes/Haupttor.glb
	87361302562472, -- modelle_kirmes/Kasse.glb
	71289896422318, -- modelle_kirmes/Riesenrad.glb
	125949781574557, -- modelle_kirmes/Geisterbahn.glb
	75304101179155, -- modelle_kirmes/Spiegelkabinett.glb
	112108165373514, -- modelle_kirmes/Budengasse.glb
	137611033202260, -- modelle_kirmes/Zirkuszelt.glb
	135189872372176, -- modelle_kirmes/Wagenburg.glb
}
local NACHSITZEN_MODELLE = {
	111220464682286, -- modelle_nachsitzen/Schulteile.glb
	87224050351441, -- modelle_nachsitzen/Detailteile.glb
}
local M = {}
local function setze(vorlage, platz, ziel)
	-- Erst das neue Bauteil vollständig vorbereiten. Ein fehlender Clone oder
	-- ein Enginefehler darf nie die sichtbare Ersatzgeometrie löschen.
	local neu
	local ok = pcall(function()
		neu = vorlage:Clone()
		assert(neu and neu:IsA("MeshPart"), "Mesh nicht klonbar")
		for _, d in neu:GetDescendants() do
			if d:IsA("LuaSourceContainer") then
				d:Destroy() -- importierte Geometrie ist keine ausführbare Spielskript-Vorlage
			end
		end
		neu.Size = platz.Size
		-- Roblox dreht die Geometrie beim Hochladen um 180 Grad (am 01.01.2027 mit Strahlen an allen Teilen nachgemessen)
		neu.CFrame = platz.CFrame * CFrame.Angles(0, math.pi, 0)
		-- Bewegliche Kirmesgruppen drehen sich beim Client bereits, wenn das Mesh
		-- später eintrifft. Er braucht die unveränderte serverseitige Ruhelage.
		neu:SetAttribute("BauteilRuhe", neu.CFrame)
		neu.Anchored = true
		neu.CanCollide = false
		neu.CanTouch = false
		neu.CanQuery = false
		neu.Parent = ziel
	end)
	if not ok then
		if neu then
			neu:Destroy()
		end
		return nil
	end
	return neu
end
-- Gruppe: mehrere Ersatzteile und ein unsichtbarer „Platz“ mit Größe und Lage
local function gruppeTauschen(gruppe, vorlage)
	local platz = gruppe:FindFirstChild("Platz")
	if not platz or not platz:IsA("BasePart") then
		return false
	end
	local kinder = gruppe:GetChildren()
	if not setze(vorlage, platz, gruppe) then
		return false
	end
	for _, p in kinder do
		if p:IsA("BasePart") then
			if p.CanCollide then
				p.Transparency = 1 -- bleibt als unsichtbares Hindernis
				p.CastShadow = false
			elseif p ~= platz then -- „Platz“ bleibt: Masken und Anzeigen richten sich danach
				p:Destroy()
			end
		end
	end
	return true
end
-- Einzelteil: Das 3D-Teil hat genau dessen Größe und Lage
local function teilTauschen(teil, vorlage)
	local gebraucht = teil.CanCollide or #teil:GetTags() > 0
	gebraucht = gebraucht or (teil.Parent:IsA("Model") and teil.Parent.PrimaryPart == teil)
	local kinder = teil:GetChildren()
	local neu = setze(vorlage, teil, if gebraucht then teil else teil.Parent)
	if not neu then
		return false
	end
	if not gebraucht then
		teil:Destroy()
		return true
	end
	for _, p in kinder do
		if p:IsA("BasePart") then
			p:Destroy()
		end
	end
	teil.Transparency = 1
	teil.CastShadow = false
	-- Die Tafeln wandern mit dem Band, das 3D-Teil hängt über die vorbereitete Naht daran
	local naht = teil:FindFirstChildOfClass("WeldConstraint")
	if naht then
		naht.Part0 = teil
		naht.Part1 = neu
		neu.Massless = true
		neu.Anchored = false
	end
	return true
end
local function hatMeshUri(v)
	local function belegt(uri)
		return type(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0"
	end
	if belegt(v.MeshId) then
		return true
	end
	-- Moderne Content-URIs gelten ebenso. Objekt-Content (EditableMesh)
	-- repliziert aktuell nicht als brauchbares Mesh vom Server.
	local ok, uri = pcall(function()
		return v.MeshContent.Uri
	end)
	return ok and belegt(uri)
end

function M.einrichten(karte, vorlagen)
	local teile = {}
	for _, v in vorlagen and vorlagen:GetDescendants() or {} do
		if v:IsA("MeshPart") and v.Archivable ~= false and v.Transparency < 1 and hatMeshUri(v) then
			-- Ohne eine Mesh-URI ist der Import keine brauchbare, zum Client
			-- replizierbare Geometrie. In diesem Fall bleibt der Platzhalter sichtbar.
			-- Studio hängt beim Import manchmal etwas an den Namen an
			local name = string.match(v.Name, "^%a+") or v.Name
			teile[name] = teile[name] or v
		end
	end
	-- Erst sammeln, dann tauschen, weil dabei Ersatzteile verschwinden
	local stellen = {}
	for _, v in karte:GetDescendants() do
		local vorlage = teile[v:GetAttribute("Bauteil")]
		if vorlage then
			table.insert(stellen, { v, vorlage })
		end
	end
	local anzahl = 0
	for _, s in stellen do
		local v, vorlage = table.unpack(s)
		-- Ein defekter oder inzwischen entfernter Einzelplatz darf die anderen
		-- Bauteile derselben Datei nicht am Import hindern.
		local ok, ersetzt = pcall(function()
			if v:IsA("BasePart") then
				return teilTauschen(v, vorlage)
			end
			return gruppeTauschen(v, vorlage)
		end)
		if ok and ersetzt then
			anzahl += 1
		end
	end
	return anzahl
end
local function nochDa(karte)
	local ok, aktiv = pcall(function()
		return karte ~= nil and karte.Parent ~= nil
	end)
	return ok and aktiv
end
local function holen(karte, nummer)
	for versuch = 1, 3 do
		if not nochDa(karte) then
			return nil
		end
		local ok, ergebnis = pcall(function()
			return game:GetService("InsertService"):LoadAsset(nummer)
		end)
		if ok then
			return ergebnis
		end
		warn(`Modell {nummer} lädt nicht (Versuch {versuch}): {ergebnis}`)
		task.wait(1)
	end
	return nil
end
local function importiere(karte, nummer)
	if nummer == 0 then
		return 0
	end
	local vorlagen = holen(karte, nummer)
	if not vorlagen then
		return 0
	end
	local ok, zahl = pcall(function()
		-- LoadAsset darf nach dem Nachtwechsel zurückkehren.
		return if nochDa(karte) then M.einrichten(karte, vorlagen) else 0
	end)
	vorlagen:Destroy() -- es werden ausschließlich einzelne unabhängige Meshes geklont
	if not ok then
		warn("Bauteil-Import abgebrochen: " .. tostring(zahl))
		return 0
	end
	return zahl
end
function M.laden(karte)
	if not nochDa(karte) then
		return 0
	end
	local liste = if karte and karte.Name == "Kirmes"
		then KIRMES_MODELLE
		elseif karte and karte.Name == "Nachsitzen" then NACHSITZEN_MODELLE
		else MODELLE
	local anzahl = 0
	if #liste > 4 then
		-- Große Karten (Kirmes) parallel laden, damit alle 3D-Teile sofort erscheinen
		local offen = #liste
		for _, nummer in liste do
			task.spawn(function()
				anzahl += importiere(karte, nummer)
				offen -= 1
			end)
		end
		local seit = os.clock()
		while offen > 0 and os.clock() - seit < 20 do
			task.wait(0.1)
		end
		return anzahl
	end
	for _, nummer in liste do
		anzahl += importiere(karte, nummer)
	end
	return anzahl
end
return M
