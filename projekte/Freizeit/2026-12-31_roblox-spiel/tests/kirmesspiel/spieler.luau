-- Testspieler für Hasans Kirmes: Sie sammeln Bälle, spielen die Wurfbude, laufen weg, verstecken sich und geben die Karte weiter.
-- Sie reagieren verzögert wie Menschen und sehen nur, was man vom Platz aus sehen kann.
local r = require("@lune/roblox")
local V = r.Vector3.new
local flach = V(1, 0, 1)
local M = {}

-- Ersatz für die echte Wurfbude: 40 Würfe, dann liegt der Chip da
function M.bude()
	return {
		neu = function(o)
			local n, da = 0, false
			o.setze("Bude", "Zu")
			return {
				oeffne = function()
					da = true
					o.setze("Bude", "Offen")
				end,
				amStand = function(_, ort)
					return da and ort.X > 50 and ort.X < 66 and ort.Z > 30 and ort.Z < 37
				end,
				wirf = function()
					if not da then
						return
					end
					n += 1
					o.setze("BudeStand", n / 40)
					if n >= 40 then
						da = false
						o.setze("Bude", "Fertig")
						o.fertig(V(58, 4, 30.5))
					end
				end,
				schritt = function() end,
				ende = function()
					o.setze("Bude", "Zu")
				end,
			}
		end,
	}
end

-- Ersatz für ein Fahrgeschäft: einsteigen, 50 Sekunden fahren, der Chip liegt am Eingang
function M.fahrt(name)
	return {
		neu = function(o)
			local J = o.J
			local api, drin, seit = {}, {}, nil
			local p = J[name]
			o.setze(name, "Zu")
			function api.oeffne()
				o.setze(name, "Offen")
			end
			function api.angebot(wer, ort)
				local da = o.karte:GetAttribute(name)
				if drin[wer] or da ~= "Offen" and da ~= "Laeuft" or ((ort - p) * flach).Magnitude > 8 then
					return ""
				end
				return name .. "Rein"
			end
			function api.druck(wer)
				drin[wer] = true
				seit = seit or o.jetzt()
				o.setze(name, "Laeuft")
			end
			function api.dabei(wer)
				return drin[wer] == true
			end
			function api.verlasse(wer)
				drin[wer] = nil
			end
			function api.schritt()
				if seit and o.karte:GetAttribute(name) == "Laeuft" then
					o.setze(name .. "Stand", math.min(1, (o.jetzt() - seit) / 50))
					if o.jetzt() - seit > 50 then
						drin = {}
						o.setze(name, "Fertig")
						o.fertig(p + V(0, 3, 0))
					end
				end
			end
			function api.ende()
				drin = {}
				o.setze(name, "Zu")
			end
			return api
		end,
	}
end
-- Alle Ersatzteile auf einmal
function M.fahrten(s)
	local J = {}
	for name, f in s.welt.lade("src/shared/Kirmes/Jagd").FAHRTEN do
		J[name] = V(f.ort[1], 0, f.ort[2])
	end
	local alle = { Bude = M.bude() }
	for _, name in { "Scooter", "Geist", "Rad" } do
		local f = M.fahrt(name)
		alle[name] = {
			neu = function(o)
				o.J = J
				return f.neu(o)
			end,
		}
	end
	return alle
end
-- Ersatz für den Stopptanz: Zehn Sekunden am Karussell genügen
function M.tanz()
	return {
		neu = function(o)
			local zeit = 0
			local api = {
				start = function() end,
				verlasse = function() end,
				ende = function() end,
				druck = function() end,
			}
			function api.angebot()
				return ""
			end
			function api.schritt(dt)
				for _, p in o.alle() do
					if (o.wurzel(p).Position * flach).Magnitude < 17 then
						zeit += dt
						if zeit > 10 then
							o.geschafft()
						end
						return
					end
				end
			end
			return api
		end,
	}
end

-- Wohin zielt man an der echten Wurfbude? Ein mittelmäßiger Werfer, sechs von zehn sitzen
function M.zielen(s, pos, zufall)
	local bude = s.welt.workspace.KirmesSpiel:FindFirstChild("Wurfbude")
	if not bude then
		return V(0, 0.2, -1).Unit
	end
	local W = s.welt.lade("src/shared/Kirmes/Wurf")
	local akt, t, ziel = bude:GetAttribute("Akt"), s.welt.zeit - 0.12, nil
	if akt == "Gesicht" or akt == "Letzte" then
		ziel = W.LOCH
	elseif akt == "Welle" then
		for _, m in bude:GetChildren() do
			local art = m.Name == "Ziel" and m:GetAttribute("Art")
			if (art == "Gross" or art == "Klein") and not m:GetAttribute("Wucht") then
				local z = { Art = art }
				for _, name in { "Reihe", "X", "Weite", "Takt", "Seit", "Auf", "Ab" } do
					z[name] = m:GetAttribute(name)
				end
				if t > z.Auf + 0.4 and t < z.Ab and (not ziel or zufall() < 0.5) then
					ziel = W.lage(z, t).Position
				end
			end
		end
	end
	if not ziel then
		return nil
	end
	if zufall() > 0.6 then
		ziel += V(0, 3.4, 0)
	end
	return (ziel - pos - V(0, W.KOPF, 0)).Unit
