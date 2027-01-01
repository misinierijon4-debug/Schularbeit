-- Hasans Kirmes auf dem Handy: verbindet Film, Welt und Oberfläche mit dem, was der Server meldet.
-- Läuft nicht von selbst los: Erst start(karte) beginnt etwas. Entscheidet nichts, jede Post an den Server ist nur ein Wunsch.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sprache = require(Shared:WaitForChild("Sprache"))
local Zahlen = require(Shared:WaitForChild("Kirmes"):WaitForChild("Zahlen"))
local sag = require(Shared:WaitForChild("Kirmes"):WaitForChild("Texte")).sag
local KirmesFilm = require(Shared:WaitForChild("Level"):WaitForChild("KirmesFilm"))
local Filmtexte = require(Shared:WaitForChild("Level"):WaitForChild("KirmesFilmTexte"))
local Client = script.Parent.Parent
local Film = require(Client:WaitForChild("FilmKirmes"))
local Sprachwahl = require(Client:WaitForChild("Sprachwahl"))
local Geraeusch = require(Client:WaitForChild("Geraeusch"))
local Spiegel = require(script.Parent:WaitForChild("Spiegel"))
local Welt = require(script.Parent:WaitForChild("Welt"))
local Schirm = require(script.Parent:WaitForChild("Schirm"))
local flach = Vector3.new(1, 0, 1)
local G, Z = Zahlen.GASSE, Zahlen.ZELT
local M = {}

