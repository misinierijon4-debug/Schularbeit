-- Holt die 3D-Teile der Karte aus dem Roblox-Konto und tauscht sie gegen die einfachen Ersatzteile.
-- Klappt das nicht oder fehlt ein Teil, bleibt an der Stelle das Ersatzteil stehen.
-- Hochgeladene Dateien aus modelle_fabrik/, 0 = noch nicht hochgeladen
local MODELLE = {
	92884062319673, -- Fabrikteile.glb
	0, -- Museumsteile.glb
}
local M = {}
function M.einrichten(karte, vorlagen)
	local teile = {}
	for _, v in vorlagen and vorlagen:GetDescendants() or {} do
		if v:IsA("MeshPart") then
			-- Studio hängt beim Import manchmal etwas an den Namen an
			local name = string.match(v.Name, "^%a+") or v.Name
			teile[name] = teile[name] or v
		end
	end
	local anzahl = 0
	for _, gruppe in karte:GetDescendants() do
		local name = gruppe:IsA("Model") and gruppe:GetAttribute("Bauteil")
		local platz = name and teile[name] and gruppe:FindFirstChild("Platz")
		if not platz then
			continue
		end
		local neu = teile[name]:Clone()
		neu.Size = platz.Size
		neu.CFrame = platz.CFrame
		neu.Anchored = true
		neu.CanCollide = false
		neu.CanTouch = false
		neu.CanQuery = false
		for _, p in gruppe:GetChildren() do
			if p.CanCollide then
				p.Transparency = 1 -- bleibt als unsichtbares Hindernis
				p.CastShadow = false
			else
				p:Destroy()
			end
		end
		neu.Parent = gruppe
		anzahl += 1
	end
	return anzahl
end
local function hole(karte, nummer)
	for versuch = 1, 3 do
		local ok, ergebnis = pcall(function()
			return game:GetService("InsertService"):LoadAsset(nummer)
		end)
		if ok then
			return M.einrichten(karte, ergebnis)
		end
		warn(`Fabrikteile laden nicht (Versuch {versuch}): {ergebnis}`)
		task.wait(1)
	end
	return 0
end
function M.laden(karte)
	local anzahl = 0
	for _, nummer in MODELLE do
		if nummer ~= 0 then
			anzahl += hole(karte, nummer)
		end
	end
	return anzahl
end
return M
