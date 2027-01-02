-- Was man in der Nacht auf Hasans Kirmes hört: seine Holzschritte, die verstimmte Orgel aus seiner Richtung, Musik und
-- alle Geräusche, die der Server meldet. Nur vorhandene Aufnahmen, mit Tempo und Lautstärke umgeformt.
-- Jeder Ton wird höchstens zweimal gebaut und dann immer wieder benutzt.
local SoundService = game:GetService("SoundService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Musikwahl = require(Shared:WaitForChild("Musikwahl"))
local Bewegung = require(Shared:WaitForChild("Level"):WaitForChild("HasanBewegung"))
local Posen = require(Shared:WaitForChild("HasanPosen"))
local J = require(Shared:WaitForChild("Kirmes"):WaitForChild("Jagd"))
local Geraeusch = require(script.Parent.Parent:WaitForChild("Geraeusch"))
local M = {}

M.SCHRITTWEITE = 45 -- ab hier (Studs) hört man ihn gehen
M.STILLE = 2.6 -- nach dem Vorhang
local ORGELWEITE = 105
local STUECKE = { Suche = 0.84, Spannung = 0.9, Jagd = 0.95, Flucht = 0.96 } -- Name = Tempo, tiefer als in der Fabrik
local LAUT = { Suche = 0.42, Spannung = 0.55, Jagd = 0.5, Flucht = 0.5 }

-- Je Ton eine oder mehrere Schichten: Aufnahme, Lautstärke, Tempo, Hörweite, nach Sekunden, höchstens so lang
M.TOENE = {
	Ballnahme = { { "Knopf", 0.5, 1.5, 40 }, { "Aufprall", 0.25, 1.9, 40 } },
	Ballkorb = { { "Aufprall", 0.5, 1.25, 60 }, { "Knopf", 0.4, 0.9, 60, 0.12 }, { "Batterie", 0.3, 1.3, 60, 0.18 } },
	Aufprall = { { "Aufprall", 0.7, 1.35, 75 }, { "Knopf", 0.35, 0.7, 75 } },
	Spindtuer = { { "Schalter", 0.55, 0.7, 50 }, { "Aufprall", 0.35, 0.8, 50, 0.16 } },
	Klatschen = { { "Knopf", 0.9, 0.55, 90 }, { "Aufprall", 0.7, 1.8, 90 } },
	Kichern = { { "Kichern1", 0.5, 0.92, 95, 0, 3.4 } },
	Starren = { { "Entdeckt", 0.5, 0.85 }, { "Schritt2", 0.7, 0.62, 80 } },
	Stimme = { { "Kichern3", 0.75, 0.84, 45, 0, 2.2 }, { "Hall", 0.18, 0.6, 45 } },
	TuerAuf = { { "Schalter", 0.6, 0.55, 60 }, { "Rolltor", 0.35, 1.5, 60, 0.1, 2.2 } },
	TorAuf = { { "Rolltor", 0.9, 0.62, 260, 0, 11.5 }, { "Hall", 0.3, 0.5, 260 } },
	ChipNimm = { { "Geschafft", 0.5, 1.15 }, { "Batterie", 0.35, 1.5 } },
	ChipRein = { { "Schalter", 0.7, 1.2, 70 }, { "Batterie", 0.6, 0.8, 70, 0.2 }, { "Befreit", 0.45, 0.85, 120, 0.5 } },
	Umfallen = { { "Statue", 0.5, 0.75, 90 }, { "Aufprall", 0.6, 0.6, 90, 0.1 } },
	-- Nachrichten ohne eigenen Tonnamen
	Gong = { { "Befreit", 0.34, 0.5, nil, 0, 2.4 }, { "Fluestern", 0.22, 0.86, nil, 0.9, 2.6 } },
	KarteNeu = { { "LuftEin", 0.7, 0.72 }, { "Batterie", 0.5, 0.6, nil, 0.25 }, { "Schritt4", 0.3, 0.5 } },
	KarteWeg = { { "LuftAus", 0.5, 0.8 } },
	Verbrannt = { { "Dampf", 0.4, 1.5, nil, 0, 1.2 }, { "Geschafft", 0.4, 1.3, nil, 0.4 } },
	Vorhang = { { "Aufprall", 0.7, 0.9, 80 }, { "Dampf", 0.4, 2.1, 80, 0, 0.5 } },
	Getroffen = { { "Statue", 0.7, 1.15, 100 }, { "Knopf", 0.8, 0.5, 100 }, { "Kichern2", 0.3, 0.7, 70, 0.5, 1.6 } },
	Fang = { { "Schreck", 0.55, 0.92 }, { "Kichern2", 0.5, 0.8, nil, 1, 2 } },
	Befreit = { { "Befreit", 0.6, 1.1, 110 } },
	Klappern = {
		{ "Knopf", 0.8, 0.8, 95 },
		{ "Knopf", 0.7, 0.95, 95, 0.16 },
		{ "Knopf", 0.8, 0.75, 95, 0.33 },
		{ "Knopf", 0.6, 0.9, 95, 0.52 },
	},
	Knarren = { { "Aufzug", 0.16, 0.5, 60, 0, 5 } },
	Gewonnen = { { "Sieg", 0.55, 0.95 } },
	Verloren = { { "Verloren", 0.5, 0.85 } },
}

-- Ein kleiner Vorrat je Schicht: zwei feste Töne, die sich abwechseln
local function vorrat()
	local lager = {}
	local function ton(schicht)
		local platz = Instance.new("Attachment")
		platz.Name = "Nachtton"
		platz.Parent = workspace.Terrain
		local s = Geraeusch.fest(schicht[1], platz)
		s.RollOffMode = Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance = 9
		return { s = s, platz = platz, nr = 0 }
	end
	local function spiele(schicht, ort)
		local l = lager[schicht]
		if not l then
			l = { stelle = 0 }
			lager[schicht] = l
		end
		l.stelle = l.stelle % 2 + 1
		l[l.stelle] = l[l.stelle] or ton(schicht)
		local t = l[l.stelle]
		t.nr += 1
		local nr = t.nr
		local raum = schicht[4] and typeof(ort) == "Vector3"
		t.s.Parent = raum and t.platz or SoundService
		if raum then
			t.platz.WorldPosition = ort
			t.s.RollOffMaxDistance = schicht[4]
		end
		t.s.Volume = schicht[2]
		t.s.PlaybackSpeed = schicht[3] * (0.97 + 0.06 * math.random())
		t.s:Play()
		if schicht[6] then -- ausklingen lassen statt abschneiden
			for i = 1, 5 do
				task.delay(schicht[6] - 0.5 + 0.1 * i, function()
					if t.nr == nr then
						t.s.Volume = schicht[2] * (1 - i / 5)
						if i == 5 then
							t.s:Stop()
						end
					end
				end)
			end
		end
	end
	return function(name, ort)
		for _, schicht in M.TOENE[name] or {} do
			if (schicht[5] or 0) > 0 then
				task.delay(schicht[5], spiele, schicht, ort)
			else
				spiele(schicht, ort)
			end
		end
	end
end

function M.neu(k)
	local karte, figur, me = k.karte, k.figur, k.me
	local spiele = vorrat()
	local api = { spiele = spiele }

	-- Alles, was von Hasan kommt, hängt an einem unsichtbaren Punkt, der mit ihm läuft
	local punkt = Instance.new("Part")
	punkt.Name = "Hasanklang"
	punkt.Size = Vector3.one * 0.2
	punkt.Anchored, punkt.CanCollide, punkt.CanQuery, punkt.CanTouch, punkt.Transparency = true, false, false, false, 1
	punkt.Parent = workspace
	local function amKoerper(name, weite)
		local s = Geraeusch.fest(name, punkt)
		s.RollOffMode = Enum.RollOffMode.Linear
		s.RollOffMinDistance, s.RollOffMaxDistance = 5, weite
		return s
	end
	local tritte, hoelzer = {}, {}
	for i = 1, 4 do
		tritte[i] = amKoerper("Schritt" .. i, M.SCHRITTWEITE)
	end
	for i = 1, 2 do
		hoelzer[i] = amKoerper("Knopf", M.SCHRITTWEITE)
	end
	local orgel = amKoerper("Lobby", ORGELWEITE)
	orgel.Looped, orgel.Volume, orgel.RollOffMinDistance = true, 0, 7

	local glut = Geraeusch.fest("Dampf", SoundService) -- die Karte in der Hand zischt leise
	glut.Looped, glut.Volume, glut.PlaybackSpeed = true, 0, 1.7
	local knistern = Geraeusch.fest("Knopf", SoundService)
	knistern.Volume = 0.1
	local knisterAb = 0

	local stuecke = {}
	for name, tempo in STUECKE do
		local s = Geraeusch.fest(name, SoundService)
		s.Name = "Kirmes" .. name
		s.Looped, s.PlaybackSpeed, s.Volume = true, tempo, 0
		stuecke[name] = s
	end
	local function blende(s, ziel, dt, schnell)
		if ziel > 0 and not s.IsPlaying then
			s:Play()
		end
		s.Volume += (ziel - s.Volume) * (1 - math.exp(-(schnell or 1.8) * dt))
		if ziel == 0 and s.Volume < 0.004 and s.IsPlaying then
			s.Volume = 0
			s:Stop()
		end
	end

	------------------------------------------------------------------ Schritte im Takt der Figur
	local zustand, takt, tempo, alt, zahl, rutsch = nil, 0, 0, nil, 0, 0
	local function holz(laut, hoch)
		zahl += 1
		local s = hoelzer[zahl % 2 + 1]
		s.Volume, s.PlaybackSpeed = laut, hoch * (0.95 + 0.1 * math.random())
		s:Play()
	end
	local function tritt(schwer)
		holz(0.85, 0.62)
		local s = tritte[zahl % 4 + 1]
		s.Volume, s.PlaybackSpeed = schwer and 1 or 0.6, 0.95 + 0.12 * math.random()
		s:Play()
	end
	-- Welche Marken aus HasanBewegung.TOENE liegen zwischen zwei Zeitpunkten? laenge: So lang ist der Takt, dann von vorn
	local function marken(liste, von, bis, laenge, f)
		for _, m in liste do
			local runde = laenge and math.floor((von - m[1]) / laenge) + 1 or 0
			local wann = m[1] + runde * (laenge or 0)
			if wann > von and wann <= bis then
				f(m[2])
			end
		end
	end
	local function schritte(dt, jetzt, da)
		local wurzel = figur and (figur.PrimaryPart or figur:FindFirstChild("HumanoidRootPart"))
		if not wurzel then
			return nil
		end
		local ort = wurzel.Position
		punkt.CFrame = CFrame.new(ort)
		local weg = alt and (ort - alt) * Vector3.new(1, 0, 1) or Vector3.zero
		alt = ort
		local z = figur:GetAttribute("Zustand") or "Streife"
		if z ~= zustand then
			zustand, takt = z, Bewegung.EINSATZ[z] or 0
		end
		-- Sprünge (Vorhang, neue Stelle) sind keine Schritte
		local strecke = weg.Magnitude < 4 and weg.Magnitude or 0
		tempo += (strecke / math.max(dt, 0.001) - tempo) * (1 - math.exp(-10 * dt))
		if not da then
			return ort
		end
		local liste = Bewegung.TOENE[z]
		local function klingt(art)
			if art == "Schritt" then
				tritt(z == "Jagd")
			elseif art == "Holzklack" then
				holz(0.4, 0.95)
			elseif art == "Kiefer" then
				holz(0.3, 1.5)
			elseif art == "Klatschen" then
				spiele("Klatschen", ort)
			end
		end
		if Bewegung.TEMPO[z] then
			local vorher = takt
			takt += Posen.schlaege(z, strecke, tempo)
			if liste and takt > vorher then
				marken(liste, vorher, takt, 3, klingt)
			end
		else
			local seit = jetzt - (figur:GetAttribute("ZustandSeit") or jetzt)
			if liste and z ~= "Ruhe" then
				marken(liste, seit - dt, seit, nil, klingt)
			end
			rutsch += strecke
			if rutsch > 3.6 then
				rutsch = 0
				tritt(false)
			end
		end
		return ort
	end

	local stillBis, jagdBis, knarrAb, schlussGespielt = 0, 0, 0, false
	function api.post(name, d)
		d = d or {}
		if name == "Ton" then
			-- Beim Beifall klatscht er im Takt seiner Hände, siehe marken
			local doppelt = d.name == "Klatschen" and figur and figur:GetAttribute("Zustand") == "Beifall"
			if M.TOENE[d.name] and not doppelt then
				spiele(d.name, d.ort)
			end
		elseif name == "Ansage" then
			spiele("Gong")
		elseif name == "Vorhang" then
			spiele("Vorhang", d.ort)
			stillBis = os.clock() + M.STILLE
		elseif name == "Karte" then
			if (d.art == "neu" or d.art == "gegeben") and d.wer == me.Name then
				spiele("KarteNeu")
			elseif d.art == "verbrannt" and d.wer == me.Name then
				spiele("Verbrannt")
			elseif (d.art == "gegeben" or d.art == "figur") and d.von == me.Name then
				spiele("KarteWeg")
			end
		elseif name == "Getroffen" or name == "Befreit" or name == "Klappern" then
			spiele(name, d.ort)
		elseif name == "Fang" then
			spiele("Fang")
		end
	end

	function api.bild(dt, phase, t)
		local uhr, jetzt = os.clock(), workspace:GetServerTimeNow()
		local spielt = phase == "Nacht" or phase == "Finale" or phase == "Flucht"
		local da = spielt and figur ~= nil and figur:GetAttribute("Da") ~= false
		local still = uhr < stillBis
		local ort = schritte(dt, jetzt, da)
		local kamera = workspace.CurrentCamera
		local weit = da and ort and kamera and (ort - kamera.CFrame.Position).Magnitude or math.huge
		local jagt = da and figur:GetAttribute("Zustand") == "Jagd"

		-- Die Orgel eiert: Das Tempo schwankt langsam, näher an ihm leiert sie stärker
		blende(orgel, da and not still and not jagt and phase ~= "Finale" and 0.5 or 0, dt, still and 14 or 1.5)
		local naehe = math.clamp(1 - weit / 60, 0, 1)
		orgel.PlaybackSpeed = 0.72 + (0.018 + 0.03 * naehe) * math.sin(uhr * 1.9) + 0.012 * math.sin(uhr * 5.3)

		-- Musik: dieselben Regeln wie in der Fabrik
		local laut
		laut, jagdBis = Musikwahl.wahl({
			art = "Spiel",
			still = still or not spielt or phase == "Finale", -- dort spielt Stopptanz.luau die Orgel
			aktiv = true,
			phase = phase,
			gefangen = me:GetAttribute("Gefangen") == true,
			abstand = weit,
			jagd = jagt and weit or math.huge,
			jagdBis = jagdBis,
			jetzt = uhr,
		})
		local leise = me:GetAttribute("Lauscht") and 0.35 or 1
		for name, s in stuecke do
			blende(s, (laut[name] or 0) * LAUT[name] * leise, dt, still and 14 or 1.8)
		end

		-- Die Karte zischt und knistert, je kürzer sie wird, desto deutlicher
		local karteMein = spielt and me:GetAttribute("Karte") == true
		local anteil = math.clamp((jetzt - (karte:GetAttribute("KarteSeit") or jetzt)) / J.KARTE.dauer, 0, 1)
		blende(glut, karteMein and not still and 0.05 + 0.13 * anteil or 0, dt, 4)
		if karteMein and uhr > knisterAb then
			knisterAb = uhr + 0.15 + (0.75 - 0.45 * anteil) * math.random()
			knistern.PlaybackSpeed = 2.2 + 0.9 * math.random()
			knistern:Play()
		end

		-- Das Karussell dreht sich von allein und knarrt dabei
		if spielt and not still and uhr > knarrAb then
			knarrAb = uhr + 11 + 7 * math.random()
			if t > 4 then
				spiele("Knarren", Vector3.new(0, 6, 0))
			end
		end

		if phase ~= "Ende" then
			schlussGespielt = false
		elseif not schlussGespielt then
			schlussGespielt = true
			spiele(karte:GetAttribute("Gut") and "Gewonnen" or "Verloren")
		end
	end
	return api
end
return M
