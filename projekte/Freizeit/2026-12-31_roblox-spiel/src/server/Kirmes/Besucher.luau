-- Die sechs Besucher im Einzelspiel: Pappgäste aus der Karte, jeder mit eigenem Ballon. Einer wird zu Hasan.
-- Der Server kennt nur Strecken (Attribute Von, Nach, Seit, Tempo). Das Handy rechnet daraus den Weg, so ruckelt nichts.
local Shared = game:GetService("ReplicatedStorage").Shared.Kirmes
local Zahlen, Bahn = require(Shared.Zahlen), require(Shared.Bahn)
local B = Zahlen.BESUCHER
local M = {}

local function platz(p)
	return Vector3.new(p[1], 0, p[2])
end

local function vorlagen(karte)
	local liste = {}
	for _, o in karte:GetDescendants() do
		local sorte = o:GetAttribute("Bauteil")
		if (sorte == "PappMann" or sorte == "PappFrau" or sorte == "PappKind") and not liste[sorte] then
			liste[sorte] = o
		end
	end
	return { liste.PappMann, liste.PappFrau, liste.PappKind }
end

-- o.zufall(a, b), o.eltern: Ordner in Workspace
function M.neu(karte, o)
	local api = { liste = {} }
	local orte = o.orte or o.bahn and Zahlen.GEIST or B
	local sorten = vorlagen(karte)
	local function jetzt()
		return workspace:GetServerTimeNow()
	end
	local function setze(b, von, nach, seit)
		b.weg = { von = von, nach = nach, seit = seit, tempo = B.tempo }
		b.bis = seit + (nach - von).Magnitude / B.tempo + o.zufall(B.pause[1], B.pause[2])
		b.modell:SetAttribute("Von", von)
		b.modell:SetAttribute("Nach", nach)
		b.modell:SetAttribute("Seit", seit)
	end
	for nr = 1, o.anzahl or B.anzahl do
		local sorte = sorten[(nr - 1) % #sorten + 1]
		local modell = sorte:Clone()
		modell.Name = "Besucher" .. nr
		modell:SetAttribute("Bauteil", nil)
		modell:SetAttribute("Besucher", nr)
		modell:SetAttribute("Tempo", B.tempo)
		for _, teil in modell:GetDescendants() do
			if teil:IsA("BasePart") then
				teil.Anchored, teil.CanCollide, teil.CanTouch, teil.CanQuery = true, false, false, false
				if teil.Name == "Platz" then
					modell.PrimaryPart = teil
				end
			end
		end
		local b = { nr = nr, modell = modell }
		local ort = platz(orte.innen[nr + 1])
		setze(b, ort, ort, jetzt())
		modell.Parent = o.eltern
		api.liste[nr] = b
	end
	function api.ort(nr)
		return (Bahn.gang(api.liste[nr].weg, jetzt()))
	end
	local function schicke(b, ziele)
		setze(b, Bahn.gang(b.weg, jetzt()), platz(ziele[math.floor(o.zufall(1, #ziele + 0.999))]), jetzt())
	end
	-- draussen: Besucher, die gerade aus der Gasse gehen sollen { [nr] = true }. drin: bleibt in der Gasse
	function api.schritt(draussen, drin)
		for nr, b in api.liste do
			if draussen[nr] and not b.draussen then
				b.draussen = true
				schicke(b, orte.aussen)
			elseif jetzt() >= b.bis and not draussen[nr] then
				b.draussen = false
				-- Ab und zu geht jeder einmal hinaus, damit es nicht auffällt
				schicke(b, nr ~= drin and o.zufall(0, 1) < 0.22 and orte.aussen or orte.innen)
			end
		end
	end
	-- Während eines Films steht die Zeit: alle Wege um dauer später
	function api.verschiebe(dauer)
		for _, b in api.liste do
			b.weg.seit += dauer
			b.bis += dauer
			b.modell:SetAttribute("Seit", b.weg.seit)
		end
	end
	function api.ende()
		for _, b in api.liste do
			b.modell:Destroy()
		end
	end
	return api
end

return M
