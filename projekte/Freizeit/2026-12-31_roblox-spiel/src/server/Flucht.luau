-- Alan entkommen: Fallgitter an den Türen, Dampfventile, ein Treffer mit der Dose und einmal Losreißen.
-- Alles entscheidet der Server. Nichts davon hält Spieler auf: Unter dem Gitter passen sie immer durch.
-- Alan steckt nie fest: Gitter und Dampf hören von selbst auf und brauchen danach eine Pause.
local tags = game:GetService("CollectionService")
local tween = game:GetService("TweenService")
local shared = game:GetService("ReplicatedStorage").Shared
local cfg = require(shared.Config).Flucht
local Regeln = require(shared.Fluchtregeln)
local Monster = require(script.Parent.Monster)
local Halten = require(script.Parent.Halten)
local M = {}
local umgebung, alan, phase
local gitter, ventile = {}, {}
local griff, verbraucht = {}, {}

local function wurzel()
	return alan and alan.Parent and alan.PrimaryPart
end
------------------------------------------------------------------ Fallgitter
local LAGE = 1.2 -- Höhe einer Gitterlage aus karte/flucht.luau
-- knall: Es fällt auf Alan und springt gleich wieder hoch. Dabei darf es ihn nicht wegschieben
local function setze(tor, unten, knall)
	tor.unten = unten and not knall
	tor.modell:SetAttribute("Unten", unten)
	for i, p in tor.lagen do
		p.CanCollide = not knall
		local y = unten and cfg.Gitter.Luecke + (i - 0.5) * LAGE or 10.65
		tween
			:Create(
				p,
				TweenInfo.new(unten and 0.16 or 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ CFrame = tor.lage * CFrame.new(0, y, 0) }
			)
			:Play()
	end
	Monster.neuerWeg()
end
local function bereitAb(tor, zeit)
	tor.bereit = os.clock() + zeit
	for _, h in tor.hebel do
		h:SetAttribute("BereitAb", workspace:GetServerTimeNow() + zeit)
	end
end
-- Manche Türen hat diese Runde ein Rolltor verschlossen (Finale.luau). Dort gibt es nichts zu ziehen
local function sperren()
	local ordner = umgebung.map:FindFirstChild("Nachtschicht")
	for _, tor in gitter do
		local zu = false
		for _, p in ordner and ordner:GetChildren() or {} do
			if p.Name == "Rolltor" and ((p.Position - tor.lage.Position) * Vector3.new(1, 0, 1)).Magnitude < 2 then
				zu = true
			end
		end
		tor.zu = zu
		for _, h in tor.hebel do
			h:SetAttribute("Zu", zu)
		end
	end
end
local function ziehe(tor)
	local jetzt = os.clock()
	if tor.zu or tor.unten or jetzt < tor.bereit then
		return
	end
	local w = wurzel()
	if w and Regeln.darunter(tor, w.Position, cfg.Gitter.Kopf) then
		-- Er steht genau darunter: Es kracht ihm auf den Kopf und springt wieder hoch
		if not Monster.benommen(cfg.Gitter.Betaeubung) then
			return
		end
		setze(tor, true, true)
		tor.bis = jetzt + 0.6
	else
		setze(tor, true)
		tor.bis = jetzt + cfg.Gitter.Unten
	end
	bereitAb(tor, cfg.Gitter.Unten + cfg.Gitter.Pause)
end
------------------------------------------------------------------ Dampf
local function drehe(ventil)
	local jetzt = os.clock()
	if jetzt < ventil.bereit then
		return
	end
	ventil.bis = jetzt + cfg.Dampf.Dauer
	ventil.bereit = jetzt + cfg.Dampf.Dauer + cfg.Dampf.Pause
	ventil.nabe:SetAttribute("DampfBis", workspace:GetServerTimeNow() + cfg.Dampf.Dauer)
	ventil.nabe:SetAttribute("BereitAb", workspace:GetServerTimeNow() + cfg.Dampf.Dauer + cfg.Dampf.Pause)
end
------------------------------------------------------------------ Losreißen
-- Ende des Griffs. Lebt die Figur noch, darf sie sich wieder bewegen
local function lass(p)
	local g = griff[p]
	if not g then
		return nil
	end
	griff[p] = nil
	p:SetAttribute("Griff", nil)
	local teil = g.figur.PrimaryPart
	if teil and p.Character == g.figur and not p:GetAttribute("Statue") and not p:GetAttribute("Versteckt") then
		teil.Anchored = false
	end
	return g
end
local function frei(p)
	if not griff[p] then
		return
	end
	-- Zuerst der Schutz: Daran erkennt der Bildschirm, dass man frei und nicht gefangen ist
	p:SetAttribute("Schutz", workspace:GetServerTimeNow() + cfg.Griff.Schutz)
	lass(p)
	umgebung.renne(p) -- volle Kraft und los
	Monster.benommen(cfg.Griff.Betaeubung, true)
