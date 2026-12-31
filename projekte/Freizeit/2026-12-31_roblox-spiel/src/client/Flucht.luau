-- Alan entkommen: Knöpfe, Bild und Ton zu Fallgitter, Dampf, Treffer und Losreißen.
-- Alles über den Knopf „Benutzen“. Was wirkt, entscheidet server/Flucht.luau.
local tags = game:GetService("CollectionService")
local debris = game:GetService("Debris")
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local M = {}
local RAUCH = "rbxasset://textures/particles/explosion01_smoke_main.dds"
function M.neu(k)
	local api = {}
	local me, cfg, anzeige, t = k.me, k.cfg.Flucht, k.anzeige, k.t
	local bekannt = {}
	local rest, naechsterSchlag, erklaert, hinweisUm = 0, 0, 0, nil
	local alan, zustand, bebenBis, bebenStaerke = nil, nil, 0, 0

	local function ich()
		return me.Character and me.Character.PrimaryPart
	end
	local function abstand(ort)
		local w = ich()
		return w and (w.Position - ort).Magnitude or math.huge
	end
	local function erschuettere(ort, staerke, dauer)
		bebenStaerke = staerke * math.clamp(1 - abstand(ort) / 50, 0, 1)
		bebenBis = os.clock() + dauer
	end
	------------------------------------------------------------------ Hebel und Ventile
	-- Nur wenn Alan in der Nähe ist, sonst bliebe an jeder Tür ein Knopf stehen
	local function noetig(ding)
		local wurzel = alan and alan.Parent and alan.PrimaryPart
		return wurzel ~= nil
			and not ding:GetAttribute("Zu")
			and (ding:GetAttribute("BereitAb") or 0) <= workspace:GetServerTimeNow()
			and (wurzel.Position - ding.Position).Magnitude < cfg.Zeigen
	end
	-- Hinter der Wand steckt derselbe Hebel noch einmal, der zählt nur von dort
	local function davor(ding, ort)
		return (ort - ding.Position):Dot(ding.CFrame.LookVector) > 0 and math.abs(ort.Y - ding.Position.Y) < 6
	end
	k.benutzen.Fallhebel = function(ding, ort)
		return noetig(ding) and davor(ding, ort), "Gitter runter!"
	end
	k.benutzen.Dampfventil = function(ding, ort)
		return noetig(ding) and davor(ding, ort), "Dampf ablassen!"
	end
	local function gitterTon(modell)
		local lage = modell:FindFirstChild("Lage1")
		if not lage then
			return
		end
		if modell:GetAttribute("Unten") then
			Geraeusch.spiele("Aufprall", lage, 1, 0.55, 110)
			Geraeusch.spiele(Geraeusch.hat("Rohrschlag") and "Rohrschlag" or "Hall", lage, 0.9, 0.9, 120)
			erschuettere(lage.Position, 0.2, 0.35)
		else
			Geraeusch.spiele("Schalter", lage, 0.6, 0.55, 70)
		end
	end
	local function dampfe(nabe)
		local dauer = (nabe:GetAttribute("DampfBis") or 0) - workspace:GetServerTimeNow()
		if dauer <= 0 then
			return
		end
		local e = Instance.new("ParticleEmitter")
		e.Name = "Dampf"
		e.Texture = RAUCH
		e.Color = ColorSequence.new(Color3.fromRGB(214, 206, 192))
		e.LightInfluence = 0.7
		e.EmissionDirection = Enum.NormalId.Front
		e.Size = NumberSequence.new(1.5, 8)
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Lifetime = NumberRange.new(0.9, 1.5)
		e.Speed = NumberRange.new(7, 12)
		e.SpreadAngle = Vector2.new(38, 24)
		e.Rate = 26
		e.Parent = nabe
		task.delay(dauer, function()
			e.Rate = 0
		end)
		debris:AddItem(e, dauer + 2)
		local ton = Geraeusch.hat("Dampf") and "Dampf" or "Luft"
		Geraeusch.spiele(ton, nabe, 0.9, ton == "Dampf" and 1 or 1.8, 80, dauer)
	end
	-- Die Karte kann erst nach diesem Skript ganz da sein
	local function suche()
		for tag, was in { Fallgitter = { "Unten", gitterTon }, Dampfventil = { "DampfBis", dampfe } } do
			for _, ding in tags:GetTagged(tag) do
				if not bekannt[ding] then
					bekannt[ding] = true
					ding:GetAttributeChangedSignal(was[1]):Connect(function()
						was[2](ding)
					end)
				end
			end
		end
	end
	------------------------------------------------------------------ Losreißen
	-- Ein unsichtbares Ding direkt vor den Augen trägt den Knopf
	local halt = Instance.new("Part")
	halt.Name = "Losreissen"
	halt.Size = Vector3.one * 0.1
	halt.Transparency = 1
	halt.Anchored = true
	halt.CanCollide, halt.CanTouch, halt.CanQuery = false, false, false
	halt.Parent = workspace
	local knopf = Instance.new("ProximityPrompt")
	knopf.ActionText = "Losreißen!"
	knopf.ObjectText = "Schnell, drück!"
	knopf.HoldDuration = 0
	knopf.MaxActivationDistance = 30
	knopf.RequiresLineOfSight = false
	knopf.Style = Enum.ProximityPromptStyle.Custom
	knopf.Enabled = false
	knopf.Parent = halt
	knopf.Triggered:Connect(function()
		k.remote:FireServer("Losreissen")
	end)
	local function gepackt()
		local jetzt = workspace:GetServerTimeNow()
		if me:GetAttribute("Griff") then
			anzeige.warne(t("Alan hat dich! Reiß dich los!"), cfg.Griff.Zeit, true)
			Geraeusch.spiele("Schreck", nil, 0.9)
			-- Einmal in sein Gesicht schauen, danach darf man sich frei umsehen
			local kamera, wurzel = workspace.CurrentCamera, alan and alan.Parent and alan.PrimaryPart
			if kamera and wurzel then
				local von, gesicht = kamera.CFrame.Position, wurzel.Position + Vector3.new(0, 3.2, 0)
				if (gesicht - von).Magnitude > 0.5 then
					kamera.CFrame = CFrame.lookAt(von, gesicht)
				end
			end
		else
			anzeige.still()
			if not me:GetAttribute("Statue") and (me:GetAttribute("Schutz") or 0) > jetzt then
				anzeige.warne(t("Losgerissen! Lauf!"), 2.5)
				Geraeusch.spiele("Aufprall", nil, 0.8, 0.9)
			end
		end
	end
	me:GetAttributeChangedSignal("Griff"):Connect(gepackt)
	-- Die ersten beiden Male verraten, wie man ihn aufhält
	me:GetAttributeChangedSignal("Entdeckt"):Connect(function()
		if erklaert < 2 and #tags:GetTagged("Fallhebel") > 0 then
			erklaert += 1
			hinweisUm = os.clock() + 2.4
		end
	end)
	k.ereignis.OnClientEvent:Connect(function(name, d)
		if name == "Dosentreffer" then
			Geraeusch.spiele("Aufprall", d.ort, 1, 1.5, 120)
			Geraeusch.spiele(Geraeusch.hat("Dose") and "Dose" or "Schalter", d.ort, 1.2, 1.15, 120)
		end
	end)

	function api.schritt(dt, kamera)
		local jetzt = os.clock()
		local griff = me:GetAttribute("Griff") ~= nil and not me:GetAttribute("Statue")
		knopf.Enabled = griff
		anzeige.rand("Griff", griff and 0.75 or 0)
		if griff then
			halt.CFrame = kamera.CFrame * CFrame.new(0, -0.6, -4)
			bebenStaerke, bebenBis = 0.14, jetzt + 0.1
		end
		if hinweisUm and jetzt > hinweisUm then
			hinweisUm = nil
			if not griff and not me:GetAttribute("Statue") and not me:GetAttribute("Versteckt") then
				anzeige.warne(t("Rote Hebel an den Türen halten ihn auf!"), 3)
			end
		end
		rest -= dt
		if rest <= 0 then
			rest = 1
			suche()
		end
		alan = workspace:FindFirstChild(k.cfg.Monster)
		local wurzel = alan and alan.PrimaryPart
		if not wurzel then
			zustand = nil
			return
		end
		local neu = alan:GetAttribute("Zustand")
		if neu ~= zustand then
			zustand = neu
			if neu == "Benommen" and not griff and abstand(wurzel.Position) < 45 and not me:GetAttribute("Statue") then
				if (me:GetAttribute("Schutz") or 0) <= workspace:GetServerTimeNow() then
					anzeige.warne(t("Er ist benommen. Lauf!"), 2.5)
				end
			end
		end
		-- Er rüttelt am Gitter
		if alan:GetAttribute("Haengt") and jetzt > naechsterSchlag then
			naechsterSchlag = jetzt + 0.55 + 0.25 * math.random()
			Geraeusch.spiele("Aufprall", wurzel.Position, 0.9, 0.7 + 0.15 * math.random(), 80, 2)
			Geraeusch.spiele("Schalter", wurzel.Position, 0.8, 0.5, 80, 2)
			erschuettere(wurzel.Position, 0.1, 0.2)
		end
	end
	function api.beben()
		return os.clock() < bebenBis and bebenStaerke or 0
	end
	function api.erlaubt()
		return me:GetAttribute("Griff") == nil
	end
	return api
end
return M
