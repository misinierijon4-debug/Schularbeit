-- Bringt Gruppen auf ihren eigenen Spielserver und einzelne Spieler zurück in die Lobby.
-- Attribut „Reise“ am Spieler, gelesen von client/Reisebild.luau:
--   „los“ / „lobby“ = unterwegs, „nochmal“ = neuer Versuch, „fehler“ = aufgegeben, nil = nichts
-- Jede Reise endet: Der Spieler ist weg, oder er bekommt nach höchstens GRENZE Sekunden die Steuerung zurück.
local Reisedaten = require(script.Parent.Reisedaten)

local M = {
	VERSUCHE = 3, -- der erste und zwei weitere
	VORLAUF = 1.2, -- so lange hat das Gerät Zeit, schwarz zu werden
	PAUSE = 3,
	ANDRANG = 15, -- Pause, wenn Roblox zu viele Wechsel auf einmal meldet
	GRENZE = 45,
}

-- d enthält alles, was Roblox braucht. So läuft die Logik auch im Test (tests/lobby.luau).
function M.neu(d)
	local api = {}
	local unterwegs = {} -- Spieler -> { reise, versuche, wartet }

	local function aufgeben(p, e)
		if unterwegs[p] ~= e then
			return
		end
		unterwegs[p] = nil
		if d.da(p) then
			d.melde(p, "fehler")
		end
	end

	local versuche
	-- Nach einem Fehlschlag: noch einmal oder aufgeben
	local function gescheitert(reise, liste, pause)
		local nochmal = {}
		for _, p in liste do
			local e = unterwegs[p]
			if e and e.reise == reise and not e.wartet then
				if e.versuche >= M.VERSUCHE then
					aufgeben(p, e)
				else
					e.wartet = true
					d.melde(p, "nochmal")
					table.insert(nochmal, p)
				end
			end
		end
		if #nochmal > 0 then
			d.spaeter(pause, function()
				for _, p in nochmal do
					local e = unterwegs[p]
					if e and e.reise == reise then
						e.wartet = false
					end
				end
				versuche(reise, nochmal)
			end)
		end
	end

	function versuche(reise, spieler)
		local liste = {}
		for _, p in spieler do
			local e = unterwegs[p]
			if e and e.reise == reise and not e.wartet and d.da(p) then
				e.versuche += 1
				table.insert(liste, p)
			end
		end
		if #liste == 0 then
			return
		end
		local ok, fehler = pcall(d.teleport, liste, reise)
		if not ok then
			d.warnung(`Wechsel nicht möglich: {fehler}`)
			gescheitert(reise, liste, M.PAUSE)
		end
	end

	-- ziel: „Spiel“ (eigener Server für die Gruppe) oder „Lobby“ (öffentlicher Server).
	-- nacht: Schlüssel aus Naechte.luau. stufe: gewählte Schwierigkeit, nur für „Spiel“
	function api.schicke(gruppe, ziel, nacht, stufe)
		-- Alle Versuche benutzen dieselbe Nummer, damit Nachzügler bei ihrer Gruppe ankommen
		local reise = {
			ziel = ziel,
			server = ziel == "Spiel" and d.nummer() or nil,
			daten = Reisedaten.packen(gruppe, nacht, stufe),
		}
		local liste = {}
		for _, p in gruppe do
			if not unterwegs[p] and d.da(p) then
				local e = { reise = reise, versuche = 0, wartet = false }
				unterwegs[p] = e
				table.insert(liste, p)
				d.melde(p, ziel == "Lobby" and "lobby" or "los")
				-- Notbremse, falls Roblox weder abreisen lässt noch einen Fehler meldet
				d.spaeter(M.GRENZE, function()
					aufgeben(p, e)
				end)
			end
		end
		d.spaeter(M.VORLAUF, function()
			versuche(reise, liste)
		end)
	end

	-- Roblox meldet: Der Wechsel hat begonnen, ist aber gescheitert
	function api.fehlschlag(p, grund)
		local e = unterwegs[p]
		if e and grund ~= "IsTeleporting" then
			gescheitert(e.reise, { p }, grund == "Flooded" and M.ANDRANG or M.PAUSE)
		end
	end

	function api.weg(p)
		unterwegs[p] = nil
	end

	function api.unterwegs(p)
		return unterwegs[p] ~= nil
	end

	return api
end

------------------------------------------------------------------ Verbindung zu Roblox
local dienst
local function holen()
	if dienst then
		return dienst
	end
	local players = game:GetService("Players")
	local teleport = game:GetService("TeleportService")
	dienst = M.neu({
		da = function(p)
			return p.Parent == players
		end,
		nummer = function()
			return game:GetService("HttpService"):GenerateGUID(false)
		end,
		melde = function(p, zustand)
			p:SetAttribute("Reise", zustand)
			if zustand == "fehler" then
				task.delay(6, function()
					if p:GetAttribute("Reise") == "fehler" then
						p:SetAttribute("Reise", nil)
					end
				end)
			end
		end,
		spaeter = task.delay,
		warnung = warn,
		teleport = function(liste, reise)
			local optionen = Instance.new("TeleportOptions")
			if reise.server then
				optionen.ReservedServerId = reise.server
			end
			optionen:SetTeleportData(reise.daten)
			teleport:TeleportAsync(game.PlaceId, liste, optionen)
		end,
	})
	teleport.TeleportInitFailed:Connect(function(p, ergebnis, text)
		warn(`Wechsel gescheitert ({ergebnis.Name}): {text}`)
		dienst.fehlschlag(p, ergebnis.Name)
	end)
	players.PlayerRemoving:Connect(dienst.weg)
	return dienst
end

function M.schicke(gruppe, ziel, nacht, stufe)
	holen().schicke(gruppe, ziel, nacht, stufe)
end

function M.unterwegs(p)
	return dienst ~= nil and dienst.unterwegs(p)
end

return M
