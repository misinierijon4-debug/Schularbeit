-- Drei Aufgaben im Flur, die nur zusammen gehen. „Auge“ sieht etwas, „Hand“ tut etwas. Wer allein ist, darf beides.
--   Wagen: Die Hand schiebt, nur das Auge sieht die roten Fallen davor und wischt sie weg.
--   Gang:  Die Hand malt eine Tür, das Auge geht hinein und klopft. Wo es klopft, malt die Hand die Brücke.
--   Augen: Das Auge hält dem Blick an der Wand stand, erst dann geht es auf, und die Hand wirft den Schwamm.
-- Die vierte Aufgabe, das falsche Bild, steht in Mathe.luau.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Zahlen = require(Shared.Nachsitzen.Zahlen)
local Weg = require(Shared.Nachsitzen.Weg)
local Kunst = require(Shared.Kunststunde.Zahlen)
local Bau = require(script.Parent.Parent.Kunststunde.Bau)
local Y = Kunst.Kreidewelt.Y
local FLACH = Vector3.new(1, 0, 1)
local M = {}

local function jetzt()
	return workspace:GetServerTimeNow()
end

-- c: map, zufall(n), oben() Liste der freien Spieler im Flur, wurzel(p), kann(p, rolle), fertig(), verliere(), laerm(ort, staerke)
-- c.prompt, c.halteknopf(teil, ding, tat, dauer, tue), c.roan() Ort, c.hinein(p), c.drin() Zahl, c.bruecke(an), c.brueckeDa(), c.alle(name, daten)
function M.neu(c)
	local map, W, G, A = c.map, Zahlen.Wagen, Zahlen.Gang, Zahlen.Auge
	local function setze(name, wert)
		map:SetAttribute(name, wert)
	end
	local function marke(name, ort)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency, p.Anchored = name, Vector3.one, 1, true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.CFrame = CFrame.new(ort)
		p.Parent = map.Mathebilder
		return p
	end

	------------------------------------------------------------------ Der Wagen
	local Wagen = {}
	do
		local anfang, dreh, s, fallen, letzte, krach
		local function stelle(weit)
			local ort, richtung = Weg.ring(anfang + dreh * weit)
			return ort, richtung * dreh
		end
		Wagen.stelle = function(weit)
			return stelle(weit)
		end
		function Wagen.start()
			anfang, dreh = c.zufall(4) * Weg.RUNDE / 4 + 8, c.zufall(2) == 1 and 1 or -1
			s, letzte, fallen, krach = 0, jetzt(), {}, 0
			setze("WagenAb", anfang)
			setze("WagenDreh", dreh)
			setze("WagenS", 0)
			for nr, weit in W.Fallen do
				-- Jedes Mal ein wenig woanders
				local hier = weit + c.zufall(9) - 5
				local ort = stelle(hier)
				local teil = marke("Falle", ort + Vector3.new(0, 1.5, 0))
				fallen[nr] = { weit = hier, da = true }
				setze("FalleS" .. nr, hier)
				setze("Falle" .. nr, "rot")
				c.halteknopf(teil, "Rote Kreide", "Wegwischen", W.Wischen, function(p)
					if fallen[nr].da and c.kann(p, "Auge") then
						fallen[nr].da = false
						setze("Falle" .. nr, "weg")
						teil:Destroy()
					end
				end)
			end
		end
		function Wagen.schritt()
			local dt = math.min(0.3, jetzt() - letzte)
			letzte = jetzt()
			local ort, richtung = stelle(s)
			local griff, schiebt = ort - richtung * W.Hinten, false
			for _, p in c.oben() do
				local w = c.wurzel(p)
				-- Nur wer dahinter steht und nach vorn schaut, schiebt
				if
					c.kann(p, "Hand")
					and ((w.Position - griff) * FLACH).Magnitude < W.Nah
					and w.CFrame.LookVector:Dot(richtung) > 0.3
				then
					schiebt = true
				end
			end
			setze("WagenRollt", schiebt or nil)
			if not schiebt then
				return
			end
			s += W.Tempo * dt
			for nr, f in fallen do
				if f.da and s > f.weit - W.Vorn and s < f.weit then
					-- Hängen geblieben: Es kracht, der Wagen rollt zurück, und jetzt sieht jeder die Falle
					s = math.max(0, s - W.Zurueck)
					setze("Falle" .. nr, "offen")
					setze("KrachSeit", jetzt())
					c.laerm(ort, 1)
					krach += 1
					if krach > 1 then
						c.verliere() -- einmal ist Pech, danach ist es Ungeduld
					end
				end
			end
			setze("WagenS", s)
			if s >= W.Lang then
				c.fertig()
			end
		end
		function Wagen.ende()
			setze("WagenAb", nil)
			setze("WagenRollt", nil)
			for nr in W.Fallen do
				setze("Falle" .. nr, nil)
			end
		end
	end

	------------------------------------------------------------------ Der Gang durch die Tafel
	local Gang = {}
	do
		local ziel, tuer, klopfte, gehoert, daneben = 1, nil, -100, -100, 0
		local function tuerZu()
			tuer = nil
			setze("MaltuerNr", nil)
			for _, name in { "Maltuer", "Maltuerloch" } do
				local o = map.Mathebilder:FindFirstChild(name)
				if o then
					o:Destroy()
				end
			end
		end
		function Gang.start()
			ziel, klopfte, gehoert, daneben = c.zufall(#Weg.TAFELN), -100, -100, 0
			tuerZu()
			setze("KlopfNr", nil)
		end
		function Gang.wunsch()
			if c.drin() > 0 then
				return not c.brueckeDa() and "Bruecke" or nil
			end
			return not tuer and "Tuer" or nil
		end
		function Gang.schon(art)
			if art == "Tuer" then
				return tuer ~= nil or c.drin() > 0
			elseif art == "Bruecke" then
				return c.drin() == 0 and "Leer" or c.brueckeDa()
			end
			return "Leer"
		end
		function Gang.gemalt(p, nr, art)
			local cf = Weg.TAFELN[nr]
			if art == "Tuer" then
				tuer = { nr = nr, bis = jetzt() + G.Tuer }
				setze("MaltuerNr", nr)
				Bau.form(map.Mathebilder, "Maltuer", "Tuer", cf * CFrame.new(0, 0, 0.16), 3.5, nil, 0.12)
				local loch = marke("Maltuerloch", cf.Position)
				loch.Size, loch.CFrame = Vector3.new(1.7, 3.4, 0.04), cf * CFrame.new(0, 0, 0.11)
				loch.Color, loch.Material, loch.Transparency = Color3.new(), Enum.Material.Neon, 0
			elseif nr == ziel then
				c.bruecke(true)
			else
				-- Falsche Tafel: Die Kreide ist weg, und Roan hat es quietschen gehört
				c.laerm(cf.Position, 0.7)
				daneben += 1
				if daneben > 1 then
					c.verliere() -- Wer rät, statt hinzuhören, zahlt dafür
				end
				c.sage(p, "Hier klopft niemand. Hör genau hin.")
			end
		end
		-- Gibt true zurück, wenn der Druck auf die Tafel schon alles war
		function Gang.tafel(p, nr)
			if tuer and tuer.nr == nr and c.kann(p, "Auge") then
				c.hinein(p)
				return true
			end
			return false
		end
		function Gang.klopfe()
			if jetzt() - klopfte > G.Nach and not c.brueckeDa() then
				klopfte = jetzt()
				-- Steht Roan genau dort, antwortet eine andere Tafel, möglichst weit weg von ihm
				local roan = c.roan()
				if (Weg.davor(ziel) - roan).Magnitude < G.Belagert then
					local weit = 0
					for nr in Weg.TAFELN do
						local l = Weg.laenge(roan, Weg.nach(roan, Weg.davor(nr)))
						if l > weit then
							ziel, weit = nr, l
						end
					end
				end
				setze("KlopfNr", ziel)
				setze("KlopfSeit", klopfte)
				-- Roan hört nicht jedes Klopfen, sonst käme er nie mehr weg
				if klopfte - gehoert > G.Ruhe then
					gehoert = klopfte
					c.laerm(Weg.TAFELN[ziel].Position, G.Laerm)
				end
			end
		end
		function Gang.schritt()
			if tuer and (c.drin() > 0 or jetzt() > tuer.bis) then
				tuerZu()
			end
		end
		function Gang.ende()
			tuerZu()
			setze("KlopfNr", nil)
		end
	end

	------------------------------------------------------------------ Die Augen an der Wand
	local Augen = {}
	do
		local augen, wurf = {}, {}
		local function uebrig()
			local n = 0
			for _, a in augen do
				n += a.da and 1 or 0
			end
			return n
		end
		function Augen.start()
			table.clear(augen)
			table.clear(wurf)
			local fehlt = c.zufall(4)
			for nr in Weg.AUGEN do
				augen[nr] = { da = nr ~= fehlt, seit = nil, zuletzt = -100, offen = 0 }
				setze("Auge" .. nr, nr ~= fehlt and "zu" or nil)
			end
			setze("AugenRest", uebrig())
		end
		local function starrt(p, nr)
			local w, ziel = c.wurzel(p), Weg.AUGEN[nr].Position
			local d = (ziel - w.Position) * FLACH
			return d.Magnitude < A.Weit
				and Weg.sicht(w.Position, ziel + Weg.AUGEN[nr].LookVector * -1)
				and w.CFrame.LookVector:Dot(d.Unit) > 0.6
		end
		function Augen.schritt(dt)
			for nr, a in augen do
				if not a.da then
					continue
				end
				local blick = false
				for _, p in c.oben() do
					if c.kann(p, "Hand") and c.kann(p, "Auge") then
						blick = blick or (jetzt() + nr * 1.7) % A.Allein[1] < A.Allein[2]
					elseif c.kann(p, "Auge") and starrt(p, nr) then
						blick = true
					end
				end
				a.seit = blick and (a.seit or jetzt()) or nil
				if a.seit and jetzt() - a.seit >= A.Oeffnen then
					a.zuletzt = jetzt()
				end
				a.auf = jetzt() - a.zuletzt < A.Bleibt
				setze("Auge" .. nr, a.auf and "auf" or "zu")
				a.offen += a.auf and dt or 0
				if a.offen > A.Laerm then
					a.offen = 0
					c.laerm(Weg.AUGEN[nr].Position, 0.6)
				end
			end
		end
		-- Das Handy schickt nur eine Richtung. Ort, Flug und Treffer rechnet der Server
		function Augen.wirf(p, richtung)
			if
				typeof(richtung) ~= "Vector3"
				or richtung ~= richtung
				or richtung.Magnitude < 0.5
				or richtung.Magnitude > 2
				or not c.kann(p, "Hand")
				or not table.find(c.oben(), p)
				or jetzt() - (wurf[p] or -100) < A.Wurf
			then
				return
			end
			wurf[p] = jetzt()
			local von, u = c.wurzel(p).Position + Vector3.new(0, 1.6, 0), richtung.Unit
			local weit, treffer = A.Reichweite, nil
			for nr, a in augen do
				local ziel = Weg.AUGEN[nr].Position
				local t = (ziel - von):Dot(u)
				if
					a.da
					and t > 0
					and t < weit
					and (von + u * t - ziel).Magnitude < A.Treffer
					and Weg.sicht(von, ziel - Weg.AUGEN[nr].LookVector)
				then
					weit, treffer = t, nr
				end
			end
			if not treffer then
				-- Bis zur nächsten Wand, Decke oder Boden
				for t = 1, A.Reichweite do
					local q = von + u * t
					local r = math.max(math.abs(q.X), math.abs(q.Z))
					if r < 20.6 or r > 33.5 or q.Y < Zahlen.Oben or q.Y > 30.5 then
						weit = t
						break
					end
				end
			end
			local gut = treffer ~= nil and augen[treffer].auf
			c.alle("Wurf", { von = von, nach = von + u * weit, seit = jetzt(), gut = gut })
			if gut then
				augen[treffer].da = false
				setze("Auge" .. treffer, "aus")
				setze("AugenRest", uebrig())
				if uebrig() == 0 then
					c.fertig()
				end
			else
				c.laerm(von + u * weit, treffer and 0.5 or 0.3)
				if treffer then
					-- Ein zugekniffenes Auge zu bewerfen weckt ein anderes wieder auf
					for nr, a in augen do
						if not a.da and map:GetAttribute("Auge" .. nr) == "aus" then
							a.da, a.seit, a.zuletzt = true, nil, -100
							setze("Auge" .. nr, "zu")
							setze("AugenRest", uebrig())
							break
						end
					end
					c.sage(p, "Es ist zu. Jemand muss es ansehen.")
				end
			end
		end
		function Augen.ende()
			for nr in Weg.AUGEN do
				setze("Auge" .. nr, nil)
			end
			setze("AugenRest", nil)
			table.clear(augen)
		end
		function Augen.weg(p)
			wurf[p] = nil
		end
	end

	assert(Y, "Kreidewelt fehlt")
	return { Wagen = Wagen, Gang = Gang, Augen = Augen }
end
return M
