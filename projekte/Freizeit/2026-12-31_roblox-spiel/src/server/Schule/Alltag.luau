-- Alle übrigen benutzbaren Dinge der Schule aus schule-detail.md:
-- Schwamm (1a/1b), Fundkiste & Klassenfotos (Foyer), Kaffeemaschine & Postfach (Lehrerzimmer),
-- Turnball & Anzeigetafel (Turnhalle), Klavier/Trommel/Metronom (Musikraum),
-- Geheimregal (Bibliothek), Durchsage (Direktorat) und Hüpfspiel-Pausenglocke (Innenhof).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Schule")
local Regeln = require(shared:WaitForChild("Regeln"))
local Texte = require(shared:WaitForChild("Texte"))
local Laerm = require(script.Parent.Laerm)
local Z = Regeln.Zahlen

local M = {}
local umgebung
local schwaemme = {}
local fundkisten = {}
local kaffeeStand = {}
local ballStand = {}
local musikZeit = 0
local regalStand = {}
local durchsageGenutzt = false
local stundeNr = 0
local fotoDinge = {}
local tafelDinge = {}
local huepfFelder = {}
local huepfFortschritt = {}
local glockeZeit = 0
local durchsageHoerer = {}
local glockeHoerer = {}

local function melde(liste, ...)
	for _, fn in liste do
		fn(...)
	end
end

function M.hoereDurchsage(fn)
	table.insert(durchsageHoerer, fn)
end

function M.hoereGlocke(fn)
	table.insert(glockeHoerer, fn)
end

function M.setzeStunde(nr)
	stundeNr = math.clamp(math.floor(nr or 0), 0, 4)
	durchsageGenutzt = false
	for _, ding in fotoDinge do
		ding:SetAttribute("Stunde", stundeNr)
	end
end

function M.setzeFelder(anzahl)
	local wert = math.max(0, math.floor(anzahl or 0))
	for _, ding in tafelDinge do
		ding:SetAttribute("Felder", wert)
		for _, o in ding:GetDescendants() do
			if o:IsA("TextLabel") then
				o.Text = `FELDER: {wert}`
			end
		end
	end
end

-- Verbraucht den Schwamm eines Spielers einmal, um eine rote Zeichnung von Roan wegzuwischen
function M.wischeRot(p)
	if p and p:GetAttribute("Schwamm") == true then
		p:SetAttribute("Schwamm", false)
		return true
	end
	return false
end

local function rundeZurueck()
	stundeNr = 0
	durchsageGenutzt = false
	musikZeit = 0
	glockeZeit = 0
	table.clear(huepfFortschritt)
	for _, s in schwaemme do
		s.weg = false
		if s.knopf then
			s.knopf.Enabled = true
		end
		for _, o in s.ding:GetChildren() do
			if o:IsA("BasePart") then
				o.Transparency = 0
			end
		end
	end
	for _, f in fundkisten do
		f.leer = false
	end
	for _, k in kaffeeStand do
		k.bis, k.naechster, k.pause = 0, 0, 0
		k.ding:SetAttribute("Laeuft", false)
	end
	for _, b in ballStand do
		b.pause = 0
		if b.teil and b.basis then
			b.teil.CFrame = b.basis
		end
	end
	for _, r in regalStand do
		r.offen = false
		r.zuUm = 0
		r.pause = 0
		r.ding:SetAttribute("Offen", false)
		r.ding:SetAttribute("Seit", workspace:GetServerTimeNow())
		r.ding:SetAttribute("Knall", false)
	end
	M.setzeStunde(0)
	M.setzeFelder(36)
end

