local Welt = require("./welt")
local V = require("@lune/roblox").Vector3.new
math.randomseed(754)
local s = Welt.neu({ "A", "B" })
local a, b = s.leute[1], s.leute[2]
s.start()
assert(a.Character.Humanoid.WalkSpeed * 7.5 < 20)
s.halte(a, "Kurbeln", 10)
assert(s.a("Stand") == 0, "Kurbeln aus der Ferne")
assert(a.Character.Humanoid.WalkSpeed == 13)
s.setze(a, V(0, 3, 19), V(0, 0, -1))
s.setze(b, V(-8, 3, 21), V(0, 0, -1))
s.laufe(0.2)
s.sage(a, "Halten", "Kurbeln")
s.laufe(2)
assert(not s.a("Kurbelt") and s.a("Stand") == 0, "Keine gültige Blickmeldung")
local function hin(p)
	s.hin(p, s.hasan() + V(0, 2, 0))
end
local letztes = 0
local warnung, blende, intervalle, zuletzt = nil, false, {}, s.welt.zeit
local function pruefeTon()
	while letztes < #s.post do
		letztes += 1
		local g = s.post[letztes]
		if g.name == "Ton" and g.daten.name == "Warnung" then
			assert(g.p == a, "Fremde Warnung")
			warnung = g.zeit
		end
		if g.name == "Ton" and g.p == a then
			assert(g.zeit - zuletzt < 9.9, "Zehn Sekunden ohne Hinweis")
			zuletzt = g.zeit
		end
	end
