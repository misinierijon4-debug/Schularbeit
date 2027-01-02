-- Bälle: Sie liegen auf der ganzen Kirmes. Man trägt höchstens zwei, legt sie in den Korb der Wurfbude oder wirft sie auf Hasan.
-- Ein geworfener Ball ist nicht weg, er bleibt dort liegen, wo er hinfällt.
local J = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Jagd)
local B = J.BALL
local V = Vector3.new
local flach = V(1, 0, 1)
local M = {
	-- In jeder Ecke ein paar, damit man überall einmal hinkommt: { x, z }
	PLAETZE = {
		{ -50, -30 }, -- Geisterbahn
		{ -60, 6 },
		{ -76, -4 },
		{ 50, -12 }, -- Spiegelkabinett
		{ 62, -30 },
		{ 76, -18 },
		{ -40, 46 }, -- Autoscooter
		{ -62, 31 },
		{ -58, 58 },
		{ -78, 50 },
		{ 74, 40 }, -- Budengasse
		{ 36, 47 },
		{ -14, -60 }, -- Riesenrad
		{ 14, -44 },
		{ 46, -60 }, -- Zelt
		{ 58, -72 },
		{ -66, -50 }, -- Wagenburg
		{ -46, -72 },
		{ -24, 4 }, -- Platz
		{ 24, -30 },
		{ 2, -26 },
	},
}
local farben = { Color3.fromRGB(214, 48, 40), Color3.fromRGB(238, 226, 196), Color3.fromRGB(226, 164, 48) }

