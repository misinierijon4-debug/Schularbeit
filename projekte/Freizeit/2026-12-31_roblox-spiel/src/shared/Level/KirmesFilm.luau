-- Standproben in lokalen Roblox-Koordinaten. Kamera = Zeit, Ort, Blick, vertikaler Bildwinkel.
local M = { schlag = 0.42, schreck = 41.2, dauer = 46 }
M.einstellungen = {
	{ von = 0, bis = 3, kamera = { { 2.1, { 0, 5, 16 }, { 0, 5, 0 }, 35 } } },
	{ von = 3, bis = 9, kamera = { { 7.14, { 0, 9, 52 }, { 0, 14, 0 }, 46 } } },
	{ von = 9, bis = 15, kamera = { { 12.6, { 3, 3, 12 }, { 0, 4.15, 0 }, 45 } } },
	{ von = 15, bis = 19, kamera = { { 17.64, { 0, 1, 6 }, { 0, 1.35, 0 }, 38 } } },
	{ von = 19, bis = 25, kamera = { { 22.26, { 0, 1, 4 }, { 0, 0, 0 }, 34 } } },
	{ von = 25, bis = 31, kamera = { { 29.4, { 0, 4, 10 }, { 0, 4, 0 }, 42 } } },
	{ von = 31, bis = 35, kamera = { { 34.44, { 0, 2, 3 }, { 0, 0.32, 0 }, 32 } } },
	{ von = 35, bis = 40, kamera = { { 38.64, { 0, 4, 16 }, { 0, 6, -5 }, 41 } } },
	{ von = 40, bis = 43, kamera = { { 41.36, { 1.7, 7, 9 }, { 1.7, 8.2, -6 }, 38 } } },
	{ von = 43, bis = 46, kamera = { { 45.36, { 0, 5, 29 }, { 0, 8.1, 12 }, 43 } } },
}
M.kurz = 6
M.texte = {
	{ 0.25, 2.95, "Meine Damen und Herren!" },
	{ 3.45, 8.45, "Früher war hier jeden Abend alles voll." },
	{ 9.42, 14.34, "Und der Star war Hasan." },
	{ 15.7, 18.85, "Bis alle über ihn lachten." },
	{ 19.42, 23.94, "Da schnitzte er sich ein Lächeln." },
	{ 25.42, 30.6, "Jetzt lacht niemand mehr über ihn." },
	{ 31.13, 34.9, "Heute Nacht gibt es noch eine Vorstellung." },
	{ 35.42, 39.64, "Ihr seid die Ehrengäste." },
	{ 43.16, 45.94, "Einer von euch gehört schon mir." },
}
M.kurztexte = { { 1.8, 5.65, "Die Vorstellung beginnt." } }
M.toene = {
	{ 0, "Wirbel", "Leise Trommel bis zur Öffnung" },
	{ 0.42, "Licht", "Schalter des Verfolgers" },
	{ 2.94, "Orgel", "Drehorgel im Dreiertakt, ein Schlag alle 0,42 s" },
	{ 3.36, "Platz", "Gemurmel und Fahrgeschäfte" },
	{ 9.24, "Beifall", "Breiter Applaus im Zelt" },
	{ 15.12, "Sturz", "Orgel abreißen lassen, Hut schlägt auf" },
	{ 15.96, "Lachen", "Publikum, im Raum verteilt" },
	{ 19.32, "Holz", "Schabendes Messer" },
	{ 23.52, "Atem", "Enger Klang hinter Holz" },
	{ 25.2, "Klatschen", "Immer genauer im Dreiertakt" },
	{ 31, "Wind", "Windstoß, dann eine Kette" },
	{ 35.7, "Schatten", "Je Spieler ein Schlag im Abstand von 0,42 s, mindestens zwei" },
	{ 40, "Stille", "Alle Spuren aus" },
	{ 41.2, "Becken", "Ein Schlag genau zur Kopfdrehung" },
	{ 43.26, "Orgel", "Verstimmter Einsatz" },
}
M.kurztoene =
	{ { 0.42, "Licht", "Schalter" }, { 1.68, "Trommel", "Walzertakt" }, { 3.78, "Hut", "Filz streift die Krempe" } }
