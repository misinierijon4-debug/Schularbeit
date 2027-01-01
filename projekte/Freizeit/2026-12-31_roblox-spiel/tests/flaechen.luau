-- Zeigen die Flächen der 3D-Teile nach außen? Roblox zeigt sie nur von einer Seite. Auf links gedrehte Modelle sahen in der
-- ersten Kirmes durchsichtig aus, in den Blender-Bildern fiel das nicht auf. Schnelle Prüfung ohne Python: das Vorzeichen des
-- Rauminhalts aller Teile einer Datei. Genauer und mit Reparatur: werkzeug/flaechen.py
local fs, serde = require("@lune/fs"), require("@lune/serde")
-- Nach allen Seiten geschlossene Skulpturen. Flache, offene Teile wie Flecken haben keinen sinnvollen Rauminhalt.
local anzahl = 0
for _, name in fs.readDir("modelle_kirmes") do
	if string.sub(name, -4) ~= ".glb" then
		continue
	end
	local roh = buffer.fromstring(fs.readFile("modelle_kirmes/" .. name))
	local laenge = buffer.readu32(roh, 12)
	local j = serde.decode("json", buffer.readstring(roh, 20, laenge))
	local anfang = 28 + laenge
	local function ort(nr)
		local a = j.accessors[nr + 1]
		return anfang + (j.bufferViews[a.bufferView + 1].byteOffset or 0) + (a.byteOffset or 0), a
	end
	for _, netz in j.meshes do
		if netz.name == "Grasbueschel" then
			continue -- offene Halme, von beiden Seiten gebaut
		end
		local p, pa = ort(netz.primitives[1].attributes.POSITION)
		local i, ia = ort(netz.primitives[1].indices)
		local mitte = (vector.create(table.unpack(pa.min)) + vector.create(table.unpack(pa.max))) / 2
		local lies = ia.componentType == 5125 and buffer.readu32 or buffer.readu16
		local breite = ia.componentType == 5125 and 4 or 2
		local function ecke(k)
			local o = p + lies(roh, i + k * breite) * 12
			return vector.create(buffer.readf32(roh, o), buffer.readf32(roh, o + 4), buffer.readf32(roh, o + 8)) - mitte
		end
		local inhalt = 0
		for k = 0, ia.count - 1, 3 do
			inhalt += vector.dot(ecke(k), vector.cross(ecke(k + 1), ecke(k + 2)))
		end
		assert(inhalt > 0, `{name}: {netz.name} ist auf links gedreht`)
		anzahl += 1
	end
end
assert(anzahl >= 100)
print(`{anzahl} Kirmes-Teile zeigen nach außen.`)
