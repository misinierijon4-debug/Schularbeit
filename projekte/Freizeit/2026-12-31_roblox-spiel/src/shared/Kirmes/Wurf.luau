-- Die Wurfbude in Zahlen. Server und Handy rechnen mit denselben Formeln aus der Serverzeit, wo ein Ziel gerade steht,
-- wie hell es ist und wo der Ball fliegt. Studs und Sekunden, X nach rechts, +Z zu den Spielern.
local V = Vector3.new
local W = {
	-- Hier steht man zum Werfen
	STAND = { x1 = 49.5, x2 = 66.5, z1 = 29, z2 = 38.5 },
	TRESEN = V(58, 3.66, 29.75), -- da liegt am Ende der Chip
	LOCH = V(58, 7.7, 24.9), -- rundes Loch in der Kulisse
	LOCHRADIUS = 1.15,
	KULISSE = 24.9,
	-- Seine Füße sind hinter der Kulisse nicht zu sehen. Er steht höher, damit sein Gesicht mitten im Loch ist
	HASAN = CFrame.lookAt(V(57.9, 1.15, 23.5), V(57.9, 1.15, 40)),
	HASANTIEF = CFrame.lookAt(V(57.9, -2.4, 23.2), V(57.9, -2.4, 40)), -- getroffen: Er sackt weg

	KOPF = 1.5, -- der Ball startet so weit über der Körpermitte
	PAUSE = 0.38, -- zwischen zwei Würfen
	BALLTEMPO = 36,
	ZURUECK = 0.25, -- so weit schaut der Server zurück, weil das Bild auf dem Handy älter ist

	-- Zwei Schienen: Höhe und Tiefe des Scharniers
	SCHIENE = { { y = 3.72, z = 27 }, { y = 6.3, z = 26.1 } },
	-- arm: Scharnier bis Mitte, scheibe: Durchmesser, maske: Höhe, treffer: so weit daneben zählt noch
	ART = {
		Gross = { arm = 1.08, scheibe = 1.9, maske = 1.62, treffer = 1.2 },
		Klein = { arm = 0.9, scheibe = 1.3, maske = 1.12, treffer = 1 },
		Gesicht = { arm = 1.05, scheibe = 1.8, treffer = 0.8 },
		Letzte = { arm = 1.4, scheibe = 0, maske = 1.85, treffer = 2.4 },
	},
	HASANTREFFER = 1.5,

	-- ziel: so viele Treffer braucht die Welle, zugleich: so viele Masken stehen (1 bis 4 Spieler am Stand)
	WELLEN = {
		{
			ziel = { 7, 12, 17, 22 },
			zugleich = { 2, 3, 4, 5 },
			klein = 0,
			gesichter = 0,
			steht = { 6, 7.5 },
			plaetze = { -3.3, -1.1, 1.1, 3.3 },
			weite = 0,
			takt = 0,
		},
		{
			ziel = { 8, 15, 21, 27 },
			zugleich = { 3, 4, 5, 5 },
			klein = 2,
			gesichter = 0,
			steht = { 5, 6.5 },
			plaetze = { -2.3, 0, 2.3 },
			weite = 1.2,
			takt = 1.3,
		},
		{
			ziel = { 9, 18, 24, 30 },
			zugleich = { 3, 4, 4, 4 },
			klein = 3,
			gesichter = { 1, 2, 2, 2 },
			steht = { 3.6, 4.8 },
			plaetze = { -2.3, 0, 2.3 },
			weite = 1.2,
			takt = 2.2,
		},
	},
	FALSCH = 1.5, -- so viele Treffer kostet ein Gesicht
	ANTEIL = 0.3, -- so viel vom ganzen Fortschritt ist eine Welle. Die letzte Lampe ist Hasan

	AUF = 0.45, -- hochklappen
	UM = 0.24, -- umfallen nach einem Treffer
	AB = 0.5, -- von selbst wegklappen
	-- Dauer der Abschnitte. Letzte und Gesicht enden durch einen Wurf oder spätestens hier
	DAUER = {
		Oeffnen = 2.2,
		Pause = 1.3,
		Dunkel = 1.9,
		Stille = 1.5,
		Letzte = 3.4,
		Hand = 2.4,
		Gesicht = 16,
		Treffer = 2.2,
	},
	LAMPEN = 10,
	LATTEN = 10,
}