function M.start(karte)
	local me = Players.LocalPlayer
	local gui = me:WaitForChild("PlayerGui")
	local remote = ReplicatedStorage:WaitForChild("Kirmes")
	local touch = UserInputService.TouchEnabled
	local welt = Welt.neu(karte)
	local spiegel = Spiegel.neu(karte)
	local film -- Nummer des laufenden Films
	local zuletzt = -9
	local schirm
	local function werfen()
		if film or os.clock() - zuletzt < Zahlen.WURF.pause then
			return
		end
		local richtung = welt.zielen()
		if richtung then
			zuletzt = os.clock()
			remote:FireServer("Wurf", richtung)
		end
	end
	schirm = Schirm.neu(gui, touch, function(was, wert)
		if was == "Wurf" then
			werfen()
		else
			remote:FireServer(was, wert)
		end
	end)
	UserInputService.InputBegan:Connect(function(eingabe, schonBenutzt)
		if not schonBenutzt and eingabe.UserInputType == Enum.UserInputType.MouseButton1 then
			if karte:GetAttribute("Phase") == "Fahrt" and (me:GetAttribute("Baelle") or 0) > 0 then
				werfen()
			end
		end
	end)

	------------------------------------------------------------------ Sprache: Schilder gibt es doppelt, gezeigt wird eins
	local function sprache(wahl)
		Sprache.aktuell = wahl
		for _, o in karte:GetDescendants() do
			local nur = o:GetAttribute("Sprache")
			if nur and o:IsA("SurfaceGui") then
				o.Enabled = nur == wahl
			end
		end
	end
	local schon = me:GetAttribute("Sprache")
	if schon == "de" or schon == "fr" then
		sprache(schon)
	else
		sprache(string.sub(me.LocaleId, 1, 2) == "fr" and "fr" or "de")
		Sprachwahl.fenster(schirm.vorn, sprache)
	end
	karte.DescendantAdded:Connect(function(o)
		local nur = o:IsA("SurfaceGui") and o:GetAttribute("Sprache")
		if nur then
			o.Enabled = nur == Sprache.aktuell
		end
	end)

	------------------------------------------------------------------ Filme
	local function maske()
		for _, o in karte:GetDescendants() do
			if o:GetAttribute("Bauteil") == "MaskeLacht" then
				local beste
				for _, t in o:IsA("BasePart") and { o } or o:GetDescendants() do
					if
						t:IsA("BasePart")
						and t.Transparency < 1
						and (not beste or t.Size.Magnitude > beste.Size.Magnitude)
					then
						beste = t
					end
				end
				if beste then
					return beste
				end
			end
		end
		return nil
	end
	local function figurVon(id)
		local name, nr = string.match(id, "^s:(.*)$"), string.match(id, "^b:(%d+)$")
		if nr then
			local spiel = workspace:FindFirstChild("KirmesSpiel")
			return spiel and spiel:FindFirstChild("Besucher" .. nr)
		end
		local p = name and Players:FindFirstChild(name)
		return p and p.Character
	end
	local stopp
	local function filmAus()
		film, stopp = nil, nil
		schirm.film(false)
	end
	local function filmAn(d)
		-- Fehlt eine Figur noch (gerade erst dazugekommen), vertritt sie die eigene
		local gaeste = {}
		for i, id in d.gaeste do
			gaeste[i] = figurVon(id) or me.Character
		end
		film = d.nr
		local knopf
		if d.nr == 2 then
			knopf = sag(d.sicht and "Maske annehmen" or "Festhalten")
		end
		schirm.film(true, knopf, d.nr == 2 and not d.sicht)
		local ausgelaufen = false
		stopp = Film.start({
			film = KirmesFilm,
			texte = Filmtexte,
			fr = Sprache.aktuell == "fr",
			start = d.start,
			los = d.los,
			kurz = d.kurz,
			runde = d.nr > 0 and d.nr or nil,
			wahl = d.wahl > 0 and d.wahl or nil,
			tauschSicht = d.nr == 2 and d.sicht or nil,
			gui = gui,
			gaeste = gaeste,
			karussell = karte:WaitForChild("Karussell"),
			kartenNull = CFrame.new(),
			hasan = workspace:WaitForChild("Hasan"),
			maske = maske(),
			ueberspringen = d.nr ~= 2 and function()
				remote:FireServer("Weiter")
			end or nil,
			fertig = function()
				ausgelaufen = true
				if film == d.nr then
					filmAus()
				end
			end,
		})
		if ausgelaufen then
			filmAus()
		end
	end

	------------------------------------------------------------------ Was der Server erzählt
	local tricks, trickAb, privatBis = 0, 0, 0
	local beweisBis, spuren = 0, 0
	local aufloesung
	local function person(id)
		local name = string.match(id, "^s:(.*)$")
		local p = name and Players:FindFirstChild(name)
		return {
			id = id,
			name = p and p.DisplayName or name or "",
			nummer = p and p.UserId or 0,
			zeige = id == "hasan" and "Hasan"
				or id == "niemand" and sag("Niemand")
				or p and p.DisplayName
				or name
				or "",
		}
	end
	local post = {
		Spiegel = spiegel.post,
		Spiegelschreck = function(d)
			spiegel.schreck(d.nr)
		end,
	}
	function post.Film(d)
		filmAn(d)
	end
	function post.FilmAus()
		if stopp then
			stopp("übersprungen")
		end
	end
	function post.Rolle(d)
		-- Bei allen außer einem steht hier immer 0
		if d.tricks > 0 then
			trickAb = os.clock() + (d.tricks < Zahlen.TRICK.anzahl and Zahlen.TRICK.pause or Zahlen.TRICK.zuerst) + 0.5
			privatBis = d.tricks == Zahlen.TRICK.anzahl and os.clock() + 9 or 0
		end
		tricks = d.tricks
	end
	local wagenbild = 0
	function post.Wagenbild(d)
		wagenbild = d.bild
	end
	function post.Bahnspuk(d)
		Geraeusch.spiele(d.art == 1 and "Statue" or "Kichern2", d.ort, 0.8, 0.78, 50)
	end
	function post.Bahnwarnung()
		schirm.warne(sag("Lichtsignal! Prüft die Weiche."), 2, true)
	end
	function post.Ball(d)
		welt.ball(d, workspace:GetServerTimeNow())
	end
	function post.Falsch(d)
		schirm.warne(sag("Falsche Maske! Eine steht wieder auf."), 2.5, true)
		Geraeusch.spiele("Schalter", d.ort, 0.9, 0.5, 60, 2)
	end
	function post.Trick(d)
		spuren += 1
		welt.trick(d, workspace:GetServerTimeNow())
		if d.art == "Spiegel" then
			schirm.warne(sag("Ein Spiegel ist verdreht!"), 2, true)
		elseif d.art == "Weiche" then
			schirm.warne(sag("Die Weiche ist verstellt!"), 2, true)
		else
			schirm.warne(sag("Die Pappfiguren klatschen. Sucht die Spur!"), 5)
		end
	end
	function post.Zugriff(d)
		Geraeusch.spiele("Schreck", d.ort, 0.9, 1, 120)
		if not karte:GetAttribute("Fertig") then
			schirm.warne(sag("Hasan hat Masken wieder aufgestellt."), 3.5, true)
		end
	end
	function post.Beweis(d)
		local liste = {}
		for i, id in d.zeugen do
			liste[i] = person(id)
		end
		beweisBis = os.clock() + 6
		schirm.beweis(sag("Diese waren bei der Spur:"), liste)
		Geraeusch.spiele("Knopf", nil, 0.5, 1)
	end
	function post.Verweht()
		schirm.warne(sag("Die Spur ist verweht."), 3, true)
	end
	function post.Anklage(d)
		local liste = {}
		for i, v in d.liste do
			v.zeige = v.id == "niemand" and sag("Niemand") or v.name
			liste[i] = v
		end
		schirm.beweis(nil)
		schirm.anklage(liste, math.max(spuren, 1))
		if d.stichwahl then
			schirm.warne(sag("Gleichstand! Wählt noch einmal."), 4)
		end
	end
	function post.Gewaehlt(d)
		schirm.gewaehlt(d.id)
		Geraeusch.spiele("Knopf", nil, 0.4, 1.2)
	end
	function post.Urteil(d)
		local satz
		if d.art == "richtig" then
			satz = d.niemand and "Richtig, es war niemand von euch!" or "Die Maske fällt! Ihr habt ihn."
		elseif d.art == "geraten" then
			satz = "Nur geraten. Ohne Spuren glaubt euch keiner."
		else
			satz = d.weg and "Falsch. Ein Fahrchip ist weg." or "Falsch. Hasan lacht."
		end
		schirm.warne(sag(satz), Zahlen.URTEIL, d.art == "falsch")
		if d.art == "falsch" then
			Geraeusch.spiele("Kichern3", nil, 0.9, 0.8)
		end
	end
	post["Auflösung"] = function(d)
		aufloesung = d.id
	end
	remote.OnClientEvent:Connect(function(name, daten)
		if post[name] then
			post[name](daten)
		end
	end)

	------------------------------------------------------------------ Jedes Bild: Was ist gerade zu tun?
	local phase, runde, akt
	local gefahr, warnung = 0, 0
	local function neueRunde()
		runde = karte:GetAttribute("Runde")
		akt = karte:GetAttribute("Akt")
		tricks, spuren, privatBis, beweisBis, aufloesung = 0, 0, 0, 0, nil
		schirm.ende(nil)
		schirm.beweis(nil)
	end
	local function wechsel(neue)
		phase = neue
		if neue ~= "Anklage" then
			schirm.anklage(nil, 0)
		end
	end
	local function korb(ort)
		local bester, nah
		for _, k in Zahlen.KORB.orte do
			local d = (Vector3.new(k[1], 0, k[2]) - ort * flach).Magnitude
			if not nah or d < nah then
				bester, nah = Vector3.new(k[1], 4.6, k[2] - 1.5), d
			end
		end
		return bester
	end
	-- Ergebnis: Überschrift, Aufgabe, Hinweis, Wegweiser
	local function geisterbahn(ort, jetzt)
		local b = Zahlen.GEIST
		local function a(k)
			return karte:GetAttribute("Bahn" .. k)
		end
		local nr = a("Nr") or 1
		local rolle = me:GetAttribute("Bahndienst") or 1
		local bild = a("Bild") or 0
		local richtig = a("Frei")
		local eingabe = a("Eingabe") or 0
		local jagd = a("Jagd")
		local laden = a("Laden")
		local wache = rolle == 2 or a("Solo")
		local griff = Vector3.new(b.x, 3, (a("Z") or b.start) + (nr % 2 == 1 and 4 or -4))
		local spur, weit, anteil = welt.spur(ort)
		local nah = spur and weit <= Zahlen.SPUR.nah
		schirm.untersuchen(nah and anteil or nil)
		local fertig = karte:GetAttribute("Fertig")
		local kann = not fertig
			and not a("Halt")
			and richtig
			and not jagd
			and not laden
			and not a("Strom")
			and (nr ~= 3 or (a("Z") or 0) >= b.start - 5)
			and tricks > 0
			and jetzt >= trickAb
			and ((ort - b.hebel) * flach).Magnitude <= Zahlen.TRICK.nah
		schirm.trick(kann and sag("Weiche verstellen") or nil)
		schirm.verdeckeBeweis(a("Halt") or jagd ~= nil or nr == 2 and bild > 0)
		gefahr = a("Halt") and 0.65 or 0
		local function ziel(text, p)
			return `GEISTERBAHN  {nr}/{b.fahrten}`, text, nil, p
		end
		if a("Halt") then
			return ziel("Wem schauen sie nach?")
		end
		if fertig then
			if spur then
				return ziel("Schau dir die Spur genau an.", spur)
			end
			return ziel("Alles gefunden. Gleich geht es ins Zelt.")
		end
		if a("Strom") then
			local weg = a("Weg" .. rolle)
			local licht = a("Ziellicht" .. rolle)
			if licht and weg and (ort - weg).Magnitude < 4 then
				return ziel("Leuchte auf die Laterne.", licht)
			end
			if weg then
				return ziel("Folge deinem Licht um die Wand.", weg)
			end
			return ziel("Zeig deinem Team den Rückweg.", griff)
		end
		if ort.X >= -44 or ort.X <= -68 then
			return ziel("Geh zum Wagen.", Vector3.new(-44, 4, 2))
		end
		if rolle >= 3 then
			local i = rolle - 2
			if not a("Licht" .. i) then
				return ziel("Leuchte auf die markierte Maske.", b.lichter[i])
			end
			if jagd then
				return ziel("Halte Abstand und warne dein Team.", jagd + Vector3.new(0, 4, 0))
			end
			if spur then
				return ziel("Schau dir die Spur genau an.", spur)
			end
			return ziel("Behalte den Hebel im Blick.", b.hebel + Vector3.new(0, 3, 0))
		end
		if nr == 3 and richtig then
			if jagd then
				local fortschritt = a("Geblendet") or 0
				gefahr = (1 - fortschritt) * 0.6
				schirm.untersuchen(fortschritt)
				if wache then
					return ziel(`Halte Hasan im Licht!  {a("Angriff") or 1}/{#b.jagd}`, jagd + Vector3.new(0, 4, 0))
				end
				return ziel("Schieb weiter, solange Hasan geblendet ist.", griff)
			end
			if laden and wache then
				return ziel("Lade die Lampe an der Maske auf.", laden)
			end
			if rolle == 2 then
				return ziel("Geh neben den Wagen und schau zurück.", griff + Vector3.new(5, 0, 4))
			end
			if laden then
				return ziel("Zeig auf die Maske für die Lampe.", laden)
			end
		end
		if nr == 2 and not richtig then
			if bild > 0 then
				schirm.fahrkarte(bild)
				return ziel("Merk dir die Bilder der Reihe nach.")
			end
			if rolle == 1 and a("Suche") then
				return ziel("Geh nah an die Maske und leuchte darauf.", a("Suche"))
			end
			if eingabe > 0 and wache then
				if not a("Hebel") then
					return ziel("Geh zum Weichenhebel.", b.hebel + Vector3.new(0, 3, 0))
				end
				return ziel(
					`Stell die Bilder aus dem Kopf ein.  {eingabe}/{a("Laenge") or 1}`,
					b.felder[2] + Vector3.new(0, 3, 0)
				)
			end
			if eingabe > 0 then
				return ziel("Zurück zum Griff. Hilf beim Erinnern.", griff)
			end
			if rolle == 2 and a("Hebel") then
				return ziel("Merk dir die Bilder der Reihe nach.")
			end
		end
		if rolle == 2 or a("Solo") and eingabe > 0 and not richtig then
			if richtig then
				if spur then
					return ziel("Schau dir die Spur genau an.", spur)
				end
				return ziel("Weiche steht. Achte auf Hasan.", b.hebel + Vector3.new(0, 3, 0))
			end
			if bild > 0 then
				schirm.fahrkarte(bild)
			end
			if not a("Hebel") then
				return ziel("Geh zum Weichenhebel.", b.hebel + Vector3.new(0, 3, 0))
			end
			if bild == 0 then
				return ziel("Warte auf das Bild vom Wagen.")
			end
			return ziel("Bleib auf dem passenden Bild stehen.", b.felder[2] + Vector3.new(0, 3, 0))
		end
		if a("Kontakt") then
			schirm.fahrkarte(wagenbild)
			return ziel("Bleib am Griff und sende das Bild.", griff)
		end
		if bild > 0 and not richtig then
			schirm.fahrkarte(bild)
			return ziel("Zeig deinem Team das Bild.", griff)
		end
		for i = 1, a("Helfer") or 0 do
			if richtig and not a("Licht" .. i) then
				return ziel("Noch fehlt Licht an der Wand.", b.lichter[i])
			end
		end
		if a("Fehler") then
			return ziel("Falsches Bild! Schieb noch mal an.", griff)
		end
		return ziel("Lauf vom Punkt aus gegen den Wagen.", griff)
	end
	local function fahrt(ort, jetzt)
		local kamera = workspace.CurrentCamera.CFrame
		local hinweis
		gefahr = 0
		local hasan, schleicht = welt.hasan()
		if hasan and schleicht then
			local hin = (hasan - kamera.Position) * flach
			if hin.Magnitude < 15 then
				if hin.Unit:Dot((kamera.LookVector * flach).Unit) < 0.75 then
					gefahr = math.clamp((17 - hin.Magnitude) / 12, 0, 0.8)
					if jetzt > warnung then
						warnung = jetzt + 1.2
						schirm.warne(sag("Hasan ist hinter dir. Schau ihn an!"), 1.4, true)
					end
				else
					hinweis = "Schau ihn weiter an!"
					if warnung > 0 then
						warnung = 0
						schirm.still()
					end
				end
			end
		end
		local spur, weit, anteil = welt.spur(ort)
		schirm.untersuchen(spur and weit <= Zahlen.SPUR.nah and anteil or nil)
		if not hinweis and spur and weit <= Zahlen.SPUR.nah then
			hinweis = "Schau dir die Spur genau an."
		end
		local knopf
		if tricks > 0 and jetzt >= trickAb then
			local was = welt.trickziel(ort)
			knopf = was == "Licht" and "Licht aus" or was and "Pappfigur versetzen"
		end
		schirm.trick(knopf and sag(knopf) or nil)
		if jetzt < privatBis then
			return "NUR DU SIEHST DAS", "Stör die anderen. Lass dich nicht erwischen.", hinweis
		elseif karte:GetAttribute("Alles") then
			return "BUDENGASSE", "Alles gefunden. Gleich geht es ins Zelt.", hinweis
		elseif karte:GetAttribute("Fertig") then
			return "BUDENGASSE", "Geschafft! Sucht noch Spuren.", hinweis
		elseif (me:GetAttribute("Baelle") or 0) == 0 then
			return "BUDENGASSE", "Hol dir Bälle aus dem Korb.", hinweis, korb(ort)
		end
		local zahl = `{karte:GetAttribute("Treffer")}/{karte:GetAttribute("Ziel")}`
		return "BUDENGASSE", "Triff Masken, die blinzeln.  " .. zahl, hinweis
	end
	local function zeige(dt)
		local jetzt = os.clock()
		local w = me.Character and me.Character.PrimaryPart
		local ort = w and w.Position or Vector3.zero
		local neue = karte:GetAttribute("Phase")
		if neue ~= phase then
			wechsel(neue)
		end
		if beweisBis > 0 and jetzt > beweisBis then
			beweisBis = 0
			schirm.beweis(nil)
		end
		local kopf, aufgabe, hinweis, marke
		local bahn = phase == "Fahrt" and karte:GetAttribute("Station") == "Geisterbahn"
		local kabinett = phase == "Fahrt" and karte:GetAttribute("Station") == Spiegel.daten.name
		if not kabinett then
			spiegel.aus()
		end
		welt.bahn(bahn)
		schirm.fahrkarte(nil)
		if phase == "Einlass" then
			kopf, aufgabe = "AUFGABE", "Links zur Geisterbahn, rechts zu den Buden."
			marke = Spiegel.daten.mitte
			if math.abs(ort.X) < 22 then
				hinweis = "Alle zum Punkt für drei Akte."
			elseif ort.X > 22 then
				marke = Vector3.new(G.x1 + 3, 5, (G.z1 + G.z2) / 2)
			end
			if ort.X < -22 then
				marke = Vector3.new(-44, 4, 2)
			end
		elseif kabinett then
			local spur, weit, anteil = welt.spur(ort)
			schirm.untersuchen(spur and weit <= Zahlen.SPUR.nah and anteil or nil)
			schirm.trick(tricks > 0 and jetzt >= trickAb and spiegel.kann(ort) and sag("Spiegel verdrehen") or nil)
			kopf, aufgabe, hinweis, marke = spiegel.zeige(ort, dt)
			if jetzt < privatBis then
				hinweis = "Stör die anderen. Lass dich nicht erwischen."
			end
		elseif bahn then
			kopf, aufgabe, hinweis, marke = geisterbahn(ort, jetzt)
		elseif phase == "Fahrt" then
			kopf, aufgabe, hinweis, marke = fahrt(ort, jetzt)
		end
		if phase ~= "Fahrt" then
			gefahr = 0
			schirm.untersuchen(nil)
			schirm.trick(nil)
		end
		local imZelt = ((ort - Vector3.new(Z.mitte[1], 0, Z.mitte[2])) * flach).Magnitude <= Z.radius
		if phase == "Zelt" or phase == "Anklage" and not imZelt then
			kopf, aufgabe = "ZIRKUSZELT", "Geht ins Zirkuszelt."
			marke = not imZelt and Vector3.new(Z.mitte[1], 5, Z.mitte[2] + 16) or nil -- der Eingang zur Budengasse hin
		elseif phase == "Anklage" then
			kopf, aufgabe = "ZIRKUSZELT", "Wer war bei jeder Spur?"
		end
		schirm.stimmen(
			phase == "Anklage" and imZelt,
			sag(`{karte:GetAttribute("Stimmen") or 0} von {karte:GetAttribute("Waehler") or 0} haben gewählt`)
		)
		schirm.baelle(me:GetAttribute("Baelle") or 0, phase == "Fahrt", sag("Werfen"))
		if phase == "Ende" and aufloesung then
			local keiner = aufloesung == "niemand"
			schirm.ende({
				titel = sag(keiner and "Hasan war diesmal niemand von euch." or "Das war Hasan:"),
				wer = person(aufloesung),
				chips = karte:GetAttribute("Chips") or 0,
				zahl = sag(`Fahrchips: {karte:GetAttribute("Chips") or 0} von {Zahlen.CHIPS_GUT}`),
				knopf = sag("Noch einmal"),
			})
			aufloesung = nil
		end
		welt.weise(marke)
		schirm.zeige({
			kopf = kopf and sag(kopf),
			aufgabe = aufgabe and sag(aufgabe),
			hinweis = hinweis and sag(hinweis),
			gefahr = gefahr,
			dt = dt,
		})
	end

	RunService.PreSimulation:Connect(function(dt)
		welt.physik(dt, workspace:GetServerTimeNow(), film ~= nil)
	end)
	RunService.RenderStepped:Connect(function(dt)
		if karte:GetAttribute("Runde") ~= runde or karte:GetAttribute("Akt") ~= akt then
			neueRunde() -- auch mitten im Film
		end
		welt.schritt(dt, workspace:GetServerTimeNow(), film ~= nil)
		if film then
			welt.weise(nil)
		else
			zeige(dt)
		end
	end)
end

return M