end

-- art: "gut" (flieht und versteckt sich), "stur" (sammelt einfach weiter), "kreis" (läuft nur um das Karussell)
function M.neu(s, p, art, zufall)
	local b = { p = p, weg = nil, ziel = nil, neu = 0, gesehen = nil, wurf = 0, druck = 0, strecke = 0 }
	local netz = s.runde.netz
	local function gehe(ziel, dt, rennen)
		local w = p.Character.PrimaryPart
		if w.Anchored then
			return
		end
		if p:GetAttribute("Rennwunsch") ~= rennen then
			s.sage(p, "Rennen", rennen)
		end
		local pos = w.Position
		if not b.ziel or (b.ziel - ziel).Magnitude > 3 or not b.weg or not b.weg[1] or s.welt.zeit > b.neu then
			b.weg, b.ziel, b.neu = netz.weg(pos, ziel) or {}, ziel, s.welt.zeit + 3
		end
		local rest = (p.Character.Humanoid.WalkSpeed or 13) * dt
		local start = pos
		local hin = V(0, 0, 0)
		while rest > 0 and b.weg[1] do
			hin = (b.weg[1] - pos) * flach
			if hin.Magnitude <= rest then
				pos += hin
				rest -= hin.Magnitude
				table.remove(b.weg, 1)
			else
				pos += hin.Unit * rest
				rest = 0
			end
		end
		local schritt = pos - start
		b.strecke += schritt.Magnitude
		w.AssemblyLinearVelocity = schritt / dt
		s.setze(p, V(pos.X, 3, pos.Z), schritt.Magnitude > 0.01 and schritt or w.CFrame.LookVector)
	end
	local function druecke()
		local was = p:GetAttribute("Aktion")
		if was ~= "" and s.welt.zeit > b.druck then
			b.druck = s.welt.zeit + 0.4
			s.sage(p, "Druck", was)
		end
	end
	function b.schritt(dt)
		local w = p.Character.PrimaryPart
		w.AssemblyLinearVelocity = V(0, 0, 0)
		local t = s.welt.zeit
		if p:GetAttribute("Draussen") then
			return
		elseif p:GetAttribute("Gefangen") then
			b.klapper = b.klapper or t + 4
			if t > b.klapper then
				b.klapper = t + 6
				druecke()
			end
			return
		elseif p:GetAttribute("Lauscht") then
			s.sage(p, "Halten", true)
			return
		elseif p:GetAttribute("Versteckt") then
			local h = s.welt.workspace.Hasan
			if not h:GetAttribute("Da") or (s.hasan() - w.Position).Magnitude > 45 then
				druecke()
			end
			return
		end
		local pos, h = w.Position, s.welt.workspace.Hasan
		local was = p:GetAttribute("Aktion")
		if art == "kreis" then
			b.winkel = (b.winkel or 0) + (p.Character.Humanoid.WalkSpeed or 13) * dt / 21
			gehe(V(math.sin(b.winkel + 0.4) * 21, 0, math.cos(b.winkel + 0.4) * 21), dt, true)
			return
		end
		-- Hasan gesehen? Nach gut einer halben Sekunde läuft man los
		local hort = h:GetAttribute("Da") and s.hasan() or nil
		local jagt = hort and h:GetAttribute("Zustand") == "Jagd"
		if jagt and (hort - pos).Magnitude < 34 and netz.sicht(pos + V(0, 1.5, 0), hort + V(0, 2, 0)) then
			b.gesehen = b.gesehen or t
			b.zuletzt = t
		elseif b.gesehen and t - b.zuletzt > 3 then
			b.gesehen = nil
		end
		if p:GetAttribute("Karte") and was == "Karte" and zufall() < 0.05 then
			druecke()
			return
		end
		if was == "Ball" or was == "Korb" or was == "Chip" or string.find(was, "Rein$") then
			druecke()
		end
		if art == "gut" and b.gesehen and t - b.gesehen > 0.6 then
			if
				(p:GetAttribute("Baelle") or 0) > 0
				and (hort and (hort - pos).Magnitude < 20)
				and t > b.wurf
				and zufall() < 0.06
			then
				b.wurf = t + 1
				local ziel = hort + V(0, 2, 0) - (pos + V(0, 1.6, 0))
				s.setze(p, pos, ziel * flach)
				local d = ziel.Magnitude
				s.sage(
					p,
					"Werfen",
					(ziel + V((zufall() - 0.5) * d * 0.3, d * d * 0.0078 - d * 0.14, (zufall() - 0.5) * d * 0.3)).Unit
				)
				return
			end
			if was == "Verstecken" and t - b.zuletzt > 1 and zufall() < 0.3 then
				druecke()
				return
			end
			-- Weg von ihm: der fernste von einigen Plätzen, zu denen es nicht an ihm vorbeigeht
			if not b.flucht or t > b.flucht.bis then
				local bester, wert
				for _ = 1, 12 do
					local q = netz.zufall(function(a, c)
						return a + (c - a) * zufall()
					end)
					local hin = (q - pos) * flach
					if hin.Magnitude > 20 and hin.Magnitude < 70 then
						local weg = ((pos - (hort or pos)) * flach)
						local wa = weg.Magnitude > 0.1 and hin.Unit:Dot(weg.Unit) or 0
						if not wert or wa > wert then
							bester, wert = q, wa
						end
					end
				end
				b.flucht = { ort = bester or V(0, 0, 50), bis = t + 2.5 }
			end
			gehe(b.flucht.ort, dt, true)
			return
		end
		-- Freund gefangen? Der Mutige geht hin
		for _, q in s.leute do
			if q ~= p and q:GetAttribute("Gefangen") and art == "gut" then
				if was == "Retten" then
					s.sage(p, "Halten", true)
					return
				end
				gehe(q.Character.PrimaryPart.Position, dt, true)
				return
			end
		end
		if (p:GetAttribute("Fahrt") or "") ~= "" then
			if M.faehrt then
				M.faehrt(s, p, b, dt, zufall)
			end
			return
		elseif s.a("Phase") == "Flucht" then
			gehe(V(0, 0, 76.5), dt, true)
			return
		elseif s.a("Phase") == "Finale" then
			if M.tanzt then
				M.tanzt(s, p, b, dt, zufall, gehe)
			else
				gehe(V(0, 0, 14), dt, true)
			end
			return
		elseif s.a("Chip") == "Liegt" then
			gehe(s.a("ChipOrt"), dt, true)
			return
		end
		-- Zum nächsten offenen Fahrgeschäft, außer man trägt die Karte oder schon Bälle
		if not p:GetAttribute("Karte") and not p:GetAttribute("AmStand") then
			local J, ort, weit = s.welt.lade("src/shared/Kirmes/Jagd"), nil, nil
			for name, f in J.FAHRTEN do
				if name ~= "Bude" and (s.a(name) == "Offen" or s.a(name) == "Laeuft") then
					local q = V(f.ort[1], 0, f.ort[2])
					local d = ((q - pos) * flach).Magnitude
					if d < (weit or 999) then
						ort, weit = q, d
					end
				end
			end
			if ort then
				gehe(ort, dt, (p:GetAttribute("Kraft") or 1) > 0.4)
				return
			end
		end
		if s.a("Bude") == "Offen" then
			if p:GetAttribute("AmStand") then
				if t > b.wurf then
					b.wurf = t + 1.1 + zufall() * 0.4
					local hin = M.zielen(s, pos, zufall)
					if hin then
						s.sage(p, "Werfen", hin)
					end
				end
				return
			end
			gehe(V(56 + (p.UserId or 0) % 3 * 2, 0, 33.5), dt, false)
		elseif s.a("Bude") == "Zu" then
			local hat = p:GetAttribute("Baelle") or 0
			if hat >= 2 or (hat > 0 and s.a("KorbZiel") - s.a("Korb") <= hat) then
				gehe(V(58, 0, 34), dt, true)
			else
				if not b.ball or not b.ball.Parent then
					local weit
					b.ball = nil
					for _, o in s.welt.workspace.KirmesSpiel:GetChildren() do
						if o.Name == "Ball" and not o:GetAttribute("Will") then
							local d = (o.Position - pos).Magnitude + zufall() * 25
							if not weit or d < weit then
								b.ball, weit = o, d
							end
						end
					end
				end
				if b.ball then
					gehe(b.ball.Position, dt, (p:GetAttribute("Kraft") or 1) > 0.4)
				end
			end
		end
	end
	return b
end
return M
