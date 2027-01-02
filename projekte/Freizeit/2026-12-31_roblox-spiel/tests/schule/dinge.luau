-- Prüft jede Funktion der Schule: allein, mit vier Spielern und mit falschen Nachrichten vom Handy.
-- Start: lune run tests/schule/dinge (braucht die gebaute karte/Nachsitzen.rbxm)
local r = require("@lune/roblox")
local neueWelt = require("./welt")
local V = r.Vector3.new
local zahl = 0
local function pruefe(ok, text)
	zahl += 1
	assert(ok, text)
end
local function vier(z)
	local liste = {}
	for i = 1, 4 do
		liste[i] = z.welt.spieler("S" .. i, 200 + i * 5, 200)
	end
	return liste
end

-- Türen -------------------------------------------------------------------------------------------
do
	local z = neueWelt.neu()
	local Z = z.welt.lade("src/shared/Schule/Regeln").Zahlen
	local p, q, s, u = table.unpack(vier(z))
	z.welt.laufe(1)
	local tueren = z.dinge("Tuer")
	pruefe(#tueren == 22, `22 zweiflüglige Türen erwartet, {#tueren} gefunden`)
	for _, t in tueren do
		local fluegel = 0
		for _, m in t.Parent:GetChildren() do
			fluegel += m:GetAttribute("Dreht") and 1 or 0
		end
		pruefe(fluegel == 2 and t:GetAttribute("Offen"), "Jede Tür hat zwei Flügel und steht am Anfang offen")
	end
	local t = tueren[1]
	local laengs = t:GetAttribute("Achse") == "x" and V(0, 0, 1) or V(1, 0, 0)
	z.hin(p, t, 0, laengs * 4)
	z.tippe(p, t)
	pruefe(not t:GetAttribute("Offen") and not t:GetAttribute("Knall"), "Langsam schließt leise")
	pruefe(z.laerm[#z.laerm].staerke == Z.Laerm.TuerLeise, "Leise Tür macht kaum Lärm")
	z.tippe(p, t)
	pruefe(not t:GetAttribute("Offen"), "Kein Flattern: kurze Pause nach jedem Wechsel")
	z.welt.laufe(1)
	pruefe(not t:GetAttribute("Offen"), "Wer davor steht, lässt sie zu")
	z.hin(p, t, 26, laengs * 0.5)
	z.welt.laufe(0.3)
	pruefe(t:GetAttribute("Offen") and t:GetAttribute("Knall"), "Im Rennen stößt man sie mit Knall auf")
	pruefe(z.laerm[#z.laerm].staerke == Z.Laerm.TuerKnall, "Der Knall ist laut")
	-- Niemand wird ausgesperrt: einer hält die Tür ständig zu, drei wollen durch
	z.hin(p, t, 0, laengs * 4)
	z.welt.laufe(1)
	for runde = 1, 6 do
		z.tippe(p, t)
		for i, wer in { q, s, u } do
			z.hin(wer, t, 13, laengs * (i - 2) * 0.8)
		end
		z.welt.laufe(1)
		pruefe(t:GetAttribute("Offen"), `Runde {runde}: Mit drei Leuten in der Tür geht sie immer wieder auf`)
		for _, wer in { q, s, u } do
			z.hin(wer, t, 0, laengs * 30)
		end
	end
	-- Falsche Nachrichten: zu weit weg, gefangen
	local vorher = #z.laerm
	z.tippe(q, t)
	z.hin(p, t, 0, laengs * 4)
	z.gesperrt[p] = true
	z.tippe(p, t)
	pruefe(t:GetAttribute("Offen") and #z.laerm == vorher, "Von weit weg oder gefangen passiert nichts")
	z.gesperrt[p] = nil
	z.tippe(p, t)
	z.start.tueren.durch(t.Position, false)
	z.welt.laufe(1)
	z.start.tueren.durch(t.Position, false)
	pruefe(t:GetAttribute("Offen"), "Auch Roan kommt durch jede Tür")
	z.tippe(p, t)
	z.start.runde()
	pruefe(t:GetAttribute("Offen"), "Neue Runde: alle Türen offen")
end

-- Licht -------------------------------------------------------------------------------------------
do
	local z = neueWelt.neu()
	local l = vier(z)
	for _, raum in { "Kunstraum", "Naturwissenschaften", "Flur unten" } do
		local schalter = z.dinge("Licht", raum)
		pruefe(#schalter >= 1, "Schalter fehlt: " .. raum)
		local k, modell = schalter[1], z.map:FindFirstChild(raum)
		local lampen = {}
		for _, o in modell:GetDescendants() do
			if o:HasTag("Lampe") then
				table.insert(lampen, { o, o.Enabled })
			end
		end
		pruefe(#lampen > 0, "Keine Lampe in " .. raum)
		for _, p in l do
			z.hin(p, k)
			z.tippe(p, k) -- alle vier gleichzeitig: nur einmal
		end
		pruefe(modell:GetAttribute("Dunkel") == true, "Licht aus in " .. raum)
		for _, v in lampen do
			pruefe(v[1].Enabled == false, "Alle Lampen sind aus")
		end
		for _, s in schalter do
			pruefe(z.knopf(s).ActionText == "Licht an", "Alle Schalter im Raum zeigen dasselbe")
		end
		z.welt.laufe(3.1)
		z.tippe(l[1], k)
		pruefe(modell:GetAttribute("Dunkel") == false, "Licht wieder an")
		for _, v in lampen do
			pruefe(v[1].Enabled == v[2], "Jede Lampe ist wieder wie vorher")
		end
		z.hin(l[1], k, 0, V(30, 0, 0))
		z.welt.laufe(3.1)
		z.tippe(l[1], k)
		pruefe(not modell:GetAttribute("Dunkel"), "Von weit weg passiert nichts")
	end
	-- Dauertippen macht kein Flackerlicht
	local k = z.dinge("Licht", "Kunstraum")[1]
	local wechsel, alt = 0, false
	z.hin(l[2], k)
	z.welt.laufe(12, function()
		z.tippe(l[2], k)
		local neu = z.map:FindFirstChild("Kunstraum"):GetAttribute("Dunkel")
		if neu ~= alt then
			wechsel, alt = wechsel + 1, neu
		end
		return false
	end)
	pruefe(wechsel <= 5, "Höchstens alle drei Sekunden ein Wechsel")
end

-- Spinde ------------------------------------------------------------------------------------------
do
	local z = neueWelt.neu(7)
	local Regeln = z.welt.lade("src/shared/Schule/Regeln")
	local Z = Regeln.Zahlen
	local spinde = z.welt.lade("src/server/Schule/Spinde").liste()
	local l = vier(z)
	pruefe(#spinde == 10, `10 Spinde zum Öffnen erwartet, {#spinde} gefunden`)
	local arten = {}
	for _, s in spinde do
		arten[s.inhalt] = (arten[s.inhalt] or 0) + 1
	end
	pruefe(arten.Kreide == 4 and arten.Zettel == 2 and arten.Schreck == 1 and arten.Leer == 3, "Inhalt falsch verteilt")
	local function finde(art)
		for _, s in spinde do
			if s.inhalt == art and not s.ding:GetAttribute("Offen") then
				return s
			end
		end
		error("kein Spind mit " .. art)
	end
	z.welt.laufe(1)
	-- Vier greifen gleichzeitig nach derselben Kreide
	local s = finde("Kreide")
	z.hin(l[1], s.ding)
	z.tippe(l[1], s.ding)
	pruefe(s.ding:GetAttribute("Offen") and s.fund ~= nil, "Kreide liegt im offenen Spind")
	local kreide = s.fund
	local knopf = z.knopf(kreide)
	for _, p in l do
		z.hin(p, kreide)
		knopf.Triggered.feuere(p)
	end
	local summe = 0
	for _, p in l do
		summe += p:GetAttribute("Kreide") or 0
	end
	pruefe(summe == 1 and s.fund == nil, "Ein Stück Kreide gibt es nur einmal")
	knopf.Triggered.feuere(l[2])
	pruefe((l[2]:GetAttribute("Kreide") or 0) <= 1 and summe == 1, "Alte Nachricht bringt nichts")
	-- Nicht mehr als sechs
	l[3]:SetAttribute("Kreide", 6)
	s = finde("Kreide")
	z.hin(l[3], s.ding)
	z.tippe(l[3], s.ding)
	z.tippe(l[3], s.fund)
	pruefe(
		l[3]:GetAttribute("Kreide") == 6 and s.fund ~= nil,
		"Mehr als sechs Stück trägt niemand, der Rest bleibt für andere"
	)
	-- Zu ist zu: durch die geschlossene Tür greift niemand
	local alt = z.knopf(s.fund)
	z.welt.laufe(1)
	z.tippe(l[3], s.ding)
	z.hin(l[4], s.ding)
	alt.Triggered.feuere(l[4])
	pruefe(l[4]:GetAttribute("Kreide") == nil, "Hinter geschlossener Spindtür greift niemand etwas heraus")
	z.welt.laufe(1)
	z.tippe(l[4], s.ding)
	z.tippe(l[4], s.fund)
	pruefe(l[4]:GetAttribute("Kreide") == 1, "Nach dem Öffnen liegt die Kreide wieder da")
	-- Zettel lesen alle
	s = finde("Zettel")
	z.hin(l[1], s.ding)
	z.tippe(l[1], s.ding)
	for _, p in l do
		z.hin(p, s.fund)
		z.tippe(p, s.fund)
		pruefe(z.satz(p) and #z.satz(p) > 20, "Den Zettel kann jeder lesen")
	end
	-- Schreck: einmal, dann 90 Sekunden Ruhe, auch in allen anderen Räumen
	s = finde("Schreck")
	z.hin(l[1], s.ding)
	z.tippe(l[1], s.ding)
	pruefe(s.ding:GetAttribute("Offen"), "Erst geht die Tür normal auf")
	z.welt.laufe(Z.Spind.SchreckNach + 0.2)
	pruefe(not s.ding:GetAttribute("Offen") and s.ding:GetAttribute("Klopfen"), "Dann schlägt sie zu und es klopft")
	local Schreck = z.welt.lade("src/server/Schule/Schreck")
	pruefe(not Schreck.darf(), "Sofort danach kein zweiter Schreck")
	z.welt.laufe(80)
	pruefe(not Schreck.darf(), "Nach 80 Sekunden noch nicht")
	z.welt.laufe(10)
	pruefe(Schreck.darf(), "Nach 90 Sekunden wieder")
	-- Neue Runde mitten im Schreck: nichts schlägt später noch zu
	z.start.runde()
	s = finde("Schreck")
	z.welt.laufe(1)
	z.hin(l[1], s.ding)
	z.tippe(l[1], s.ding)
	z.start.runde()
	local klopf = s.ding:GetAttribute("Klopfen")
	z.welt.laufe(3)
	pruefe(s.ding:GetAttribute("Klopfen") == klopf, "Alter Schreck läuft nicht in die neue Runde")
	-- Weit weg
	z.hin(l[1], spinde[1].ding, 0, V(20, 0, 0))
	z.tippe(l[1], spinde[1].ding)
	pruefe(not spinde[1].ding:GetAttribute("Offen"), "Von weit weg öffnet niemand einen Spind")
end

-- Trinkbrunnen ------------------------------------------------------------------------------------
do
	local z = neueWelt.neu()
	local Z = z.welt.lade("src/shared/Schule/Regeln").Zahlen
	local l = vier(z)
	local b = z.dinge("Brunnen")[1]
	z.welt.laufe(1)
	pruefe(#z.laerm == 0, "Am Anfang ist es still")
	for _, p in l do
		z.hin(p, b)
		z.tippe(p, b)
	end
	z.welt.laufe(Z.Brunnen.Dauer + 0.5)
	pruefe(#z.laerm == 3, `Dreimal Gurgeln erwartet, {#z.laerm} gehört`)
	pruefe((z.laerm[1].ort - b.Position).Magnitude < 1, "Der Lärm kommt vom Brunnen, nicht vom Spieler")
	pruefe(b:GetAttribute("Laeuft") == false, "Er hört von selbst auf")
	z.welt.laufe(3, function()
		z.tippe(l[1], b)
		return false
	end)
	pruefe(#z.laerm == 3, "Dauertippen bringt nichts")
	z.welt.laufe(Z.Brunnen.Pause)
	z.tippe(l[1], b)
	z.welt.laufe(1)
	pruefe(#z.laerm == 4, "Nach der Pause geht er wieder")
	z.welt.laufe(10)
	local davor = #z.laerm
	z.welt.laufe(Z.Brunnen.SelbstBis + 5)
	pruefe(#z.laerm > davor, "Ab und zu gurgelt er von allein")
	z.welt.laufe(40)
	davor = #z.laerm
	z.hin(l[1], b, 0, V(-15, 0, 0))
	z.tippe(l[1], b)
	z.welt.laufe(1)
	pruefe(#z.laerm == davor, "Von weit weg dreht ihn niemand auf")
end

-- Mischen -----------------------------------------------------------------------------------------
do
	local z = neueWelt.neu()
	local Regeln = z.welt.lade("src/shared/Schule/Regeln")
	local Z = Regeln.Zahlen
	local l = vier(z)
	local p, q = l[1], l[2]
	local kessel, glaeser = z.dinge("Mischkessel")[1], {}
	for _, g in z.dinge("Glas") do
		glaeser[g:GetAttribute("Farbe")] = g
	end
	local raum = z.map:FindFirstChild("Naturwissenschaften")
	local function bringe(wer, farbe)
		z.hin(wer, glaeser[farbe])
		z.tippe(wer, glaeser[farbe])
		pruefe(wer:GetAttribute("Glas") == farbe, farbe .. " ist nicht in der Hand")
		z.hin(wer, kessel)
		z.tippe(wer, kessel)
		pruefe(wer:GetAttribute("Glas") == nil, "Nach dem Eingießen ist die Hand leer")
	end
	z.hin(p, kessel)
	z.tippe(p, kessel)
	pruefe(z.satz(p) == "Hol zuerst ein Glas mit Farbe.", "Ohne Glas kommt ein Hinweis")
	-- Licht
	bringe(p, "Blau")
	bringe(q, "Gelb")
	pruefe(
		q:GetAttribute("Leuchtglas") ~= nil and p:GetAttribute("Leuchtglas") == nil,
		"Wer zuletzt gießt, bekommt das Leuchtglas"
	)
	for _, v in z.laerm do
		pruefe((v.ort - kessel.Position).Magnitude > 5, "Licht macht keinen Lärm")
	end
	z.welt.laufe(Z.Mischen.Lampe + 0.3)
	pruefe(q:GetAttribute("Leuchtglas") == nil, "Das Leuchtglas geht aus")
	-- Nebel
	bringe(p, "Gelb")
	bringe(p, "Rot")
	z.welt.laufe(0.3)
	pruefe(
		raum:GetAttribute("Nebel") and p:GetAttribute("ImNebel") and not l[3]:GetAttribute("ImNebel"),
		"Nur wer im Nebel steht, ist versteckt"
	)
	z.welt.laufe(Z.Mischen.Nebel + 0.3)
	pruefe(not raum:GetAttribute("Nebel") and not p:GetAttribute("ImNebel"), "Der Nebel verschwindet")
	-- Knall
	bringe(p, "Rot")
	bringe(q, "Blau")
	pruefe(
		z.laerm[#z.laerm].staerke == 1 and z.laerm[#z.laerm].ort == kessel.Position,
		"Rot und Blau knallen so laut es geht"
	)
	-- Zwei greifen nach demselben Glas
	z.welt.laufe(Z.Mischen.Zurueck + 0.3)
	z.hin(p, glaeser.Rot)
	z.hin(q, glaeser.Rot)
	z.tippe(p, glaeser.Rot)
	z.tippe(q, glaeser.Rot)
	pruefe(p:GetAttribute("Glas") == "Rot" and q:GetAttribute("Glas") == nil, "Ein Glas gibt es nur einmal")
	-- Zwei Gläser trägt niemand
	z.hin(p, glaeser.Gelb)
	z.tippe(p, glaeser.Gelb)
	pruefe(p:GetAttribute("Glas") == "Rot", "Mehr als ein Glas trägt niemand")
	-- Glas behalten, gehen oder gefangen werden blockiert niemanden
	z.welt.laufe(Z.Mischen.Tragen + 1.5)
	pruefe(p:GetAttribute("Glas") == nil and z.knopf(glaeser.Rot).Enabled, "Ein gehortetes Glas kommt zurück")
	z.hin(l[4], glaeser.Rot)
	z.tippe(l[4], glaeser.Rot)
	z.start.weg(l[4])
	z.welt.geht(l[4])
	z.welt.laufe(1.5)
	pruefe(z.knopf(glaeser.Rot).Enabled, "Wer das Spiel verlässt, nimmt kein Glas mit")
	z.hin(l[3], glaeser.Rot)
	z.tippe(l[3], glaeser.Rot)
	z.gesperrt[l[3]] = true
	z.welt.laufe(1.5)
	pruefe(l[3]:GetAttribute("Glas") == nil and z.knopf(glaeser.Rot).Enabled, "Gefangene verlieren ihr Glas")
	-- Gleiche Farbe und Reste
	bringe(p, "Rot")
	z.welt.laufe(Z.Mischen.Zurueck + 0.3)
	bringe(q, "Rot")
	local knalle = 0
	for _, v in z.laerm do -- der Brunnen im Flur gurgelt inzwischen auch
		knalle += v.staerke == Z.Laerm.Knall and 1 or 0
	end
	pruefe(knalle == 1, "Zweimal dieselbe Farbe tut nichts")
	z.welt.laufe(Z.Mischen.Rest + 0.3)
	pruefe(kessel.Parent:FindFirstChild("Fuellung").Transparency == 1, "Ein Rest verdampft")
	-- Von weit weg
	z.hin(p, kessel, 0, V(20, 0, 0))
	z.tippe(p, glaeser.Blau)
	pruefe(p:GetAttribute("Glas") == nil, "Von weit weg nimmt niemand ein Glas")
	z.start.runde()
end

-- Bilder im Kunstraum (nur das eigene Handy) ------------------------------------------------------
do
	local z = neueWelt.neu()
	local Bilder = z.welt.lade("src/client/Schule/Bilder")
	local liste, spur = z.dinge("Bild"), z.dinge("Spur")
	pruefe(#liste == 5 and #spur == 1, "Fünf Bilder und eine Spur erwartet")
	local function handy()
		return Bilder.neu({ Bild = liste, Spur = spur })
	end
	local h = handy()
	local auge = V(-44, 22, -18)
	local function schau(ziel, dauer)
		local blick = (ziel - auge).Unit
		for _ = 1, math.ceil(dauer / 0.05) do
			h.schritt(auge, blick, 0.05)
		end
	end
	local function vorn(b)
		-- Welches Bild liegt außen auf der Leinwand?
		return b.jetzt:FindFirstChild("Platz").Position, b.danach:FindFirstChild("Platz").Position
	end
	local function sichtbareSpur()
		local n = 0
		for _, t in spur[1].Parent:GetDescendants() do
			n += t:IsA("BasePart") and t.Name ~= "Ding" and t.Name ~= "Platz" and t.Transparency < 1 and 1 or 0
		end
		return n
	end
	local letztes
	for _, b in h.bilder do
		if b.nr == 5 then
			letztes = b
		end
	end
	pruefe(sichtbareSpur() == 0, "Am Anfang keine Schuhabdrücke")
	local a0, d0 = vorn(letztes)
	schau(letztes.ort, 3)
	pruefe(vorn(letztes) == a0, "Solange man hinsieht, bewegt sich nichts")
	schau(auge + V(20, 0, 0), 0.3)
	schau(letztes.ort, 0.2)
	pruefe(vorn(letztes) == a0, "Ein kurzes Blinzeln reicht nicht")
	schau(auge + V(20, 0, 0), 1)
	local a1, d1 = vorn(letztes)
	pruefe((d1 - a0).Magnitude < 0.01 and (a1 - d0).Magnitude < 0.01, "Nach dem Wegsehen liegt das nächste Bild vorn")
	pruefe(sichtbareSpur() > 0, "Roan ist weg, die Abdrücke sind da")
	schau(letztes.ort, 3)
	schau(auge + V(20, 0, 0), 3)
	pruefe((vorn(letztes) - a1).Magnitude < 0.01, "Jedes Bild wechselt nur einmal")
	h.runde()
	pruefe((vorn(letztes) - a0).Magnitude < 0.01 and sichtbareSpur() == 0, "Neue Runde: alles wie am Anfang")
end

-- Bewegung auf dem Handy --------------------------------------------------------------------------
do
	local z = neueWelt.neu()
	local Dreher = z.welt.lade("src/client/Schule/Dreher")
	local p = z.welt.spieler("S1", 0, 0)
	local dinge = { Tuer = z.dinge("Tuer"), Spind = z.dinge("Spind") }
	local h = Dreher.neu(dinge)
	local t = dinge.Tuer[1]
	local f
	for _, m in t.Parent:GetChildren() do
		f = m:GetAttribute("Dreht") and m or f
	end
	local offen = f:GetPivot()
	z.welt.laufe(1)
	local laengs = t:GetAttribute("Achse") == "x" and V(0, 0, 1) or V(1, 0, 0)
	z.hin(p, t, 0, laengs * 4)
	z.tippe(p, t)
	z.welt.laufe(2, function()
		h.schritt(z.welt.zeit)
		return false
	end)
	local zu = f:GetPivot()
	local quer = math.abs(zu.RightVector:Dot(laengs))
	pruefe(quer < 0.02, "Geschlossen stehen die Flügel genau in der Wand")
	pruefe((zu.Position - offen.Position).Magnitude < 0.001, "Die Angel bewegt sich nicht")
	-- Wer später dazukommt, sieht dieselbe Stellung
	f:PivotTo(offen)
	local spaet = Dreher.neu(dinge)
	z.welt.laufe(0.1)
	spaet.schritt(z.welt.zeit)
	pruefe(
		(f:GetPivot().RightVector - zu.RightVector).Magnitude < 0.001,
		"Auch wer später kommt, sieht die Tür geschlossen"
	)
	z.tippe(p, t)
	z.welt.laufe(2, function()
		spaet.schritt(z.welt.zeit)
		return false
	end)
	pruefe((f:GetPivot().RightVector - offen.RightVector).Magnitude < 0.001, "Und wieder ganz offen")
	-- Alle neuen Funktionen der übrigen Räume (Schwamm, Fundkiste, Kaffee, Postfach, Ball, Musik, Regal, Durchsage, Hüpfspiel, Kreideblick)
	do
		local z = neueWelt.neu()
		local p = z.welt.spieler("A", -38, 32)
		local p2 = z.welt.spieler("B", 0, 0)
		local alltag = z.start.alltag
		-- 1. Schwamm aufnehmen und einmal verbrauchen
		local schwaemme = z.dinge("Schwamm")
		pruefe(#schwaemme >= 2, "Schwämme in 1a und 1b")
		z.hin(p, schwaemme[1])
		z.tippe(p, schwaemme[1])
		pruefe(p:GetAttribute("Schwamm") == true, "Schwamm aufgenommen")
		pruefe(alltag.wischeRot(p) == true and p:GetAttribute("Schwamm") == false, "Schwamm einmal verbraucht")
		pruefe(alltag.wischeRot(p) == false, "Ohne Schwamm nichts gewischt")
		-- 2. Fundkiste: ein Fund pro Runde
		local kiste = z.dinge("Fundkiste")[1]
		p:SetAttribute("Kreide", 1)
		z.hin(p, kiste)
		z.tippe(p, kiste)
		pruefe(p:GetAttribute("Kreide") == 3, "Fundkiste gibt +2 Kreide")
		z.hin(p2, kiste)
		z.tippe(p2, kiste)
		pruefe((p2:GetAttribute("Kreide") or 0) == 0, "Fundkiste ist danach leer")
		-- 3. Klassenfoto & Anzeigetafel
		alltag.setzeStunde(2)
		pruefe(z.dinge("Klassenfoto")[1]:GetAttribute("Stunde") == 2, "Klassenfoto zeigt Stunde")
		alltag.setzeFelder(19)
		pruefe(z.dinge("Anzeigetafel")[1]:GetAttribute("Felder") == 19, "Anzeigetafel zählt Felder")
		-- 4. Kaffeemaschine lärmt 8 Sekunden
		local vorher = #z.laerm
		local kaffee = z.dinge("Kaffeemaschine")[1]
		z.hin(p, kaffee)
		z.tippe(p, kaffee)
		z.welt.laufe(9)
		pruefe(#z.laerm >= vorher + 4, "Kaffeemaschine lärmt mehrfach über 8 s")
		-- 5. Postfach gibt Hinweis
		local post = z.dinge("Postfach")[1]
		z.hin(p, post)
		z.tippe(p, post)
		pruefe(#z.saetze > 0, "Postfach liefert Hinweis")
		-- 6. Ball werfen macht Lärm
		vorher = #z.laerm
		local ball = z.dinge("Ball")[1]
		z.hin(p, ball)
		z.tippe(p, ball)
		pruefe(#z.laerm > vorher, "Ball werfen macht Lärm")
		-- 7. Musikraum: Umrisse + Lärm
		vorher = #z.laerm
		local klavier = z.dinge("Klavier")[1]
		z.hin(p, klavier)
		z.tippe(p, klavier)
		pruefe(
			(z.map:GetAttribute("UmrissBis") or 0) > z.welt.zeit and #z.laerm > vorher,
			"Klavier zeigt Umrisse und lärmt"
		)
		-- 8. Geheimregal öffnet für 20 s und klemmt niemanden ein
		local regal = z.dinge("Buchregal")[1]
		z.hin(p, regal)
		z.tippe(p, regal)
		pruefe(regal:GetAttribute("Offen") == true, "Geheimregal offen")
		p.Character.PrimaryPart.CFrame = r.CFrame.new(regal.Position)
		z.welt.laufe(22)
		pruefe(regal:GetAttribute("Offen") == true, "Niemand wird im Geheimregal eingeklemmt")
		p.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 0)
		z.welt.laufe(1)
		pruefe(regal:GetAttribute("Offen") == false, "Geheimregal schließt, sobald frei")
		-- 9. Durchsage einmal pro Stunde
		local durchsagen = 0
		alltag.hoereDurchsage(function()
			durchsagen += 1
		end)
		local mikro = z.dinge("Durchsage")[1]
		z.hin(p, mikro)
		z.tippe(p, mikro)
		z.tippe(p, mikro)
		pruefe(durchsagen == 1, "Durchsage nur einmal pro Stunde")
		alltag.setzeStunde(3)
		z.tippe(p, mikro)
		pruefe(durchsagen == 2, "In neuer Stunde wieder erlaubt")
		-- 10. Hüpfspiel 1..8 löst Pausenglocke aus
		local glocken = 0
		alltag.hoereGlocke(function(dauer)
			glocken += 1
			pruefe(dauer == 5, "Pausenglocke hält Roan 5 s an")
		end)
		local felder = {}
		for _, f in z.dinge("Huepfspiel") do
			felder[f:GetAttribute("Feld")] = f
		end
		for nr = 1, 8 do
			p.Character.PrimaryPart.CFrame = r.CFrame.new(felder[nr].Position)
			z.welt.laufe(0.25)
		end
		pruefe(
			glocken == 1 and (z.map:GetAttribute("RoanStillBis") or 0) > z.welt.zeit,
			"Hüpfspiel klingelt Pausenglocke"
		)
		-- 11. Kreideblick in 1b dreht Figuren beim Wegsehen
		local Kreideblick = z.welt.lade("src/client/Schule/Kreideblick")
		local kreideDinge = { Kreidefigur = z.dinge("Kreidefigur") }
		pruefe(#kreideDinge.Kreidefigur >= 4, "Vier Kreidefiguren in 1b")
		local blick = Kreideblick.neu(kreideDinge)
		local ort = kreideDinge.Kreidefigur[1].Position
		local auge = ort + V(0, 1, 8)
		blick.schritt(auge, (ort - auge).Unit, 0.8) -- hinsehen
		blick.schritt(auge, (auge - ort).Unit, 0.6) -- wegsehen -> dreht sich
		blick.runde()
	end
end

-- Alle Sätze gibt es auf Französisch --------------------------------------------------------------
do
	local fs = require("@lune/fs")
	local z = neueWelt.neu()
	local Texte = z.welt.lade("src/shared/Schule/Texte")
	for _, zettel in Texte.Zettel do
		pruefe(Texte.fr[zettel], "Französisch fehlt: " .. zettel)
	end
	for _, hinweis in Texte.Hinweise do
		pruefe(Texte.fr[hinweis], "Französisch fehlt: " .. hinweis)
	end
	for _, o in z.map:GetDescendants() do
		if o.ClassName == "ProximityPrompt" then
			pruefe(
				Texte.fr[o.ObjectText] and Texte.fr[o.ActionText],
				`Französisch fehlt: {o.ObjectText} / {o.ActionText}`
			)
		end
	end
	-- Knöpfe, die erst beim Spielen entstehen
	for _, satz in { "Öffnen", "Schließen", "Licht an", "Licht aus", "Kreide", "Nehmen", "Zettel", "Lesen" } do
		pruefe(Texte.fr[satz], "Französisch fehlt: " .. satz)
	end
	for _, datei in fs.readDir("src/server/Schule") do
		local code = fs.readFile("src/server/Schule/" .. datei)
		for satz in string.gmatch(code, 'umgebung%.sage%([%w]+, "(.-)"') do
			pruefe(Texte.fr[satz], "Französisch fehlt: " .. satz)
		end
		for satz in string.gmatch(code, 'u%.sage%([%w]+, "(.-)"') do
			pruefe(Texte.fr[satz], "Französisch fehlt: " .. satz)
		end
	end
end

print(`Schule OK: {zahl} Prüfungen für alle Schul-Funktionen (allein, zu viert, falsche Nachrichten).`)
