-- Kurze persönliche Ziele. Die Fundauswahl und der Fortschritt kommen vom Server.
local tags = game:GetService("CollectionService")
local lager = game:GetService("ReplicatedStorage")
local shared = lager.Shared
local t = require(shared.Sprache).t
local cfg = require(shared.Config)
local ton = require(script.Parent.Geraeusch)
local M = {}
M.raeume = {
	Eingang = "Such am Empfang.",
	Stromraum = "Such im Stromraum.",
	Umkleide = "Such in der Umkleide.",
	["Fließband"] = "Such am Fließband.",
	Museum = "Such im Museum.",
	Treppenhaus = "Such im Treppenhaus.",
	["Büro"] = "Such im Büro.",
	Labor = "Such im Labor.",
	Keller = "Such im Keller.",
	Formenraum = "Such im Formenraum.",
	["Kühlraum"] = "Such im Kühlraum.",
	Lager = "Such im Lager.",
	Packhalle = "Such in der Packhalle.",
}

local function nah(p, tag, abstand, sicht)
	local wurzel = p.Character and p.Character.PrimaryPart
	local teil = tags:GetTagged(tag)[1]
	if not wurzel or not teil or (wurzel.Position - teil.Position).Magnitude >= abstand then
		return false
	end
	local von = wurzel.Position + Vector3.new(0, 1.4, 0)
	local hit = workspace:Raycast(von, teil.Position - von, sicht)
	return not hit or hit.Instance == teil
end

local function kammer(p, tor)
	local art = tor and tor:GetAttribute("Zustand")
	if art == "offen" then
		return t("Sicherung in der Kammer holen")
	end
	if p:GetAttribute("Haelt") == "Tor" then
		return t("Halte die Kette fest.")
	end
	if art == "gehalten" or art == "eingerastet" or art == "faellt" then
		return t("Geh durch und zieh den Hebel.")
	end
	return t("Zieh an der Kette.")
end

