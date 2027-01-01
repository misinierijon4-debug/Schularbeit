-- Der Gegner selbst: Hasan als große Figur in der Budengasse. Er schleicht einem Spieler nach. Schaut ihn jemand
-- lange genug an, verbeugt er sich und verschwindet. Beachtet ihn niemand, greift er zu (o.zugriff).
-- Er weiß nicht, wer getauscht ist, und verhält sich immer gleich. Aus seinem Weg lässt sich also nichts ablesen.
local Zahlen = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Zahlen)
local H, G = Zahlen.HASAN, Zahlen.GASSE
local DAUER = { Verbeugung = 1.4, Verschwinden = 1.2, Beifall = 3 }
local LAGER = CFrame.new(54, -60, 40)
local HOEHE = 2.65 -- Wurzel über dem Boden
local flach = Vector3.new(1, 0, 1)
local M = {}

-- o.spieler(): Liste { p, ort, blick, dunkel }, o.zugriff(p), o.zufall(a, b)
function M.neu(figur, o)
	local wurzel, mensch = figur.PrimaryPart, figur:FindFirstChildOfClass("Humanoid")
	local api = {}
	local zustand, seit, uhr = "Weg", 0, 0
	local pause, ziel, zuletzt, gesehen, ruht = 0, nil, nil, 0, false
	local mutig = false -- Der letzte Griff ist geglückt: Er kommt schneller wieder, bis ihn jemand anschaut

	local function zeige(name)
		figur:SetAttribute("Zustand", name)
		figur:SetAttribute("ZustandSeit", workspace:GetServerTimeNow())
	end
	local function geh(tempo, ort)
		mensch.WalkSpeed = tempo
		mensch:MoveTo(ort or wurzel.Position)
	end
	local function wechsle(name)
		zustand, seit = name, uhr
		zeige(name)
		if name ~= "Streife" then
			geh(0)
		end
	end
	local function weg(dauer)
		zustand, seit, ziel, gesehen = "Weg", uhr, nil, 0
		pause = dauer or o.zufall(H.pause[1], H.pause[2]) * (mutig and H.mutig or 1)
		wurzel.Anchored = true
		figur:PivotTo(LAGER)
		geh(0)
		zeige("Ruhe")
	end

	-- Ort am Boden oder nil, solange er nicht da ist
	function api.ort()
		return zustand ~= "Weg" and wurzel.Position * flach or nil
	end
	function api.da()
		return zustand == "Streife"
	end
	function api.weg(dauer)
		weg(dauer)
	end
	-- Steht irgendwo und tut nur etwas vor (Zelt)
	function api.stelle(cf, name, weiterlaufen)
		zustand, seit, ziel = "Auftritt", uhr, nil
		wurzel.Anchored = true
		figur:PivotTo(cf + Vector3.new(0, HOEHE, 0))
		geh(0)
		-- Positionsschritte auf dem Gleis dürfen die laufende Animation nicht neu starten.
		if not weiterlaufen or figur:GetAttribute("Zustand") ~= name then
			zeige(name or "Ruhe")
		end
	end
	-- Steht kurz am Ende der Gasse, verbeugt sich und ist weg. Tut niemandem etwas
	function api.auftritt(cf, dauer)
		wurzel.Anchored = true
		figur:PivotTo(cf + Vector3.new(0, HOEHE, 0))
		wechsle("Verbeugung")
		seit = uhr + dauer - DAUER.Verbeugung
	end
	function api.ruht()
		return zustand == "Weg" and not ruht
	end
	function api.zeige(name)
		zeige(name)
	end
	-- Hält ihn während eines Films an
	function api.halte(an)
		ruht = an
		if zustand == "Streife" then
			geh(0)
			zeige(an and "Ruhe" or "Streife")
		end
	end

	local function schaut(s)
		local hin = (wurzel.Position - s.ort) * flach
		local weit = hin.Magnitude
		return not s.dunkel and weit > 0.1 and weit <= H.blickweite and (s.blick * flach).Unit:Dot(hin.Unit) >= H.blick
	end
	-- Wen er sich holt: den, der am weitesten von den anderen weg ist, aber nicht zweimal hintereinander denselben
	local function waehle(liste)
		local bester, wert
		for _, s in liste do
			local allein = 60
			for _, t in liste do
				if t ~= s then
					allein = math.min(allein, (t.ort - s.ort).Magnitude)
				end
			end
			if s.p == zuletzt then
				allein -= 100
			end
			if not wert or allein > wert then
				bester, wert = s, allein
			end
		end
		return bester
	end
	local function erscheine(liste)
		ziel = waehle(liste)
		if not ziel then
			return
		end
		-- Der dunkelste Platz: weit weg, und am besten schaut keiner hin
		local bester, wert
		for _, ecke in { { 33, 46 }, { 33, 34 }, { 75, 33 }, { 75, 47 }, { 48, 47 }, { 64, 47 }, { 56, 34 } } do
			local ort = Vector3.new(ecke[1], 0, ecke[2])
			local nah, sieht = 99, 0
			for _, s in liste do
				local hin = (ort - s.ort) * flach
				nah = math.min(nah, hin.Magnitude)
				if hin.Magnitude > 0.1 and (s.blick * flach).Unit:Dot(hin.Unit) > 0.5 then
					sieht += 1
				end
			end
			local w = (nah >= 14 and 50 or 0) - sieht * 12 - math.abs(nah - 18)
			if not wert or w > wert then
				bester, wert = ort, w
			end
		end
		figur:PivotTo(CFrame.lookAt(bester, (ziel.ort * flach) + Vector3.new(0, 0, 0.01)) + Vector3.new(0, HOEHE, 0))
		wurzel.Anchored = false
		pcall(function()
			wurzel:SetNetworkOwner(nil)
		end)
		gesehen = 0
		zuletzt = ziel.p
		wechsle("Streife")
	end

	function api.schritt(dt)
		if ruht or zustand == "Auftritt" then
			return
		end
		uhr += dt
		local liste = o.spieler()
		if zustand == "Weg" then
			if uhr - seit >= pause and #liste > 0 then
				erscheine(liste)
			end
			return
		elseif DAUER[zustand] then
			if uhr - seit >= DAUER[zustand] then
				if zustand == "Verschwinden" then
					weg()
				else
					wechsle("Verschwinden")
				end
			end
			return
		end
		-- Streife
		local opfer
		for _, s in liste do
			opfer = ziel and s.p == ziel.p and s or opfer
		end
		if not opfer or uhr - seit > H.geduld then
			wechsle("Verschwinden")
			return
		end
		local blick = false
		for _, s in liste do
			blick = blick or schaut(s)
		end
		gesehen = math.max(0, gesehen + (blick and dt or -dt / 2))
		if gesehen >= H.blickdauer then
			mutig = false
			wechsle("Verbeugung")
			return
		end
		local hin = (opfer.ort - wurzel.Position) * flach
		if hin.Magnitude <= H.nah then
			wechsle("Beifall")
			mutig = true
			o.zugriff(opfer.p)
			return
		end
		local ort = opfer.ort
		geh(
			blick and H.tempo * 0.4 or H.tempo,
			Vector3.new(math.clamp(ort.X, G.x1 + 1, G.x2 - 1), wurzel.Position.Y, math.clamp(ort.Z, G.z1 + 1, G.z2 - 1))
		)
	end
	weg(6)
	return api
end

return M
