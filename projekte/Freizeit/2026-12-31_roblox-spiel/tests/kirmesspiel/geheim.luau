-- Die wichtigste Prüfung: Wer Hasan ist, erfährt nur dessen eigenes Handy. Dieselbe Runde läuft mehrmals, nur der
-- Getauschte ist ein anderer. Was ein Dritter empfängt und sehen kann, muss dabei Zeichen für Zeichen gleich bleiben,
-- auch Zeitpunkt, Reihenfolge und Größe der Nachrichten. Start: lune run tests/kirmesspiel/geheim
local r = require("@lune/roblox")
local Welt = require("./welt")
local V = r.Vector3.new

local function text(wert)
	if type(wert) == "table" then
		local namen = {}
		for name in wert do
			table.insert(namen, name)
		end
		table.sort(namen, function(a, b)
			return tostring(a) < tostring(b)
		end)
		local teile = {}
		for _, name in namen do
			table.insert(teile, `{name}={text(wert[name])}`)
		end
		return "{" .. table.concat(teile, ",") .. "}"
	end
	return `{typeof(wert)}:{tostring(wert)}`
end
-- Gleiche Form und gleiche Größe auf der Leitung. Ja und Nein sind in Roblox gleich groß, Zahlen auch
local function form(wert)
	if type(wert) ~= "table" then
		return typeof(wert) == "string" and "string" .. #wert or typeof(wert)
	end
	local teile = {}
	for name, v in wert do
		table.insert(teile, `{name}:{form(v)}`)
	end
	table.sort(teile)
	return "{" .. table.concat(teile, ",") .. "}"
end

-- wer: 1, 2 oder nil (niemand). ja: nimmt die Maske an
-- paar: nur Eins und Zwei, und Zwei ist der Dritte, der nichts merken darf. wer ist dann 1 oder „Gast“
local function spiele(wer, ja, paar)
	local n = paar and 2 or 3
	local s = Welt.neu(paar and { "Eins", "Zwei" } or { "Eins", "Zwei", "Drei" }, {
		saat = 5,
		tausch = function()
			if paar then
				return wer == nil, wer == "Gast" and 0.9 or 0.1
			end
			return wer == nil, wer and (wer - 0.5) / 3 or 0
		end,
	})
	local sieht, rollen, geheim = {}, {}, nil
	local stellen = { V(57, 3, 38), V(59, 3, 38), V(50, 3, 44) }
	s.empfang = function(p, name, daten)
		if p == s.leute[n] then
			table.insert(sieht, { s.welt.zeit, `{name} {text(daten)}`, name })
		end
		if name == "Film" and daten.nr == 2 then
			assert(daten.sicht == (wer ~= nil and p == s.leute[wer]), "Falscher sieht die Hinterbühne")
			-- Alle drücken denselben Knopf an derselben Stelle
			if ja then
				s.welt.task.delay(2, function()
					s.sage(p, "Maske")
				end)
			end
		end
		if name == "Rolle" or name == "Film" then
			table.insert(rollen, { s.welt.zeit, p, name, form(daten), daten.tricks })
		end
	end
	local function attribute()
		local liste = {}
		for _, wurzel in { s.welt.workspace, s.welt.shared, s.welt.lager } do
			for _, o in wurzel:GetDescendants() do
				for name, wert in o.attribute do
					table.insert(liste, `{o.Name}.{name}={text(wert)}`)
				end
				if o.Name == "HumanoidRootPart" then
					table.insert(liste, tostring(o.CFrame))
				end
			end
		end
		table.sort(liste)
		return table.concat(liste, "\n")
	end
	local naechste = 0
	s.laufe(600, function()
		for i, p in s.leute do
			if s.a("Phase") == "Einlass" then
				s.setze(p, stellen[i], V(0, 0, -1))
			end
			if s.a("Phase") == "Anklage" then
				s.sage(p, "Stimme", "niemand")
			end
			if s.a("Phase") == "Ankunft" then
				s.sage(p, "Weiter")
			end
		end
		geheim = s.runde.geheim() or geheim
		if s.welt.zeit >= naechste then
			naechste = s.welt.zeit + 1
			table.insert(sieht, { s.welt.zeit, attribute(), "Attribute" })
		end
		return s.a("Phase") == "Urteil"
	end)
	assert(s.a("Phase") == "Urteil")
	-- Film und Rolle kommen bei allen dreien im selben Augenblick und in derselben Form an
	for i = 1, #rollen, n do
		for k = 1, n - 1 do
			assert(rollen[i][1] == rollen[i + k][1], "Nicht zur selben Zeit")
			assert(rollen[i][4] == rollen[i + k][4], `Andere Form: {rollen[i][4]} {rollen[i + k][4]}`)
			assert(rollen[i][2] ~= rollen[i + k][2])
		end
	end
	assert(#rollen % n == 0 and #rollen > 6)
	local tricks = 0
	for _, x in rollen do
		if x[3] == "Rolle" and x[5] > 0 then
			tricks += 1
			assert(ja and wer and x[2] == s.leute[wer], "Die Rolle kam beim Falschen an")
		end
	end
	return { sieht = sieht, geheim = geheim, tricks = tricks }
end

-- bis: Name der Nachricht, ab der die Läufe verschieden sein dürfen
local function gleich(a, b, bis, was)
	for i, x in a.sieht do
		local y = b.sieht[i]
		if bis and (x[3] == bis or (y and y[3] == bis)) then
			break
		end
		-- Beim Urteil ist das Geheimnis keines mehr
		if x[3] == "Urteil" or (y and y[3] == "Urteil") then
			break
		end
		assert(
			y and x[1] == y[1] and x[2] == y[2],
			`{was}: verrät sich bei {x[1]} s\n{string.sub(x[2], 1, 400)}\n{y and string.sub(y[2], 1, 400)}`
		)
	end
end
local eins, zwei = spiele(1, true), spiele(2, true)
assert(eins.geheim == "s:Eins" and zwei.geheim == "s:Zwei" and eins.tricks > 0 and zwei.tricks > 0)
gleich(eins, zwei, nil, "Eins oder Zwei")
local abgelehnt, niemand = spiele(1, false), spiele(nil, true)
assert(abgelehnt.geheim == "niemand" and niemand.geheim == "niemand" and niemand.tricks == 0)
gleich(abgelehnt, niemand, nil, "abgelehnt oder niemand")
gleich(eins, niemand, "Trick", "jemand oder niemand")
-- Zu zweit: Zwei merkt bis zum ersten Trick nicht, ob Eins, ein Besucher oder niemand getauscht ist
local freund, gast, keiner = spiele(1, true, true), spiele("Gast", true, true), spiele(nil, true, true)
assert(freund.geheim == "s:Eins" and string.sub(gast.geheim, 1, 2) == "b:" and keiner.geheim == "niemand")
gleich(freund, gast, "Trick", "Freund oder Besucher")
gleich(freund, keiner, "Trick", "Freund oder niemand")
print(`Geheim bleibt geheim: {#eins.sieht} Nachrichten und Zustände eines Dritten verglichen, 7 Runden.`)
