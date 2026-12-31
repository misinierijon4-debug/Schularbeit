-- Luft anhalten im Spind: Knopf, Bild und Ton. Ob Alan einen hört, entscheidet server/Luft.luau.
local input = game:GetService("UserInputService")
local binding = game:GetService("ContextActionService")
local service = game:GetService("SoundService")
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local M = {}
function M.neu(k)
	local api = {}
	local me, anzeige = k.me, k.anzeige
	local vorrat = k.cfg.Luft.Vorrat
	local lauscht, haelt, luft = false, false, vorrat
	local finger, blick, naechsterSchlag = nil, nil, 0
	local filter = {}

	local function halte(an)
		if an == haelt or (an and (not lauscht or luft <= 0)) then
			return
		end
		haelt = an
		k.remote:FireServer("Luft", an)
		if Geraeusch.hat("LuftEin") then
			Geraeusch.spiele(an and "LuftEin" or "LuftAus", nil, 0.9)
		else
			Geraeusch.spiele("Luft", nil, an and 0.35 or 0.5, an and 2.4 or 1.5, nil, an and 0.35 or 0.8)
		end
		-- Die Welt klingt dumpf, solange man die Luft anhält
		for _, f in filter do
			f:Destroy()
		end
		table.clear(filter)
		if an then
			for _, name in { "Nachtschicht", "ChocoAlan", "Musik" } do
				local gruppe = service:FindFirstChild(name)
				if gruppe then
					local f = Instance.new("EqualizerSoundEffect")
					f.HighGain = -26
					f.MidGain = -9
					f.LowGain = 2
					f.Parent = gruppe
					table.insert(filter, f)
				end
			end
		end
	end
	anzeige.luftknopf(function(eingabe)
		finger = eingabe
		halte(true)
	end)
	-- Loslassen zählt überall auf dem Bildschirm, auch wenn der Daumen verrutscht ist
	input.InputEnded:Connect(function(eingabe)
		if finger and eingabe == finger then
			finger = nil
			halte(false)
		end
	end)
	local function taste(_, zustand)
		halte(zustand == Enum.UserInputState.Begin)
		return Enum.ContextActionResult.Sink
	end
	local function wechsel()
		lauscht = me:GetAttribute("Lauscht") == true
		if lauscht then
			luft = vorrat
			finger = nil
			anzeige.warne(k.t(k.touch and "Halt die Luft an!" or "Leertaste halten: Luft anhalten!"), 6, true)
			binding:BindAction("Luft", taste, false, Enum.KeyCode.Space)
		else
			local geschafft = haelt and me:GetAttribute("Versteckt") and not me:GetAttribute("Statue")
			halte(false)
			binding:UnbindAction("Luft")
			anzeige.still()
			if geschafft then
				anzeige.warne(k.t("Er geht weiter ..."), 2)
			end
		end
	end
	me:GetAttributeChangedSignal("Lauscht"):Connect(wechsel)

	function api.schritt(dt, kamera)
		if haelt then
			luft = math.max(0, luft - dt)
			if luft == 0 then
				halte(false)
			end
		end
		local leer = 1 - luft / vorrat
		anzeige.luft(lauscht, luft / vorrat, haelt)
		anzeige.rand("Luft", haelt and 0.45 + 0.55 * leer or lauscht and 0.35 or 0)
		-- Der eigene Puls wird schneller, je knapper die Luft wird
		local jetzt = os.clock()
		if haelt and jetzt > naechsterSchlag then
			naechsterSchlag = jetzt + 0.75 - 0.4 * leer
			Geraeusch.spiele("Herzschlag", nil, 0.5 + 0.5 * leer, 1.1 + 0.3 * leer)
		end
		-- Der Blick verengt sich
		if haelt or blick then
			blick = blick or kamera.FieldOfView
			local ziel = haelt and blick - 6 - 8 * leer or blick
			kamera.FieldOfView += (ziel - kamera.FieldOfView) * (1 - math.exp(-6 * dt))
			if not haelt and math.abs(kamera.FieldOfView - blick) < 0.1 then
				kamera.FieldOfView = blick
				blick = nil
			end
		end
	end
	return api
end
return M