end
local beginn = s.welt.zeit
local ort = s.hasan()
s.laufe(35, function()
	pruefeTon()
	hin(a)
	s.sage(a, "Halten", "Kurbeln")
	if warnung then
		hin(b)
	end
	assert(not s.a("Dunkel") and not b:GetAttribute("Flackert"))
	if a:GetAttribute("Flackert") and not blende then
		assert(warnung and s.welt.zeit - warnung >= 0.65)
		local dauer = s.welt.zeit - beginn
		assert(dauer >= 6.94 and dauer < 14.2, dauer)
		table.insert(intervalle, dauer)
	elseif blende and not a:GetAttribute("Flackert") then
		beginn = s.welt.zeit
		warnung = nil
	end
	blende = a:GetAttribute("Flackert")
	assert((ort - s.hasan()).Magnitude < 0.01 and s.a("Stand") == 0, "Starren und Kurbeln")
end)
assert(#intervalle >= 2 and math.abs(intervalle[1] - intervalle[2]) > 0.05)
assert(s.welt.zeit - zuletzt < 9.9 and not a:GetAttribute("Gefangen") and not b:GetAttribute("Gefangen"))
s.sage(a, "Los")
s.laufe(1, function()
	hin(b)
end)
assert(s.welt.workspace.Hasan:GetAttribute("Still"))
assert(s.laufe(6, function()
	return a:GetAttribute("Gefangen") or b:GetAttribute("Gefangen")
end))
local gefangen = a:GetAttribute("Gefangen") and a or b
s.laufe(1)
local function maske()
	s.sage(gefangen, "Blick", (s.hasan() + V(0, 0.4, 0) - s.ort(gefangen)).Unit)
end
s.laufe(0.25, maske)
assert(s.welt.workspace.Hasan:GetAttribute("Still"))
s.laufe(1.4, maske)
assert(not s.welt.workspace.Hasan:GetAttribute("Still"))
print("Individuelle Warnung, zweite Wache, Maskenblick und Abstände der Hörzeichen")

for n = 1, 2 do
	local starr = Welt.neu(n == 1 and { "A" } or { "A", "B" })
	starr.start()
	starr.laufe(9.2)
	local p = starr.leute[1]
	starr.setze(p, V(0, 3, 19), V(0, 0, -1))
	local function halte()
		starr.hin(p, V(0, 3, 15.8))
		starr.sage(p, "Halten", "Kurbeln")
	end
	starr.laufe(1, halte)
	assert(starr.a("Kurbelt"))
	starr.laufe(0.8, function()
		starr.hin(p, V(0, 3, 15.8))
	end)
	assert(not starr.a("Kurbelt"), "Verlorenes Loslassen")
	local wert = starr.a("Stand")
	starr.laufe(1.2, function()
		starr.hin(p, starr.hasan() + V(0, 2, 0))
		starr.sage(p, "Halten", "Kurbeln")
	end)
	assert(not starr.a("Kurbelt") and starr.a("Stand") == wert)
	assert(starr.laufe(33, function()
		halte()
		return starr.a("Viertel") == 1
	end))
	assert(starr.welt.zeit - starr.a("Beginn") < 45 and (starr.ort(p) - V(0, 3, 19)).Magnitude < 0.01)
	starr.sage(p, "Los")
	starr.laufe(9.9)
	assert(starr.a("Stand") == 0.25 and not starr.a("Kurbelt") and not p:GetAttribute("Gefangen"))
	assert(
		starr.laufe(30, function()
			halte()
			return p:GetAttribute("Gefangen")
		end),
		"Starrer Blick gewinnt ohne Wache"
	)
	assert(starr.a("Viertel") == 1)
	print("Nach dem Kontrollblick gefangen nach", math.round(starr.welt.zeit - starr.a("Beginn")), "s")
end

-- Auch ganz ohne den Kontrollblick und das Loslassen aus dem Test oben.
local allein = Welt.neu({ "A" })
allein.start()
allein.laufe(9.2)
local hand = allein.leute[1]
allein.setze(hand, V(0, 3, 19), V(0, 0, -1))
assert(allein.laufe(90, function()
	allein.hin(hand, V(0, 3, 15.8))
	allein.sage(hand, "Halten", "Kurbeln")
	return hand:GetAttribute("Gefangen")
end))
assert(allein.a("Viertel") == 1)
print("Durchgehend aufs Pult geschaut, Fang bei", math.round(10 * (allein.welt.zeit - allein.a("Beginn"))) / 10, "s")

-- Nach der Raste beide Seiten der Orgel passieren, wenn beide kurz wegsehen.
local seiten = Welt.neu({ "A", "B" })
seiten.start()
seiten.laufe(10)
local eins, zwei = table.unpack(seiten.leute)
seiten.setze(eins, V(0, 3, 19), V(0, 0, -1))
seiten.setze(zwei, V(8, 3, 17), V(0, 0, -1))
local function decken()
	seiten.hin(eins, V(0, 3, 15.8))
	seiten.hin(zwei, seiten.hasan() + V(0, 2, 0))
	seiten.sage(eins, "Halten", "Kurbeln")
end
assert(seiten.laufe(45, function()
	decken()
	return seiten.a("Viertel") == 1
end))
seiten.laufe(10.3, decken)
local links, rechts, schritte = false, false, 0
local ab = seiten.welt.zeit
seiten.laufe(5, function()
	seiten.hin(eins, V(0, 0, 19.3))
	seiten.hin(zwei, V(8, 0, 17.3))
	assert(not seiten.a("Dunkel"))
	links = links or seiten.hasan().X < -7
	rechts = rechts or (links and seiten.hasan().X > 7)
end)
for _, g in seiten.post do
	if g.p == eins and g.zeit > ab and g.name == "Ton" and g.daten.name == "Schritt" then
		schritte += 1
	end
end
assert(links and rechts and schritte >= 4)
local K = seiten.welt.lade("src/server/Kirmes/Karussell")
local function zug(spieler)
	local k = K.neu()
	k.ersteHand, k.viertel, k.stand = eins, 2, 0.5
	K.drehe(k, 0.1, 130, spieler, false, 2)
	return k.stand
end
assert(zug(eins) < zug(zwei))
print("Hörbarer Seitenwechsel bei freier Flanke, Rollentausch hilft")
