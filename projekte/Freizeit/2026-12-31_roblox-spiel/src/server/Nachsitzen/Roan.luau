-- Roans Kopf im endlosen Flur: geht seine Runde, hört, sieht, jagt, greift.
-- Die Figur bewegt jedes Handy selbst (client/Nachsitzen/Figur.luau). Hier stehen nur Ort, Ziel, Tempo und Zustand.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Zahlen = require(ReplicatedStorage.Shared.Nachsitzen.Zahlen)
local Weg = require(ReplicatedStorage.Shared.Nachsitzen.Weg)
local Dauer = require(ReplicatedStorage.Shared.Level.RoanBewegung).Dauer
local R = Zahlen.Roan
local M = {}
local FLACH = Vector3.new(1, 0, 1)

-- d.map, d.zufall(n), d.spieler(): wen er sehen kann, d.locker(): Ort eines Strichmännchens oder nil
-- d.gefangen(p): Der Griff ist zu Ende. d.gegriffen(p): Er hält ihn gerade fest
function M.neu(d)
	local r = { an = false }
	local map = d.map
	local art, seit = "Streife", 0
	local strecke = { von = Weg.ECKEN[1], nach = Weg.ECKEN[1], seit = 0, tempo = 6 }
	local weg, richtung, ecke = {}, 1, 1
	local opfer, gesehen, jagdSeit, blind, weiss
	local merken, gegriffen = {}, nil
	local geplant = 0
	local blick = Vector3.zAxis

	local function jetzt()
		return workspace:GetServerTimeNow()
	end
	function r.ort()
		local ort, richtungen, da = Weg.ort(strecke.von, strecke.nach, strecke.tempo, jetzt() - strecke.seit)
		return ort, richtungen or blick, da
	end
	local function schreibe(v)
		strecke = v
		map:SetAttribute("RVon", v.von)
		map:SetAttribute("RNach", v.nach)
		map:SetAttribute("RSeit", v.seit)
		map:SetAttribute("RTempo", v.tempo)
	end
	local function geh(nach, tempo)
		local ort, b = r.ort()
		blick = b
		schreibe({ von = ort, nach = nach, seit = jetzt(), tempo = tempo })
	end
	local function halt()
		local ort, b = r.ort()
		blick = b
		schreibe({ von = ort, nach = ort, seit = jetzt(), tempo = 1 })
		map:SetAttribute("RBlick", b)
		weg = {}
	end
	local function setze(neu)
		art, seit = neu, jetzt()
		map:SetAttribute("RZustand", neu)
		map:SetAttribute("RZustandSeit", seit)
		map:SetAttribute("Gejagt", neu == "Jagd" and opfer and opfer.Name or nil)
	end
	local function tempo()
		return art == "Jagd" and R.Jagd or art == "Suche" and R.Suche or R.Streife
	end
	-- Folgt der Punktliste. Liefert true, wenn sie zu Ende ist
	local function folge()
		local _, _, da = r.ort()
		if da then
			if #weg == 0 then
				return true
			end
			geh(table.remove(weg, 1), tempo())
		end
		return false
	end
	local function streife()
		setze("Streife")
		opfer = nil
		-- Zur nächsten Ecke, an der er noch nicht steht
		local ort = r.ort()
		local beste, kurz = 1, math.huge
		for i, e in Weg.ECKEN do
			local l = Weg.laenge(ort, Weg.nach(ort, e))
			if l > 3 and l < kurz then
				beste, kurz = i, l
			end
		end
		ecke = beste
		halt()
		weg = Weg.nach(ort, Weg.ECKEN[ecke])
	end
	local function horche()
		halt()
		setze("Horchen")
	end
	local function jage(p, sicher)
		opfer, gesehen, jagdSeit = p, jetzt(), jetzt()
		weiss = sicher and jetzt() + R.Weiss or 0
		geplant = 0
		setze("Jagd")
	end

	local function wurzel(p)
		return p.Character and p.Character.PrimaryPart
	end
	local function frei(p)
		return table.find(d.spieler(), p) ~= nil and wurzel(p) ~= nil
	end
	local function sieht(p)
		local ort, b = r.ort()
		local ziel = wurzel(p).Position
		local da = (ziel - ort) * FLACH
		if da.Magnitude > R.Sicht or not Weg.sicht(ort, ziel) then
			return false
		end
		return da.Magnitude < R.Nah or da.Unit:Dot(b) > 0.35
	end

	-- Etwas war laut. Je lauter, desto weiter hört er es
	function r.laerm(ort, staerke)
		if not r.an or staerke < 0.2 or (art ~= "Streife" and art ~= "Horchen") then
			return
		end
		local hier = r.ort()
		if ((ort - hier) * FLACH).Magnitude < 90 * staerke then
			halt()
			setze("Suche")
			weg = Weg.nach(hier, Weg.boden(ort))
		end
	end
	-- Jemand hat ein richtiges Bild übermalt: Er zeigt auf ihn, dann läuft er los
	function r.fehler(p)
		if r.an and art ~= "Jagd" and art ~= "Fang" and art ~= "Fehler" and frei(p) then
			halt()
			opfer = p
			map:SetAttribute("Schuldiger", p.Name)
			setze("Fehler")
		end
	end
	function r.weg(p)
		merken[p] = nil
		if opfer == p and art ~= "Fang" then
			horche()
		end
	end
	function r.jagt(p)
		return opfer == p and (art == "Jagd" or art == "Fehler" or art == "Fang")
	end

	-- nr: Ecke, an der er anfängt
	function r.start(nr)
		r.an = true
		local e = Weg.ECKEN[nr]
		schreibe({ von = e, nach = e, seit = jetzt(), tempo = 1 })
		table.clear(merken)
		opfer, blind, gegriffen = nil, jetzt() + 4, nil
		richtung = d.zufall(2) == 1 and 1 or -1
		streife()
	end
	function r.stopp(zustand)
		r.an = false
		opfer = nil
		halt()
		setze(zustand or "Ruhe")
	end

	local letzte = 0
	function r.schritt()
		local nun = jetzt()
		local dt = math.min(0.5, nun - letzte)
		letzte = nun
		if not r.an then
			return
		end
		local t = nun - seit
		local lock = d.locker()
		if art == "Fang" then
			if t >= Dauer.Fang then
				blind = nun + R.Blind
				if gegriffen then
					local p = gegriffen
					gegriffen = nil
					d.gefangen(p)
				end
				streife()
			end
			return
		elseif art == "Fehler" then
			if t >= Dauer.Fehler then
				if frei(opfer) then
					jage(opfer, true)
				else
					streife()
				end
			end
			return
		end
		if art == "Jagd" then
			local ort = r.ort()
			if not frei(opfer) or nun - jagdSeit > R.JagdHoechstens then
				blind = nun + R.Blind
				horche()
				return
			end
			local ziel = wurzel(opfer).Position
			local abstand = ((ziel - ort) * FLACH).Magnitude
			if Weg.sicht(ort, ziel) or nun < weiss then
				gesehen = nun
			end
			-- Ein tanzendes Strichmännchen kann er nicht durchgehen lassen, außer er hat einen schon fast
			if lock and abstand > 8 and ((lock - ort) * FLACH).Magnitude < R.LockWeite then
				halt()
				setze("Suche")
				weg = Weg.nach(ort, Weg.boden(lock))
				opfer = nil
				return
			elseif abstand < R.Griff and Weg.sicht(ort, ziel) then
				halt()
				gegriffen = opfer
				setze("Fang")
				map:SetAttribute("Schuldiger", opfer.Name)
				d.gegriffen(opfer)
				return
			elseif nun - gesehen > R.Verloren then
				blind = nun + 2
				horche()
				return
			end
			-- Viermal je Sekunde neu zielen, aber nur, solange er weiß, wo man ist
			if nun - geplant > 0.25 and nun - gesehen < 0.6 then
				geplant = nun
				weg = Weg.nach(ort, Weg.boden(ziel))
				geh(table.remove(weg, 1), R.Jagd)
			else
				folge()
			end
			return
		end
		-- Wen sieht er?
		if nun > (blind or 0) then
			for _, p in d.spieler() do
				if wurzel(p) and sieht(p) then
					merken[p] = (merken[p] or 0) + dt
					if merken[p] >= R.Merken and not lock then
						merken[p] = nil
						jage(p)
						return
					end
				else
					merken[p] = nil
				end
			end
		end
		if lock and art ~= "Suche" then
			local ort = r.ort()
			if ((lock - ort) * FLACH).Magnitude < R.LockWeite then
				halt()
				setze("Suche")
				weg = Weg.nach(ort, Weg.boden(lock))
				return
			end
		end
		if art == "Horchen" then
			if t >= Dauer.Horchen then
				-- Manchmal kehrt er um. Man kann sich nie ganz sicher sein
				if d.zufall(2) == 1 then
					richtung = -richtung
				end
				streife()
			end
		elseif art == "Suche" then
			if folge() and not lock then
				horche()
			end
		elseif folge() then
			if d.zufall(3) == 1 then
				horche()
			else
				ecke = (ecke - 1 + richtung) % 4 + 1
				weg = { Weg.ECKEN[ecke] }
			end
		end
	end
	return r
end
return M
