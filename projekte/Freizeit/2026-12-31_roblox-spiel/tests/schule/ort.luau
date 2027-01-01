-- Prüft die gebauten Dateien: Im fertigen Spiel startet von der Schule nichts von selbst, im eigenen Ort genau zwei Skripte.
-- Dazu die Dreiecke der ganzen Karte. Start: lune run tests/schule/ort <fertiges Spiel.rbxlx> <nachsitzen.rbxlx>
local fs = require("@lune/fs")
local process = require("@lune/process")
local r = require("@lune/roblox")
local function lies(datei, nurSchule)
	local liste, module = {}, 0
	local ort = r.deserializePlace(fs.readFile(datei))
	for _, o in ort:GetDescendants() do
		if o.ClassName == "ModuleScript" and string.find(o:GetFullName(), "Schule") then
			module += 1
		elseif
			(o.ClassName == "Script" or o.ClassName == "LocalScript")
			and (not nurSchule or string.find(o:GetFullName(), "Schule"))
		then
			table.insert(liste, o:GetFullName())
		end
	end
	return liste, module, ort
end
local spiel, module = lies(process.args[1], true)
assert(module >= 10, "Falsche Datei: Die Schule fehlt")
assert(#spiel == 0, "Startet im fertigen Spiel von selbst: " .. table.concat(spiel, ", "))
local eigen, _, ort = lies(process.args[2], false)
assert(#eigen == 2, "Im eigenen Ort sollen genau Server und Handy starten: " .. table.concat(eigen, ", "))

local masse = {}
for _, datei in { "Schulteile", "Detailteile" } do
	for name, v in require("../../karte/nachsitzen/masse/" .. datei) do
		assert(not masse[name], "Name doppelt: " .. name)
		assert(string.match(name, "^%a+$"), "Nur Buchstaben im Namen: " .. name)
		assert(v.dreiecke <= 20000, name .. " hat zu viele Dreiecke")
		masse[name] = v.dreiecke
	end
	assert(fs.metadata(`modelle_nachsitzen/{datei}.glb`).kind == "file", datei .. ".glb fehlt")
	assert(#fs.readFile(`modelle_nachsitzen/{datei}.glb`) < 20 * 1024 * 1024, datei .. ".glb ist größer als 20 MB")
end
local summe, benutzt, teile = 0, {}, 0
local GLATT = { Ball = 400, Cylinder = 100 }
for _, o in ort:GetService("Workspace"):FindFirstChild("Nachsitzen"):GetDescendants() do
	local art = o:GetAttribute("Bauteil")
	if art then
		summe += assert(masse[art], "Unbekanntes 3D-Teil: " .. art)
		benutzt[art] = true
		local platz = o:FindFirstChild("Platz")
		assert(
			platz and math.min(platz.Size.X, platz.Size.Y, platz.Size.Z) >= 0.0049,
			art .. " ist platt gedrückt und unsichtbar"
		)
	elseif o:IsA("BasePart") and o.Transparency < 1 then
		teile += 1
		-- Ersatzteile verschwinden später, hier zählen sie trotzdem mit: lieber zu viel als zu wenig
		summe += o:IsA("Part") and GLATT[o.Shape.Name] or 12
	end
end
assert(summe < 600000, `Zu viele Dreiecke auf der Karte: {summe}`)
local fehlt = {}
for name in masse do
	if not benutzt[name] then
		table.insert(fehlt, name)
	end
end
table.sort(fehlt)
print(
	`Ort OK: nichts startet von selbst, {summe} von 600000 Dreiecken, {teile} sichtbare einfache Teile. Noch nicht eingebaut: {#fehlt > 0 and table.concat(
		fehlt,
		", "
	) or "nichts"}`
)
