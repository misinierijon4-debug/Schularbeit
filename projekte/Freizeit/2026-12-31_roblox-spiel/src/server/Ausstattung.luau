-- Holt die 3D-Teile der Karte aus dem Roblox-Konto und tauscht sie gegen die einfachen Ersatzteile.
-- Klappt das nicht oder fehlt ein Teil, bleibt an der Stelle das Ersatzteil stehen.
-- Jede GLB-Datei ist ein eigenes Modell. Neue Dateien bekommen hier eine eigene Zeile.
local MODELLE = {
	92884062319673, -- modelle_fabrik/Fabrikteile.glb
	72393836301042, -- modelle_fabrik/Raumteile.glb
	0, -- modelle_fabrik/Museumsteile.glb, 0 = noch nicht hochgeladen
}
local M = {}
local function setze(vorlage, platz, ziel)
	local neu = vorlage:Clone()
	neu.Size = platz.Size
	neu.CFrame = platz.CFrame
	neu.Anchored = true
	neu.CanCollide = false
	neu.CanTouch = false
	neu.CanQuery = false
	neu.Parent = ziel
	return neu
end
-- Gruppe: mehrere Ersatzteile und ein unsichtbarer „Platz“ mit Größe und Lage
local function gruppeTauschen(gruppe, vorlage)
	local platz = gruppe:FindFirstChild("Platz")
	if not platz then
		return false
	end
	local neu = setze(vorlage, platz, nil)
	for _, p in gruppe:GetChildren() do
		if p.CanCollide then
			p.Transparency = 1 -- bleibt als unsichtbares Hindernis
			p.CastShadow = false
		else
			p:Destroy()
		end
	end
	neu.Parent = gruppe
	return true
end
-- Einzelteil: Das 3D-Teil hat genau dessen Größe und Lage
local function teilTauschen(teil, vorlage)
	local gebraucht = teil.CanCollide or #teil:GetTags() > 0
	gebraucht = gebraucht or (teil.Parent:IsA("Model") and teil.Parent.PrimaryPart == teil)
	if not gebraucht then
		setze(vorlage, teil, teil.Parent)
		teil:Destroy()
		return
	end
	for _, p in teil:GetChildren() do
		if p:IsA("BasePart") then
			p:Destroy()
		end
	end
	local neu = setze(vorlage, teil, teil)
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
end
function M.einrichten(karte, vorlagen)
	local teile = {}
	for _, v in vorlagen and vorlagen:GetDescendants() or {} do
		if v:IsA("MeshPart") then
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
		if v:IsA("BasePart") then
			teilTauschen(v, vorlage)
			anzahl += 1
		elseif gruppeTauschen(v, vorlage) then
			anzahl += 1
		end
	end
	return anzahl
end
local function holen(nummer)
	for versuch = 1, 3 do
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
function M.laden(karte)
	local anzahl = 0
	for _, nummer in MODELLE do
		if nummer ~= 0 then
			anzahl += M.einrichten(karte, holen(nummer))
		end
	end
	return anzahl
end
return M
