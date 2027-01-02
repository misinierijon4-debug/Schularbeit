-- Die fünf Filme während der Runde und am Ende: nur Zahlen, reine Funktion der Zeit.
-- Maße in Studs, Weltkoordinaten der Schule. Gezeichnet wird in client/FilmNachsitzen/Runde.luau.
-- Läuft in Roblox und mit Lua 5.3, daher keine Kurzformen wie += benutzen.
local M = {}
local X0 = -48 -- Mitte der Tafel in Klasse 1a

local function weich(t, a, b)
	local k = math.max(0, math.min(1, (t - a) / (b - a)))
	return k * k * (3 - 2 * k)
end
M.weich = weich
local function spur(werte, t)
	for i = 2, #werte do
		local a, b = werte[i - 1], werte[i]
		if t <= b[1] then
			return a[2] + (b[2] - a[2]) * weich(t, a[1], b[1])
		end
	end
	return werte[#werte][2]
end
M.spur = spur

-- Eine Einstellung: von, bis, Kamerapunkte { Sekunde, Ort, Blick, Winkel }
M.filme = {
	Kunst = {
		dauer = 8,
		ort = "Klasse",
		einstellungen = {
			{
				von = 0,
				bis = 6.4,
				kamera = {
					{ 0, { X0 - 1.5, 6.7, 10.6 }, { X0 - 1.1, 6.35, 0.91 }, 41 },
					{ 5.94, { X0 - 1, 6.48, 9.4 }, { X0 - 0.15, 6.2, 0.91 }, 39 },
				},
			},
			{
				von = 6.4,
				bis = 8,
				kamera = {
					{ 6.4, { X0, 4.45, 9 }, { X0, 5.35, 17 }, 47 },
					{ 7.9, { X0, 4.3, 10 }, { X0, 5.65, 17 }, 45 },
				},
			},
		},
		texte = { { 0.4, 3.4, "Er malt euch.", "Er malt dich." }, { 3.9, 6.3, "Und dann malt er sich." } },
		toene = {
			{ 0, "Ruhe", "Das Licht im Zimmer brummt nur noch leise." },
			{ 0.5, "Rotstift", "Langes, ruhiges Kratzen, ein Ansatz je Umriss." },
			{ 3.9, "Rotstift nah", "Derselbe Strich, tiefer und näher." },
			{ 6.3, "Licht weg", "Ein Schalter, alles ist kurz still." },
			{ 6.62, "Atem", "Holz knarrt direkt hinter euch." },
		},
	},
	Kreidewelt = {
		dauer = 6,
		ort = "Klasse",
		einstellungen = {
			{
				von = 0,
				bis = 6,
				kamera = {
					{ 0, { X0 + 0.35, 6.3, 7.4 }, { X0 + 0.15, 6.1, 0.91 }, 42 },
					{ 3.65, { X0, 6.2, 5.75 }, { X0, 6.2, 0.91 }, 40 },
					{ 4.7, { X0, 6.2, 5.3 }, { X0, 6.2, 0.91 }, 40 },
					{ 6, { X0, 6.2, 1.5 }, { X0, 6.2, 0.91 }, 52 },
				},
			},
		},
		texte = {},
		toene = {
			{ 0.9, "Berührung", "Ein Finger tippt auf Schiefer, es klingt wie Wasser." },
			{ 1.3, "Kreide", "Viele kurze, helle Striche laufen die Hand hinauf." },
			{ 1.6, "Staub", "Farbe rieselt wie feiner Sand." },
			{ 4.7, "Sog", "Alle Töne werden dünn und flach, dann Stille." },
		},
	},
	Sport = {
		dauer = 8,
		ort = "Turnhalle",
		einstellungen = {
			{
				von = 0,
				bis = 4.2,
				kamera = {
					{ 0, { 3, 6.4, -37 }, { 4, 14.2, -75 }, 54 },
					{ 4.2, { 5, 6.6, -39.5 }, { 7, 14.6, -75 }, 50 },
				},
			},
			{
				von = 4.2,
				bis = 6,
				kamera = {
					{ 4.2, { 16.4, 7.3, -41 }, { 10.6, 15, -75 }, 43 },
					{ 6, { 15.3, 7.7, -44.5 }, { 11.8, 15.9, -75 }, 40 },
				},
			},
			{
				von = 6,
				bis = 8,
				kamera = {
					{ 6, { 11.7, 11.9, -63.6 }, { 13, 17.6, -76 }, 39 },
					{ 7.25, { 12, 12.2, -65 }, { 13, 17.6, -76 }, 38 },
					{ 7.9, { 12.3, 13, -67.4 }, { 13, 17.1, -76 }, 38 },
				},
			},
		},
		texte = {},
		toene = {
			{ 0.9, "Schalter 1", "Die erste Lampenreihe fällt aus, hallt durch die Halle." },
			{ 1.8, "Schalter 2", "Näher an der hinteren Wand." },
			{ 2.7, "Schalter 3", "Noch näher." },
			{ 3.5, "Röhre", "Die letzte Lampe surrt und flackert zweimal." },
			{ 4.6, "Seile", "Zwei Seile ächzen unter Gewicht." },
			{ 6.85, "Ruck", "Der Tafelkopf klappt herum, Holz auf Holz." },
			{ 7.78, "Schalter 4", "Die letzte Lampe fällt aus." },
		},
	},
	Gut = {
		dauer = 22,
		ort = "Klasse",
		einstellungen = {
			{
				von = 0,
				bis = 3.8,
				kamera = {
					{ 0, { X0 - 0.9, 5.9, 9.9 }, { X0, 6.3, 3.6 }, 43 },
					{ 3.8, { X0 - 0.3, 6, 8.9 }, { X0, 6.5, 3.6 }, 41 },
				},
			},
			{
				von = 3.8,
				bis = 13.8,
				kamera = {
					{ 3.8, { X0 - 0.7, 5.9, 12.2 }, { X0 - 0.7, 5.8, 1 }, 37 },
					{ 7.4, { X0 - 0.7, 5.85, 12.3 }, { X0 - 0.6, 5.75, 1 }, 37 },
					{ 10.5, { X0, 5.75, 12.6 }, { X0, 5.58, 1 }, 37 },
					{ 13.8, { X0 + 0.7, 5.7, 11.4 }, { X0 + 0.6, 5.6, 1 }, 37 },
				},
			},
			{
				von = 13.8,
				bis = 19.5,
				kamera = {
					{ 13.8, { X0 + 0.5, 5.9, 10.4 }, { X0, 6.1, 4 }, 45 },
					{ 19.4, { X0 - 0.2, 5.7, 9.6 }, { X0, 6, 4 }, 45 },
				},
			},
			{
				von = 19.5,
				bis = 22,
				kamera = {
					{ 19.5, { X0 + 0.9, 5.8, 11.6 }, { X0 + 0.9, 5.7, 1 }, 36 },
					{ 22, { X0 + 1.9, 5.9, 9.6 }, { X0 + 2.1, 5.9, 1 }, 36 },
				},
			},
		},
		texte = { { 8.9, 12.6, "Die Stunde ist vorbei." }, { 15.8, 19.2, "Jetzt kann auch ich nach Hause." } },
		toene = {
			{ 0.5, "Kreide", "Der Mund wird fertig gezogen, ganz leise." },
			{ 2.4, "Schulglocke", "Zum ersten Mal klingt sie freundlich." },
			{ 4.3, "Wischen", "Ein Ärmel wischt langsam über die Tafel." },
			{ 6.2, "Haken", "Zwei kurze Kreidestriche." },
			{ 7.3, "Tür", "Eine gemalte Tür geht auf, Vögel und Wind." },
			{ 8.5, "Kinder", "Lachen und schnelle Schritte, nach rechts hinaus." },
			{ 15.9, "Schokolade", "Papier raschelt, ein warmer Ton." },
			{ 20, "Schritte", "Roan geht, seine kleine Glocke klingelt bei jedem Schritt." },
			{ 21.9, "Schloss", "Ein Schlüssel dreht sich." },
		},
	},
	Schlecht = {
		dauer = 15,
		ort = "Foyer",
		einstellungen = {
			{
				von = 0,
				bis = 7.6,
				kamera = {
					{ 0, { 4.6, 5.3, 37.2 }, { 0.6, 4.5, 49.5 }, 52 },
					{ 7.1, { 1.54, 4.45, 41.5 }, { 0, 4.39, 49.5 }, 49 },
				},
			},
			{
				von = 7.6,
				bis = 15,
				kamera = {
					{ 7.6, { 0.34, 5.62, 46.7 }, { 0, 5.45, 49.05 }, 42 },
					{ 13.3, { 0.17, 5.55, 47.18 }, { 0, 5.4, 49.05 }, 41 },
					{ 14.9, { 0.1, 5.5, 47.4 }, { 0, 5.36, 49.05 }, 41 },
				},
			},
		},
		texte = { { 11.9, 14.6, "Alle anwesend." } },
		toene = {
			{ 0, "Foyer", "Regen an der Tür, sonst nichts." },
			{ 3.1, "Licht", "Die Lampe in der Vitrine geht an." },
			{ 8.3, "Kreide", "Feine Striche, eine neue Bank in der Reihe." },
			{ 11.7, "Strich", "Der letzte Strich, dann Stille." },
			{ 13.7, "Blick", "Ein kurzes Quietschen: Alle auf dem Foto lächeln." },
			{ 14.55, "Gong", "Der Schulgong reißt ab." },
		},
	},
}
-- Teile der Karte, die während des Films unsichtbar sind (Mittelpunkt im Kasten): Tische und die zwei biegsamen Seile.
-- Für die Klasse reicht der Kasten bis vor die Rückwand, damit Spieler und Roan frei stehen.
M.frei = {
	Klasse = { { { -61, 0.3, 4.5 }, { -35, 5, 32 } } },
	Turnhalle = { { { 7, 1, -79 }, { 9, 24, -77 } }, { { 17, 1, -75 }, { 19, 24, -73 } } },
	Foyer = {},
}
M.reihenfolge = { "Kunst", "Kreidewelt", "Sport", "Gut", "Schlecht" }

local function punkt(k, t)
	local a = k[1]
	for i = 2, #k do
		local b = k[i]
		if t <= b[1] then
			local w = weich(t, a[1], b[1])
			local function m(p, q)
				return { p[1] + (q[1] - p[1]) * w, p[2] + (q[2] - p[2]) * w, p[3] + (q[3] - p[3]) * w }
			end
			return m(a[2], b[2]), m(a[3], b[3]), a[4] + (b[4] - a[4]) * w
		end
		a = b
	end
	return a[2], a[3], a[4]
end

-- Alles, was Bühne, Kamera und Vorschau in dieser Sekunde brauchen
function M.bild(name, t, spieler)
	local film = M.filme[name]
	t = math.max(0, math.min(t, film.dauer))
	spieler = math.max(1, math.min(4, spieler))
	local nr = 1
	for i, e in ipairs(film.einstellungen) do
		if t >= e.von then
			nr = i
		end
	end
	local ort, blick, winkel = punkt(film.einstellungen[nr].kamera, t)
	local z = { film = name, t = t, nr = nr, spieler = spieler, sicht = 1, licht = 1 }
	z.kamera = { ort = ort, blick = blick, winkel = winkel }
	for _, v in ipairs(film.texte) do
		if t >= v[1] and t < v[2] then
			z.text = spieler == 1 and v[4] or v[3]
		end
	end
	z.sicht = weich(t, 0, 0.35) * (1 - weich(t, film.dauer - 0.3, film.dauer - 0.04))
	if name == "Kunst" then
		z.licht = 1 - 0.3 * weich(t, 3.4, 5.6)
		if t > 6.2 then
			z.sicht = z.sicht * (1 - weich(t, 6.24, 6.34) + weich(t, 6.46, 6.66))
		end
		if nr == 2 then
			z.roan = { X0, 0.07, 20.6 - 1.1 * weich(t, 6.6, 7.5), math.pi }
		end
	elseif name == "Kreidewelt" then
		z.sicht = weich(t, 0, 0.35) * (1 - weich(t, 5.55, 5.95))
	elseif name == "Sport" then
		z.reihen = {
			1 - weich(t, 0.9, 0.98),
			1 - weich(t, 1.8, 1.88),
			1 - weich(t, 2.7, 2.78),
			spur({
				{ 0, 1 },
				{ 3.5, 1 },
				{ 3.56, 0.25 },
				{ 3.78, 1 },
				{ 4, 1 },
				{ 4.06, 0.35 },
				{ 4.3, 1 },
				{ 7.78, 1 },
				{ 7.84, 0 },
			}, t),
		}
		z.sicht = weich(t, 0, 0.35) * (1 - weich(t, 7.8, 7.9))
		if nr > 1 then
			z.roan = {
				13 + 0.16 * math.sin(t * 1.7),
				23.5 - 0.9 * weich(t, 4.2, 5.4) - 0.5 * weich(t, 6.9, 7.8),
				-76,
				0,
				true,
			}
		end
		z.schwung = 0.35 * math.sin(t * 1.7)
	elseif name == "Gut" then
		if nr == 1 or nr == 3 then
			z.roan = { X0 + 0.08, -0.15, 3.68, 0 }
		elseif nr == 2 and t < 8.6 then
			local x =
				spur({ { 3.8, -6.9 }, { 4.2, -6.9 }, { 5.9, 0.3 }, { 6.25, -6.4 }, { 7.15, -6.4 }, { 8.3, -11 } }, t)
			z.roan = { X0 + x, -0.15, 3.3, math.pi }
		end
		z.tuer = weich(t, 7.5, 8.5) * (1 - weich(t, 21.25, 21.8))
		z.licht = nr == 4 and 1 - 0.75 * weich(t, 19.9, 21.6) or 1
		z.gabe = weich(t, 14.3, 15.8)
		z.nehmen = weich(t, 18.2, 19.3)
		if nr == 3 then
			z.sicht = weich(t, 13.8, 14.05)
		end
	elseif name == "Schlecht" then
		z.vitrine = 0.12 + 0.88 * spur({ { 0, 0 }, { 3.1, 0 }, { 3.2, 0.8 }, { 3.35, 0.2 }, { 3.6, 1 } }, t)
		z.laecheln = weich(t, 13.7, 13.85)
		z.sicht = weich(t, 0, 0.6) * (1 - weich(t, 14.55, 14.7))
	end
	return z
end

return M