-- o: eltern, netz, zufall(a, b), jetzt(), sende, ton, laerm(ort), hasan() -> Ort seiner Mitte oder nil, treffer(ort, p) -> bool
function M.neu(o)
	local api, liegt, fliegt = {}, {}, {}
	local hand, wurf = {}, {}
	local nummer = 0

	local function lege(ort)
		nummer += 1
		local ball = Instance.new("Part")
		ball.Name, ball.Shape, ball.Size = "Ball", Enum.PartType.Ball, V(1.15, 1.15, 1.15)
		ball.Anchored, ball.CanCollide, ball.CanTouch, ball.CanQuery = true, false, false, false
		ball.Color, ball.Material = farben[nummer % #farben + 1], Enum.Material.Neon
		ball.CFrame = CFrame.new(ort.X, 0.95, ort.Z)
		local licht = Instance.new("PointLight")
		licht.Color, licht.Range, licht.Brightness, licht.Shadows = Color3.fromRGB(255, 190, 110), 12, 1.3, false
		licht.Parent = ball
		ball.Parent = o.eltern
		table.insert(liegt, { ort = V(ort.X, 0, ort.Z), teil = ball })
	end
	local function setze(p, n)
		hand[p] = n
		p:SetAttribute("Baelle", n)
	end
	function api.hat(p)
		return hand[p] or 0
	end
	function api.gib(p, n)
		setze(p, math.clamp(api.hat(p) + n, 0, B.tragen + 1))
	end
	-- Wer gefangen wird oder geht, lässt seine Bälle fallen
	function api.verliere(p, ort)
		for i = 1, api.hat(p) do
			local q = ort and o.netz.nah(ort + V(i * 2 - 3, 0, 1.5))
			if q then
				lege(q)
			end
		end
		setze(p, 0)
	end
	-- So viele sollen mindestens herumliegen. Neue kommen dort, wo gerade niemand ist
	function api.fuelle(ziel, leute)
		while #liegt < ziel do
			local bester, wert
			for _, x in M.PLAETZE do
				local ort = V(x[1], 0, x[2])
				local nah = 60
				for _, l in liegt do
					nah = math.min(nah, (l.ort - ort).Magnitude)
				end
				local weit = 60
				for _, q in leute do
					weit = math.min(weit, ((q - ort) * flach).Magnitude)
				end
				if nah > 8 and weit > 14 then
					local w = nah + math.min(weit, 40) * 0.5 + o.zufall(0, 45)
					if not wert or w > wert then
						bester, wert = ort, w
					end
				end
			end
			if not bester then
				return
			end
			lege(o.netz.nah(bester) or bester)
		end
	end
	local function naechster(ort)
		local nr, weit = nil, B.nah
		for i, l in liegt do
			local d = ((l.ort - ort) * flach).Magnitude
			if d < weit then
				nr, weit = i, d
			end
		end
		return nr
	end
	function api.greifbar(p, ort)
		return api.hat(p) < B.tragen and naechster(ort) ~= nil
	end
	function api.nimm(p, ort)
		local nr = api.greifbar(p, ort) and naechster(ort)
		if not nr then
			return false
		end
		liegt[nr].teil:Destroy()
		table.remove(liegt, nr)
		setze(p, api.hat(p) + 1)
		o.ton("Ballnahme", ort)
		return true
	end
	function api.orte()
		local liste = {}
		for _, l in liegt do
			table.insert(liste, l.ort)
		end
		return liste
	end

	function api.wirf(p, kopf, blick, richtung)
		local t = o.jetzt()
		if api.hat(p) < 1 or t - (wurf[p] or -9) < B.pause or typeof(richtung) ~= "Vector3" then
			return false
		end
		-- „Keine Zahl“ macht jeden Vergleich falsch
		if not (math.abs(richtung.Magnitude - 1) < 0.05) then
			return false
		end
		if (richtung * flach).Magnitude > 0.2 and (richtung * flach).Unit:Dot((blick * flach).Unit) < 0.2 then
			return false
		end
		wurf[p] = t
		setze(p, api.hat(p) - 1)
		local tempo = richtung.Unit * B.tempo + V(0, B.bogen, 0)
		local function ort(z)
			return kopf + tempo * z - V(0, B.schwere * z * z / 2, 0)
		end
		-- Wo schlägt er auf? Wände zählen, der Boden auch
		local dauer, alt = 0, kopf
		while dauer < 3 do
			dauer += 0.05
			local neu = ort(dauer)
			if neu.Y < 0.6 then
				break
			end
			local weit = o.netz.strahl(alt, neu - alt)
			if weit < 1 then
				dauer -= 0.05 * (1 - weit)
				break
			end
			alt = neu
		end
		table.insert(fliegt, { p = p, seit = t, geprueft = 0, dauer = dauer, ort = ort })
		o.sende("Flug", { von = kopf, tempo = tempo, schwere = B.schwere, dauer = dauer, wer = p.Name })
		return true
	end
	function api.schritt()
		local t = o.jetzt()
		for i = #fliegt, 1, -1 do
			local f = fliegt[i]
			local bis = math.min(t - f.seit, f.dauer)
			local mitte, fertig = o.hasan(), false
			-- Auch der Weg seit dem letzten Mal zählt, damit er nicht durch Hasan hindurchfliegt
			while f.geprueft < bis and not fertig do
				f.geprueft = math.min(bis, f.geprueft + 0.03)
				local q = f.ort(f.geprueft)
				local d = mitte and q - mitte
				if d and (d * flach).Magnitude < B.treffer * 0.75 and math.abs(d.Y) < B.treffer * 1.3 then
					fertig = o.treffer(q, f.p)
				end
			end
			if fertig or f.geprueft >= f.dauer then
				table.remove(fliegt, i)
				local ende = f.ort(f.geprueft)
				local platz = o.netz.nah(ende)
				if platz then
					lege(platz)
				end
				if not fertig then
					o.ton("Aufprall", ende)
					o.laerm(ende * flach)
				end
			end
		end
	end
	function api.ende()
		for _, l in liegt do
			l.teil:Destroy()
		end
		liegt, fliegt = {}, {}
		for p in hand do
			if p.Parent then
				p:SetAttribute("Baelle", 0)
			end
		end
		hand = {}
	end
	return api
end

return M
