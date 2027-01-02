-- Mit den bewegten Sichtkörpern aus dem echten Serverbau. Nur im Bereich der Fahrt,
-- Zylinder (Masten, Orgel) als umschließende Quader. Kein Ersatz für Roblox-Physik.
local r = require("@lune/roblox")
local V = r.Vector3.new
local M = {}
local function trifft(p, von, hin)
	local cf, halb = p.CFrame, p.Size / 2
	local a, d = cf:PointToObjectSpace(von), cf:VectorToObjectSpace(hin)
	local lo, hi = 0, 1
	for _, k in { "X", "Y", "Z" } do
		if math.abs(d[k]) < 0.00001 then
			if math.abs(a[k]) > halb[k] then
				return false
			end
		else
			local u, w = (-halb[k] - a[k]) / d[k], (halb[k] - a[k]) / d[k]
			lo, hi = math.max(lo, math.min(u, w)), math.min(hi, math.max(u, w))
			if lo > hi then
				return false
			end
		end
	end
	return true
end
function M.sicht(s)
	local teile = {}
	for _, p in s.karte:GetDescendants() do
		if
			p.Name == "Sicht"
			or p.Name == "Mittelachse"
			or p.Name == "Laternenmast"
			or p.Name == "Wegmast"
			or p.Name == "Pult"
		then
			table.insert(teile, p)
		end
	end
	s.welt.blockiert = function(von, hin, filter)
		for _, p in teile do
			if p.CanQuery and (p.CanCollide or not filter.RespectCanCollide) and trifft(p, von, hin) then
				return { Instance = p }
			end
		end
	end
end

function M.spiele(s, handy)
	local K = s.welt.lade("src/shared/Kirmes/Karussell")
	local anzahl = #s.leute
	local pult = V(0, 3, 19)
	local alt, zuletzt, zeit, vorher, post = 0, s.a("Beginn"), 0, s.hasan(), 0
	local aus, mitte = false, false
	local weg = { Weg = 0, Deckung = 0, Lampe = 0, Strom = 0, Rueckzug = 0 }
	local holen, abgabe, pausen, stille = false, false, 0, 0
	local letzterBlick, letzteTaste = {}, {}
	local warPause = false
	local pauseSeit, stand = 0, 0
	local nah, vorbei, still = false, 0, 0
	local start = s.a("Beginn")
	local function lauf(p, ziel)
		local ort = s.ort(p)
		local d = (ziel - ort) * V(1, 0, 1)
		if d.Magnitude > 0.4 then
			s.setze(p, ort + d.Unit * math.min(d.Magnitude, 0.03 * p.Character.Humanoid.WalkSpeed), d)
			return false
		end
		return true
	end
	local ziel = s.laufe(340, function()
		local t = s.welt.zeit - start
		local v = s.a("Viertel")
		if s.a("Phase") == "Ende" then
			return true
		end
		assert(v >= alt)
		if v ~= alt then
			print("Viertel", v, math.round(t * 10) / 10)
			alt = v
		end
		if s.a("Pause") then
			if not warPause then
				pausen += 1
				pauseSeit, stand = t, s.a("Stand")
			end
			assert(stand == s.a("Stand"))
			zuletzt = s.welt.zeit
		elseif warPause then
			assert(math.abs(t - pauseSeit - 10) < 0.1)
		end
		warPause = s.a("Pause")
		while post < #s.post do
			post += 1
			local g = s.post[post]
			if g.name == "Ton" then
				zuletzt = math.max(zuletzt, g.zeit)
			end
		end
		stille = math.max(stille, s.welt.zeit - zuletzt)
		if s.a("Dunkel") then
			assert(v == 3)
			aus = true
		elseif aus and not mitte then
			assert(math.abs((s.hasan() * V(1, 0, 1)).Magnitude - 9.75) < 0.05)
			mitte = true
		end
		if v == 3 and mitte and not s.a("Pause") then
			if s.hasan().Z > 7 and not nah then
				vorbei += 1
				nah = true
			end
			if s.hasan().Z < 0 then
				nah = false
			end
			if s.welt.workspace.Hasan:GetAttribute("Still") then
				still += 0.03
			end
		end
		local dist = ((s.hasan() - vorher) * V(1, 0, 1)).Magnitude
		if dist > 0.001 then
			local h = s.welt.workspace.Hasan
			assert(not h:GetAttribute("Still") or s.a("Dunkel"), "Schritt im Blick")
			vorher = s.hasan()
			local grund = h:GetAttribute("Grund")
			weg[grund] += dist
		end
		local fund = K.fundorte[s.a("Fund")]
		local traeger = s.a("Traeger")
		local arbeiter = if v >= 2 and anzahl > 1 then 2 else 1
		for i, p in s.leute do
			assert(
				not p:GetAttribute("Gefangen"),
				"Fang bei " .. t .. " mit " .. anzahl .. " Spielern, Stand " .. s.a("Stand")
			)
			local zielOrt = if i == arbeiter
				then pult
				else V(if i == 1 then -8 else (i == 2 and 8 or (i == 3 and -16 or 16)), 3, 17)
			if fund and i == arbeiter then
				if traeger == "" then
					holen = true
					zielOrt = fund
				else
					abgabe = true
				end
				-- Am Außenrand um die Messingschranke herum.
				if fund.Z < 0 then
					local ort = s.ort(p)
					local ecke = V(math.sign(fund.X) * 20, 3, 18)
					if (traeger == "" and math.abs(ort.X) < 19.5) or (traeger ~= "" and ort.Z < 17.5) then
						zielOrt = ecke
					end
				end
			end
			local da = lauf(p, zielOrt)
			local wache = i ~= arbeiter or t < 9 or (anzahl == 1 and (t % 4.1 < 0.80 or fund ~= nil))
			local hin = if wache then s.hasan() + V(0, 2, 0) else K.pult
			if t >= (letzterBlick[p] or 0) then
				s.hin(p, hin)
				letzterBlick[p] = t + 0.085
			end
			if handy then
				local auge = s.ort(p) + V(0, 1.5, 0)
				s.welt.workspace.CurrentCamera.CFrame = r.CFrame.lookAt(auge, hin)
			end
			if i == arbeiter and da and t >= (letzteTaste[p] or 0) then
				local was = p:GetAttribute("Aktion")
				if was == "Kurbeln" and wache then
					s.sage(p, "Los")
				elseif was ~= "" then
					s.sage(p, "Halten", was)
				end
				letzteTaste[p] = t + 0.16
			end
		end
		zeit = t
	end)
	local gut = weg.Weg + weg.Deckung
	local gesamt = gut + weg.Strom + weg.Lampe + weg.Rueckzug
	print(
		string.format(
			"%d Spieler %.2f s, Stille %.2f s, Weg %.1f Deckung %.1f Lampe %.1f Strom %.1f Rückzug %.1f = %.1f %%",
			anzahl,
			zeit,
			stille,
			weg.Weg,
			weg.Deckung,
			weg.Lampe,
			weg.Strom,
			weg.Rueckzug,
			100 * gut / gesamt
		)
	)
	assert(ziel and s.a("Gut") and s.a("Stand") == 1 and aus and mitte, "Fahrt hängt " .. s.a("Stand"))
	assert(holen and abgabe and pausen == 4 and stille <= 15)
	assert(zeit >= 240 and zeit <= 300)
	print(string.format("Am Pult %d-mal, sichtbar %.1f s", vorbei, still))
	assert(gut >= gesamt / 2 and vorbei >= 3 and still > 1)
end
return M
