-- Erst alle Blicke sammeln, dann höchstens eine Bewegung. Auch Rückzug und
-- Seitenwechsel warten auf freie Sicht des Monsters, nicht auf einen Timer.
local Blick = require(script.Parent.Blick)
local V = Vector3.new
local flach = V(1, 0, 1)
local M = {}
local posen = { { "Horchen", 1.34 }, { "Verbeugung", 0.54 }, { "MaskeAnbieten", 1.72 } }
local function kreis(a)
	return V(math.sin(a), 0, math.cos(a)) * 9.75
end

function M.neu(figur, frei, ton, weg, warnen)
	local h = { ort = V(0, 0, 28), zeit = 0, ruhe = 0, pose = 1, schritte = 0, soloBis = 0 }
	local function stelle(ort, ziel, grund, sprung)
		local dist = (h.ort - ort).Magnitude
		h.ort = ort * flach
		local boden = h.ort.Magnitude < 13 and 0.88 or (h.ort.Magnitude < 15.6 and 0.44 or 0)
		local pos = h.ort + V(0, 2.6 + boden, 0)
		local hin = (ziel - ort) * flach
		figur:PivotTo(CFrame.lookAt(pos, pos + (hin.Magnitude > 0.01 and hin.Unit or V(0, 0, 1))))
		if not grund then
			return
		end
		h.zeit += dist / 8
		h.schritte += dist
		if h.schritte >= 3 or (sprung and dist >= 2) then
			h.schritte = 0
			h.pose = h.pose % #posen + 1
			ton("Schritt", ort + V(0, 1, 0))
			if sprung and dist >= 2 then
				ton("Holz", ort + V(0, 4, 0))
			end
		end
		local pose = (hin.Magnitude < 4.3 and posen[2]) or posen[h.pose]
		figur:SetAttribute("Zustand", pose[1])
		figur:SetAttribute("Posenzeit", pose[2])
		figur:SetAttribute("Grund", grund)
		figur:SetAttribute("Schrittzeit", h.zeit)
	end
	local function halt(ja)
		if ja and not h.fest and not h.weg then
			ton("Klack", h.ort + V(0, 5, 0))
		end
		h.fest = ja
		figur:SetAttribute("Still", ja)
	end
	local function blicke(liste, t, dt, pause)
		local fest, deckung, lampe = false, false, false
		local brust = figur.PrimaryPart.Position + V(0, 1.9, 0)
		for _, s in liste do
			local da, grund = Blick.sieht(s, s.w, brust, t, frei)
			-- Ein Kopf über dem Pferderücken zählt ebenfalls.
			if not da then
				local kopf, warum = Blick.sieht(s, s.w, brust + V(0, 2.5, 0), t, frei)
				da = kopf
				if grund ~= "Lampe" then
					grund = warum or grund
				end
			end
			if s.sitz then
				if da and (not s.maskeSeit or t - s.maskeSeit >= 3.5) then
					s.maskeSeit = t
				end
				da = da and t - s.maskeSeit < 1.15
			end
			if pause or s.sitz then
				s.warnung, s.flackertBis = nil, nil
				s.starr = 0
			elseif s.warnung then
				if t >= s.warnung then
					s.flackertBis = t + 0.88
					s.warnung, s.grenze, s.starr = nil, nil, 0
				end
			elseif da and t >= (s.flackertBis or 0) then
				s.starr = (s.starr or 0) + dt
				s.grenze = s.grenze or math.random(70, 140) / 10
				if s.starr >= s.grenze - 0.72 then
					s.warnung = t + 0.72
					warnen(s)
				end
			else
				s.starr = 0
			end
			s.p:SetAttribute("Flackert", t < (s.flackertBis or 0))
			fest = fest or da
			deckung = deckung or grund == "Deckung"
			lampe = lampe or grund == "Lampe"
		end
		return fest, deckung, lampe
	end

	function h.rueckzug(t, anzahl)
		h.weg = t + 0.35
		h.ruhe = t + (anzahl <= 2 and 8 or (anzahl == 3 and 4 or 2.5))
		h.soloBis, h.nah, h.route = 0, nil, nil
	end

	function h.tick(t, dt, k, liste, kurbel)
		local opfer, abstand = nil, math.huge
		for _, s in liste do
			local d = ((s.w.Position - h.ort) * flach).Magnitude
			if not s.sitz and (d < abstand or s == kurbel or s == k.traeger) then
				opfer, abstand = s, d
				if s == kurbel or s == k.traeger then
					break
				end
			end
		end
		local ziel = opfer and opfer.w.Position * flach or V(0, 0, 18)
		local pause = t < k.pause
		local dunkel = not pause and t < k.ausBis
		local blick, deckung, lampe = blicke(liste, t, dt, pause or dunkel)
		if t >= 5 and not h.knall then
			h.knall = true
			ton("Platzen", V(8, 7, 40))
		end
		if dunkel then
			-- Nur dieser Vorhang wird ganz schwarz. Zeit für die Übertragung lassen.
			if not h.mitte and k.ausBis - t < 0.75 then
				h.mitte = true
				h.weg, h.route, h.nah = nil, nil, nil
				h.bogen = k.winkel + math.pi / 8
				h.bogen -= math.floor(h.bogen / (math.pi / 4) + 0.5) * math.pi / 4
				h.alt = k.winkel
				stelle(kreis(h.bogen), ziel, "Strom")
				h.ruhe = k.ausBis + 1.1
			end
			halt(false)
			return true
		end
		local strahl = false
		if k.strahlBis > t then
			local r = figur.PrimaryPart.Position + V(0, 1.9, 0) - k.licht
			strahl = r.Magnitude <= 48 and frei(k.licht, r)
		end
		if blick then
			h.zuletzt = t
			h.nah = nil
			-- Allein bleibt nach einem bewussten Kontrollblick Zeit für die Rückdrehung.
			if #liste == 1 and not liste[1].sitz and not pause then
				h.kontakt = (h.kontakt or 0) + dt
				if h.kontakt >= 0.3 then
					h.soloBis = t + 4.1
				end
			end
		else
			h.kontakt = 0
		end
		local verdeckt = deckung and not h.deckung
		h.deckung = deckung and not blick
		local schutz = #liste == 1 and t < h.soloBis
		halt(blick or strahl)
		local delta = k.winkel - (h.alt or k.winkel)
		h.alt = k.winkel
		if blick or strahl or pause or t < 5 then
			return false
		end
		if h.weg and t >= h.weg then
			h.weg = nil
			if k.viertel == 3 then
				h.bogen = k.winkel + math.pi / 8
				stelle(kreis(h.bogen), ziel, "Rueckzug")
			else
				stelle(ziel.Z > 36 and V(0, 0, 32) or V(17, 0, -7), ziel, "Rueckzug")
			end
			return false
		end
		if not opfer or t < h.ruhe or h.weg then
			return false
		end
		-- Ist auch nur ein freier Blick ausschließlich wegen Flackerns ausgefallen,
		-- den ganzen Schritt konservativ dem Licht zurechnen.
		local grund = if lampe then "Lampe" elseif deckung then "Deckung" else "Weg"
		local sicher = k.viertel == 0 and t < 45
		local blind = t - (h.zuletzt or 0)
		local sprung = verdeckt and math.random(24, 38) / 10 or nil
		if schutz and not sprung and not h.bogen then
			return false
		end
		-- Der Antrieb trägt ihn nur im unbeobachteten Teil des Umlaufs.
		-- Nach einem Halt holt er keine sichtbaren Schritte nach.
		if h.bogen then
			-- Nach dem Anlauf kann er sich am Rand vom Pferd lösen.
			if abstand < 15 and blind > 4.5 and not deckung and not schutz and t > k.ausBis + 10 then
				h.bogen = nil
			else
				-- Hinter dem Samt einen Satz, dann aus dem Schatten in die Lücke
				-- treten, damit er nicht unter demselben Tuch mitfährt.
				local luecke = (k.winkel + math.pi / 8 - h.bogen) % (math.pi / 4)
				local schub = if deckung and luecke > 0.06 and luecke < 0.68 then math.min(luecke, delta * 1.3) else 0
				h.bogen += sprung and sprung / 9.75 or delta + schub
				if delta > 0 or sprung then
					stelle(kreis(h.bogen), ziel, grund, sprung)
				end
				return false
			end
		end
		-- Hinter den hohen Pferden um die Orgel. Die Wache kann den Wechsel
		-- jederzeit abbrechen. Bei völlig fehlender Wache greift er direkt an.
		if k.viertel == 1 and not h.gewechselt and blind < 3 and not h.weg then
			h.gewechselt = true
			local seite = math.random(1, 2) == 1 and 1 or -1
			for _, gast in liste do
				if gast ~= opfer and not gast.sitz then
					seite = if gast.w.Position.X > 0 then -1 else 1
					break
				end
			end
			h.route = {
				V(12 * seite, 0, 15),
				V(7 * seite, 0, 6),
				V(8 * seite, 0, -4),
				V(0, 0, -8),
				V(-9 * seite, 0, -4),
				V(-16 * seite, 0, 15),
			}
		end
		if k.viertel ~= 1 or blind > 6 then
			h.route = nil
		end
		local punkt = h.route and h.route[1]
		if punkt and (punkt - h.ort).Magnitude < 2.1 then
			table.remove(h.route, 1)
			punkt = h.route[1]
		end
		local minimum = if sicher then 6 elseif schutz then 4 else 2.9
		if not punkt and abstand <= minimum + 0.06 then
			if sicher or schutz then
				return false
			end
			if not h.nah then
				h.nah = t
				ton("Atem", h.ort + V(0, 4, 0))
			end
			if t - h.nah >= 0.86 and not lampe and weg(h.ort + V(0, 4.25, 0), ziel - h.ort) then
				return false, opfer
			end
			return false
		end
		h.nah = nil
		local tempo = if sicher then 1.12 elseif #liste == 1 then 5.8 else 8.4
		if punkt then
			tempo = 18
		end
		if t < 9 then
			tempo = 4.4
		end
		local dist = sprung or tempo * dt
		-- Wenn die Flanke frei ist, mit einem weiten Schritt in den
		-- Pferdekreis wechseln, bevor der Gegenüber ihn am Rand entdeckt.
		if punkt and h.ort.Magnitude > 10.7 and h.ort.Magnitude < 16 and punkt.Magnitude < 10.7 then
			dist = 3.8
		end
		if not punkt then
			dist = math.min(dist, abstand - minimum)
		end
		local hin = ((punkt or ziel) - h.ort).Unit
		local function offen(r)
			return (h.ort + r * dist).Magnitude > 4.45 and weg(h.ort + V(0, 4.25, 0), r * (dist + 0.35))
		end
		if not offen(hin) then
			local seite = V(-hin.Z, 0, hin.X)
			if h.ort:Dot(seite) < 0 then
				seite = -seite
			end
			if offen(seite) then
				hin = seite
			elseif offen(-seite) then
				hin = -seite
			else
				return false
			end
		end
		stelle(h.ort + hin * dist, ziel, grund, sprung)
		return false
	end
	figur:SetAttribute("Zustand", "Horchen")
	figur:SetAttribute("Posenzeit", 1.34)
	figur:SetAttribute("Schrittzeit", 0)
	figur:SetAttribute("Gang", Vector3.zero)
	figur:SetAttribute("Still", false)
	stelle(h.ort, V(0, 0, 56))
	return h
end
return M