function M.start(u, dinge)
	umgebung = u
	table.clear(schwaemme)
	table.clear(fundkisten)
	table.clear(kaffeeStand)
	table.clear(ballStand)
	table.clear(regalStand)
	table.clear(fotoDinge)
	table.clear(tafelDinge)
	table.clear(huepfFelder)

	-- 1. Schwamm (1a / 1b)
	for _, ding in dinge.Schwamm or {} do
		local eintrag = { ding = ding, weg = false, knopf = nil }
		eintrag.knopf = u.prompt(ding, "Schwamm", "Nehmen", function(p)
			if not u.bereit(p) or eintrag.weg then
				return
			end
			if p:GetAttribute("Schwamm") == true then
				u.sage(p, "Du hast schon einen Schwamm.", 2.5)
				return
			end
			eintrag.weg = true
			if eintrag.knopf then
				eintrag.knopf.Enabled = false
			end
			for _, o in ding:GetChildren() do
				if o:IsA("BasePart") then
					o.Transparency = 1
				end
			end
			p:SetAttribute("Schwamm", true)
			u.sage(p, "Der Schwamm wischt einmal rote Kreide weg.", 3.5)
		end)
		table.insert(schwaemme, eintrag)
	end

	-- 2. Fundkiste (Foyer): ein Fund pro Runde
	for _, ding in dinge.Fundkiste or {} do
		local eintrag = { ding = ding, leer = false }
		u.prompt(ding, "Fundkiste", "Durchsuchen", function(p)
			if not u.bereit(p) then
				return
			end
			if eintrag.leer then
				u.sage(p, "Die Fundkiste ist schon leer.", 2.5)
				return
			end
			local kreide = p:GetAttribute("Kreide") or 0
			if kreide >= Z.Spind.KreideMax then
				u.sage(p, "Du hast schon genug Kreide.", 2.5)
				return
			end
			if u.nimmKreide then
				if not u.nimmKreide(p, 2) then
					return
				end
			else
				p:SetAttribute("Kreide", math.min(Z.Spind.KreideMax, kreide + 2))
			end
			eintrag.leer = true
			u.sage(p, "In der Fundkiste lag noch Kreide.", 3)
		end)
		table.insert(fundkisten, eintrag)
	end

	-- 3. Klassenfotos (Foyer) und Anzeigetafel (Turnhalle)
	for _, ding in dinge.Klassenfoto or {} do
		table.insert(fotoDinge, ding)
	end
	for _, ding in dinge.Anzeigetafel or {} do
		table.insert(tafelDinge, ding)
	end

	-- 4. Kaffeemaschine (Lehrerzimmer): lärmt 8 Sekunden als Ablenkung
	for _, ding in dinge.Kaffeemaschine or {} do
		local eintrag = { ding = ding, bis = 0, naechster = 0, pause = 0 }
		u.prompt(ding, "Kaffeemaschine", "Einschalten", function(p)
			local jetzt = workspace:GetServerTimeNow()
			if not u.bereit(p) or jetzt < eintrag.pause then
				return
			end
			eintrag.bis = jetzt + Z.Kaffee.Dauer
			eintrag.naechster = jetzt + Z.Kaffee.Takt
			eintrag.pause = jetzt + Z.Kaffee.Pause
			ding:SetAttribute("Laeuft", true)
			Laerm.laerm(ding.Position, Z.Laerm.Kaffee)
			u.sage(p, "Die Kaffeemaschine lärmt. Lauf weg!", 3)
		end)
		table.insert(kaffeeStand, eintrag)
	end

	-- 5. Postfach (Lehrerzimmer): Hinweis zur nächsten Stunde
	for _, ding in dinge.Postfach or {} do
		u.prompt(ding, "Postfach", "Lesen", function(p)
			if not u.bereit(p) then
				return
			end
			local nr = math.clamp(stundeNr + 1, 1, #Texte.Hinweise)
			u.sage(p, Texte.Hinweise[nr], 4)
		end)
	end

	-- 6. Ball (Turnhalle): werfen -> rollt ein Stück weg und macht Lärm
	for _, ding in dinge.Ball or {} do
		local teil = ding:FindFirstChildOfClass("BasePart")
		local eintrag = { ding = ding, teil = teil, basis = teil and teil.CFrame or nil, pause = 0 }
		u.prompt(ding, "Turnball", "Werfen", function(p)
			local jetzt = workspace:GetServerTimeNow()
			if not u.bereit(p) or jetzt < eintrag.pause then
				return
			end
			eintrag.pause = jetzt + Z.Ball.Pause
			local wurzel = p.Character and p.Character.PrimaryPart
			local blick = wurzel and Vector3.new(wurzel.CFrame.LookVector.X, 0, wurzel.CFrame.LookVector.Z)
				or Vector3.new(1, 0, 0)
			local richtung = blick.Magnitude > 0.1 and blick.Unit or Vector3.new(1, 0, 0)
			local ziel = ding.Position + richtung * Z.Ball.Weite
			if teil then
				teil.CFrame = CFrame.new(math.clamp(ziel.X, -30, 30), 0.7, math.clamp(ziel.Z, -86, -38))
			end
			Laerm.laerm(ziel, Z.Laerm.Ball)
		end)
		table.insert(ballStand, eintrag)
	end

	-- 7. Musikraum: Klavier, Trommel, Metronom -> Umrisse für 2 s + Lärm
	for _, art in { "Klavier", "Trommel", "Metronom" } do
		for _, ding in dinge[art] or {} do
			u.prompt(ding, art, "Anspielen", function(p)
				local jetzt = workspace:GetServerTimeNow()
				if not u.bereit(p) or jetzt < musikZeit then
					return
				end
				musikZeit = jetzt + Z.Musik.Pause
				u.map:SetAttribute("UmrissBis", jetzt + Z.Musik.Umriss)
				Laerm.laerm(ding.Position, Z.Laerm.Musik)
				u.sage(p, "Der Ton zeigt Umrisse – und lockt ihn an.", 3)
			end)
		end
	end

	-- 8. Bibliothek: Buch ziehen öffnet das Geheimregal für 20 s, niemand klemmt fest
	for _, ding in dinge.Buchregal or {} do
		local eintrag = { ding = ding, offen = false, zuUm = 0, pause = 0 }
		u.prompt(ding, "Geheimregal", "Buch ziehen", function(p)
			local jetzt = workspace:GetServerTimeNow()
			if not u.bereit(p) or eintrag.offen or jetzt < eintrag.pause then
				return
			end
			eintrag.offen = true
			eintrag.zuUm = jetzt + Z.Regal.Offen
			eintrag.pause = jetzt + Z.Regal.Pause
			ding:SetAttribute("Offen", true)
			ding:SetAttribute("Seit", jetzt)
			ding:SetAttribute("Knall", false)
			Laerm.laerm(ding.Position, Z.Laerm.Regal)
			u.sage(p, "Das Regal öffnet sich kurz.", 2.5)
		end)
		table.insert(regalStand, eintrag)
	end

	-- 9. Direktorat: Durchsage einmal pro Stunde, schickt Roan in einen anderen Raum
	for _, ding in dinge.Durchsage or {} do
		u.prompt(ding, "Mikrofon", "Durchsage", function(p)
			if not u.bereit(p) then
				return
			end
			if durchsageGenutzt then
				u.sage(p, "Erst in der nächsten Stunde wieder.", 2.5)
				return
			end
			durchsageGenutzt = true
			local ziele = {
				{ raum = "Turnhalle", ort = Vector3.new(0, 3, -62) },
				{ raum = "Foyer", ort = Vector3.new(0, 3, 48) },
				{ raum = "Innenhof", ort = Vector3.new(0, 3, 0) },
			}
			local wahl = ziele[u.zufall(#ziele)]
			Laerm.laerm(wahl.ort, Z.Laerm.Durchsage)
			melde(durchsageHoerer, wahl.raum, wahl.ort)
			u.sage(p, "Die Durchsage schickt ihn fort.", 3)
		end)
	end

	-- 10. Innenhof: Hüpfspiel-Felder 1..8
	for _, ding in dinge.Huepfspiel or {} do
		local nr = ding:GetAttribute("Feld")
		if type(nr) == "number" then
			huepfFelder[nr] = ding
		end
	end
end

function M.runde()
	rundeZurueck()
end

function M.weg(p)
	huepfFortschritt[p] = nil
end

function M.schritt(spielerListe)
	local jetzt = workspace:GetServerTimeNow()
	-- Kaffeemaschine lärmt im Takt bis zu ihrer Endzeit
	for _, k in kaffeeStand do
		if k.bis > 0 then
			if jetzt >= k.bis then
				k.bis = 0
				k.ding:SetAttribute("Laeuft", false)
			elseif jetzt >= k.naechster then
				k.naechster = jetzt + Z.Kaffee.Takt
				Laerm.laerm(k.ding.Position, Z.Laerm.Kaffee)
			end
		end
	end
	-- Geheimregal schließt nach 20 s, aber niemals solange jemand im Durchgang steht
	for _, r in regalStand do
		if r.offen and jetzt >= r.zuUm then
			local besetzt = false
			for _, p in spielerListe do
				local w = p.Character and p.Character.PrimaryPart
				if w and (w.Position - r.ding.Position).Magnitude < Z.Regal.Nah then
					besetzt = true
					break
				end
			end
			if not besetzt then
				r.offen = false
				r.ding:SetAttribute("Offen", false)
				r.ding:SetAttribute("Seit", jetzt)
				r.ding:SetAttribute("Knall", false)
			end
		end
	end
	-- Hüpfspiel: Wer alle 8 Felder nacheinander durchläuft, lässt die Pausenglocke klingeln (Roan 5 s still)
	if #huepfFelder >= 8 and jetzt >= glockeZeit then
		for _, p in spielerListe do
			local w = umgebung and umgebung.bereit(p) and p.Character and p.Character.PrimaryPart
			if not w then
				continue
			end
			local naechstes = (huepfFortschritt[p] or 0) + 1
			local feld = huepfFelder[naechstes]
			if feld and (w.Position - feld.Position).Magnitude <= Z.Huepfspiel.Nah then
				huepfFortschritt[p] = naechstes
				if naechstes == 8 then
					huepfFortschritt[p] = 0
					glockeZeit = jetzt + Z.Huepfspiel.Pause
					umgebung.map:SetAttribute("RoanStillBis", jetzt + Z.Huepfspiel.Still)
					melde(glockeHoerer, Z.Huepfspiel.Still)
					umgebung.sage(p, "Die Pausenglocke! Er bleibt kurz stehen.", 3.5)
					break
				end
			end
		end
	end
end

return M
