-- Schreibt Bildschirm und Umgebung des nachgebauten Handys als Liste. karte/kirmes/schirm.py macht daraus ein Bild.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local M = {}

local function wert(v)
	local art = typeof(v)
	if art == "UDim2" then
		return { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset }
	elseif art == "UDim" then
		return { v.Scale, v.Offset }
	elseif art == "Vector2" then
		return { v.X, v.Y }
	elseif art == "Vector3" then
		return { v.X, v.Y, v.Z }
	elseif art == "Color3" then
		return { v.R, v.G, v.B }
	elseif art == "CFrame" then
		return { v:GetComponents() }
	elseif art == "EnumItem" then
		return v.Name
	elseif art == "string" or art == "boolean" or art == "number" then
		return v
	end
	return nil
end
local FELDER = {
	"ClassName",
	"Name",
	"Position",
	"Size",
	"AnchorPoint",
	"BackgroundColor3",
	"BackgroundTransparency",
	"Rotation",
	"ZIndex",
	"DisplayOrder",
	"Text",
	"TextSize",
	"TextScaled",
	"TextColor3",
	"TextTransparency",
	"TextStrokeTransparency",
	"TextWrapped",
	"TextXAlignment",
	"TextYAlignment",
	"Font",
	"Image",
	"ImageRectOffset",
	"ImageColor3",
	"ImageTransparency",
	"CornerRadius",
	"Color",
	"Thickness",
	"Transparency",
	"MaxTextSize",
	"MinTextSize",
	"MinSize",
	"MaxSize",
	"GroupTransparency",
	"SizeConstraint",
	"AutomaticSize",
	"ScreenInsets",
}
local function gui(o)
	local x = { kinder = {} }
	for _, f in FELDER do
		x[f] = wert(o[f])
	end
	for _, kind in o:GetChildren() do
		if kind.Visible ~= false and kind.Enabled ~= false then
			table.insert(x.kinder, gui(kind))
		end
	end
	return x
end

function M.speichere(s, datei)
	local kamera = s.welt.workspace.CurrentCamera
	local aus = { gui = {}, teile = {}, lichter = {}, kamera = wert(kamera.CFrame), winkel = kamera.FieldOfView }
	for _, g in s.h.gui:GetChildren() do
		if g.Enabled ~= false then
			table.insert(aus.gui, gui(g))
		end
	end
	-- Bilder auf Flächen der Welt (Glücksrad, Bildtafeln)
	aus.flaechen = {}
	local auge = kamera.CFrame.Position
	for _, o in s.welt.workspace:GetDescendants() do
		if o.ClassName == "SurfaceGui" and o.Name == "Bild" and (o.Parent.Position - auge).Magnitude < 40 then
			local x = gui(o)
			x.ort, x.mass, x.feld = wert(o.Parent.CFrame), wert(o.Parent.Size), wert(o.CanvasSize)
			table.insert(aus.flaechen, x)
		end
		if o:IsA("BasePart") and o.Transparency < 0.95 and (o.Position - auge).Magnitude < 110 then
			table.insert(aus.teile, {
				ort = wert(o.CFrame),
				mass = wert(o.Size),
				farbe = wert(o.Color),
				neon = o.Material and o.Material.Name == "Neon",
				form = o.Shape and o.Shape.Name,
				name = o.Name,
			})
		elseif o.ClassName == "PointLight" and o.Enabled and o.Parent.CFrame then
			local ort = o.Parent.Position
			if (ort - auge).Magnitude < 60 then
				table.insert(
					aus.lichter,
					{ ort = wert(ort), farbe = wert(o.Color), weite = o.Range, hell = o.Brightness }
				)
			end
		end
	end
	local lampe = s.welt.workspace.KirmesHandy.Taschenlampe.Kegel
	aus.lampe = lampe.Enabled ~= false
	fs.writeFile(datei, serde.encode("json", aus))
end
return M
