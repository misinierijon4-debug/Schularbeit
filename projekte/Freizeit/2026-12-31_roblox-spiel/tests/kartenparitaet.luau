-- Export gegen die frisch erzeugten .rbxm-Quellen prüfen. Reine Objektstruktur und
-- Spiel-/Bilddaten, nicht Roblox-interne Instanznummern oder die Reihenfolge von Kindern.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local M = {}

local function zahl(x)
	-- Binärdateien und Rojo-XML runden Fließkommazahlen geringfügig unterschiedlich.
	-- 0,0001 Stud / Quaternion-Komponente ist wesentlich kleiner als jede Spielmarke.
	return string.format("%.4f", if math.abs(x) < 0.00005 then 0 else x)
end
local function wert(v)
	local t = typeof(v)
	if t == "number" then
		return zahl(v)
	elseif t == "Vector3" then
		return zahl(v.X) .. "," .. zahl(v.Y) .. "," .. zahl(v.Z)
	elseif t == "Vector2" then
		return zahl(v.X) .. "," .. zahl(v.Y)
	elseif t == "Color3" then
		return zahl(v.R) .. "," .. zahl(v.G) .. "," .. zahl(v.B)
	elseif t == "CFrame" then
		local a = { v:GetComponents() }
		for i, x in a do
			a[i] = zahl(x)
		end
		return table.concat(a, ",")
	end
	return tostring(v)
end
local function pack(s)
	return #s .. ":" .. s
end

local function inhalt(modell)
	local zeilen, pfade = {}, {}
	local function registriere(o, pfad)
		pfade[o] = pfad
		for _, d in o:GetChildren() do
			registriere(d, pfad .. "/" .. pack(d.ClassName) .. pack(d.Name))
		end
	end
	registriere(modell, "ROOT")
	local function bezug(o)
		if not o then
			return "nil"
		end
		local p = assert(pfade[o], "Kartenteil verweist außerhalb des eigenen Modells")
		return p .. (if o:IsA("BasePart") then "@" .. wert(o.CFrame) else "")
	end
	for o, pfad in pfade do
		local f = {}
		local function feld(name, v)
			table.insert(f, pack(name) .. pack(typeof(v)) .. pack(wert(v)))
		end
		local function felder(namen)
			for _, name in namen do
				feld(name, o[name])
			end
		end
		feld("Klasse", o.ClassName)
		local tags = o:GetTags()
		table.sort(tags)
		for _, tag in tags do
			feld("Tag", tag)
		end
		local attrs = o:GetAttributes()
		local schluessel = {}
		for name in attrs do
			table.insert(schluessel, name)
		end
		table.sort(schluessel)
		for _, name in schluessel do
			feld("Attribut:" .. name, attrs[name])
		end
		if o:IsA("BasePart") then
			felder({
				"CFrame",
				"Size",
				"Anchored",
				"CanCollide",
				"CanTouch",
				"CanQuery",
				"Transparency",
				"Color",
				"Material",
				"CastShadow",
			})
			if o:IsA("Part") then
				feld("Shape", o.Shape)
			end
			if o:IsA("SpawnLocation") then
				felder({ "Enabled", "Neutral" })
			end
		elseif o:IsA("Model") then
			feld("PrimaryPart", bezug(o.PrimaryPart))
		elseif o:IsA("JointInstance") then
			feld("Part0", bezug(o.Part0))
			feld("Part1", bezug(o.Part1))
			felder({ "C0", "C1" })
		elseif o:IsA("WeldConstraint") then
			feld("Part0", bezug(o.Part0))
			feld("Part1", bezug(o.Part1))
		elseif o:IsA("Attachment") then
			feld("CFrame", o.CFrame)
		elseif o:IsA("Light") then
			felder({ "Color", "Brightness", "Shadows", "Enabled" })
			if o:IsA("PointLight") or o:IsA("SpotLight") or o:IsA("SurfaceLight") then
				feld("Range", o.Range)
			end
			if o:IsA("SpotLight") or o:IsA("SurfaceLight") then
				felder({ "Angle", "Face" })
			end
		elseif o:IsA("SurfaceGui") then
			felder({ "CanvasSize", "SizingMode", "Face", "Enabled", "LightInfluence" })
		elseif o:IsA("TextLabel") or o:IsA("TextButton") then
			felder({ "Text", "TextScaled", "TextWrapped", "TextColor3", "TextSize", "Visible" })
		end
		table.insert(zeilen, pfad .. "|" .. table.concat(f))
	end
	table.sort(zeilen)
	return zeilen
end

function M.pruefe(quelle, objekt)
	local modelle = r.deserializeModel(fs.readFile(quelle))
	assert(#modelle == 1, quelle .. " erwartet genau ein Modell")
	local erwartet = inhalt(modelle[1])
	local wirklich = inhalt(objekt)
	assert(#wirklich == #erwartet, quelle .. " im Place hat andere Teilezahl: " .. #wirklich .. " statt " .. #erwartet)
	for i, zeile in erwartet do
		assert(wirklich[i] == zeile, quelle .. " im Place weicht ab: " .. (zeile:match("^[^|]+") or zeile))
	end
	return #erwartet
end
return M
