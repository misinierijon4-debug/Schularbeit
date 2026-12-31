-- Verbindet die Zusatzregeln mit dem Bildschirm. init.client.luau ruft nur diese Datei auf.
-- Neue Regel: Datei anlegen und in TEILE eintragen. Jede Datei hat neu(k) und liefert, was sie braucht:
-- schritt(dt, kamera, an), beben() in Studs, licht() als Faktor, erlaubt(tag) für Knöpfe an Gegenständen
local TEILE = { "Ereignisse", "Luft", "Dosen", "Batterie", "Rufe", "Halten", "Tresor", "Kurbeln", "Zettel" }
local M = {}
function M.neu(k)
	k.anzeige = require(script.Parent:WaitForChild("Zusatzanzeige")).neu(k.bau, k.gui, k.flaeche)
	k.ereignis = game:GetService("ReplicatedStorage"):WaitForChild("Ereignis")
	k.duo = game:GetService("ReplicatedStorage"):WaitForChild("Duo")
	local teile = {}
	for _, name in TEILE do
		table.insert(teile, require(script.Parent:WaitForChild(name)).neu(k))
	end
	local api = {}
	-- Liefert, wie hell die Taschenlampe noch ist (1 = voll)
	function api.schritt(dt, kamera, an)
		k.anzeige.schritt(dt)
		local licht = 1
		for _, teil in teile do
			if teil.schritt then
				teil.schritt(dt, kamera, an)
			end
			if teil.licht then
				licht *= teil.licht()
			end
		end
		return licht
	end
	function api.beben()
		local staerke = 0
		for _, teil in teile do
			staerke = math.max(staerke, teil.beben and teil.beben() or 0)
		end
		return staerke
	end
	function api.erlaubt(tag)
		for _, teil in teile do
			if teil.erlaubt and not teil.erlaubt(tag) then
				return false
			end
		end
		return true
	end
	return api
end
return M
