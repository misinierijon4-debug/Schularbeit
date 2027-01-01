-- Roblox-Standardprompts (Kirmes und Schule) sind keine Karten-TextLabels.
-- Übersetzt auf dem einzelnen Client, einschließlich späterer Serveränderungen:
-- z.B. "Öffnen" -> "Schließen", oder neu erschienene Kreide.
local M = {}

function M.binde(karte, me, uebersetze)
	local texte = setmetatable({}, { __mode = "k" })
	local function anmelden(o)
		if not o:IsA("ProximityPrompt") or texte[o] then
			return
		end
		local felder = {}
		texte[o] = felder
		for _, feld in { "ObjectText", "ActionText" } do
			local daten = { quelle = o[feld], zuletzt = o[feld] }
			felder[feld] = daten
			local function zeigen()
				-- Auch bei verzögerten Roblox-Signalen niemals den eigenen
				-- französischen Text als neues deutsches Original übernehmen.
				if o[feld] ~= daten.zuletzt then
					daten.quelle = o[feld]
				end
				local text = me:GetAttribute("Sprache") == "fr" and uebersetze(daten.quelle) or daten.quelle
				daten.zuletzt = text
				if o[feld] ~= text then
					o[feld] = text
				end
			end
			daten.zeigen = zeigen
			o:GetPropertyChangedSignal(feld):Connect(zeigen)
			zeigen()
		end
	end
	karte.DescendantAdded:Connect(anmelden)
	for _, o in karte:GetDescendants() do
		anmelden(o)
	end
	me:GetAttributeChangedSignal("Sprache"):Connect(function()
		for o, felder in texte do
			if o:IsDescendantOf(karte) then
				for _, daten in felder do
					daten.zeigen()
				end
			else
				texte[o] = nil
			end
		end
	end)
end

return M
