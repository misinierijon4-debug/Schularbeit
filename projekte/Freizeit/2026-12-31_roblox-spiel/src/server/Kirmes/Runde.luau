-- Eine Nacht auf Hasans Kirmes: drei Fahrgeschäfte, drei Chips, Stopptanz am Karussell, Flucht.
-- Dazwischen jagt Hasan, und die schwarze Karte wandert.
-- Hier laufen alle Teile zusammen. Was Server und Handy einander sagen, steht in schritt1-schnittstelle.md und schritt2-schnittstelle.md.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local tags = game:GetService("CollectionService")
local J = require(RS.Shared.Kirmes.Jagd)
local Film = require(RS.Shared.Level.KirmesFilm)
local Figur = require(script.Parent.Figur)
local Netz = require(script.Parent.Netz)
local Tueren = require(script.Parent.Tueren)
local Baelle = require(script.Parent.Baelle)
local Karte = require(script.Parent.Karte)
local Gefangen = require(script.Parent.Gefangen)
local Jaeger = require(script.Parent.Jaeger)
local Ereignisse = require(script.Parent.Ereignisse)
local FAHRTEN = { "Bude", "Scooter", "Geist", "Rad" }
local BAUEN = {
	Bude = require(script.Parent.Wurfbude),
	Scooter = require(script.Parent.Scooter),
	Geist = require(script.Parent.Geist),
	Rad = require(script.Parent.Rad),
}
local Stopptanz = require(script.Parent.Stopptanz)
local M = {}
local V = Vector3.new
local flach = V(1, 0, 1)
local function jetzt()
	return workspace:GetServerTimeNow()
end
local function alle()
	return Players:GetPlayers()
end
local function zufall(a, b)
	return a + (b - a) * math.random()
end
local function weite(a, b)
	return ((a - b) * flach).Magnitude
end
local function punkt(x)
	return V(x[1], 0, x[2])
end

