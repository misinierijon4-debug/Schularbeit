-- Bei Stillstand ändern sich weder Ort noch Richtung noch die Zeit der Pose.
local Blick = require(script.Parent.Blick)
local V = Vector3.new
local flach = V(1, 0, 1)
local M = {}

function M.neu(figur, frei, ton, weg)
	local h = { ort = V(0, 0, 28), zeit = 0, ruhe = 0, schritt = 0, starr = 0 }
	local function stelle(ort, ziel)
		h.ort = ort * flach
		local boden = h.ort.Magnitude < 13 and 0.88 or (h.ort.Magnitude < 15.6 and 0.44 or 0)
		local pos = h.ort + V(0, 2.6 + boden, 0)
		local hin = (ziel - ort) * flach
		figur:PivotTo(CFrame.lookAt(pos, pos + (hin.Magnitude > 0.01 and hin.Unit or V(0, 0, 1))))
	end
	local function halt(ja)
		if ja and not h.fest then
			ton("Klack", h.ort + V(0, 5, 0))
		end
		h.fest = ja
		figur:SetAttribute("Still", ja)
	end
	local function gesehen(liste, t)
		local ziel = figur.PrimaryPart.Position + V(0, 1.9, 0)
		local sieht = false
		for _, s in liste do
			local da = Blick.sieht(s, s.w, ziel, t, frei)
			if s.sitz then
				-- Durch die schmalen Augenlöcher zählt nur der erste kurze Blick je Vorbeifahrt.
				if da and (not s.maskeSeit or t - s.maskeSeit >= 3.5) then
					s.maskeSeit = t
				end
				da = da and t - s.maskeSeit < 1.15
			end
			sieht = sieht or da
		end
		return sieht
	end
	local function ring(t)
		stelle(V(19, 0, -10), V(0, 0, 18))
		h.ruhe = t + 1.2
		h.starr = 0
	end
	function h.rueckzug(t, anzahl)
		-- Der Vorhang fällt für den Fang. Erst dahinter wechselt er den Platz.
		h.weg = t + 0.55
		h.ruhe = t + (anzahl <= 2 and 8 or (anzahl == 3 and 4 or 2.5))
	end
	function h.tick(t, dt, k, liste, kurbel)
		local opfer, abstand = nil, math.huge
		for _, s in liste do
			local d = ((s.w.Position - h.ort) * flach).Magnitude
			if not s.sitz and (d < abstand or s == kurbel) then
				opfer, abstand = s, d
				if s == kurbel then
					break
				end
			end
		end
		local ziel = opfer and opfer.w.Position * flach or V(0, 0, 18)
		local dunkel = false
		if h.weg then
			dunkel = true
			if t >= h.weg then
				local pause = h.ruhe
				if ziel.Z > 36 then
					stelle(V(0, 0, 32), ziel)
				elseif #liste > 2 then
					stelle(V(14, 0, 9), ziel)
				else
					ring(t)
				end
				h.weg, h.ruhe = nil, pause
			end
		elseif k.ausBis > t then
			dunkel = true
			if k.ausBis - t < 0.62 and not h.mitte then
				h.mitte = true
				local a = k.winkel + math.pi / 8
				a -= math.floor(a / (math.pi / 4) + 0.5) * math.pi / 4
				stelle(V(math.sin(a), 0, math.cos(a)) * 9.75, V(0, 0, 18))
				h.ruhe = k.ausBis + 1.6
				h.starr = 0
			end
		elseif t < 16 then
			if t >= 5 and not h.knall then
				h.knall = true
				ton("Platzen", V(8, 7, 40))
			end
			dunkel = t >= 6.6 and t < 7.45
		elseif not h.ring then
			dunkel = true
			if t >= 16.38 then
				ring(t)
				h.ring = true
			end
		elseif t < 16.8 then
			dunkel = true
		end
		if dunkel and t >= 16 then
			halt(false)
			return true
		end
		local strahl = false
		if k.strahlBis > t then
			local richtung = figur.PrimaryPart.Position + V(0, 1.9, 0) - k.licht
			strahl = richtung.Magnitude <= 48 and frei(k.licht, richtung)
		end
		local blick = not dunkel and gesehen(liste, t)
		-- Nach langem Starren fällt tatsächlich das Licht aus. Ein Strahler überbrückt das Flackern.
		if t >= 18 and t >= h.ruhe and blick and not strahl then
			h.starr += dt
		else
			h.starr = 0
		end
		if h.starr >= 6 then
			h.starr = 0
			h.blitz = t + 0.76
			h.flanke = abstand < 7.6
			h.seite = if h.ort.X >= ziel.X then -1 else 1
			ton("Schalter", h.ort)
		end
		dunkel = dunkel or t < (h.blitz or 0)
		halt(strahl or (blick and not dunkel))
		if h.fest or not opfer or t < h.ruhe or t < 5 or (dunkel and h.blitz and h.blitz - t > 0.63) then
			return dunkel
		end
		local minimum = t < 16 and 7 or (t < 60 and 5.5 or 2.7)
		-- Im Dunkeln geht er in einem Bogen an die Schulter. Ein festgeklemmter Blick
		-- aufs Pult reicht dann nicht mehr. Die Wache kann ihn von der Seite abfangen.
		local bogen = dunkel and h.flanke and abstand > 1
		if not bogen and abstand <= minimum + 0.05 then
			if t >= 60 and not dunkel and weg(h.ort + V(0, 4.25, 0), ziel - h.ort) then
				return false, opfer
			end
			return dunkel
		end
		local tempo = t < 16 and 10 or (#liste == 1 and 6 or 9)
		local schritt = bogen and dt * tempo or math.min(dt * tempo, abstand - minimum)
		if t < 16 then
			schritt = math.min(schritt, math.max(0, 13 - (h.anlauf or 0)))
		end
		if schritt < 0.001 then
			return dunkel
		end
		local hin = (ziel - h.ort).Unit
		if bogen then
			local drehung = CFrame.Angles(0, h.seite * schritt / abstand, 0)
			hin = (hin - drehung:VectorToWorldSpace(hin)).Unit
		end
		-- Um die Orgel herum. Keine Schritte durch geschlossene Buden und Wände.
		local ort = h.ort
		local function offen(r)
			return (ort + r * schritt).Magnitude > 4.45 and weg(ort + V(0, 4.25, 0), r * (schritt + 0.7))
		end
		if not offen(hin) then
			local seite = V(-hin.Z, 0, hin.X)
			if ort:Dot(seite) < 0 then
				seite = -seite
			end
			if offen(seite) then
				hin = seite
			elseif offen(-seite) then
				hin = -seite
			else
				return dunkel
			end
		end
		if t < 16 then
			h.anlauf = (h.anlauf or 0) + schritt
		end
		h.zeit += dt
		h.schritt += schritt
		if h.schritt >= 3.1 then
			h.schritt -= 3.1
			ton("Schritt", ort + V(0, 1, 0))
		end
		stelle(ort + hin * schritt, ort + hin * 3)
		figur:SetAttribute("Zustand", "Streife")
		figur:SetAttribute("Gang", hin * tempo)
		figur:SetAttribute("Schrittzeit", h.zeit)
		return dunkel
	end
	figur:SetAttribute("Zustand", "Horchen")
	figur:SetAttribute("Schrittzeit", 0)
	figur:SetAttribute("Gang", Vector3.zero)
	figur:SetAttribute("Still", false)
	stelle(h.ort, V(0, 0, 56))
	return h
end
return M
