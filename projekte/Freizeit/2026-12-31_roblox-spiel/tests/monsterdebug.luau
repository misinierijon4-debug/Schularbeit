-- Kein Studio-Ersatz: echte Servermodule, kontrollierte Uhr und reproduzierbare Positionen.
local r = require("@lune/roblox")
local Attrappe = require("./attrappe")
local C, V = r.CFrame.new, r.Vector3.new

local function darfZiehen(hoehe)
	local w = Attrappe.neu()
	w.alanVorlage()
	local start = w.neu("Part", { CFrame = C(0, 3, 0) })
	local p = w.spieler("A", 0, -4.5)
	local gezogen = false
	w.lade("src/server/Monster").start(start, { start }, function()
		return not gezogen
	end, function()
		error("Unerwarteter Fang vor der Schrecksekunde")
	end, function(wer)
		assert(wer == p)
		gezogen = true
	end, function()
		return "Strom"
	end, V(100, 3, 0))
	w.laufe(0.2)
	assert(p:GetAttribute("Entdeckt"), "Versuch ohne Sichtkontakt")
	p.Character.PrimaryPart.CFrame = C(0, hoehe, -4.5)
	p:SetAttribute("Versteckt", true)
	w.laufe(0.5)
	return gezogen
end
assert(darfZiehen(3.9), "Alan muss den sichtbaren Spind auf seiner Etage öffnen")
assert(not darfZiehen(18.9), "Alan zieht Spieler durch die Geschossdecke")

local function fabrik(fall)
	local w = Attrappe.neu()
	local starten, laden = 0, 0
	w.ersetze("src/server/Ausstattung", { laden = function() end })
	w.ersetze("src/server/Figur", {
		laden = function()
			laden += 1
			if fall == "blockiert" then
				w.task.wait(100)
			elseif fall == "Fehler" then
				error("Fehler beim Laden der Figur (Test)")
			else
				w.task.wait(2)
			end
		end,
	})
	w.ersetze("src/server/Ankunft", {
		warte = function() end,
		stufe = function()
			return "Normal"
		end,
	})
	w.ersetze("src/server/Stufenwahl", { gilt = function() end })
	w.ersetze("src/server/Runde", {
		start = function()
			starten += 1
		end,
	})
	local nacht = w.lade("src/server/Nacht/Fabrik")
	w.task.spawn(function()
		nacht.vorladen({})
		nacht.start({})
	end)
	w.laufe(7)
	assert(starten == 1 and laden == 1, "Fabrik muss einmal starten: " .. fall)
	w.laufe(100)
	assert(starten == 1, "Ein verspätetes Modell startet keine zweite Runde")
end
for _, fall in { "normal", "blockiert", "Fehler" } do
	fabrik(fall)
end
print("Spind auf korrekter Etage; Fabrikstart mit schnellem, verzögertem und fehlerhaftem Modell geprüft.")
