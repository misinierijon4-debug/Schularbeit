-- Wie die Grusel-Regie des Servers auf diesem Handy aussieht und klingt. Wann etwas kommt, entscheidet src/server/Kirmes/Grusel.luau.
-- Kein Blut, kein Bild über den ganzen Schirm: Alles passiert in der Welt und ist nach zwei, drei Sekunden vorbei.
local Client = script.Parent.Parent
local Geraeusch = require(Client:WaitForChild("Geraeusch"))
local flach = Vector3.new(1, 0, 1)
local HOLZ = Color3.fromRGB(196, 150, 98)
local SCHWARZ = Color3.fromRGB(20, 12, 8)
local GLUT = Color3.fromRGB(255, 60, 40)
local M = {}

-- o: karte, ordner, teil(...), masken, lichter: { licht, ort, aus }
function M.neu(o)
	local api = {}
	local laufend = {} -- Funktionen(dt) -> true, solange sie weitergehen
	local function auge()
		return workspace.CurrentCamera.CFrame
	end
	local function spur(f)
		local t = 0
		table.insert(laufend, function(dt)
			t += dt
			return f(t)
		end)
	end
	-- Hasans Gesicht als Holzmaske. Ergebnis: setze(cf), weg()
	local function holzmaske()
		local teile = {}
		local function dazu(name, groesse, farbe, cf, stoff, ball)
			local p = o.teil(o.ordner, name, groesse, farbe, stoff or Enum.Material.Wood)
			if ball then
				p.Shape = Enum.PartType.Ball
			end
			table.insert(teile, { p, cf })
			return p
		end
		dazu("Maske", Vector3.one * 2, HOLZ, CFrame.new(), nil, true)
		for _, x in { -0.4, 0.4 } do
			dazu("Maskenloch", Vector3.one * 0.5, SCHWARZ, CFrame.new(x, 0.28, -0.78), nil, true)
			dazu("Maskenblick", Vector3.one * 0.16, GLUT, CFrame.new(x, 0.28, -1.0), Enum.Material.Neon, true)
			dazu(
				"Maskenmund",
				Vector3.new(0.5, 0.2, 0.3),
				SCHWARZ,
				CFrame.new(x * 0.62, -0.38, -0.84) * CFrame.Angles(0, 0, x < 0 and -0.35 or 0.35)
			)
		end
		local schein = Instance.new("PointLight")
		schein.Range, schein.Brightness, schein.Color = 8, 1.1, Color3.fromRGB(255, 170, 110)
		schein.Parent = teile[3][1]
		return function(cf)
			for _, t in teile do
				t[1].CFrame = cf * t[2]
			end
		end, function()
			for _, t in teile do
				t[1]:Destroy()
			end
		end
	end
	local function dunkel(l, an)
		l.licht.Enabled = not an and not l.aus
		l.spuk = an or nil
	end
	local function flackern(dauer)
		spur(function(t)
			local aus = t < dauer and math.noise(t * 9, 0.5) > -0.05
			for _, l in o.lichter do
				dunkel(l, aus)
			end
			return t < dauer
		end)
	end

	local art = {}
	------------------------------------------------------------------ 1. Etwas stimmt nicht
	-- Alle Pappfiguren der Gasse haben sich zu dir gedreht
	function art.Koepfe()
		for _, nr in { 14, 13, 16 } do
			local f = o.karte:FindFirstChild("Pappfigur_" .. nr, true)
			if f then
				local alt = f:GetPivot()
				local hin = (auge().Position - alt.Position) * flach
				if hin.Magnitude > 1 then
					local fuss = f:FindFirstChild("Standfuss")
					local steht = fuss and fuss.CFrame or alt
					local dreh = CFrame.lookAt(steht.Position, steht.Position + hin)
						* (steht - steht.Position):Inverse()
					f:PivotTo(dreh * CFrame.new(-steht.Position) * alt)
					local neu = f:GetPivot()
					spur(function(t)
						if t < 9 then
							return true
						end
						-- Hat der Server sie inzwischen versetzt, bleibt sie dort
						if (f:GetPivot().Position - neu.Position).Magnitude < 0.1 then
							f:PivotTo(alt)
						end
						return false
					end)
				end
				Geraeusch.spiele("Statue", alt.Position, 0.5, 0.7, 50, 1.5)
			end
		end
	end
	function art.Lampen()
		flackern(2.4)
		Geraeusch.spiele("Schalter", nil, 0.3, 0.4, nil, 2)
	end
	function art.Kichern()
		local cf = auge()
		Geraeusch.spiele("Kichern1", cf.Position - cf.LookVector * flach * 9, 0.8, 0.75, 60)
	end
	-- Holzschuhe gehen hinter dir her und bleiben stehen
	function art.Schritte()
		local nr = 0
		spur(function(t)
			if t > nr * 0.55 then
				nr += 1
				local cf = auge()
				local ort = cf.Position - (cf.LookVector * flach).Unit * (17 - nr * 2)
				Geraeusch.spiele("Schritt" .. (nr % 4 + 1), ort, 0.9, 1.1, 50)
			end
			return nr < 6
		end)
	end

	------------------------------------------------------------------ 2. Er ist nah
	function art.Auftritt()
		flackern(0.9)
		Geraeusch.spiele("Kichern2", Vector3.new(54, 5, 40), 0.4, 0.55, 120)
	end

	------------------------------------------------------------------ 3. Der Schreck. Jeder sieht ihn bei sich
	-- Aus der nächsten Bude in Blickrichtung schießt eine Maske hoch
	function art.Bude()
		local cf = auge()
		local bestes, wert
		for _, x in { 42, 58, 74 } do
			for _, z in { 29, 51 } do
				local hin = (Vector3.new(x, cf.Position.Y, z) - cf.Position) * flach
				local w = hin.Unit:Dot((cf.LookVector * flach).Unit) * 30 - hin.Magnitude * 0.5
				if not wert or w > wert then
					bestes, wert = Vector3.new(x, 0, z), w
				end
			end
		end
		local setze, weg = holzmaske()
		Geraeusch.spiele("Aufprall", bestes, 0.9, 0.6, 90, 2)
		Geraeusch.spiele("Schreck", bestes, 0.8, 1.1, 90)
		spur(function(t)
			local hoch = math.min(1, t / 0.14) * (1 - math.clamp((t - 1.1) / 0.3, 0, 1))
			local ort = bestes + Vector3.new(0, 1 + 4.4 * hoch, 0)
			local zu = auge().Position
			setze(CFrame.lookAt(ort, Vector3.new(zu.X, ort.Y, zu.Z)) * CFrame.Angles(0, 0, 0.14 * math.sin(t * 30)))
			if t > 1.4 then
				weg()
				return false
			end
			return true
		end)
	end
	-- Lampe für Lampe geht aus, immer näher, dann lacht es hinter dir
	function art.Ring()
		local hier = auge().Position
		local liste = {}
		for _, l in o.lichter do
			local d = ((l.ort - hier) * flach).Magnitude
			if d < 60 then
				table.insert(liste, { l, 0.25 * math.floor((60 - d) / 8) })
			end
		end
		local gelacht = false
		spur(function(t)
			for _, x in liste do
				dunkel(x[1], t >= x[2] and t < 3.4)
			end
			if t > 2 and not gelacht then
				gelacht = true
				local cf = auge()
				Geraeusch.spiele("Kichern3", cf.Position - cf.LookVector * flach * 3, 1, 0.8, 40)
			end
			return t < 3.4
		end)
		Geraeusch.spiele("Schalter", nil, 0.5, 0.5, nil, 2)
	end
	-- Alle Masken der Schießbude reißen die Augen auf und lachen
	function art.Masken()
		Geraeusch.spiele("Kichern3", Vector3.new(58, 5, 25), 1, 0.65, 120)
		Geraeusch.spiele("Schreck", Vector3.new(58, 5, 25), 0.6, 0.8, 120)
		spur(function(t)
			local an = t < 2
			for _, m in o.masken do
				for _, a in m.augen do
					a.Color = an and GLUT or Color3.fromRGB(240, 185, 90)
				end
				m.spuk = an
			end
			return an
		end)
	end
	-- Eine Maske fällt an Fäden genau vor dich, schaut dich an und wird wieder hochgezogen
	function art.Gesicht()
		local cf = auge()
		local vor = (cf.LookVector * flach).Unit * 5.5
		local ort = cf.Position + vor
		local setze, weg = holzmaske()
		local faden = o.teil(o.ordner, "Faden", Vector3.new(0.05, 12, 0.05), Color3.fromRGB(226, 208, 168))
		Geraeusch.spiele("Schreck", ort, 0.9, 1, 60)
		spur(function(t)
			local hoch = t < 0.18 and 9 * (1 - t / 0.18)
				or t > 1.3 and 14 * (t - 1.3)
				or 0.25 * math.sin(t * 22) * math.exp(-t * 3)
			ort = auge().Position + vor -- läuft man weiter, bleibt sie auf Abstand
			local hier = ort + Vector3.new(0.3 * math.sin(t * 5), hoch, 0)
			setze(CFrame.lookAt(hier, hier - vor) * CFrame.Angles(0, 0, 0.2 * math.sin(t * 6)))
			faden.CFrame = CFrame.new(hier + Vector3.new(0, 7, 0))
			if t > 2.1 then
				weg()
				faden:Destroy()
				return false
			end
			return true
		end)
	end

	function api.zeige(name)
		if art[name] then
			art[name]()
		end
	end
	function api.schritt(dt)
		for i = #laufend, 1, -1 do
			if not laufend[i](dt) then
				table.remove(laufend, i)
			end
		end
	end
	return api
end

return M
