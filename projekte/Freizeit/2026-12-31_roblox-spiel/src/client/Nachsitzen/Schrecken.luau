-- Die Schreckmomente auf dem Handy, immer in drei Stufen: Lampen zucken, Schritte kommen näher, dann der Schreck.
-- „Nichts“ hat denselben Aufbau und hört einfach auf. Alles wird hier gebaut und wieder entfernt, niemandem passiert etwas.
--   Selbst:    Man kommt sich selbst entgegen und löst sich in Kreide auf.
--   Schueler:  Kreideschüler stehen an der Wand und sind plötzlich ganz nah.
--   Haende:    Rote Hände laufen an der Wand auf einen zu.
--   Dunkel:    Das Licht geht aus, und ein Grinsen aus Kreide leuchtet auf.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Zahlen = require(Shared.Nachsitzen.Zahlen)
local Weg = require(Shared.Nachsitzen.Weg)
local Gang = require(Shared.Kunststunde.Bewegung)
local Uebungen = require(script.Parent.Uebungen)
local S, F = Zahlen.Schreck, Zahlen.Flur
local linien, teil = Uebungen.linien, Uebungen.teil
local FLACH = Vector3.new(1, 0, 1)
local M = {}

local GRINSEN = {
	{ { -2.2, 0.2 }, { -1.5, -0.9 }, { -0.5, -1.4 }, { 0.5, -1.4 }, { 1.5, -0.9 }, { 2.2, 0.2 } },
	{ { -2.2, 0.2 }, { -1, -0.3 }, { 0, -0.5 }, { 1, -0.3 }, { 2.2, 0.2 } },
	{ { -1, -0.3 }, { -1, -1.2 } },
	{ { 0, -0.5 }, { 0, -1.4 } },
	{ { 1, -0.3 }, { 1, -1.2 } },
	{ { -1.6, 1.2 }, { -1.1, 1.8 }, { -0.6, 1.2 }, { -1.1, 0.9 }, { -1.6, 1.2 } },
	{ { 0.6, 1.2 }, { 1.1, 1.8 }, { 1.6, 1.2 }, { 1.1, 0.9 }, { 0.6, 1.2 } },
}
local HAND = {
	{ { -0.35, -0.5 }, { 0.35, -0.5 }, { 0.4, 0.1 }, { -0.4, 0.1 }, { -0.35, -0.5 } },
	{ { -0.35, 0.1 }, { -0.45, 0.75 } },
	{ { -0.1, 0.1 }, { -0.12, 0.95 } },
	{ { 0.12, 0.1 }, { 0.16, 0.9 } },
	{ { 0.35, 0.1 }, { 0.48, 0.7 } },
	{ { 0.4, -0.2 }, { 0.8, 0.15 } },
}