function M.neu(map, me)
	local sicht = RaycastParams.new()
	sicht.FilterType = Enum.RaycastFilterType.Include
	sicht.FilterDescendantsInstances = { map }
	sicht.RespectCanCollide = true
	local zeit, zuletzt, fortschritt = 0, os.clock(), nil
	local laerm = 0
	local ansage, schein = 0, 0 -- so lange stehen Besonderheit und Lieferschein noch da
	local schwer = 0 -- und so lange, ob die Herausforderung gilt
	map:GetAttributeChangedSignal("ErsterFund"):Connect(function()
		local seit = map:GetAttribute("ErsterFund")
		laerm = seit and cfg.Laermtipp or 0
		if seit then
			ton.spiele("Schalter", nil, 0.32, 1.4)
			task.delay(0.45, function()
				if map:GetAttribute("ErsterFund") == seit then
					ton.spiele("Schalter", nil, 0.18, 0.72)
				end
			end)
		end
	end)
	local karten = cfg.Besonderheit
	local function neueNacht()
		ansage = map:GetAttribute("Besonderheit") and karten.Ansage or 0
	end
	map:GetAttributeChangedSignal("Runde"):Connect(neueNacht)
	map:GetAttributeChangedSignal("Besonderheit"):Connect(neueNacht)
	neueNacht()
	local function herausforderung()
		schwer = map:GetAttribute("Herausforderung") and cfg.Herausforderung.Ansage or 0
	end
	map:GetAttributeChangedSignal("Runde"):Connect(herausforderung)
	map:GetAttributeChangedSignal("Herausforderung"):Connect(herausforderung)
	herausforderung()
	-- Die Schwierigkeit steht einmal am Anfang der ersten Nacht dort, bei „Leicht“ gar nicht
	local stufe = 5
	map:GetAttributeChangedSignal("Lieferschein"):Connect(function()
		schein = map:GetAttribute("Lieferschein") and karten.Ansage or 0
	end)
	return function(phase, blockiert)
		local jetzt = os.clock()
		local dt = math.clamp(jetzt - zuletzt, 0, 0.5)
		zuletzt = jetzt
		local ziel = t(map:GetAttribute("Aufgabe") or cfg.Start)
		local strom = phase == "Ankommen" or phase == "Strom"
		if not strom and phase ~= "Rezept" then
			return ziel
		end
		local gilt = map:GetAttribute("Herausforderung")
		if schwer > 0 and gilt and not blockiert then
			schwer -= dt
			if gilt == "an" then
				-- Allein bleibt die Pause am Tor gleich lang
				local regeln = map:GetAttribute("Solo") and t("Keine Raumtipps.")
					or t("Keine Raumtipps, am Tor weniger Zeit.")
				return regeln, t("Herausforderung")
			end
			return t("Nicht alle wollten die Herausforderung."), t("Normale Nacht")
		end
		local gewaehlt = lager:GetAttribute("Schwierigkeit")
		if stufe > 0 and gewaehlt and gewaehlt ~= "Leicht" and map:GetAttribute("Runde") == 1 and not blockiert then
			stufe -= dt
			return t(gewaehlt), t("Schwierigkeit")
		end
		-- Dann die Besonderheit dieser Nacht. Bei Gefahr wartet die Ansage
		local karte = ansage > 0 and karten.Texte[map:GetAttribute("Besonderheit")]
		if karte and not blockiert then
			ansage -= dt
			return t(karte.ziel), t(karte.kopf)
		end
		local anzahl = map:GetAttribute("Gefunden") or 0
		local soll = map:GetAttribute("Ziel") or cfg.Ziel
		local drin = map:GetAttribute("Sicherungen") or 0
		local zutaten = map:GetAttribute("Zutaten") or 0
		local kopf = t(`Zutaten {zutaten}/{#cfg.Zutaten}`)
		local tor = tags:GetTagged("Hebetor")[1]
		local tresor = tags:GetTagged("Tresor")[1]
		local offen = tresor and tresor:GetAttribute("Offen")
		local stand = `{map:GetAttribute("Runde")}/{anzahl}/{soll}/{drin}/{zutaten}/{offen}`
		if fortschritt ~= stand then
			fortschritt, zeit = stand, 0
		end
		if strom then
			kopf = anzahl == soll and t(`Eingesetzt {drin}/{soll}`) or t(`Sicherungen {anzahl}/{soll}`)
			if not me:GetAttribute("Lampe") then
				return t(cfg.Start), kopf
			end
			if
				tor
				and tor:GetAttribute("Zustand") ~= "offen"
				and nah(me, "Torhebel", 26, sicht)
				and me.Character.PrimaryPart.Position.Z < tor.Position.Z
			then
				return t("Zieh den Hebel."), kopf
			end
			if map:GetAttribute("Kammerfund") and tor then
				if nah(me, "Kettenzug", 22, sicht) then
					return kammer(me, tor), kopf
				elseif anzahl == soll - 1 and not map:GetAttribute("Solo") then
					ziel = t("Zum Rolltor im Treppenhaus")
				end
			end
		elseif map:GetAttribute("TresorZiel") then
			local tafel = tags:GetTagged("Zeichentafel")[1]
			if offen then
				ziel = t("Zutat aus dem Tresor holen")
			elseif tafel and tafel:FindFirstChild("Kreide") then
				ziel = map:GetAttribute("Solo") and t("Merke dir die Bilder.") or t("Ruf die vier Bilder.")
			elseif nah(me, "Tresor", 12, sicht) then
				ziel = t("Stell die Bilder ein.")
			end
		end
		if not blockiert then
			if schein > 0 and not strom and map:GetAttribute("Lieferschein") then
				schein -= dt
				return ziel, t("Lieferschein")
			end
			zeit += dt
			if laerm > 0 and strom then
				laerm -= dt
				return t("Lärm lockt Alan an."), kopf
			end
			local regel = cfg.Raumtipp
			local hinweis = M.raeume[map:GetAttribute("Suchraum")]
			if gilt ~= "an" and hinweis and zeit >= regel.Warten and zeit < regel.Warten + regel.Dauer then
				return t(hinweis), kopf
			end
		end
		return ziel, kopf
	end
end
return M
