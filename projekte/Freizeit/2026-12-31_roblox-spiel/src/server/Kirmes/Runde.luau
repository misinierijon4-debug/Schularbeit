-- Die Testfahrt endet nach genau einem Fahrgeschäft. Die früheren Akte bleiben separat im Projekt.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local K = require(RS.Shared.Kirmes.Karussell)
local Film = require(RS.Shared.Level.KirmesFilm)
local Figur = require(script.Parent.Figur)
local Blick = require(script.Parent.Blick)
local Karussell = require(script.Parent.Karussell)
local Sattel = require(script.Parent.Sattel)
local Waechter = require(script.Parent.Waechter)
local M = {}
local V = Vector3.new
local function jetzt()
	return workspace:GetServerTimeNow()
end
local function alle()
	return Players:GetPlayers()
end

function M.start(karte, opt)
	opt = opt or {}
	local function set(name, wert)
		karte:SetAttribute(name, wert)
	end
	local drehen = Karussell.bauen(karte)
	drehen(0)
	local frei = Blick.strahl(karte)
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
	local stand, nummer, phase = {}, 0, "Start"
	local k, film, start, nochmal, kurbel
	local function ablegen(s)
		if k and k.traeger == s then
			k.traeger = nil
			set("Traeger", "")
			ton("Klack", K.fundorte[k.fund])
		end
	end
	local function wechsle(name)
		phase = name
		set("Phase", phase)
	end
	local function neu(p)
		local s = { p = p, chancen = 3, lampe = true, hilfe = 0 }
		stand[p] = s
		p:SetAttribute("Lampe", true)
		p:SetAttribute("Flackert", false)
		p:SetAttribute("AmPult", false)
		p:SetAttribute("Gefangen", false)
		p:SetAttribute("Aktion", "")
		p:SetAttribute("Hilfe", 0)
		return s
	end
	local function liste()
		local da = {}
		for i, p in alle() do
			local s = stand[p] or neu(p)
			local c = p.Character
			local w = c and c.PrimaryPart
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if s.w and (s.w ~= w or not hum or hum.Health <= 0) then
				ablegen(s)
				Sattel.frei(s, k.winkel)
				s.w, s.blick, s.angebot, s.aktion = nil, nil, nil, nil
			end
			if w and hum and hum.Health > 0 then
				if not s.w then
					s.w = w
					hum.WalkSpeed, hum.JumpHeight, hum.JumpPower = 13, 0, 0
					w.AssemblyLinearVelocity = Vector3.zero
					local pos = V(0.6 + ((i - 1) % 2) * 3.6, 3.2, 55 + math.floor((i - 1) / 2) * 3.5)
					c:PivotTo(CFrame.lookAt(pos, V(0, 3.2, 22)))
					w.Anchored = phase == "Ankunft"
				end
				table.insert(da, s)
			end
		end
		return da
	end
	local function angebot(s, da, t)
		if s.sitz then
			return "Glocke"
		end
		local ort = s.w.Position
		local nah, ziel = 8.5, nil
		for _, q in da do
			if q.sitz then
				local d = (q.w.Position - ort).Magnitude
				if d < nah then
					nah, ziel = d, q
				end
			end
		end
		if ziel then
			return "Retten", ziel
		end
		if t < 9 or t < k.pause or t < k.ausBis then
			return ""
		end
		if #da == 1 and (t >= 45 or k.viertel > 0) and t >= k.strahlBis and t >= k.ausBis then
			for i, x in K.strahler do
				if not k.verbraucht[i] and (ort - x).Magnitude < 4.2 then
					return "Licht", i
				end
			end
		end
		local nahDran = ort.Z >= 16.4 and (ort - K.pult).Magnitude < 5.7
		if k.fund then
			if not k.traeger and (ort - K.fundorte[k.fund]).Magnitude < 5 then
				return "Holen"
			end
			if k.traeger == s and nahDran then
				return "Einsetzen"
			end
			return ""
		end
		if (not kurbel or kurbel == s) and nahDran then
			return "Kurbeln"
		end
		return ""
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
		elseif name == "Weiter" and film then
			film.stimmen[p] = true
		elseif name == "Nochmal" and phase == "Ende" and jetzt() - start >= 3 then
			nochmal = true
		elseif phase == "Fahrt" then
			local s = stand[p]
			if not s or not s.w then
				return
			end
			local t = jetzt() - start
			if name == "Blick" then
				Blick.melde(s, wert, t)
			elseif name == "Lampe" and (not s.schalter or t - s.schalter > 0.2) then
				s.schalter, s.lampe = t, not s.lampe
				p:SetAttribute("Lampe", s.lampe)
			elseif name == "Los" and (s.aktion == "Retten" or s.aktion == "Kurbeln") then
				s.aktion = nil
			elseif name == "Halten" and typeof(wert) == "string" and wert ~= "" and wert == s.angebot then
				if s.taste and t - s.taste < 0.04 then
					return
				end
				s.taste = t
				s.aktion, s.bis = wert, t + 0.55
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		local s = stand[p]
		if s then
			ablegen(s)
			if s.sitz then
				Sattel.frei(s, k.winkel)
			end
			if kurbel == s then
				kurbel = nil
			end
			stand[p] = nil
		end
	end)
	wechsle("Start")
	remote.Parent = RS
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
				if not film.stimmen[p] then
					weiter = false
				end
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
			-- Selbst mit voll gedrücktem Stick bleibt der erste Schritt auf dem Südweg im Bild.
			s.p.Character.Humanoid.WalkSpeed = 2.4
			s.schleicht = true
		end
	end

	local function eingabe(da, t, hasan)
		local sitze = 0
		for _, s in da do
			if s.sitz then
				sitze += 1
			end
			if s.schleicht and t >= 7.5 then
				s.p.Character.Humanoid.WalkSpeed = 13
				s.schleicht = nil
			end
			if s.aktion and t > s.bis then
				s.aktion = nil
			end
		end
		kurbel = nil
		for _, s in da do
			local was, ziel = angebot(s, da, t)
			if
				s.aktion == "Retten"
				and s.rettet
				and s.rettet.sitz
				and (s.w.Position - s.rettet.w.Position).Magnitude <= 10
			then
				was, ziel = "Retten", s.rettet
			end
			if was ~= s.aktion then
				s.aktion = nil
			end
			local schaut = was == "Kurbeln" and Blick.amPult(s, K.pult, hasan, t)
			s.p:SetAttribute("AmPult", schaut)
			if s.aktion == "Kurbeln" and schaut then
				kurbel = s
			elseif s.aktion == "Holen" then
				k.traeger = s
				set("Traeger", s.p.Name)
				ton("Raste", s.w.Position)
				s.aktion = nil
			elseif s.aktion == "Einsetzen" then
				k.fund, k.traeger = nil, nil
				set("Fund", 0)
				set("Traeger", "")
				ton("Raste", K.pult)
				s.aktion = nil
			elseif s.aktion == "Glocke" and (not s.glocke or t - s.glocke > 2) then
				s.glocke = t
				ton("Glocke", s.w.Position)
				s.aktion = nil
			elseif s.aktion == "Licht" then
				k.verbraucht[ziel] = true
				k.licht, k.strahlBis = K.strahler[ziel], t + 5
				set("Strahler", ziel)
				set("Licht" .. ziel, false)
				ton("Strom", k.licht)
				s.aktion = nil
			end
			if was == "Retten" and s.rettet ~= ziel then
				s.hilfe = 0
			end
			s.rettet = was == "Retten" and ziel or nil
			s.angebot = was
			s.p:SetAttribute("Aktion", was)
			s.p:SetAttribute("Chancen", s.chancen)
		end

		if t >= k.strahlBis or #da > 1 then
			k.strahlBis = 0
			set("Strahler", 0)
		end
		set("Allein", #da == 1)
		set("Rettung", sitze > 0)
		set("Kurbelt", kurbel ~= nil)
		return sitze
	end

	local function spiele(figur)
		nummer += 1
		stand, k, kurbel, nochmal = {}, Karussell.neu(), nil, false
		set("Runde", nummer)
		set("Fund", 0)
		set("Traeger", "")
		set("Pause", false)
		set("Begonnen", false)
		set("Kurbler", "")
		set("Dunkel", false)
		set("Gut", false)
		set("Licht1", true)
		set("Licht2", true)
		set("Strahler", 0)
		set("Winkel", 0)
		set("Viertel", 0)
		set("Stand", 0)
		drehen(0)
		figur:PivotTo(CFrame.new(0, -60, 0))
		intro()
		local h = Waechter.neu(figur, frei, ton, Blick.strahl(karte, true), function(s)
			remote:FireClient(s.p, "Ton", { name = "Warnung" })
		end)
		start = jetzt()
		set("Beginn", start)
		wechsle("Fahrt")
		ton("Rolltor", V(0, 4, 69))
		local takt, letzter, sitzeAlt = 0, 0, 0
		while #alle() > 0 do
			local dt = math.min(task.wait(0.05), 0.12)
			local t, da = jetzt() - start, liste()
			if #da == 0 then
				continue
			end
			if k.viertel == 2 and t >= k.pause and not k.abgesprungen then
				k.abgesprungen = true
				k.fund = math.random(1, #K.fundorte)
				set("Fund", k.fund)
				ton("Platzen", K.pult)
				ton("Klack", K.fundorte[k.fund])
			end
			if k.viertel == 3 and t >= k.pause and not k.aus then
				k.aus = true
				ton("Aus", K.pult)
			end
			local sitze = eingabe(da, t, figur.PrimaryPart.Position)
			if sitze == #da and (#da > 1 or da[1].chancen == 0) then
				return false
			end
			if Karussell.drehe(k, dt, t, kurbel, sitze > 0, #da) then
				set("Viertel", k.viertel)
				ton("Raste", K.pult)
				kurbel = nil
				set("Kurbelt", false)
			end
			set("Begonnen", k.begonnen == true)
			set("Kurbler", kurbel and kurbel.p.Name or "")
			set("Pause", t < k.pause)
			if k.winkel ~= letzter or sitze ~= sitzeAlt then
				local besetzt = {}
				for _, s in da do
					if s.sitz then
						besetzt[s.sitz] = true
					end
				end
				sitzeAlt = sitze
				drehen(k.winkel, besetzt, k.viertel >= 1)
				set("Winkel", k.winkel)
				letzter = k.winkel
			end
			set("Stand", math.floor(1000 * k.stand) / 1000)
			if k.viertel == 4 then
				for _, s in da do
					if s.sitz then
						Sattel.frei(s, k.winkel)
					end
					s.p:SetAttribute("Aktion", "")
					s.p:SetAttribute("Flackert", false)
				end
				task.wait(10)
				return true
			end
			Sattel.schritt(da, k, t, dt, ton)
			local dunkel, fang = h.tick(t, dt, k, da, kurbel)
			set("Dunkel", dunkel)
			if fang then
				ablegen(fang)
				Sattel.fange(karte, fang, da, k, t, #da == 1)
				ton("Fang", fang.w.Position)
				h.rueckzug(t, #da)
				if fang == kurbel then
					kurbel = nil
				end
			end
			if t >= takt and t >= k.pause and not dunkel then
				if takt > 0 then
					local name = if t < 13 or math.random(1, 3) == 1
						then "Kichern2"
						elseif h.fest then "Atem"
						else "Statue"
					ton(name, h.ort + V(0, 4, 0))
				end
				takt = t + math.random(48, 88) / 10
			end
		end
		return nil
	end

	task.spawn(function()
		local figur = Figur.laden()
		figur.PrimaryPart.Anchored = true
		figur.PrimaryPart.CanCollide = false
		figur:PivotTo(CFrame.new(0, -60, 0))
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
			for _, s in stand do
				if s.sitz then
					Sattel.frei(s, k.winkel)
				end
				s.p:SetAttribute("Aktion", "")
			end
			set("Dunkel", false)
			set("Gut", gut == true)
			set("Kurbelt", false)
			start = jetzt()
			set("Schluss", start)
			wechsle("Ende")
			if gut ~= nil and opt.geschafft then
				opt.geschafft(gut)
			end
			while not nochmal and #alle() > 0 do
				task.wait(0.15)
			end
		end
	end)
end
return M
