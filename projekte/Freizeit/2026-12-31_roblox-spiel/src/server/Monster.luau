local paths = game:GetService("PathfindingService")
local players = game:GetService("Players")
local storage = game:GetService("ServerStorage")
local tags = game:GetService("CollectionService")
local cfg = require(game.ReplicatedStorage.Shared.Config)
local luft = require(script.Parent.Luft)
local Gruppe = require(game.ReplicatedStorage.Shared.Gruppe)
local Regeln = require(game.ReplicatedStorage.Shared.Fluchtregeln)
local M = {}
local FLACH = Vector3.new(1, 0, 1)
local laut -- Ort des letzten lauten Geräuschs aus der Runde
local hall -- Ort eines Echos: gilt nur für seinen nächsten Gedanken, danach ist es vergessen
local lauscht, sprungfrei = 0, 0 -- Zeiten, gesetzt vom Regisseur
local betaeubt, haltung = 0, "Horchen" -- bis dahin steht er still und fängt niemanden, und so sieht er dabei aus
local zaehBis = 0 -- gleich nach dem Aufwachen haut ihn nichts wieder um, sonst stünde er ewig da
local abzug -- nach einem Fang: { ort, bis }
local tore, wegwechsel = {}, 0 -- Fallgitter, die ihn aufhalten (Flucht.luau)
-- Als Funktion, damit Tests eigene Spieler einsetzen können
function M.spieler()
	return players:GetPlayers()
end
-- Lautes Ereignis (Sicherung, Kessel): Alan kommt nachsehen
function M.laerm(ort)
	laut = ort
end
-- Zweiter Klang derselben Dose. Anders als bei laerm() wird er nie nachgeholt und stört keine Jagd
function M.echo(ort)
	hall = ort
end
-- Auf der Streife bleibt er bis dahin stehen und lauscht
function M.lausche(bis)
	lauscht = bis
end
-- Bis dahin springt er nicht durch die Rohre
function M.keinSprung(bis)
	sprungfrei = bis
end
-- Mehr Spieler: Er wird etwas schneller und sucht länger. Gilt sofort, auch wenn jemand geht
local werte = Gruppe.fuer(cfg, 1)
function M.anpassen(anzahl)
	werte = Gruppe.fuer(cfg, anzahl)
end
-- Ein Kreischen wie am Haupttor: Bis dahin steht er still und fängt niemanden
function M.betaeube(bis)
	betaeubt, haltung = bis, "Horchen"
end
-- Er hält jemanden fest
function M.halte(bis)
	betaeubt, haltung = bis, "Fang"
end
-- Er hat genug: So viele Sekunden geht er weg von diesem Ort und beachtet niemanden
function M.geh(ort, dauer)
	abzug = { ort = ort, bis = os.clock() + dauer }
end
-- Etwas hat ihn getroffen. sicher: wirkt immer, auch wenn er gerade erst aufgewacht ist.
-- Liefert false, wenn es ihm nichts ausmacht
function M.benommen(dauer, sicher)
	local jetzt = os.clock()
	if not sicher and jetzt < zaehBis then
		return false
	end
	betaeubt, haltung = math.max(haltung == "Benommen" and betaeubt or 0, jetzt + dauer), "Benommen"
	zaehBis = betaeubt + cfg.Flucht.Zaeh
	if M.beiBenommen then
		M.beiBenommen()
	end
	return true
end
function M.tore(liste)
	tore = liste
end
-- Ein Gitter ist gefallen oder wieder oben: neu überlegen, wo es langgeht
function M.neuerWeg()
	wegwechsel += 1
end
local function clear(model, origin, pos, char)
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	filter.FilterDescendantsInstances = { model }
	filter.RespectCanCollide = true
	local hit = workspace:Raycast(origin, pos - origin, filter)
	return not hit or hit.Instance:IsDescendantOf(char)
