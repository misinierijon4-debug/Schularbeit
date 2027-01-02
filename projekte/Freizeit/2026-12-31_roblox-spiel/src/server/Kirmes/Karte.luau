-- Die schwarze Karte. Wer sie hat, den jagt Hasan. Dafür öffnet sie seine Türen, und wer sie behält,
-- bis sie verbrannt ist, bekommt einen Ball. Zu zweit gibt man sie weiter, allein steckt man sie einer Pappfigur zu.
local J = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Jagd)
local K = J.KARTE
local flach = Vector3.new(1, 0, 1)
local M = {}

-- o: zufall(a, b), jetzt(), setze(name, wert), sende, figuren: { { nr, ort, teil } }
--    neu(p): Hasan kommt, umgelenkt(p), gelockt(ort), weg(): Ruhe, belohne(p)
function M.neu(o)
	local api = { bei = nil :: any }
	local seit, sperre, letzter, zahl, allein = 0, 0, nil, 0, false
	local naechste = math.huge
	local benutzt = {}

	-- Die Nacht beginnt jetzt
	function api.stelle(t)
		naechste = t + o.zufall(K.erste[1], K.erste[2])
	end
	local function gib(p)
		if api.bei then
			api.bei:SetAttribute("Karte", false)
		end
		api.bei = p
		o.setze("KarteBei", p and p.Name or "")
		if p then
			p:SetAttribute("Karte", true)
			p:SetAttribute("KarteSperre", sperre)
		end
	end
	local function schluss(art, wer)
		letzter = api.bei or letzter
		gib(nil)
		naechste = o.jetzt() + o.zufall(K.pause[1], K.pause[2]) * (allein and K.pauseAllein or 1)
		o.sende("Karte", { art = art, wer = wer })
	end
	-- leute: { p, ort, frei } (frei: nicht gefangen, nicht versteckt, nicht draußen)
	function api.schritt(leute, darf)
		local t = o.jetzt()
		allein = #leute == 1
		if api.bei then
			if t - seit >= K.dauer then
				local p = api.bei
				schluss("verbrannt", p.Name)
				o.belohne(p)
				o.weg()
			end
			return
		end
		if not darf or t < naechste then
			return
		end
		local wahl = {}
		for _, s in leute do
			if s.frei and (s.p ~= letzter or #leute == 1) then
				table.insert(wahl, s.p)
			end
		end
		if #wahl == 0 then
			naechste = t + 2
			return
		end
		zahl += 1
		seit, sperre = t, t + 2.5
		o.setze("KarteSeit", t)
		gib(wahl[math.clamp(math.floor(o.zufall(1, #wahl + 0.999)), 1, #wahl)])
		o.sende("Karte", { art = "neu", wer = api.bei.Name, nr = zahl })
		o.neu(api.bei, zahl)
	end
	function api.rest()
		return api.bei and math.max(0, K.dauer - (o.jetzt() - seit)) or 0
	end
	-- An wen könnte er sie jetzt geben? Ein Mitspieler geht vor, sonst eine Pappfigur, die noch keine hatte
	local function ziel(s, leute)
		if api.bei ~= s.p or o.jetzt() < sperre then
			return nil
		end
		local bester, weit = nil, K.nah
		local helfer = 0
		for _, q in leute do
			if q.p ~= s.p and q.frei then
				helfer += 1
				local d = ((q.ort - s.ort) * flach).Magnitude
				if d < weit then
					bester, weit = q, d
				end
			end
		end
		if bester or helfer > 0 then
			return bester
		end
		for _, f in o.figuren do
			local d = ((f.ort - s.ort) * flach).Magnitude
			if not benutzt[f] and d < weit then
				bester, weit = f, d
			end
		end
		return bester
	end
	function api.kann(s, leute)
		return ziel(s, leute) ~= nil
	end
	function api.weiter(s, leute)
		local z = ziel(s, leute)
		if not z then
			return false
		end
		if z.p then
			sperre = o.jetzt() + K.sperre
			gib(z.p)
			o.sende("Karte", { art = "gegeben", wer = z.p.Name, von = s.p.Name })
			o.umgelenkt(z.p)
		else
			benutzt[z] = true
			schluss("figur", s.p.Name)
			o.gelockt(z)
		end
		return true
	end
	-- Nach einem gewonnenen Chip will er sofort Revanche
	function api.bald(sekunden)
		naechste = math.min(naechste, o.jetzt() + sekunden)
	end
	-- Gefangen, weggegangen oder die Jagd ist vorbei
	function api.verliere(p)
		if api.bei and (not p or api.bei == p) then
			schluss("weg", api.bei.Name)
		end
	end
	function api.ende()
		gib(nil)
	end
	o.setze("KarteBei", "")
	return api
end

return M