local function weich(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
W.weich = weich

function W.amStand(ort)
	local S = W.STAND
	return ort.X >= S.x1 and ort.X <= S.x2 and ort.Z >= S.z1 and ort.Z <= S.z2 and math.abs(ort.Y) < 12
end

------------------------------------------------------------------ Ziele: z = { Art, Reihe, X, Weite, Takt, Seit, Auf, Ab, Wucht }
function W.steht(z, t)
	return t >= z.Auf + 0.12 and t < z.Ab
end
-- Wie weit es nach hinten liegt, in Grad. 0 steht, 100 liegt
function W.neigung(z, t)
	if t >= z.Ab then
		local s = (t - z.Ab) / (z.Wucht and W.UM or W.AB)
		return 100 * math.min(1, z.Wucht and s ^ 1.6 or weich(s))
	end
	local s = math.clamp((t - z.Auf) / W.AUF, 0, 1) - 1
	return 100 * (1 - (1 + 2.7 * s ^ 3 + 1.7 * s ^ 2)) -- schwingt am Ende kurz über
end
-- Lage der Scheibenmitte, Schauseite nach +Z
function W.lage(z, t)
	local S, A = W.SCHIENE[z.Reihe], W.ART[z.Art]
	local u = (t - z.Seit) * z.Takt
	local x = W.LOCH.X + z.X + z.Weite * math.sin(u)
	local wiegen = z.Weite * z.Takt * math.cos(u) * -0.05 + 0.025 * math.sin(t * 2.1 + z.X)
	return CFrame.new(x, S.y, S.z)
		* CFrame.Angles(-math.rad(W.neigung(z, t)), 0, 0)
		* CFrame.Angles(0, 0, wiegen)
		* CFrame.new(0, A.arm, 0)
end

-- Wie weit der Strahl an einem Ort vorbeigeht. Hinter dem Werfer: unendlich
local function daneben(von, richtung, ort)
	local s = (ort - von):Dot(richtung)
	return s > 0 and (von + richtung * s - ort).Magnitude or math.huge
end
W.daneben = daneben

-- Welches Ziel ein Wurf trifft. Masken großzügig und auch da, wo sie eben noch waren.
-- Gesichter nur, wenn man wirklich darauf zielt. alt: so alt ist das Bild beim Werfer ungefähr
function W.finde(von, richtung, ziele, t, alt)
	local beste, wert
	for nr, z in ziele do
		local A = W.ART[z.Art]
		if z.Art == "Gross" or z.Art == "Klein" then
			for i = 0, 3 do
				local t2 = t - W.ZURUECK * i / 3
				if not z.Wucht and W.steht(z, t2) then
					local q = daneben(von, richtung, W.lage(z, t2).Position) / A.treffer
					if q <= 1 and (not wert or q < wert) then
						beste, wert = nr, q
					end
				end
			end
		end
	end
	if beste then
		return beste
	end
	for nr, z in ziele do
		if z.Art == "Gesicht" and not z.Wucht and W.steht(z, t) and W.steht(z, t - alt) then
			if daneben(von, richtung, W.lage(z, t - alt).Position) <= W.ART.Gesicht.treffer then
				return nr
			end
		end
	end
	return nil
end

------------------------------------------------------------------ Ball
-- Wohin ein Wurf ohne Treffer fliegt: in die Kulisse oder weit vorbei
function W.vorbei(von, richtung)
	local s = richtung.Z < -0.05 and (W.KULISSE + 0.1 - von.Z) / richtung.Z or 18
	local ort = von + richtung * math.min(s, 18)
	return V(ort.X, math.max(ort.Y, 0.3), ort.Z)
end
function W.flugdauer(von, nach)
	return math.clamp((nach - von).Magnitude / W.BALLTEMPO, 0.16, 0.5)
end
-- anteil: 0 in der Hand, 1 im Ziel
function W.ball(von, nach, anteil)
	local bogen = 0.055 * (nach - von).Magnitude
	return von:Lerp(nach, anteil) + V(0, 4 * bogen * anteil * (1 - anteil), 0)
end

------------------------------------------------------------------ Bühne: akt und s (Sekunden seit seinem Beginn)
-- Rollladen: 0 unten, 1 oben. Er ruckelt beim ersten Anheben
function W.rollladen(akt, s)
	if akt ~= "Oeffnen" then
		return akt == "Zu" and 0 or 1
	end
	return 0.05 * weich(s / 0.25) + 0.95 * weich((s - 0.55) / 1.45)
end
-- Der Deckel hinter dem Loch: 0 zu, 1 offen
function W.deckel(akt, s)
	if akt == "Dunkel" then
		return weich((s - 1.3) / 0.6)
	elseif akt == "Treffer" then
		return 1 - weich((s - 0.75) / 0.14)
	end
	return (akt == "Stille" or akt == "Letzte" or akt == "Hand" or akt == "Gesicht") and 1 or 0
end
-- Die lange Hand: 0 hinter der Kulisse, 1 an der Maske. Danach nimmt sie die Maske mit
function W.hand(akt, s)
	if akt ~= "Hand" then
		return 0
	end
	return s < 1 and weich(s / 0.6) or 1 - weich((s - 1) / 0.5)
end
function W.geholt(akt, s)
	return akt == "Hand" and weich((s - 1) / 0.5) or 0
end
-- Innenlicht, Strahler auf das Loch, Licht vor der Bude, jeweils 0 bis 1. Sanftes Flackern, kein Blitzen
function W.licht(akt, s, t)
	if akt == "Zu" then
		return 0, 0, 0.8 + 0.14 * math.sin(t * 1.3) + 0.06 * math.sin(t * 3.1)
	elseif akt == "Oeffnen" then
		return weich((s - 0.5) / 1.5), 0, 0.8 - 0.5 * weich(s / 2)
	elseif akt == "Dunkel" then
		local glimmen = 0.7 + 0.3 * math.cos(s * 2 * math.pi * 1.5)
		local rest = 1 - weich(s / 1.7)
		return 0.02 + 0.98 * rest * glimmen, 0, 0.3 * rest
	elseif akt == "Stille" then
		return 0.02, 0, 0
	elseif akt == "Letzte" then
		return 0.02, 0.8 * weich(s / 1.6), 0
	elseif akt == "Hand" then
		return 0.02, 0.8 * (1 - weich((s - 1) / 0.45)), 0
	elseif akt == "Gesicht" then
		return 0.02, weich(s / 0.9), 0
	elseif akt == "Treffer" then
		return 0.02 + 0.98 * weich((s - 1) / 1), 1 - weich((s - 0.8) / 0.4), 0.3 * weich(s - 1)
	end
	return 1, 0, 0.3
end

return W