end
-- Darf er geradeaus laufen? Nur wenn auch in Kniehöhe nichts im Weg steht und überall Boden ist.
-- Sonst nimmt er die Wegsuche, damit er nicht an niedrigen Möbeln hängen bleibt.
local function geradeaus(model, origin, ziel, char)
	if Regeln.halt(tore, origin, ziel) then
		return false
	end
	local delta = ziel - origin
	if delta.Magnitude < 0.05 then
		return true -- dieselbe Stelle; Spherecast erwartet eine Richtung.
	elseif math.abs(delta.Y) > 2.5 then
		return false -- nicht über eine andere Etage abkürzen.
	end
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	filter.FilterDescendantsInstances = { model, char }
	filter.RespectCanCollide = true
	local knie = Vector3.new(0, -0.9, 0)
	if workspace:Spherecast(origin + knie, 1.1, ziel - origin, filter) then
		return false
	end
	local schritte = math.ceil(delta.Magnitude / 1.5)
	for i = 1, schritte do
		if not workspace:Raycast(origin:Lerp(ziel, i / schritte), Vector3.new(0, -6, 0), filter) then
			return false
		end
	end
	return true
end
M.geradeaus = geradeaus
local function flach(a, b)
	return ((a - b) * FLACH).Magnitude
end
local function schaue(root, ort)
	local p = root.Position
	if flach(ort, p) > 0.5 then
		root.CFrame = CFrame.lookAt(p, Vector3.new(ort.X, p.Y, ort.Z))
	end
end
-- Spinde in der Nähe, der nächste zuerst
local function naheSpinde(ort)
	local liste = {}
	for _, spind in tags:GetTagged("Versteck") do
		if math.abs(spind.Position.Y - ort.Y) <= 4 and flach(spind.Position, ort) < 32 then
			table.insert(liste, spind)
		end
	end
	table.sort(liste, function(a, b)
		return flach(a.Position, ort) < flach(b.Position, ort)
	end)
	return table.move(liste, 1, werte.Spinde, 1, {})
end
-- Wer sitzt in diesem Spind?
local function insasse(slot)
	for _, p in M.spieler() do
		local char = p.Character
		if
			p:GetAttribute("Versteckt")
			and char
			and char.PrimaryPart
			and (char.PrimaryPart.Position - slot.Position).Magnitude < 2
		then
			return p
		end
	end
	return nil
end
-- Ein Wegpunkt in der Nähe der Spieler. `heimlich`: keiner kann ihn von dort aus sehen
local function nahePunkte(nodes, orte, von, bis, heimlich, model)
	local liste = {}
	for _, node in nodes do
		local naechster, sichtbar = math.huge, false
		for _, ort in orte do
			naechster = math.min(naechster, (node.Position - ort).Magnitude)
			sichtbar = sichtbar or heimlich and clear(model, ort, node.Position + Vector3.new(0, 3, 0), model)
		end
		if naechster >= von and naechster <= bis and not sichtbar then
			table.insert(liste, node)
		end
	end
	return liste
