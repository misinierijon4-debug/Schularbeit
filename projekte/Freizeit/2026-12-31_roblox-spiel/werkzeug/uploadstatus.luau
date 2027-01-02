-- Liest ausschließlich den vom Upload zurückgegebenen JSON-Status.
-- Kein Zugangsschlüssel, keine Dateiänderung und kein Netzwerk.
local args = require("@lune/process").args
local serde = require("@lune/serde")
local ok, daten = pcall(serde.decode, "json", args[2] or "")
assert(ok and type(daten) == "table", "Roblox antwortete nicht mit gültigem Status-JSON")

if args[1] == "start" then
	assert(
		type(daten.path) == "string" and daten.path:match("^operations/[%w_%-]+$"),
		"Roblox gab keine gültige Operation zurück"
	)
	print(daten.path)
elseif args[1] == "status" then
	if daten.done == false then
		print("wartet")
		return
	end
	assert(daten.done == true, "Roblox meldete keinen abgeschlossenen Upload")
	if daten.error then
		local fehler = daten.error
		local meldung = if type(fehler) == "table" then fehler.message or fehler.code else fehler
		error("Roblox-Upload fehlgeschlagen: " .. tostring(meldung))
	end
	local antwort = daten.response
	assert(
		type(antwort) == "table" and antwort.path == "assets/" .. tostring(args[3]),
		"Roblox meldete den falschen Ort"
	)
	assert(antwort.isPublished == true, "Roblox meldete keine Veröffentlichung")
	local revision = tostring(antwort.revisionId)
	assert(revision:match("^[1-9]%d*$"), "Keine gültige neue Roblox-Revision")
	print("fertig:" .. revision)
else
	error("Unbekannte Statusprüfung")
end