end
-- Alan packt zu. Beim ersten Mal in jedem Leben bleibt Zeit, sich loszureißen.
-- weiter(): fängt wirklich. Liefert true, wenn der Fang erst einmal aufgeschoben ist
function M.faengt(p, grund, weiter)
	if griff[p] then
		return true
	elseif grund == "Welle" or verbraucht[p] or not wurzel() then
		return false
	end
	verbraucht[p] = true
	Halten.lass(p)
	-- So reißt auch der Druck auf „Rennen“ los und schaltet nicht nur auf Gehen um
	p:SetAttribute("Tempo", "Schritt")
	p:SetAttribute("Rennwunsch", false)
	local figur = p.Character
	figur.PrimaryPart.Anchored = true
	griff[p] = { figur = figur, bis = os.clock() + cfg.Griff.Zeit + cfg.Griff.Kulanz, weiter = weiter }
	p:SetAttribute("Griff", workspace:GetServerTimeNow() + cfg.Griff.Zeit)
	Monster.halte(os.clock() + cfg.Griff.Zeit + cfg.Griff.Kulanz + 0.2)
	return true
end
------------------------------------------------------------------ Anschluss an die Runde
function M.start(d)
	umgebung = d
	for _, modell in tags:GetTagged("Fallgitter") do
		local tor = { modell = modell, lagen = {}, hebel = {}, bereit = 0, breite = 8, unten = false }
		for i = 1, 3 do
			tor.lagen[i] = modell:FindFirstChild("Lage" .. i)
		end
		tor.lage = tor.lagen[1].CFrame * CFrame.new(0, -10.65, 0)
		for _, h in modell:GetChildren() do
			if h:HasTag("Fallhebel") then
				table.insert(tor.hebel, h)
				d.prompt(h, "Alan passt nicht durch", "Gitter runter!", function()
					ziehe(tor)
				end, cfg.Gitter.Weite)
			end
		end
		table.insert(gitter, tor)
	end
	for _, nabe in tags:GetTagged("Dampfventil") do
		local ventil = { nabe = nabe, bereit = 0 }
		table.insert(ventile, ventil)
		d.prompt(nabe, "Macht Alan benommen", "Dampf ablassen!", function()
			drehe(ventil)
		end, cfg.Dampf.Weite)
	end
	Monster.tore(gitter)
	-- Kracht ihm etwas auf den Kopf, lässt er los
	Monster.beiBenommen = function()
		for p in table.clone(griff) do
			frei(p)
		end
	end
end
function M.runde()
	phase = nil
	table.clear(verbraucht)
	M.schluss()
	sperren()
end
function M.schluss()
	alan = nil
	for p in table.clone(griff) do
		lass(p)
	end
	for _, tor in gitter do
		if tor.bis then
			tor.bis = nil
			setze(tor, false)
		end
		bereitAb(tor, 0)
	end
	for _, v in ventile do
		v.bis, v.bereit = nil, 0
		v.nabe:SetAttribute("DampfBis", nil)
		v.nabe:SetAttribute("BereitAb", nil)
	end
end
function M.schritt(_, beast, neuePhase)
	alan = beast
	if neuePhase ~= phase then
		phase = neuePhase
		sperren()
	end
	local jetzt = os.clock()
	for _, tor in gitter do
		if tor.bis and jetzt > tor.bis then
			tor.bis = nil
			setze(tor, false)
		end
	end
	local w = wurzel()
	for _, v in ventile do
		if v.bis and jetzt > v.bis then
			v.bis = nil
		elseif v.bis and w and Regeln.imDampf(v.nabe.CFrame, w.Position, cfg.Dampf.Radius) then
			if Monster.benommen(cfg.Dampf.Betaeubung) then
				v.bis = nil
			end
		end
	end
	for p, g in table.clone(griff) do
		if p.Character ~= g.figur or not w then
			lass(p) -- neue Figur, oder Alan ist gar nicht mehr da
		elseif jetzt >= g.bis then
			lass(p)
			g.weiter()
		end
	end
end
function M.zurueck(p)
	lass(p)
	verbraucht[p] = nil
end
-- Wirklich gefangen: Im nächsten Leben geht es wieder
function M.gefangen(p)
	lass(p)
	verbraucht[p] = nil
end
function M.weg(p)
	lass(p)
	verbraucht[p] = nil
end
-- Der Knopf „Losreißen“ oder einfach „Rennen“
function M.befehl(p, name)
	if name == "Losreissen" then
		frei(p)
		return true
	elseif name == "Rennen" and griff[p] then
		frei(p)
	end
	return false
end
return M