end
function M.start(start, nodes, active, catch, pull, phase, keyPosition)
	local model = storage.Monster[cfg.Monster]:Clone()
	model:PivotTo(start.CFrame)
	model.Parent = workspace
	local root = model.PrimaryPart
	root:SetNetworkOwner(nil)
	local hum = model.Humanoid
	task.spawn(function()
		local goal, last, untilTime, route, index, repath, previous = nil, nil, 0, {}, 1, 0, nil
		local patrolUntil = 0
		local guard = {}
		for _, v in nodes do
			if (v.Position - keyPosition).Magnitude < 32 then
				table.insert(guard, v)
			end
		end
		local prior = nil
		local starrt, naechstesStarren = nil, 0 -- steht reglos da und starrt, bis wann
		local jagt = false
		local pruefen, warten = nil, nil -- Spinde, an denen er beim Suchen lauscht
		local horcht = nil -- wer gerade im Spind vor ihm die Luft anhalten muss
		local fern, naechsterSprung = nil, os.clock() + werte.Rohrpause
		laut, hall = nil, nil
		local aufJagd = false -- auch noch, solange er nach einer Jagd weitersucht
		lauscht, sprungfrei, betaeubt, zaehBis, abzug = 0, 0, 0, 0, nil
		local gegangen = nil -- der Abzug, für den schon ein Ziel gewählt ist
		local wechsel = wegwechsel
		-- Alle Schritte gehen hier durch: Vor einem Gitter bleibt er stehen, statt hindurchzulaufen
		local function geh(ziel)
			local halt = Regeln.halt(tore, root.Position, ziel)
			model:SetAttribute("Haengt", halt ~= nil)
			hum:MoveTo(halt or ziel)
		end
		local heard = {}
		local erstarrt = 0 -- bis dahin steht er nach dem Entdecken still
		local entdeckt, darf = {}, {} -- wen er wann gesehen hat und ab wann er ihn fangen darf
		local seen, found = {}, {} -- wen es zuletzt gesehen hat und wessen Spind es kennt
		while model.Parent and active() do
			local now = os.clock()
			local echo = not aufJagd and hall or nil
			hall = nil
			if now < betaeubt then
				-- Wer gerade im Spind die Luft anhält, darf wieder atmen
				if horcht then
					luft.ende(horcht)
				end
				horcht, warten, pruefen = nil, nil, nil
				model:SetAttribute("Zustand", haltung)
				model:SetAttribute("Haengt", false)
				hum:MoveTo(root.Position)
				task.wait(0.12)
				continue
			end
			local stage = phase()
			local speed = werte.Tempo[stage]
			local alarm = stage == "Flucht" or stage == "Tor"
			local guarding = stage == "Schluessel" or stage == "Kuehlen"
			if wechsel ~= wegwechsel then
				wechsel = wegwechsel
				repath = 0
			end
			if prior ~= stage then
				patrolUntil = 0
				repath = 0
				prior = stage
			end
			local target, distance = nil, math.huge
			local nearest, dist, noise = nil, cfg.Reichweite, nil
			local origin = root.Position
			local eyes = origin + Vector3.new(0, 3.5, 0) -- schaut über Möbel hinweg
			local spind, spindOrt
			local orte, abstand = {}, math.huge
			for _, p in M.spieler() do
				local char = p.Character
				if char and char.PrimaryPart and not p:GetAttribute("Statue") then
					table.insert(orte, char.PrimaryPart.Position)
					abstand = math.min(abstand, (char.PrimaryPart.Position - origin).Magnitude)
				end
				if not p:GetAttribute("Versteckt") or not char or not char.PrimaryPart then
					found[p] = nil
				else
					-- Wer sich vor seinen Augen versteckt, wird herausgezogen
					if not found[p] and now - (seen[p] or -math.huge) < cfg.Gesehen then
						found[p] = now + 14
					end
					if found[p] and now < found[p] then
						spind, spindOrt = p, char.PrimaryPart.Position + Vector3.new(0, 0, 4.5)
					end
				end
			end
			for _, p in M.spieler() do
				local char = p.Character
				if
					char
					and char.PrimaryPart
					and not p:GetAttribute("Statue")
					and not p:GetAttribute("Versteckt")
					and (p:GetAttribute("Schutz") or 0) < workspace:GetServerTimeNow()
				then
					local delta = char.PrimaryPart.Position - origin
					local d = delta.Magnitude
					if alarm and d < distance then
						target = char.PrimaryPart.Position
						distance = d
					end
					local tempo = p:GetAttribute("Tempo")
					if
						d < (tempo == "Rennen" and cfg.Hoeren or tempo == "Schritt" and cfg.HoerenGehen or 0)
						and char.PrimaryPart.AssemblyLinearVelocity.Magnitude > 5
					then
						noise = char.PrimaryPart.Position
						if tempo == "Rennen" and now - (seen[p] or -math.huge) > 2 then
							heard[p] = now
						end
					end
					if
						d < dist
						and (alarm or d < cfg.Spueren or root.CFrame.LookVector:Dot(delta.Unit) > -0.1)
						and clear(model, eyes, char.PrimaryPart.Position, char)
					then
						nearest, dist = p, d
					end
				end
			end
			local geht = abzug and now < abzug.bis and abzug or nil
			if geht then
				nearest, spind, target, noise, laut, echo = nil, nil, nil, nil, nil, nil
				aufJagd = false
				starrt, last, untilTime = nil, nil, 0
				lauscht, sprungfrei = 0, math.max(sprungfrei, geht.bis)
				table.clear(found)
				table.clear(seen)
				table.clear(entdeckt)
			end
			local state
			local angesehen, steht = false, false
			local tempo
			if not nearest then
				erstarrt = 0
			end
			if nearest or spind or target or noise or laut or echo then
				pruefen, warten = nil, nil
			end
			if nearest or spind or target then
				aufJagd = true
			elseif noise or laut or not last or now >= untilTime then
				aufJagd = false
			end
			if nearest then
				-- Neu entdeckt: Der Spieler bekommt eine Warnung und einen Vorsprung
				if now - (entdeckt[nearest] or -math.huge) > cfg.Gedaechtnis then
					nearest:SetAttribute("Entdeckt", workspace:GetServerTimeNow())
					darf[nearest] = now + (alarm and cfg.SchreckAlarm or cfg.Schrecksekunde)
					-- Jagt er schon jemand anderen, läuft er weiter
					if model:GetAttribute("Zustand") ~= "Jagd" then
						erstarrt = darf[nearest]
					end
				end
				entdeckt[nearest] = now
				-- Manchmal rennt er nicht sofort los. Er bleibt stehen und starrt.
				-- Wer ihn ansieht, hält ihn fest. Wer wegsieht, dem schleicht er nach.
				if not jagt and not alarm and dist > 14 and now > naechstesStarren then
					naechstesStarren = now + 25
					if math.random() < cfg.Starren then
						starrt = now + 7
					end
				end
				if starrt and (alarm or now > starrt or dist < 9) then
					starrt = nil
				end
				jagt = not starrt
				state = starrt and "Starren" or "Jagd"
				if starrt then
					local teil = nearest.Character.PrimaryPart
					local richtung = (origin - teil.Position) * FLACH
					angesehen = teil.CFrame.LookVector:Dot(richtung.Unit) > 0.5
					tempo = cfg.Anschleichen
				end
				if now < erstarrt then
					state = "Starren"
					angesehen = true
				end
				last = nearest.Character.PrimaryPart.Position
				untilTime = now + werte.Gedaechtnis
				seen[nearest] = now
				goal = last
				if dist < cfg.Greifen and now >= darf[nearest] and not Regeln.getrennt(tore, origin, last) then
					entdeckt[nearest] = nil
					catch(nearest, now - (heard[nearest] or -math.huge) < 9 and "Laut" or "Sicht")
					if not active() then
						return
					end
				end
			elseif spind then
				state = "Jagd"
				goal = spindOrt
				last = goal
				jagt = true
				untilTime = now + 2
				if
					(goal - origin).Magnitude < 3.5
					and not Regeln.getrennt(tore, origin, spind.Character.PrimaryPart.Position)
					and geradeaus(model, origin, goal, spind.Character)
				then
					found[spind] = nil
					seen[spind] = nil
					pull(spind)
					if not active() then
						return
					end
				end
			elseif target then
				state = "Jagd"
				goal = target
				last = target
				untilTime = now + 2
			elseif noise then
				state = "Horchen"
				last = noise
				goal = noise
				untilTime = now + 3
			elseif laut or echo then
				state = "Horchen"
				last = laut or echo
				goal = last
				untilTime = now + 5 + flach(last, origin) / speed[1]
				laut = nil
			elseif last and now < untilTime then
				state = "Suche"
				goal = last
				if not pruefen and (last - origin).Magnitude < 5 then
					pruefen = naheSpinde(last)
					untilTime = now + 4 + 6 * #pruefen
				end
				local slot = pruefen and pruefen[1]
				if slot then
					goal = slot.Position + Vector3.new(0, -0.8, 4.5)
					if
						(goal - origin).Magnitude < 3
						and not Regeln.getrennt(tore, origin, slot.Position)
						and geradeaus(model, origin, goal, nil)
					then
						-- Steht vor der Tür und lauscht. Hört er jemanden atmen, reißt er sie auf
						warten = warten or now + 1.8
						schaue(root, slot.Position)
						if not horcht then
							horcht = insasse(slot)
							if horcht then
								luft.beginnen(horcht, now)
							end
						end
						local ergebnis = horcht and luft.schritt(horcht, now) or now > warten and "sicher"
						if horcht and ergebnis == "lauscht" then
							untilTime = math.max(untilTime, now + 2)
						elseif ergebnis then
							local wer = horcht
							table.remove(pruefen, 1)
							warten, horcht = nil, nil
							if ergebnis == "gehoert" then
								pull(wer, "Luft")
								if not active() then
									return
								end
							end
						end
					end
				end
			elseif now < lauscht then
				state = "Horchen"
				jagt = false
				steht = true
				goal, last = origin, nil
			else
				state = "Streife"
				jagt = false
				pruefen, warten = nil, nil
				-- Zu weit weg? Dann verschwindet er in den Rohren und kommt in eurer Nähe wieder heraus
				fern = abstand > 60 and abstand < math.huge and (fern or now) or nil
				if fern and now - fern > 6 and now > math.max(naechsterSprung, sprungfrei) and not guarding then
					local punkte = nahePunkte(nodes, orte, 32, 62, true, model)
					if #punkte > 0 then
						model:PivotTo(CFrame.new(punkte[math.random(#punkte)].Position))
						model:SetAttribute("Sprung", now)
						origin = root.Position
						naechsterSprung = now + werte.Rohrpause
						fern, goal, previous = nil, nil, nil
					end
				end
				if geht and (gegangen ~= geht or (goal - origin).Magnitude < 3) then
					local weit = {}
					for _, node in nodes do
						if (node.Position - geht.ort).Magnitude > cfg.Abstand then
							table.insert(weit, node)
						end
					end
					table.sort(weit, function(a, b)
						return (a.Position - origin).Magnitude < (b.Position - origin).Magnitude
					end)
					gegangen = geht
					goal = #weit > 0 and weit[math.random(math.min(4, #weit))].Position or origin
					patrolUntil = geht.bis
				elseif last or not goal or (goal - origin).Magnitude < 3 or now > patrolUntil then
					local pool = guarding and #guard > 0 and guard or nodes
					-- Meistens streift er dort herum, wo ihr gerade seid
					if not guarding and math.random() < cfg.Naehe then
						local nah = nahePunkte(nodes, orte, 8, 45, false, model)
						pool = #nah > 0 and nah or pool
					end
					goal = pool[math.random(#pool)].Position
					patrolUntil = now + 14
				end
				last = nil
			end
			-- Etwas anderes hat ihn abgelenkt: Wer im Spind sitzt, darf wieder atmen
			if horcht and not warten then
				luft.ende(horcht)
				horcht = nil
			end
			model:SetAttribute("Zustand", state)
			hum.WalkSpeed = tempo or (state == "Jagd" and speed[2] or speed[1])
			if state ~= "Starren" and starrt then
				starrt = nil
			end
			if angesehen then
				hum:MoveTo(origin)
				schaue(root, goal)
			elseif warten or steht then
				hum:MoveTo(origin)
			elseif
				nearest
				and math.abs(goal.Y - origin.Y) < 2.5
				and geradeaus(model, origin, goal, nearest.Character)
			then
				geh(goal)
				repath = 0
			else
				if now >= repath or not previous or (goal - previous).Magnitude > 4 then
					local path
					local ok, neu = pcall(function()
						path = paths:CreatePath({
							AgentRadius = 2,
							AgentHeight = 8,
							AgentCanJump = false,
							WaypointSpacing = 5,
						})
						path:ComputeAsync(origin, goal)
						return if path.Status == Enum.PathStatus.Success then path:GetWaypoints() else {}
					end)
					if path and path.Destroy then
						path:Destroy()
					end
					if not model.Parent or not active() then
						break
					end
					route = if ok then neu else {}
					index = 2
					previous = goal
					repath = now + (alarm and 0.45 or 1.25)
					if #route == 0 then
						patrolUntil = 0
					end
				end
				while
					route[index]
					and flach(route[index].Position, origin) < 2
					and math.abs(route[index].Position.Y - origin.Y) < 3.5
				do
					index += 1
				end
				if route[index] then
					geh(route[index].Position)
				elseif
					Regeln.halt(tore, origin, goal) or geradeaus(model, origin, goal, nearest and nearest.Character)
				then
					-- Ein Fallgitter behält seinen vorgesehenen Haltpunkt; sonst
					-- nur eine tatsächlich freie Abkürzung wählen.
					geh(goal)
				else
					model:SetAttribute("Haengt", false)
					hum:MoveTo(origin)
				end
			end
			task.wait(0.12)
		end
		-- Die Welle holt ihn mitten beim Lauschen weg: wieder atmen
		if horcht then
			luft.ende(horcht)
		end
	end)
	return model
end
return M