function M.start(karte, opt)
	opt = opt or {}
	local function set(name, wert)
		if karte:GetAttribute(name) ~= wert then
			karte:SetAttribute(name, wert)
		end
	end
	------------------------------------------------------------------ Die Karte vorbereiten
	local tueren = opt.tueren or Tueren.bauen(karte)
	for _, p in karte.Karussell:GetDescendants() do
		if p:IsA("BasePart") and (string.match(p.Name, "^Pferdestange_") or p.Name == "Gondelkoerper") then
			p.CanCollide, p.CanQuery = false, false -- es dreht sich nur auf dem Handy
		end
	end
	local netz = Netz.neu(karte)
	-- Die Torflügel schwingen nur auf dem Handy. Halten tut die unsichtbare Sperre, sie geht erst auf, wenn das Tor offen ist
	for _, name in { "TorfluegelLinks", "TorfluegelRechts" } do
		local m = karte:FindFirstChild(name, true)
		for _, p in m and m:GetDescendants() or {} do
			if p:IsA("BasePart") then
				p.CanCollide = false
			end
		end
	end
	local ordner = Instance.new("Folder")
	ordner.Name = "KirmesSpiel"
	ordner.Parent = workspace
	local sperre = Instance.new("Part")
	sperre.Name = "Torsperre"
	sperre.Size, sperre.CFrame = V(21, 16, 1), CFrame.new(0, 8, 77.5)
	sperre.Anchored, sperre.Transparency, sperre.CanQuery = true, 1, false
	sperre.Parent = ordner
	local spinde, figuren = {}, {}
	for _, p in tags:GetTagged("Versteck") do
		if p:IsDescendantOf(karte) then
			table.insert(
				spinde,
				{ teil = p, ort = p.Position, vorn = netz.nah((p.CFrame * CFrame.new(0, 0, 4.5)).Position) }
			)
		end
	end
	for _, p in tags:GetTagged("Pappfigur") do
		if p:IsDescendantOf(karte) then
			table.insert(
				figuren,
				{ nr = p:GetAttribute("Nr"), ort = p.Position * flach, teil = p, ruhe = p.Parent:GetPivot() }
			)
		end
	end
	table.sort(figuren, function(a, b)
		return a.nr < b.nr
	end)

	local remote = Instance.new("RemoteEvent")
	remote.Name = "Kirmes"
	local function sende(was, d)
		for _, p in alle() do
			remote:FireClient(p, was, d)
		end
	end
	local function ton(name, ort)
		sende("Ton", { name = name, ort = ort })
	end
	local phase, nummer, film, nochmal, start = "Start", 0, nil, false, 0
	local stand = {} -- Spieler -> alles, was die Runde über ihn weiß
	local r -- die laufende Runde
	local function wechsle(name)
		phase = name
		set("Phase", name)
	end

	------------------------------------------------------------------ Spieler
	local function neu(p)
		local s = { p = p, kraft = J.AUSDAUER, hilfe = 0, blick = V(0, 0, -1) }
		stand[p] = s
		for name, wert in
			{
				Tempo = "Schritt",
				Rennwunsch = false,
				Kraft = 1,
				Baelle = 0,
				AmStand = false,
				Versteckt = false,
				Lauscht = false,
				Gefangen = false,
				Leben = r and r.leben or J.FANG.leben,
				Karte = false,
				Draussen = false,
				Fahrt = "",
				Aktion = "",
				Hilfe = 0,
			}
		do
			p:SetAttribute(name, wert)
		end
		return s
	end
	local function raus(s)
		local sp = s.versteckt
		if not sp then
			return
		end
		s.versteckt = nil
		sp.besetzt = nil
		sp.sperre = jetzt() + J.VERSTECK.sperre
		sp.teil:SetAttribute("Besetzt", false)
		s.p:SetAttribute("Versteckt", false)
		s.p:SetAttribute("Lauscht", false)
		if s.w and s.w.Parent and s.w.Parent == s.p.Character then
			s.p.Character:PivotTo(sp.teil.CFrame * CFrame.new(0, -0.8, 4.3) * CFrame.Angles(0, math.pi, 0))
			s.w.Anchored = false
		end
		ton("Spindtuer", sp.ort)
	end
	local function hinein(s, sp)
		sp.besetzt = s
		s.versteckt, s.seit = sp, jetzt()
		sp.teil:SetAttribute("Besetzt", true)
		s.p:SetAttribute("Versteckt", true)
		s.p:SetAttribute("VersteckEnde", s.seit + J.VERSTECK.ende)
		s.w.AssemblyLinearVelocity = Vector3.zero
		s.w.Anchored = true
		s.p.Character:PivotTo(sp.teil.CFrame * CFrame.new(0, -0.8, 0) * CFrame.Angles(0, math.pi, 0))
		ton("Spindtuer", sp.ort)
	end
	local function spielt()
		return phase == "Nacht" or phase == "Finale" or phase == "Flucht"
	end
	-- Ein Chip zählt sofort für alle, egal wer ihn aufhebt
	local function nimmChip(ort)
		r.chips += 1
		set("Chips", r.chips)
		set("Chip", "")
		ton("ChipNimm", ort)
		r.hasan.merke()
		r.ereignis.chip()
		r.karte.bald(zufall(3, 5))
		-- Kurz sind alle Fahrgeschäfte dunkel: Jetzt ist Hasan dran
		r.zuBis = jetzt() + J.CHIPS.pause
		set("ZuBis", r.zuBis)
		if r.chips >= J.CHIPS.ziel then
			r.finaleAb = jetzt() + 3
			r.karte.verliere()
		end
	end
	local function legeChip(ort)
		if karte:GetAttribute("Chip") == "Liegt" then
			nimmChip(ort) -- der vorige liegt noch: Er geht nicht verloren
		end
		set("ChipOrt", ort)
		set("Chip", "Liegt")
	end
	-- Alles, was jemand in der Hand hat, fällt herunter
	local function verliere(s)
		if not r then
			return
		end
		raus(s)
		r.baelle.verliere(s.p, s.ort)
		r.karte.verliere(s.p)
		for _, f in r.fahrten do
			if f.verlasse then
				f.verlasse(s.p)
			end
		end
		r.tanz.verlasse(s.p)
		s.faehrt = nil
		s.p:SetAttribute("Fahrt", "")
	end
	local function liste()
		local da = {}
		for i, p in alle() do
			local s = stand[p] or neu(p)
			local c = p.Character
			local w = c and c.PrimaryPart
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if s.w and (s.w ~= w or not hum or hum.Health <= 0) then
				verliere(s)
				if s.sitz then
					r.gefangen.frei(s, true)
				end
				s.w = nil
			end
			if w and hum and hum.Health > 0 then
				if not s.w then
					s.w = w
					s.tempo = nil
					hum.JumpHeight, hum.JumpPower = 0, 0
					w.AssemblyLinearVelocity = Vector3.zero
					local ort = V(0.6 + ((i - 1) % 2) * 3.6, 3.2, 55 + math.floor((i - 1) / 2) * 3.5)
					c:PivotTo(CFrame.lookAt(ort, V(0, 3.2, 22)))
					w.Anchored = phase == "Ankunft"
				end
				s.hum = hum
				s.ort = w.Position
				s.blick = w.CFrame.LookVector
				table.insert(da, s)
			end
		end
		return da
	end

	------------------------------------------------------------------ Was der eine Knopf gerade kann
	local function versteckNah(s)
		local bester, weit = nil, J.VERSTECK.nah
		for _, sp in spinde do
			local d = weite(sp.ort, s.ort)
			if d < weit and not sp.besetzt and jetzt() >= (sp.sperre or 0) then
				bester, weit = sp, d
			end
		end
		return bester
	end
	local function angebot(s, da)
		if s.draussen then
			return ""
		elseif s.sitz then
			return "Klappern"
		elseif s.versteckt then
			return s.luft and "Luft" or "Raus"
		elseif s.faehrt then
			return r.fahrten[s.faehrt].angebot(s.p, s.ort)
		elseif r.gefangen.nah(s, da) then
			return "Retten"
		elseif karte:GetAttribute("Chip") == "Liegt" and weite(karte:GetAttribute("ChipOrt"), s.ort) < J.CHIPS.nah then
			return "Chip"
		elseif phase == "Finale" then
			return r.tanz.angebot(s.p, s.ort)
		elseif r.karte.kann(s, da) then
			return "Karte"
		end
		-- Fahren ist kein Versteck: Wen er gerade hetzt, der kommt nicht hinein
		local gehetzt = r.hasan.modus() == "Jagd" and weite(r.hasan.ort, s.ort) < 40
		if phase == "Nacht" and r.karte.bei ~= s.p and not gehetzt and jetzt() >= r.zuBis then
			for _, f in r.fahrten do
				local was = f.angebot and f.angebot(s.p, s.ort) or ""
				if was ~= "" then
					return was
				end
			end
		end
		local zu = karte:GetAttribute("Bude") == "Zu"
		if zu and r.baelle.hat(s.p) > 0 and weite(punkt(J.KORB.ort), s.ort) < J.KORB.nah then
			return "Korb"
		end
		local spind = r.karte.bei ~= s.p and versteckNah(s)
		local eilig = workspace:GetServerTimeNow() - (s.p:GetAttribute("Entdeckt") or -99) < 14
		if spind and eilig then
			return "Verstecken"
		elseif r.baelle.greifbar(s.p, s.ort) then
			return "Ball"
		end
		return spind and "Verstecken" or ""
	end
	local function oeffneBude()
		r.fahrten.Bude.oeffne()
		r.ansage("BudeAuf")
	end
	local function drueck(s, da)
		local was = angebot(s, da)
		if was ~= s.angebot then
			return -- das Handy meinte noch etwas anderes
		end
		if was == "Klappern" then
			r.gefangen.klappere(s)
		elseif was == "Raus" then
			raus(s)
		elseif was == "Karte" then
			r.karte.weiter(s, da)
		elseif was == "Ball" then
			r.baelle.nimm(s.p, s.ort)
		elseif was == "Korb" then
			local n = math.min(r.baelle.hat(s.p), r.ziel - r.korb)
			r.baelle.gib(s.p, -n)
			if r.korb == 0 then
				r.ansage("Ball")
			end
			r.korb += n
			set("Korb", r.korb)
			ton("Ballkorb", punkt(J.KORB.ort) + V(0, 3, 0))
			r.hasan.merke()
			if r.korb >= r.ziel then
				oeffneBude()
			end
		elseif was == "Verstecken" then
			local sp = versteckNah(s)
			if sp then
				hinein(s, sp)
			end
		elseif was == "Chip" then
			nimmChip(s.ort)
			r.baelle.gib(s.p, 1) -- als Andenken ein Ball gegen Hasan
		elseif was ~= "" then
			if phase == "Finale" then
				r.tanz.druck(s.p, was)
			else
				for name, f in r.fahrten do
					if f.druck and (s.faehrt == name or not s.faehrt and f.angebot(s.p, s.ort) == was) then
						f.druck(s.p, was)
						break
					end
				end
			end
		end
		s.angebot = angebot(s, da)
		s.p:SetAttribute("Aktion", s.angebot)
	end

	remote.OnServerEvent:Connect(function(p, name, wert)
		if not p.Parent then
			return
		end
		if name == "Bereit" then
			p:SetAttribute("KirmesBereit", true)
			if film and not film.gesehen[p] then
				film.gesehen[p] = true
				remote:FireClient(p, "Film", film.daten)
			end
			return
		elseif name == "Weiter" and film then
			film.stimmen[p] = true
			return
		elseif name == "Nochmal" then
			if phase == "Ende" and jetzt() - start >= 3 then
				nochmal = true
			end
			return
		end
		local s = stand[p]
		if not r or not s or not s.w or not spielt() then
			return
		end
		if name == "Rennen" then
			s.wunsch = wert == true
			p:SetAttribute("Rennwunsch", s.wunsch)
		elseif name == "Halten" then
			s.haelt = wert == true and (s.angebot == "Luft" or s.angebot == "Retten") and s.angebot or nil
			if s.faehrt and r.fahrten[s.faehrt].halten then
				r.fahrten[s.faehrt].halten(p, wert == true)
			end
		elseif name == "Fahrt" and s.faehrt then
			if r.fahrten[s.faehrt].eingabe then
				r.fahrten[s.faehrt].eingabe(p, wert)
			end
		elseif name == "Druck" and wert == s.angebot and jetzt() - (s.druck or -9) > 0.15 then
			s.druck = jetzt()
			drueck(s, liste())
		elseif name == "Werfen" and not s.sitz and not s.versteckt and not s.draussen and not s.faehrt then
			if p:GetAttribute("AmStand") and typeof(wert) == "Vector3" and wert.Z < 0 then
				r.fahrten.Bude.wirf(p, wert)
			else
				r.baelle.wirf(p, s.w.Position + V(0, 1.6, 0), s.w.CFrame.LookVector, wert)
			end
		elseif name == "Figur" then
			r.gefangen.blaettere(s, wert)
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		local s = stand[p]
		if s then
			verliere(s)
			if s.sitz and r then
				r.gefangen.frei(s, true)
			end
			stand[p] = nil
		end
	end)
	wechsle("Start")
	remote.Parent = RS

	------------------------------------------------------------------ Der Film am Anfang
	local function intro()
		wechsle("Ankunft")
		local gaeste = {}
		for _, s in liste() do
			table.insert(gaeste, "s:" .. s.p.Name)
		end
		local d = { nr = 0, start = jetzt() + 0.5, kurz = nummer > 1, gaeste = gaeste, los = math.random(1, 999) }
		film = { daten = d, stimmen = {}, gesehen = {} }
		for _, p in alle() do
			if p:GetAttribute("KirmesBereit") or not opt.warten then
				film.gesehen[p] = true
				remote:FireClient(p, "Film", d)
			end
		end
		while jetzt() < d.start + (d.kurz and Film.kurz or Film.dauer) do
			local weiter = true
			for _, p in alle() do
				weiter = weiter and film.stimmen[p] == true
			end
			if weiter then
				break
			end
			task.wait(0.1)
		end
		film = nil
		sende("FilmAus", {})
		for _, s in liste() do
			s.w.Anchored = false
		end
	end

	------------------------------------------------------------------ Eine Runde
	local function beginne(figur)
		local n = math.clamp(#alle(), 1, 4)
		r = { korb = 0, ziel = J.BALL.ziel[n], chips = 0, zuBis = 0, leben = J.FANG.leben, fahrten = {} }
		local ansagen = {}
		function r.ansage(satz)
			local t = jetzt()
			if string.find(satz, "^Locken") and t - (ansagen.zuletzt or -99) < 14 then
				return
			end
			ansagen.zuletzt = t
			sende("Ansage", { satz = satz })
			if r.hasan then
				r.hasan.merke()
			end
		end
		function r.dreheFigur(f, zu)
			local hin = (zu - f.ort) * flach
			if hin.Magnitude > 1 and not f.liegt then
				-- Die Vorderseite der Pappfiguren zeigt nach hinten (+Z)
				local m = f.teil.Parent
				local soll = CFrame.lookAt(f.teil.Position, f.teil.Position - hin)
				m:PivotTo(soll * f.teil.CFrame:Inverse() * m:GetPivot())
			end
		end
		local function falle(f)
			f.liegt = true
			local m = f.teil.Parent
			local fuss = f.teil.CFrame
			m:PivotTo(fuss * CFrame.Angles(math.rad(84), 0, 0) * fuss:Inverse() * m:GetPivot())
			ton("Umfallen", f.ort + V(0, 2, 0))
		end
		for _, f in figuren do
			f.liegt = nil
			f.teil.Parent:PivotTo(f.ruhe)
		end
		r.tueren = Tueren.neu(tueren, netz, sende, ton)
		r.tueren.zu()
		r.gefangen = Gefangen.neu({
			karte = karte,
			jetzt = jetzt,
			ton = ton,
			sende = sende,
			figuren = figuren,
			lockruf = function(ort)
				r.hasan.laerm(ort, true)
			end,
		})
		local function fange(s, art)
			if s.sitz then
				return
			end
			local da = liste()
			local allein = #da == 1
			verliere(s)
			r.gefangen.fange(s, da, allein)
			sende("Fang", { wer = s.p.Name, art = art })
			if not r.gesagt then
				r.gesagt = true
				r.ansage("Gefangen")
			end
		end
		function r.fange(p) -- für die Prüfung
			fange(stand[p])
		end
		r.hasan = Jaeger.neu(figur, {
			netz = netz,
			zufall = zufall,
			jetzt = jetzt,
			ton = ton,
			sende = sende,
			ansage = r.ansage,
			spinde = spinde,
			fang = fange,
			koepfe = function(s)
				local zahl = 0
				for _, f in figuren do
					local hin = (f.ort - s.ort) * flach
					if
						hin.Magnitude > 7
						and hin.Magnitude < 45
						and (s.blick * flach).Unit:Dot(hin.Unit) < 0.4
						and netz.sicht(s.ort + V(0, 1.5, 0), f.ort + V(0, 5, 0))
					then
						r.dreheFigur(f, s.ort)
						zahl += 1
						if zahl == 1 then
							ton("Kichern", f.ort + V(0, 4, 0))
						end
					end
				end
				return zahl > 0
			end,
		})
		r.baelle = Baelle.neu({
			eltern = ordner,
			netz = netz,
			zufall = zufall,
			jetzt = jetzt,
			ton = ton,
			sende = sende,
			hasan = r.hasan.mitte,
			laerm = r.hasan.laerm,
			treffer = function(ort, p)
				if r.ereignis.treffer(ort) then
					return true
				end
				if r.hasan.getroffen() then
					sende("Getroffen", { ort = ort, wer = p.Name })
					return true
				end
				return false
			end,
		})
		r.karte = Karte.neu({
			zufall = zufall,
			jetzt = jetzt,
			setze = set,
			sende = sende,
			figuren = figuren,
			neu = function(p, nr)
				if nr == 1 then
					r.ansage("KarteNeu")
				end
				r.hasan.karte(stand[p], nr)
			end,
			umgelenkt = function(p)
				r.hasan.umgelenkt(stand[p])
			end,
			gelockt = function(f)
				r.hasan.locke(f.ort, function()
					falle(f)
				end)
			end,
			weg = function()
				r.hasan.ruhe()
			end,
			belohne = function(p)
				r.baelle.gib(p, 1)
				ton("Ballnahme", stand[p].ort)
			end,
		})
		r.ereignis = Ereignisse.neu({
			netz = netz,
			zufall = zufall,
			jetzt = jetzt,
			ton = ton,
			sende = sende,
			setze = set,
			ansage = r.ansage,
			hasan = r.hasan,
			figur = figur,
			eltern = ordner,
			figuren = figuren,
		})
		local leiher -- welches Fahrgeschäft Hasan gerade ausgeliehen hat
		local function frei()
			local m = r.hasan.modus()
			return not leiher and m ~= "Jagd" and m ~= "Fang" and m ~= "Buehne"
		end
		r.ruhig = function()
			return frei() and not r.karte.bei and r.hasan.modus() ~= "Benommen"
		end
		-- Was jedes Fahrgeschäft von der Runde bekommt
		local function werkzeug(name)
			return {
				karte = karte,
				eltern = ordner,
				netz = netz,
				zufall = zufall,
				jetzt = jetzt,
				sende = sende,
				ton = ton,
				setze = set,
				alle = function()
					local da = {}
					for p, s in stand do
						if s.w and not s.sitz and not s.draussen and not s.versteckt then
							table.insert(da, p)
						end
					end
					return da
				end,
				wurzel = function(p)
					local s = stand[p]
					return s and s.w
				end,
				laerm = function(ort)
					if r.hasan.modus() ~= "Buehne" then
						r.hasan.laerm(ort, true)
					end
				end,
				hasanFrei = frei,
				hasanZeig = function(cf, zustand)
					if leiher and leiher ~= name or r.hasan.modus() == "Fang" then
						return
					end
					if leiher ~= name then
						r.ereignis.abbruch()
						r.karte.verliere()
						leiher = name
					end
					r.hasan.zeig(cf, zustand, nil, true)
				end,
				hasanWeg = function()
					if leiher == name then
						leiher = nil
						r.hasan.ruhe(6)
					end
				end,
				fang = function(p)
					local s = stand[p]
					if s and s.w and not s.sitz and not s.draussen then
						fange(s, name)
					end
				end,
				fertig = function(ort)
					legeChip(ort)
					r.ansage(r.chips >= J.CHIPS.ziel - 1 and "ChipLetzter" or "Chip")
					if leiher == name then
						leiher = nil
					end
					if r.hasan.modus() ~= "Fang" and not leiher then
						r.ereignis.abbruch()
						r.hasan.applaus(ort)
					end
				end,
				geschafft = function()
					r.geholt = true
				end,
			}
		end
		-- Drei der vier Fahrgeschäfte sind in dieser Nacht dabei
		local bauen = opt.Fahrten or BAUEN
		local fehlt = opt.fehlt or FAHRTEN[math.clamp(math.floor(zufall(1, #FAHRTEN + 0.999)), 1, #FAHRTEN)]
		for _, name in FAHRTEN do
			set(name .. "Stand", 0)
			if name == fehlt then
				set(name, "Aus")
			else
				r.fahrten[name] = bauen[name].neu(werkzeug(name))
			end
		end
		r.tanz = (opt.Stopptanz or Stopptanz).neu(werkzeug("Finale"))
	end

	local function raeumeAuf()
		for _, s in stand do
			raus(s)
			if s.sitz then
				r.gefangen.frei(s, true)
			end
			s.p:SetAttribute("Aktion", "")
			s.p:SetAttribute("AmStand", false)
			s.p:SetAttribute("Fahrt", "")
			s.faehrt = nil
			s.haelt = nil
		end
		r.karte.ende()
		r.baelle.ende()
		for _, f in r.fahrten do
			f.ende()
		end
		r.tanz.ende()
		r.ereignis.ende()
		r.hasan.ende()
		r.tueren.zu()
	end

	local function laufen(s, dt)
		local bewegt = (s.w.AssemblyLinearVelocity * flach).Magnitude > 3
		s.bewegt = bewegt and not s.sitz and not s.versteckt and not s.faehrt
		if s.wunsch and s.bewegt and not s.matt then
			s.kraft -= dt
			s.matt = s.kraft <= 0
			s.rennt = true
		else
			s.kraft = math.min(J.AUSDAUER, s.kraft + J.ERHOLUNG * dt)
			s.matt = s.matt and s.kraft < J.AUSDAUER * J.WEITER
			s.rennt = false
		end
		local tempo = s.wunsch and not s.matt and J.RENNEN or J.SCHRITT
		if s.tempo ~= tempo then
			s.tempo = tempo
			s.hum.WalkSpeed = tempo
			s.p:SetAttribute("Tempo", tempo == J.RENNEN and "Rennen" or "Schritt")
		end
		local kraft = math.clamp(math.floor(s.kraft / J.AUSDAUER * 20 + 0.5) / 20, 0, 1)
		if s.p:GetAttribute("Kraft") ~= kraft then
			s.p:SetAttribute("Kraft", kraft)
		end
	end

	-- Liefert true (jemand ist entkommen), false (verloren) oder nil (alle weg)
	local function spiele(figur)
		nummer += 1
		stand, nochmal = {}, false
		set("Runde", nummer)
		set("Gut", false)
		set("Korb", 0)
		set("KorbZiel", J.BALL.ziel[math.clamp(#alle(), 1, 4)])
		set("Chip", "")
		set("Chips", 0)
		set("ZuBis", 0)
		set("ChipsZiel", J.CHIPS.ziel)
		karte:SetAttribute("TorSeit", nil)
		karte:SetAttribute("FluchtSeit", nil)
		sperre.CanCollide = true
		beginne(figur)
		intro()
		-- Im Film kann jemand gegangen sein
		r.ziel = J.BALL.ziel[math.clamp(#alle(), 1, 4)]
		set("KorbZiel", r.ziel)
		start = jetzt()
		r.karte.stelle(start)
		r.hasan.beginn()
		set("Beginn", start)
		for name, f in r.fahrten do
			if name ~= "Bude" then
				f.oeffne()
			end
		end
		wechsle("Nacht")
		local begruesst = false
		while #alle() > 0 do
			local dt = math.min(task.wait(0.05), 0.15)
			local t, da = jetzt(), liste()
			if #da == 0 then
				continue
			end
			set("Allein", #da == 1)
			if not begruesst and t - start > 2.5 then
				begruesst = true
				r.ansage("Willkommen")
			end
			local orte, draussen, sitzen, hand = {}, 0, 0, 0
			for _, s in da do
				local faehrt
				for name, f in r.fahrten do
					if f.dabei and f.dabei(s.p) then
						faehrt = name
					end
				end
				if s.faehrt ~= faehrt then
					s.faehrt, s.haelt = faehrt, nil
					s.p:SetAttribute("Fahrt", faehrt or "")
					if faehrt then
						r.karte.verliere(s.p)
					else
						s.schutz = math.max(s.schutz or 0, t + J.FANG.schutz)
					end
				end
				laufen(s, dt)
				s.frei = not s.sitz and not s.versteckt and not s.draussen and not s.faehrt
				if s.frei then
					table.insert(orte, s.ort)
				end
				hand += r.baelle.hat(s.p)
				if s.versteckt and t - s.seit > J.VERSTECK.ende and not s.luft then
					raus(s)
				end
				if r.torSeit and t - r.torSeit >= J.FLUCHT.oeffnen and s.frei then
					if s.ort.Z > J.FLUCHT.draussen and math.abs(s.ort.X) < 14 then
						s.draussen = true
						s.p:SetAttribute("Draussen", true)
						s.w.Anchored = true
					end
				end
				draussen += s.draussen and 1 or 0
				sitzen += s.sitz and 1 or 0
			end
			if r.torSeit and t - r.torSeit >= J.FLUCHT.oeffnen and sperre.CanCollide then
				sperre.CanCollide = false
			end
			------------------------------------------ Ende?
			if draussen == #da then
				return true
			elseif sitzen == #da then
				-- Alle zugleich gefangen: Das kostet die Gruppe ein Leben, dann geht es bald weiter
				if not r.alleGefangen then
					r.alleGefangen = true
					r.leben -= 1
					for _, s in da do
						s.p:SetAttribute("Leben", r.leben)
						s.freiAb = math.min(s.freiAb, t + J.FANG.allein)
						s.p:SetAttribute("FreiAb", s.freiAb)
					end
					if r.leben <= 0 then
						return false
					end
				end
			else
				r.alleGefangen = nil
			end
			if r.torSeit and t - r.torSeit > J.FLUCHT.oeffnen + J.FLUCHT.warten then
				return draussen > 0
			end
			------------------------------------------ Alle Teile einen Schritt weiter
			local bude = karte:GetAttribute("Bude")
			local offen = phase ~= "Nacht" and 0
				or bude == "Zu" and math.max(0, r.ziel - r.korb - hand) + J.BALL.mehr
				or J.BALL.mehr
			r.baelle.fuelle(offen, orte)
			r.baelle.schritt()
			for _, f in r.fahrten do
				f.schritt(dt)
			end
			if phase == "Nacht" then
				local draus = {}
				for _, s in da do
					if s.frei then
						table.insert(draus, s)
					end
				end
				r.ereignis.schritt(draus, r.ruhig())
				if r.finaleAb and t >= r.finaleAb and r.hasan.modus() ~= "Fang" then
					r.ereignis.abbruch()
					r.karte.verliere()
					for _, s in da do
						raus(s)
					end
					r.hasan.ruhe(9999) -- bis zur Flucht gehört er dem Stopptanz
					wechsle("Finale")
					r.ansage("Finale")
					r.tanz.start()
				end
			elseif phase == "Finale" then
				r.tanz.schritt(dt)
				if r.geholt then
					r.tanz.ende()
					set("Strom", 0)
					r.torSeit = t
					set("FluchtSeit", t)
					set("TorSeit", t)
					wechsle("Flucht")
					r.ansage("Flucht")
					ton("TorAuf", V(0, 8, 78))
					r.hasan.ruhe(4.5)
					for _, f in figuren do
						r.dreheFigur(f, V(0, 0, 0))
					end
				end
			end
			r.karte.schritt(da, phase == "Nacht" and not r.finaleAb and r.hasan.modus() ~= "Buehne")
			local traeger = r.karte.bei
			r.tueren.schritt(t, traeger and stand[traeger] and stand[traeger].ort, orte)
			r.hasan.schritt(dt, da, { phase = phase, karte = traeger, anzahl = #da })
			r.gefangen.schritt(da, dt)
			for _, s in da do
				local amStand = s.frei and r.fahrten.Bude ~= nil and r.fahrten.Bude.amStand(s.p, s.ort)
				if s.p:GetAttribute("AmStand") ~= amStand then
					s.p:SetAttribute("AmStand", amStand)
				end
				local was = angebot(s, da)
				if was ~= s.angebot then
					s.angebot = was
					if was ~= "Luft" and was ~= "Retten" then
						s.haelt = nil
					end
					s.p:SetAttribute("Aktion", was)
				end
			end
		end
		return nil
	end

	task.spawn(function()
		local figur = Figur.laden()
		figur.PrimaryPart.Anchored = true
		figur.PrimaryPart.CanCollide = false
		figur:PivotTo(CFrame.new(0, -60, 0))
		figur:SetAttribute("Lage", CFrame.new(0, -60, 0))
		figur:SetAttribute("Da", false)
		figur.Parent = workspace
		while true do
			while #alle() == 0 do
				task.wait(0.2)
			end
			local frist = jetzt() + (opt.warten or 0)
			while jetzt() < frist do
				local bereit = true
				for _, p in alle() do
					if not p:GetAttribute("KirmesBereit") or not p.Character or not p.Character.PrimaryPart then
						bereit = false
					end
				end
				if bereit then
					break
				end
				task.wait(0.1)
			end
			local gut = spiele(figur)
			raeumeAuf()
			if gut then
				r.hasan.abschied(V(0, 0, 58), V(0, 0, 80))
			elseif gut == false then
				local b = J.FANG.buehne
				r.hasan.abschied(V(b[1] - 3, 0, b[2] + 14), V(b[1] - 1, 0, b[2]))
			end
			set("Gut", gut == true)
			start = jetzt()
			set("Schluss", start)
			wechsle("Ende")
			if gut ~= nil and opt.geschafft then
				opt.geschafft(gut)
			end
			while not nochmal and #alle() > 0 do
				task.wait(0.15)
			end
			for _, s in stand do
				if s.w then
					s.w.Anchored = false
				end
				s.w = nil -- alle stehen wieder am Kassenhaus
			end
		end
	end)
	return {
		netz = netz,
		figuren = figuren,
		spinde = spinde,
		runde = function()
			return r
		end,
	}
end

return M
