local Attrappe = require("./attrappe")
Attrappe.vorlesen("src")
for _, nacht in { "Kirmes", "Nachsitzen" } do
	local w = Attrappe.neu()
	local players = w.dienste.Players
	players.PlayerAdded, players.PlayerRemoving = w.signal(), w.signal()
	local map = w.neu("Model", { Name = nacht })
	map.Parent = w.workspace
	local path = w.lade("src/server/Nachtpfad")
	w.ersetze("src/server/Nachtpfad", {
		fuer = function()
			return path.freiesFeld
		end,
	})
	w.ersetze("src/server/Speicher", {
		geschafft = function()
			error("no completed round")
		end,
	})
	w.ersetze("src/server/Schule/Start", { start = function() end, runde = function() end, weg = function() end })
	local function join(name, id)
		local p = w.spieler(name, 0, 0)
		p.UserId = id
		players.PlayerAdded.feuere(p)
		return p
	end
	local a = join("A", 1)
	local b = join("B", 2)
	local st
	w.task.spawn(function()
		st = w.lade("src/server/" .. nacht .. "/Start").start(map, "Leicht")
	end)
	local rem = assert(w.shared[nacht])
	local function emit(p, d)
		rem.OnServerEvent.feuere(p, d)
	end
	assert(map:GetAttribute("WarteAufHandy") == true and not map:GetAttribute("FilmStart"))
	emit(a, nil)
	emit(a, "hi")
	emit(a, { art = {} })
	emit(a, { art = "HandyBereit" })
	emit(b, { art = "HandyBereit" })
	-- before 0.2s gate next check, B drops and rejoins
	players.PlayerRemoving.feuere(b)
	w.geht(b)
	local neu = join("B neu", 2)
	emit(b, { art = "HandyBereit" })
	w.laufe(4)
	assert(
		map:GetAttribute("WarteAufHandy") == true and not map:GetAttribute("FilmStart"),
		nacht .. ": waiting for new B"
	)
	emit(neu, { art = "HandyBereit" })
	w.laufe(0.25)
	local film = map:GetAttribute("FilmStart")
	assert(st and film and not map:GetAttribute("WarteAufHandy"), nacht .. ": genuine wrapper starts")
	emit(a, nil)
	emit(a, { art = {} })
	emit(b, { art = "HandyBereit" })
	emit(neu, { art = "HandyBereit" })
	w.laufe(2)
	assert(map:GetAttribute("FilmStart") == film, nacht .. ": late ready/malformed must not restart intro")
	print(nacht, "actual server start+RemoteEvent, drop/rejoin+old and malformed late packet passed")
end
