-- Ein nachgebautes Handy auf der Attrappe des fertigen Spiels: Bildschirm, Finger, Kamera.
-- Speichert den Bildschirm als Liste, daraus macht karte/kunststunde/bildschirm.py ein Bild.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local r = require("@lune/roblox")
local attrappe = require("../attrappe")
local M = {}

function M.signal(welt)
	local s = { hoerer = {} }
	function s.Connect(_, f)
		table.insert(s.hoerer, f)
		return {
			Disconnect = function()
				table.remove(s.hoerer, table.find(s.hoerer, f))
			end,
		}
	end
	function s.feuere(...)
		for _, f in table.clone(s.hoerer) do
			welt.task.spawn(f, ...)
		end
	end
	return s
end

function M.neu(sprache, welt)
	welt = welt or attrappe.neu()
	local h = { welt = welt, breit = 844, hoch = 390 }
	welt.dienste.UserInputService.InputChanged = M.signal(welt)
	welt.workspace.CurrentCamera = welt.neu("Camera", { CFrame = r.CFrame.new(-48, 4.5, 10), FieldOfView = 70 })
	h.gui = welt.neu("PlayerGui")
	h.gui.Parent = welt.workspace
	welt.lade("src/shared/Sprache").aktuell = sprache

	-- Rechnet die Maße aller Bildschirmteile aus wie Roblox (ohne Drehung der Eltern)
	local function masse(o, x, y, b, hoch)
		if o.ClassName == "ScreenGui" then
			if o.ScreenInsets == (r.Enum :: any).ScreenInsets.DeviceSafeInsets then
				x, b = x + 47, b - 94 -- Platz für die Kamerakerbe
			end
		elseif o.Size and typeof(o.Size) == "UDim2" then
			local g, p, a = o.Size, o.Position or r.UDim2.new(), o.AnchorPoint or r.Vector2.zero
			local nb, nh = g.X.Scale * b + g.X.Offset, g.Y.Scale * hoch + g.Y.Offset
			x = x + p.X.Scale * b + p.X.Offset - a.X * nb
			y = y + p.Y.Scale * hoch + p.Y.Offset - a.Y * nh
			b, hoch = nb, nh
		end
		o.werte.AbsolutePosition, o.werte.AbsoluteSize = r.Vector2.new(x, y), r.Vector2.new(b, hoch)
		for _, kind in o:GetChildren() do
			masse(kind, x, y, b, hoch)
		end
	end
	function h.groesse(b, hoch)
		h.breit, h.hoch = b or h.breit, hoch or h.hoch
		for _, g in h.gui:GetChildren() do
			masse(g, 0, 0, h.breit, h.hoch)
		end
	end
	-- Ein Finger fährt die Punkte ab
	function h.finger(flaeche, punkte)
		local eingabe =
			{ UserInputType = r.Enum.UserInputType.Touch, Position = r.Vector3.new(punkte[1][1], punkte[1][2], 0) }
		flaeche.InputBegan.feuere(eingabe)
		for _, p in punkte do
			eingabe.Position = r.Vector3.new(p[1], p[2], 0)
			welt.dienste.UserInputService.InputChanged.feuere(eingabe)
		end
		welt.dienste.UserInputService.InputEnded.feuere(eingabe)
	end
	-- Auch ein sichtbarer Knopf ist weg, wenn einer seiner Rahmen ausgeblendet ist
	local function zuSehen(o, gui)
		while o and o ~= gui do
			if o.Visible == false then
				return false
			end
			o = o.Parent
		end
		return true
	end
	-- Knöpfe sind groß genug für Daumen, liegen auf dem Bildschirm und überdecken sich nicht
	function h.pruefeKnoepfe(gui)
		for _, masze in { { 844, 390 }, { 667, 375 }, { 1180, 820 } } do
			h.groesse(masze[1], masze[2])
			local liste = {}
			for _, o in gui:GetDescendants() do
				if o.ClassName == "TextButton" and zuSehen(o, gui) then
					local p, g = o.AbsolutePosition, o.AbsoluteSize
					assert(g.X >= 44 and g.Y >= 44, o.Name .. " ist zu klein")
					assert(
						p.X >= 0 and p.Y >= 0 and p.X + g.X <= h.breit and p.Y + g.Y <= h.hoch,
						o.Name .. " ragt hinaus"
					)
					-- Links oben sitzen die Knöpfe von Roblox (Menü, Chat, Mikrofon)
					assert(p.X > 300 or p.Y >= 58, o.Name .. " liegt unter den Knöpfen von Roblox")
					for _, q in liste do
						local a, b = q.AbsolutePosition, q.AbsoluteSize
						assert(
							p.X >= a.X + b.X or a.X >= p.X + g.X or p.Y >= a.Y + b.Y or a.Y >= p.Y + g.Y,
							`{o.Name} liegt auf {q.Name}`
						)
					end
					table.insert(liste, o)
				end
			end
		end
		h.groesse(844, 390)
	end
	function h.speichere(datei)
		h.groesse()
		local aus = {}
		local function geh(o)
			if o.ClassName == "ScreenGui" and not o.Enabled or o.Visible == false then
				return
			end
			if o.ClassName ~= "ScreenGui" and typeof(o.Size) == "UDim2" then
				local ecke, rand
				for _, kind in o:GetChildren() do
					if kind.ClassName == "UICorner" then
						ecke = { kind.CornerRadius.Scale, kind.CornerRadius.Offset }
					elseif kind.ClassName == "UIStroke" and kind.Enabled then
						rand = { dick = kind.Thickness, farbe = { kind.Color.R, kind.Color.G, kind.Color.B } }
					end
				end
				local c = o.BackgroundColor3
				local v = {
					x = o.AbsolutePosition.X,
					y = o.AbsolutePosition.Y,
					b = o.AbsoluteSize.X,
					h = o.AbsoluteSize.Y,
					dreh = o.Rotation,
					farbe = { c.R, c.G, c.B },
					durch = o.BackgroundTransparency,
					ecke = ecke,
					rand = rand,
				}
				if string.find(o.ClassName, "^Text") and o.Text ~= "" then
					local f = o.TextColor3
					v.text, v.schrift, v.textfarbe, v.textdurch =
						o.Text, o.TextSize, { f.R, f.G, f.B }, o.TextTransparency
				end
				table.insert(aus, v)
			end
			for _, kind in o:GetChildren() do
				geh(kind)
			end
		end
		local guis = h.gui:GetChildren()
		table.sort(guis, function(a, b)
			return (a.DisplayOrder or 0) < (b.DisplayOrder or 0)
		end)
		for _, g in guis do
			geh(g)
		end
		fs.writeFile(datei, serde.encode("json", { breit = h.breit, hoch = h.hoch, teile = aus }))
	end
	return h
end
return M
