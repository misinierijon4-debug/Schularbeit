-- Fehlerpfade an den wirklichen Karten statt an ausgedachten Bauteilstellen.
-- Es wird kein Mesh heruntergeladen; Roblox-Fehler/Clone-Vertrag sind Mocks.
local r, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local tausch = require("@lune/luau").load(fs.readFile("src/server/Ausstattung.luau"), {
	debugName = "Ausstattung",
	environment = setmetatable({ CFrame = r.CFrame }, { __index = getfenv() }),
})()
local function kirmes()
	return r.deserializeModel(fs.readFile("karte/Kirmes.rbxm"))[1]
end
local function schild(map)
	local g = assert(map:FindFirstChild("TafelTorDeutsch", true))
	return g, assert(g:FindFirstChild("Schild"))
end
local function mesh(name, parent)
	local m = r.Instance.new("MeshPart")
	m.Name = name
	m.MeshId = "rbxassetid://1" -- hier nur nichtleere Referenz; kein echter Assetabruf
	m.Parent = parent
	return m
end
do
	local map = kirmes()
	local g, s = schild(map)
	local vorlagen = r.Instance.new("Model")
	local unsichtbar = mesh("TafelTorDeutsch", vorlagen)
	unsichtbar.Transparency = 1
	assert(tausch.einrichten(map, vorlagen) == 0, "Unsichtbarer Import ersetzt lesbares Schild")
	assert(s:IsDescendantOf(g) and s.Aufschrift.Text.Text == "HASANS KIRMES")
	-- Derselbe Modellname kann mehrfach aus Studio kommen. Die wirklich sichtbare
	-- Variante muss den defekten ersten Treffer verdrängen.
	local gut = mesh("TafelTorDeutsch_1", vorlagen)
	local runtimeOrdner = r.Instance.new("Folder")
	runtimeOrdner.Parent = g
	assert(tausch.einrichten(map, vorlagen) == 1)
	assert(g:FindFirstChildOfClass("MeshPart").Transparency < 1)
	assert(runtimeOrdner.Parent == g, "Import hat zur Laufzeit angelegte Gruppendaten gelöscht")
end
do
	local map = kirmes()
	local spind = assert(map:FindFirstChild("Materialschrank", true))
	assert(spind:GetAttribute("Bauteil") == "Garderobenschrank")
	local vorhang = spind:FindFirstChild("Vorhang")
	local dach = spind:FindFirstChild("Dachkappe")
	assert(vorhang and dach)
	local g = schild(map)
	local vorlagen = r.Instance.new("Model")
	local nichtKlonbar = mesh("Garderobenschrank", vorlagen)
	nichtKlonbar.Archivable = false
	assert(tausch.einrichten(map, vorlagen) == 0, "Originalbauteil bei nicht klonbarer Vorlage verschwunden")
	assert(vorhang.Parent == spind and dach.Parent == spind)
	-- Clone kann unabhängig von Archivable an einer Engine-Einschränkung scheitern.
	-- Die alte Geometrie (auch die Vorhang-/Dachstücke) bleibt, der gültige
	-- nächste Import darf nicht zusammen mit dem fehlerhaften abbrechen.
	local kaputt = {
		Name = "Garderobenschrank",
		MeshId = "rbxassetid://1",
		Transparency = 0,
		Archivable = true,
		IsA = function(_, art)
			return art == "MeshPart"
		end,
		Clone = function()
			error("Test: Engine verweigert Clone")
		end,
	}
	local gueltig = mesh("TafelTorDeutsch", vorlagen)
	local fake = {
		GetDescendants = function()
			return { kaputt, gueltig }
		end,
	}
	assert(tausch.einrichten(map, fake) == 1, "Ein fehlerhaftes Teil verhindert alle übrigen Importe")
	assert(vorhang.Parent == spind and dach.Parent == spind, "Nicht zuerst den funktionierenden Spind zerlegen!")
	assert(g:FindFirstChildOfClass("MeshPart"))
end
do
	-- Das Asset kommt erst, als die alte Karte beim Nachtwechsel schon getrennt
	-- ist. Sie darf weder umgebaut noch durch die übrigen Abrufe festgehalten werden.
	local map = kirmes()
	map.Name = "Fabrik" -- sequentieller Abruf in diesem Fehlerpfad
	local welt = r.Instance.new("Folder")
	map.Parent = welt
	local g, s = schild(map)
	local vorlagen = r.Instance.new("Model")
	mesh("TafelTorDeutsch", vorlagen)
	local abrufe = 0
	local dienst = {
		LoadAsset = function()
			abrufe += 1
			map.Parent = nil
			return vorlagen
		end,
	}
	local mod = luau.load(fs.readFile("src/server/Ausstattung.luau"), {
		environment = {
			game = {
				GetService = function(_, n)
					assert(n == "InsertService")
					return dienst
				end,
			},
			task = { wait = function() end },
		},
	})()
	assert(mod.laden(map) == 0 and abrufe == 1, "Veraltete Map erhält noch nach Nachtwechsel Importe")
	assert(s:IsDescendantOf(g) and s.Aufschrift.Text.Text == "HASANS KIRMES")
end
print("Ausstattung: Transparenz, Clone-Fehler, partielle Importe, Gruppendaten und alter Map-Wechsel geprüft.")