local function weich(a, b, t)
	local x = math.max(0, math.min(1, (t - a) / (b - a)))
	return x * x * (3 - 2 * x)
end
local function spur(keys, t)
	for i = 2, #keys do
		local a, b = keys[i - 1], keys[i]
		if t <= b[1] then
			return a[2] + (b[2] - a[2]) * weich(a[1], b[1], t)
		end
	end
	return keys[#keys][2]
end
function M.bild(t, gruppe, los, kurz)
	local dauer = kurz and M.kurz or M.dauer
	t = math.max(0, math.min(t, dauer))
	local n = 1
	while n < 10 and t >= M.einstellungen[n].bis do
		n = n + 1
	end
	if kurz then
		n = t < 1.68 and 1 or (t < 3.36 and 8 or 9)
	end
	local e = M.einstellungen[n]
	local k = e.kamera[1]
	local a = math.max(2, gruppe)
	local w = math.min(6.8, 16 / a)
	local hut = 1 + los % a
	local x = (hut - (a + 1) / 2) * w
	local u = t - e.von
	if kurz then
		u = n == 1 and t or (n == 8 and (t - 1.68) * 2.95 or t - 3.36)
	end
	local phase = t * 2 * math.pi / M.schlag
	local sturz = weich(14.22, 15.19, t)
	local dreh = kurz and 3.78 or M.schreck
	local kopf = weich(dreh, dreh + 0.16, t)
	local z = {
		t = t,
		nr = n,
		u = u,
		einstellung = e,
		kurz = kurz,
		spieler = gruppe,
		schatten = a,
		abstand = w,
		zylinder = hut,
		kopf = kopf,
		schlag = phase,
		walzer = phase / 3,
		sturz = sturz,
		hut = kurz and weich(3.38, 3.77, t) or weich(40.66, 40.99, t),
		ziehen = kurz and (weich(3.78, 4.36, t) - weich(4.8, 5.58, t)) or 0,
		licht = 1,
		augen = 0,
		blende = 1,
		neigung = 0,
		farbe = ({ 1, 1, 0.9, 0.78, 0.63, 0.47, 0.08, 0.04, 0, 0 })[n],
	}
	local function kamera(px, py, pz, bx, by, bz, f)
		z.kamera = { ort = { px, py, pz }, blick = { bx, by, bz }, winkel = f }
	end
	kamera(k[2][1], k[2][2], k[2][3], k[3][1], k[3][2], k[3][3], k[4])
	if n == 1 then
		z.blende = weich(0.34, 0.46, t)
		z.offen = 0
	elseif n == 2 then
		local f = weich(0, 6.7, u)
		z.offen = weich(0, 1.03, u)
		kamera(-4 + 5 * f, 7 + 3 * f, 60 - 13 * f, -3 + 4 * f, 14, 0, 46)
	elseif n == 3 then
		local r = -0.86 + 1.72 * weich(-1, 7, u)
		kamera(
			12.5 * math.sin(r),
			3.7 - 0.55 * math.sin(u * 0.53) - 0.64 * sturz,
			12.5 * math.cos(r),
			0,
			4.2 - 0.45 * sturz,
			0,
			47
		)
		z.neigung = -7 * sturz
	elseif n == 4 then
		local f = weich(0, 1.32, u)
		z.roll = weich(-0.26, 3.25, u)
		z.hutX = -2.5 + 3.7 * z.roll
		z.hutY = 0.98 + 3 * (1 - f) + 0.43 * math.abs(math.sin((u - 1.32) * 7)) * f * (1 - z.roll)
		kamera(z.hutX - 0.57, 3.8 - 2.86 * f, 7 - f, z.hutX - 0.54, z.hutY + 0.27, 0, 39)
		z.neigung = -7 + 14 * f - 7 * weich(1.32, 3.5, u)
	elseif n == 5 then
		z.maske = weich(3.58, 5.87, u)
		z.augen = weich(5.17, 5.86, u)
		z.blende = 1 - weich(5.35, 5.95, u)
		kamera(0.55 * (1 - weich(0, 3, u)), 0.75 - 0.75 * weich(0, 4, u), 4.58 - 0.65 * weich(0, 3, u), 0, 0, 0, 34)
	elseif n == 6 then
		z.augen = 1
		z.masken = 0
		for i = 1, 12 do
			local dt = u - i * 0.42
			if dt >= 0 then
				z.masken = i
			end
			if math.abs(dt) < 0.10 then
				z.licht = 0.28 + 0.72 * math.abs(dt) / 0.10
			end
		end
	elseif n == 7 then
		local f = weich(0, 3.48, u)
		z.flug = 1 - f
		kamera(0.4 * (1 - f), 1.04 + 1.12 * f, 3.25 - 6 * z.flug, 0, 0.33 + 0.42 * z.flug, -6 * z.flug, 36)
	elseif n == 8 then
		local f = weich(0, 5, u)
		z.licht = 0.23 + 0.77 * weich(0.4, 0.75, u)
		kamera(0, 2.5 + 2 * f, 18 - 2 * f, 0, 5 + 1.1 * f, -5, 42)
	elseif n == 9 then
		local r = spur({ { dreh, 0 }, { dreh + 0.13, 1 }, { dreh + 0.36, 0.83 } }, t)
		local f = weich(0, 1.06, u)
		kamera(x * 0.65 * f, 6.65 + 0.35 * f, 12 - 3 * r, x * 0.65 * f, 7.3 + 0.8 * f, -6, 39)
		z.neigung = 2.4 * math.sin((t - dreh) * 33) * r * (1 - weich(dreh + 0.1, dreh + 0.4, t))
	else
		local f = weich(0, 1.08, u)
		z.lampe = spur({ { 0, 0 }, { 0.49, 0 }, { 0.56, 1 }, { 0.76, 0.28 }, { 1, 1 }, { 2.45, 0.84 }, { 2.81, 0 } }, u)
		kamera(-1.42 + 0.62 * f, 4.65 + 0.2 * f, 36 - 7 * f, -1.42 + 0.62 * f, 4.9 + 3.2 * f, 12, 47 - 5 * f)
		z.blende = weich(0.5, 0.78, u) + 0.95 * (1 - weich(0.22, 0.41, u))
		z.blende = z.blende * (1 - weich(2.58, 3, u))
	end
	if kurz then
		z.blende = z.blende * (1 - weich(5.66, 6, t))
	end
	if n >= 2 and n <= 8 then
		z.blende = z.blende * (0.16 + 0.84 * weich(0, 0.22, u))
	end
	for _, v in ipairs(kurz and M.kurztexte or M.texte) do
		if v[1] <= t and t < v[2] then
			z.text = v[3]
		end
	end
	return z
end

-- Die Nummern 11–21 identifizieren die Motive der Standproben, 22/23 die Anschlüsse.
M.runden = {
	{
		name = "Einlass",
		dauer = 8,
		texte = { { 1.3, 5.7, "Manege frei für meine Ehrengäste!" } },
		toene = {
			{ 0, "Getriebe", "Rückwärts anlaufende Orgelwalze" },
			{ 1.26, "Seile", "Drei gespannte Fäden" },
			{ 4.62, "Schuhe", "Beide Sohlen auf dem Holz" },
			{ 6.3, "Verbeugung", "Frack raschelt, höflicher Trommelschlag" },
		},
	},
	{
		name = "Tausch",
		dauer = 5,
		privat = true,
		texte = { { 1.6, 4.85, "Die hier passt dir." } },
		toene = {
			{ 0.42, "Haken", "Metall streift über Holz" },
			{ 1.68, "Blättern", "Drei Masken schlagen aneinander" },
			{ 3.36, "Angebot", "Stimme ganz nah" },
		},
	},
	{
		name = "Anklage",
		dauer = 6,
		texte = { { 2.8, 5.65, "Bravo, ihr habt mich gefunden!" } },
		toene = {
			{ 0.42, "Verfolger", "Schalter" },
			{ 0.84, "Riss", "Splitterndes Holz" },
			{ 2.1, "Enttarnung", "Maske springt auf" },
			{ 3.36, "Beifall", "Drei einzelne Schläge, Abstand 0,84 s" },
		},
	},
	{
		name = "Finale",
		dauer = 7,
		texte = { { 0.45, 3.45, "Glaubt ihr, ich sehe euch nicht?" } },
		toene = {
			{ 1.26, "Hals", "Holzgelenke drehen sich" },
			{ 4.62, "Einrasten", "Trockenes Klicken" },
			{ 5.46, "Stille", "Nur ein kurzer Atemzug" },
		},
	},
	{
		name = "Gut",
		dauer = 20,
		ende = true,
		texte = {
			{ 2.15, 5.14, "Diesmal lacht niemand." },
			{ 9.6, 12.9, "Du kannst sie abnehmen." },
			{ 15.8, 19.3, "Das hier gehört euch." },
		},
		toene = {
			{ 1.26, "Sturz", "Der gleiche Hut wie im Vorspann" },
			{ 3.36, "Stille", "Niemand lacht" },
			{ 6.72, "Griff", "Handschuhe berühren sich" },
			{ 10.08, "Schnalle", "Maskenband löst sich" },
			{ 12.6, "Applaus", "Einzelne Hände, dann das ganze Zelt" },
			{ 16.8, "Geschenk", "Goldpapier raschelt" },
		},
	},
	{
		name = "Schlecht",
		dauer = 15,
		ende = true,
		texte = { { 0.3, 3.02, "Wir haben es geschafft!" }, { 9.4, 13.96, "Die Vorstellung endet nie." } },
		toene = {
			{ 0, "Flucht", "Laufende Schritte" },
			{ 3.36, "Scheibe", "Leises Glasklirren" },
			{ 5.46, "Maske", "Zwei Holzschläge" },
			{ 8.4, "Schnitt", "Dunkelheit" },
			{ 9.24, "Publikum", "Alle klatschen alle 0,42 Sekunden" },
		},
	},
}

function M.rundenbild(id, t, anzahl, wahl, privat)
	local plan = assert(M.runden[id], "Unbekannter Kirmesfilm: " .. tostring(id))
	t = math.max(0, math.min(plan.dauer, t))
	local function w(a, b)
		return weich(a, b, t)
	end
	local z = {
		id = id,
		t = t,
		spieler = anzahl,
		wahl = wahl,
		augen = 0,
		neigung = 0,
		licht = 1,
		farbe = 0.58,
		blende = w(0, 0.29) * (1 - w(plan.dauer - 0.37, plan.dauer)),
		schlag = 2 * math.pi * t / M.schlag,
	}
	local function cam(n, x, y, d, bx, by, bd, f)
		z.nr = n
		z.kamera = { ort = { x, y, d }, blick = { bx, by, bd }, winkel = f }
	end
	if plan.privat and not privat then
		z.dunkel = true
		z.blende = 0
		cam(0, 0, 0, 2, 0, 0, 0, 40)
		return z
	end
	for _, v in ipairs(plan.texte) do
		if t >= v[1] and t < v[2] then
			z.text = v[3]
		end
	end
	if id == 1 then
		local ab = w(0.42, 4.62)
		z.hoehe = 3.54 * (1 - ab) + 0.14 * math.abs(math.sin((t - 4.62) * 8)) * w(4.62, 4.71) * (1 - w(4.62, 5.4))
		z.bogen = 0.87 * (w(5.04, 6.37) - w(6.76, 7.88))
		z.rad = -2.6 * (1 - (1 - w(0, 5.04)) ^ 2)
		local a = w(4.2, 7.9)
		cam(
			11 + math.floor(a + 0.5),
			-1.4 + 1.4 * ab + 6 * a,
			3.6 + 0.83 * a,
			36 - 5 * ab - 5.4 * a,
			0,
			8.35 - 3.91 * ab,
			13 + 3 * a,
			39 + 3 * a
		)
	elseif id == 2 then
		local a = w(0, 2.65)
		z.reichen = w(2.55, 4.08)
		z.farbe = 0.45
		cam(t < 2.52 and 13 or 14, 0.57 - 0.57 * a, 5.68 + 0.18 * a, 9.2 - 0.84 * a, 0, 5.86 + 0.16 * a, 0, 43 - 7 * a)
	elseif id == 3 then
		z.riss = w(0.84, 1.94)
		z.auf = w(2.1, 2.77)
		z.klatsch = w(2.7, 3.27) * (0.5 + 0.5 * math.cos(z.schlag / 2)) ^ 2
		z.licht = 0.14 + 0.86 * w(0.32, 0.45)
		z.neigung = 3 * math.sin(t * 53) * w(2, 2.1) * (1 - w(2.11, 2.55))
		if t < 2.1 then
			cam(15, 0, 4.61, 6.3 - 1.4 * w(0, 2), 0, 4.5, 0, 32)
		else
			cam(16, 1.3 * w(2.8, 5.94), 4.4, 8.2 + 1.8 * z.auf - 1.1 * w(3, 6), 0, 5.13, 0, 44 - 5 * w(3, 6))
		end
	elseif id == 4 then
		local a = w(0.2, 5.84)
		z.dreh = math.pi * (0.3 * w(1.26, 2.5) + 0.53 * w(2.55, 4.28) + 0.17 * w(4.43, 4.62))
		z.neigung = -3.6 * math.sin(math.pi * a)
		z.farbe = 0.52 - 0.43 * a
		cam(17, 1.56 - 2.03 * a, 5.8 + 0.52 * a, 9.3 - 4.64 * a, 0, 6.41 + 0.68 * a, 0, 40 - 4 * a)
	elseif id == 5 then
		z.farbe = 0.28 + 0.18 * w(7, 9) + 0.23 * w(11, 13) + 0.31 * w(14, 16.8)
		z.licht = 0.89 + 0.11 * w(10, 15)
		z.fall = w(0.68, 1.7)
		z.hilfe = w(4.56, 6.72)
		z.hoch = w(7.1, 9.36)
		z.ab = w(10.08, 12.58)
		z.gabe = w(14.65, 16.8)
		if t < 1.68 then
			cam(22, 2.5, 3.6 - 1.23 * z.fall, 13, 0, 4.32 - 1.6 * z.fall, 0, 46)
			z.neigung = -6 * z.fall
		elseif t < 7.98 then
			local a = w(1.68, 4.25)
			cam(18, -1.48 + 1.48 * a, 1.58 - 0.53 * a + z.hoch, 7.41 - 1.6 * a, 0, 1.22 + z.hoch, 0, 42 - 5 * a)
		else
			local a = w(8.2, 18)
			cam(
				19,
				-1.3 + 2.96 * a,
				2.4 + 3.49 * z.hoch,
				13 - 4.65 * a,
				-1.16 + 1.2 * a,
				3.2 + 1.98 * z.hoch,
				0,
				45 - 3 * a
			)
		end
	else
		z.farbe = 0.45 - 0.36 * w(3.1, 9.2)
		z.maske = w(5.22, 5.56)
		if t < 3.36 then
			local a = w(-0.6, 3.9)
			cam(23, 0.14 * math.sin(12 * t), 4.4 + 0.13 * math.cos(16 * t), 24 - 23 * a, 0, 4, -12, 65)
			z.neigung = 2.7 * math.sin(t * 9)
		elseif t < 8.4 then
			local a = w(3.36, 7.52)
			cam(20, 1.1 - 0.76 * a, 4.4, 10 - 2 * a, 0, 4.26, 0, 37 + 3 * (anzahl - 2))
			z.blende = (1 - w(5.14, 5.38) + w(5.4, 5.61)) * (1 - w(8, 8.4))
		else
			local a = w(8.4, 14.9)
			cam(21, 0, 4.49, 5.3 + 4.43 * a, 0, 4.31, 0, 37 + 5 * a + 3 * (anzahl - 2))
			z.blende = z.blende * w(8.55, 9.2)
		end
	end
	return z
end
return M
