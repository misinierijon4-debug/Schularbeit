-- Verbindet die Zusatzregeln mit dem Bildschirm. init.client.luau ruft nur diese Datei auf.
-- Neue Regel: Datei anlegen und in TEILE eintragen. Jede Datei hat neu(k) und liefert, was sie braucht:
-- schritt(dt, kamera, an), beben() in Studs, versatz() der Kamera, licht() als Faktor, erlaubt(tag) für Knöpfe an Gegenständen
local TEILE = {
	"Ereignisse",
	"Rohrruf",
	"Luft",
	"Dosen",
	"Spieluhr",
	"Batterie",
	"Rufe",
	"Halten",
	"Flucht",
	"Herz",
	"Warnring",
	"Tresor",
	"Kurbeln",
	"Zettel",
	"Laufgefuehl",
}
local M = {}
function M.neu(k)
	k.anzeige = require(script.Parent:WaitForChild("Zusatzanzeige")).neu(k.bau, k.gui, k.flaeche)
	k.ereignis = game:GetService("ReplicatedStorage"):WaitForChild("Ereignis")
	k.duo = game:GetService("ReplicatedStorage"):WaitForChild("Duo")
	k.sicht = require(script.Parent:WaitForChild("Sichtfeld")).neu()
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
		k.sicht.schritt(dt, kamera)
		return licht
	end
	-- Wippen beim Rennen: Studs zur Seite und nach oben
	function api.versatz()
		local x, y = 0, 0
		for _, teil in teile do
			if teil.versatz then
				local a, b = teil.versatz()
				x, y = x + a, y + b
			end
		end
		return x, y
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
