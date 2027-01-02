-- Schlüsselbilder für Klasse 1a, Weltkoordinaten in Studs. Die Tafel schaut nach +Z.
local M = { schreck = 36.4 }
local nah = { { 0, { -48, 6.2, 6.5 }, { -48, 6.2, 0.9 }, 47 } }
local function szene(name, von, bis, stand, text, kamera)
	return { name = name, von = von, bis = bis, stand = stand, text = text, kamera = kamera or nah }
end
M.Filme = {
	lang = {
		dauer = 48,
		einstellungen = {
			szene("Fenster", 0, 3, 2.87, "Vor vielen Jahren, in einer Schule …"),
			szene("Klasse", 3, 9, 8.5, "Herr Roan war streng, aber er mochte seine Klasse."),
			szene("Versprechen", 9, 14, 13, "„Bin gleich wieder da“, sagte er."),
			szene("Heimweg", 14, 20, 18, "Er vergaß die Zeit."),
			szene("Warten", 20, 26, 25.5, "Und er wartete."),
			szene(
				"Rückfahrt",
				26,
				31,
				30.9,
				"Damit es nicht so leer war, malte er sie alle an.",
				{ { 0, { -48, 6.2, 6.5 }, { -48, 6.2, 0.9 }, 47 }, { 4.9, { -46.2, 5.2, 15 }, { -48, 5.7, 1 }, 40 } }
			),
			szene(
				"Hand",
				31,
				35,
				34.8,
				"Eines Nachts meldete sich jemand.",
				{ { 3.8, { -44.9, 6.5, 6.8 }, { -46.3, 6.2, 0.9 }, 39 } }
			),
			szene("Schiefer", 35, 39, 37.9, nil, { { 2.9, { -49.02, 5.84, 7.32 }, { -49.38, 6.28, 3.55 }, 43 } }),
			szene("Heute", 39, 44, 43.6, "Heute ist die Klasse wieder voll."),
			szene("Aufwachen", 44, 48, 47, "Setzen.", { { 3, { -46.95, 3.48, 14.05 }, { -48, 5.05, 1 }, 44 } }),
		},
	},
}
local e = M.Filme.lang.einstellungen
local function rampe(t, a, b)
	local k = math.max(0, math.min(1, (t - a) / (b - a)))
	return k * k * (3 - 2 * k)
end
local function misch(a, b, k)
	return a + (b - a) * k
end
local function vector(a, b, k)
	return { misch(a[1], b[1], k), misch(a[2], b[2], k), misch(a[3], b[3], k) }
end
local function kamera(spur, t)
	local a = spur[1]
	for i = 2, #spur do
		local b = spur[i]
		if t <= b[1] then
			local k = rampe(t, a[1], b[1])
			return vector(a[2], b[2], k), vector(a[3], b[3], k), misch(a[4], b[4], k)
		end
		a = b
	end
	return a[2], a[3], a[4]
end

-- Zu Beginn der Rückfahrt füllt dieselbe Zeichenfläche die Kamera exakt aus.
local abstand = 4.93 / (2 * math.tan(math.rad(47 / 2)))
nah[1][2][3] = 0.908 + abstand
-- Rechts neben der Kreidehand zurückfahren. Das alte Tafelbild belegt
-- anfangs 27 Prozent der Tafelbreite und genau den gesamten Bildwinkel.
e[6].kamera[1] = { 0, { -46.58, 6.56, 0.908 + abstand * 0.27 }, { -46.58, 6.56, 0.908 }, 47 }
e[7].kamera[1][1] = 4
table.insert(e[7].kamera, 1, { 0, { -45.2, 6.55, 8.8 }, { -46.45, 6.1, 0.91 }, 42 })
e[8].kamera = {
	{ 0, { -49.12, 5.92, 6.97 }, { -49.4, 6.18, 3.28 }, 40 },
	{ 1.4, { -49.12, 5.92, 6.97 }, { -49.4, 6.18, 3.28 }, 40 },
	{ 1.54, { -48.97, 5.8, 7.69 }, { -49.45, 6.31, 3.55 }, 44 },
	{ 1.91, { -49.02, 5.84, 7.32 }, { -49.38, 6.28, 3.55 }, 43 },
	{ 4, { -49.14, 5.87, 7.12 }, { -49.4, 6.25, 3.55 }, 42 },
}
e[10].kamera = {
	{ 0, { -46.95, 3.19, 13.72 }, { -47, -5.8, 1 }, 48 },
	{ 1.45, { -46.95, 3.51, 14.05 }, { -48, 5.28, 1 }, 44 },
	{ 4, { -46.95, 3.48, 14.05 }, { -48, 5.05, 1 }, 44 },
}
M.Filme.kurz = {
	dauer = 6,
	einstellungen = {
		szene("Heute", 0, 2, 1.5, nil),
		szene("Aufwachen", 2, 6, 5, e[10].text, e[10].kamera),
	},
}
M.toene = {
	{ 0, "Kreide", "Die erste lange Linie kratzt über Schiefer." },
	{ 4.2, "Klasse", "Stimmen und Lachen in der Ferne." },
	{ 8.6, "Glocke", "Das Läuten hallt durch den leeren Flur." },
	{ 12.8, "Tür", "Die alte Tür knarrt." },
	{ 13.4, "Schnee", "Schritte knirschen und entfernen sich." },
	{ 14, "Uhr", "Ticken wird schneller, ab Sekunde 20 wieder langsam." },
	{ 26, "Nähe", "Trockenes Kratzen rückt in den Raum, ab 31 Stille." },
	{ 33.1, "Hand", "Ein einzelnes dünnes Quietschen." },
	{ M.schreck, "Ruck", "Ein einziger lauter Kreidestrich." },
	{ 39, "Plätze", "Kurze, schnelle Kreidestriche." },
	{ 44, "Gong", "Schulgong beim Aufwachen." },
	{ 46.78, "Ärmel", "Wollstoff reibt über Schiefer." },
}
M.kurzToene = { { 0, "Plätze", M.toene[10][3] }, { 2, "Gong", M.toene[11][3] }, { 4.78, "Ärmel", M.toene[12][3] } }