-- k: map, me, ton(name, tempo, ort)
function M.neu(k)
	local api = {}
	local map, me = k.map, k.me
	local ordner = Instance.new("Folder")
	ordner.Name = "Schreckbilder"
	ordner.Parent = workspace
	local lampen
	local lauf = nil
	local hell = 1

	local function licht(u)
		if math.abs(u - hell) < 0.01 then
			return
		end
		hell = u
		if not lampen then
			lampen = {}
			for _, name in { "Flur oben", "Flur unten" } do
				for _, o in map[name]:GetDescendants() do
					if o:HasTag("Lampe") then
						table.insert(lampen, { o, o.Brightness or 1 })
					end
				end
			end
		end
		for _, l in lampen do
			l[1].Brightness = l[2] * u
		end
	end
	local function ende()
		lauf = nil
		ordner:ClearAllChildren()
		licht(1)
	end
	local function ich()
		local w = me.Character and me.Character.PrimaryPart
		return w and w.Position
	end
	-- Boden des Stockwerks, auf dem man steht
	local function unten(ort)
		return ort.Y > Zahlen.Oben - 1 and Zahlen.Oben or 0
	end
	-- Punkt auf dem Ring, so weit vor dem Spieler, wie er gerade schaut
	local function voraus(ort, weit)
		local s = Weg.ringstelle(ort)
		local _, richtung = Weg.ring(s)
		local dreh = workspace.CurrentCamera.CFrame.LookVector:Dot(richtung) >= 0 and 1 or -1
		local p, d = Weg.ring(s + dreh * weit)
		return Vector3.new(p.X, unten(ort), p.Z), d * dreh, dreh
	end
	local function zu(von, nach)
		local d = (nach - von) * FLACH
		return CFrame.lookAt(von, von - (d.Magnitude > 0.1 and d or Vector3.zAxis))
	end

	local STUFE3 = {}
	function STUFE3.Selbst(l, t, ort)
		if not l.geist then
			local figur = me.Character
			l.von, l.blick, l.dreh = voraus(ort, 26)
			l.s = Weg.ringstelle(l.von)
			l.geist = Instance.new("Model")
			l.geist.Name = "Geist"
			l.geist.Parent = ordner
			l.teile = {}
			local mitte = figur.PrimaryPart.CFrame
			for _, p in figur:GetDescendants() do
				if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 0.9 then
					local q = p:Clone()
					for _, o in q:GetChildren() do
						if not o:IsA("SpecialMesh") then
							o:Destroy()
						end
					end
					q.Anchored = true
					q.CanCollide, q.CanTouch, q.CanQuery = false, false, false
					q.LocalTransparencyModifier = 0
					q.Parent = l.geist
					table.insert(l.teile, { q, mitte:ToObjectSpace(p.CFrame) })
				end
			end
		end
		local hier = Weg.ring(l.s - l.dreh * t * 7)
		hier = Vector3.new(hier.X, unten(ort), hier.Z)
		local weg = l.weg or ((ort - hier) * FLACH).Magnitude < 7 or t > 4
		if weg and not l.weg then
			l.weg = true
			l.geist:Destroy()
			-- Übrig bleibt für einen Moment nur der Umriss
			local glieder = {}
			for _, s in Gang.glieder(0, 0, "Springt") do
				table.insert(glieder, { { s[1] * 1.6, s[2] * 1.6 }, { s[3] * 1.6, s[4] * 1.6 } })
			end
			linien(ordner, zu(hier, ort) * CFrame.new(0, 0.3, 0), glieder, 0.14, true)
			k.ton("Wischen", 0.4, hier)
			l.fertig = t + 0.5
		elseif not l.weg then
			local cf = CFrame.lookAt(hier + Vector3.new(0, 3, 0), ort * FLACH + Vector3.new(0, hier.Y + 3, 0))
			for _, v in l.teile do
				v[1].CFrame = cf * CFrame.new(0, math.abs(math.sin(t * 6)) * 0.12, 0) * v[2]
			end
		end
	end
	function STUFE3.Schueler(l, t, ort)
		local function reihe(nah)
			ordner:ClearAllChildren()
			for i = -2, 2 do
				local p
				if nah then
					local vorn = workspace.CurrentCamera.CFrame.LookVector * FLACH
					vorn = vorn.Magnitude > 0.1 and vorn.Unit or Vector3.zAxis
					p = ort + vorn * 5.5 + vorn:Cross(Vector3.yAxis) * i * 2.1
				else
					p = voraus(ort, 20 + i * 2.6)
				end
				local glieder = {}
				for _, s in Gang.glieder(nah and i * 0.7 or 0, 0, nah and "Springt" or "Steht") do
					table.insert(glieder, { { s[1] * 1.7, s[2] * 1.7 }, { s[3] * 1.7, s[4] * 1.7 } })
				end
				linien(ordner, zu(Vector3.new(p.X, unten(ort) + 0.1, p.Z), ort), glieder, 0.13)
			end
		end
		if not l.da then
			l.da = true
			reihe(false)
		elseif t > 2.2 and not l.nah then
			l.nah = true
			reihe(true)
			k.ton("Wischen", 0.55)
			l.fertig = t + 0.55
		end
	end
	function STUFE3.Haende(l, t, ort)
		l.zahl = l.zahl or 0
		local n = math.min(9, math.floor(t / 0.28) + 1)
		if n > l.zahl then
			l.zahl = n
			-- An der Außenwand entlang, die letzte direkt neben einem
			local p, d = voraus(ort, math.max(1, 22 - n * 2.5))
			local quer = math.abs(d.X) > math.abs(d.Z)
			local wand = quer and Vector3.new(p.X, 0, math.sign(p.Z) * (F.Aussen + 0.72))
				or Vector3.new(math.sign(p.X) * (F.Aussen + 0.72), 0, p.Z)
			local innen = quer and Vector3.new(0, 0, -math.sign(p.Z)) or Vector3.new(-math.sign(p.X), 0, 0)
			local mitte = Vector3.new(wand.X, unten(ort) + 4 + (n % 2) * 1.6, wand.Z)
			linien(
				ordner,
				CFrame.lookAt(mitte, mitte - innen) * CFrame.Angles(0, 0, (n % 3 - 1) * 0.5),
				HAND,
				0.16,
				true
			)
			k.ton("Schritt", 0.9 + n * 0.05, mitte)
			if n == 9 then
				k.ton("Wischen", 0.35)
				l.fertig = t + 1.2
			end
		end
	end
	function STUFE3.Dunkel(l, t, ort)
		licht(0)
		if t > 1.3 and not l.da then
			l.da = true
			local cf = workspace.CurrentCamera.CFrame
			local vorn = cf.LookVector * FLACH
			vorn = vorn.Magnitude > 0.1 and vorn.Unit or Vector3.zAxis
			local p = ort + vorn * 7 + Vector3.new(0, 2.6, 0)
			linien(ordner, zu(p, ort), GRINSEN, 0.16)
			local schein = teil(ordner, "Schein", CFrame.new(p), Vector3.one * 0.2, Color3.new())
			schein.Transparency = 1
			local l2 = Instance.new("PointLight")
			l2.Range, l2.Brightness, l2.Color = 12, 1.4, Color3.fromRGB(226, 223, 208)
			l2.Parent = schein
			k.ton("Wischen", 0.3)
			l.fertig = t + 0.6
		end
	end

	local zuletzt
	function api.schritt(frei)
		local art, seit = map:GetAttribute("SchreckArt"), map:GetAttribute("SchreckSeit")
		local ort = ich()
		if not art or not ort or not frei then
			if lauf then
				ende()
			end
			if art then
				zuletzt = seit -- verpasst ist verpasst
			end
			return
		end
		if seit ~= zuletzt then
			zuletzt = seit
			local wer = map:GetAttribute("SchreckWer")
			lauf = { art = art, seit = seit, meins = wer == nil or wer == me.Name, tritt = 0 }
		end
		if not lauf then
			return
		end
		local t = workspace:GetServerTimeNow() - lauf.seit
		if t < S.Aufbau then
			-- Stufe 1: Die Lampen zucken. Stufe 2: Schritte, erst langsam, dann schneller, und das Licht wird schwächer
			local zuck = math.sin(t * 23) + math.sin(t * 37) > 1.1 and 0.25 or 1
			licht(zuck * (t > 3 and 1 - (t - 3) / 6 or 1))
			if t > 2.5 then
				local n = math.floor((t - 2.5) * (1 + (t - 2.5) * 0.35))
				if n > lauf.tritt then
					lauf.tritt = n
					local _, _, dreh = voraus(ort, 1)
					local hinten = Weg.ring(Weg.ringstelle(ort) - dreh * math.max(5, 30 - t * 4))
					k.ton("Schritt", 0.36, Vector3.new(hinten.X, ort.Y - 3, hinten.Z))
				end
			end
			return
		end
		-- Im Treppenhaus oder in einem Zimmer passt das Bild nicht hin. Dann bleibt es beim Aufbau
		local _, neben = Weg.ringstelle(ort)
		if not lauf.passt then
			lauf.passt = (art == "Nichts" or not lauf.meins or neben > 7) and "nein" or "ja"
		end
		if lauf.passt == "nein" or lauf.fertig and t - S.Aufbau > lauf.fertig then
			ende()
			return
		end
		licht(0.5)
		STUFE3[art](lauf, t - S.Aufbau, ort)
	end
	function api.stand()
		return lauf and lauf.art, #ordner:GetChildren()
	end
	return api
end
return M
