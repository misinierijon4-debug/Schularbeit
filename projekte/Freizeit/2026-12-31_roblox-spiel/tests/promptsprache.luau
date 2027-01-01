-- Prüft echte Texte beider Nächte und verspäteten Servertext ohne Roblox-Engine.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local function signal()
	local hoerer = {}
	return {
		Connect = function(_, f)
			table.insert(hoerer, f)
		end,
		feuere = function(...)
			for _, f in table.clone(hoerer) do
				f(...)
			end
		end,
	}
end
local fr = require("../src/shared/Sprache").franzoesisch
local schule = require("../src/shared/Schule/Texte").fr
local function uebersetze(text)
	return schule[text] or (fr(text))
end
local function prompt(objekt, aktion)
	local werte = { ObjectText = objekt, ActionText = aktion }
	local aenderung = { ObjectText = signal(), ActionText = signal() }
	return setmetatable({
		IsA = function(_, klasse)
			return klasse == "ProximityPrompt"
		end,
		IsDescendantOf = function()
			return true
		end,
		GetPropertyChangedSignal = function(_, key)
			return aenderung[key]
		end,
	}, {
		__index = werte,
		__newindex = function(_, key, value)
			if werte[key] ~= value then
				werte[key] = value
				aenderung[key].feuere()
			end
		end,
	})
end
local sprache = "fr"
local signalSprache = signal()
local me = {
	GetAttribute = function()
		return sprache
	end,
	GetAttributeChangedSignal = function()
		return signalSprache
	end,
}
local tuer = prompt("Tür", "Öffnen")
local karte = {
	DescendantAdded = signal(),
	GetDescendants = function()
		return { tuer }
	end,
}
local modul = luau.load(fs.readFile("src/client/PromptSprache.luau"))()
modul.binde(karte, me, uebersetze)
assert(tuer.ObjectText == "Porte" and tuer.ActionText == "Ouvrir")
-- Türzustand ändert sich am Server, nachdem der französische Text angezeigt ist.
tuer.ActionText = "Schließen"
assert(tuer.ActionText == "Fermer")
-- Verspätet replizierter Prompt und später eintreffender Text.
local kreide = prompt("", "")
karte.DescendantAdded.feuere(kreide)
kreide.ObjectText, kreide.ActionText = "Kreide", "Nehmen"
assert(kreide.ObjectText == "Craie" and kreide.ActionText == "Prendre")
sprache = "de"
signalSprache.feuere()
assert(kreide.ObjectText == "Kreide" and kreide.ActionText == "Nehmen")
sprache = "fr"
signalSprache.feuere()
assert(tuer.ActionText == "Fermer" and kreide.ActionText == "Prendre")
print("Französische Prompts: Fahrt, Türen, verspätete Kreide und Sprachwechsel geprüft.")