function M.bild(art, t)
	local film = M.Filme[art]
	t = math.max(0, math.min(t, film.dauer))
	local kurz = art == "kurz"
	local nummer = kurz and 9 or 1
	for i, s in ipairs(film.einstellungen) do
		if t >= s.von then
			nummer = i + (kurz and 8 or 0)
		end
	end
	local sz = e[nummer]
	local u = kurz and (t < 2 and 39 + t * 2.5 or 42 + t) or t
	local ort, blick, winkel = kamera(sz.kamera, u - sz.von)
	local z = {
		t = u,
		n = nummer,
		zeit = t,
		einstellung = sz,
		text = sz.text,
		kamera = { ort = ort, blick = blick, winkel = winkel },
		zoom = 1,
		pan = 0,
		raum = 0,
		licht = 1,
		sicht = 1,
		hand = rampe(u, 32.84, 33.62),
		mund = rampe(u, 37.18, 38.38),
		wisch = rampe(u, 46.78, 47.6),
		dreh = rampe(u, 36.4, 36.72),
	}
	if kurz and nummer == 9 then
		z.text = nil
	end
	if nummer == 1 then
		z.zoom = 1 + 0.29 * (1 - rampe(u, 0.2, 2.4))
		z.pan = 310 * (1 - rampe(u, 0, 2.1))
	elseif nummer == 3 then
		z.pan = -51 * rampe(u, 10.8, 13.6)
	elseif nummer == 5 then
		z.zoom = 0.86 + 0.14 * rampe(u, 20, 26)
		z.pan = 65 * (1 - rampe(u, 20, 26))
	elseif nummer == 6 then
		z.raum = 1
	elseif nummer == 7 or nummer == 8 then
		z.raum = 1
		z.licht = 1 - 0.18 * rampe(u, 35, 36.35) + 0.25 * rampe(u, 36.4, 36.63)
		z.sicht = 1 - rampe(u, 38.74, 39)
	elseif nummer == 9 then
		local k = rampe(u, 43.06, 44)
		z.zoom = 1 + 3.1 * k
		z.pan = -128 * k * z.zoom
		z.sicht = rampe(u, 39, 39.3) * (1 - rampe(u, 43.58, 44))
	elseif nummer == 10 then
		z.raum = 1
		z.sicht = rampe(u, 44, 44.49) * (1 - rampe(u, 47.75, 48))
	end
	return z
end
-- Etappe 3a: nur Bildmuster, bewusst getrennt vom freigegebenen Vorspann.
-- Jeweils Zeitpunkt, Kameraposition, Blickpunkt, vertikaler Winkel in Klasse/Karte.
M.runde = {
	{
		name = "Kunst",
		dauer = 8,
		bilder = {
			{
				id = "Zeichnung",
				text = "Und dann malt er sich.",
				kamera = { 5.94, { -49, 6.48, 9.4 }, { -48.15, 6.2, 0.91 }, 39 },
			},
			{ id = "Dahinter", kamera = { 7.35, { -48, 4.35, 9.6 }, { -48, 5.55, 17 }, 46 } },
		},
	},
	{
		name = "Kreidewelt",
		dauer = 6,
		bilder = {
			{ id = "Hand", kamera = { 3.65, { -48, 6.2, 5.75 }, { -48, 6.2, 0.91 }, 40 } },
		},
	},
	{
		name = "Sport",
		dauer = 8,
		bilder = {
			{ id = "Licht", kamera = { 4.9, { 16, 7.4, -42 }, { 11, 15.3, -75 }, 42 } },
			{ id = "Seile", kamera = { 7.25, { 12, 12.2, -65 }, { 13, 17.7, -76 }, 38 } },
		},
	},
	{
		name = "Gut",
		dauer = 22,
		bilder = {
			{
				id = "Heimweg",
				text = "Die Stunde ist vorbei.",
				kamera = { 10.5, { -48, 5.75, 12.6 }, { -48, 5.58, 1 }, 37 },
			},
			{
				id = "Geschenk",
				text = "Jetzt kann auch ich nach Hause.",
				kamera = { 19.4, { -48.2, 5.7, 9.6 }, {
					-48,
					6,
					4,
				}, 45 },
			},
		},
	},
	{
		name = "Schlecht",
		dauer = 15,
		bilder = {
			{ id = "Vitrine", kamera = { 7.1, { 1.54, 4.45, 41.5 }, { 0, 4.39, 49.5 }, 49 } },
			{ id = "Foto", text = "Alle anwesend.", kamera = { 13.3, { 0.17, 5.55, 47.18 }, { 0, 5.4, 49.05 }, 41 } },
		},
	},
}
return M
