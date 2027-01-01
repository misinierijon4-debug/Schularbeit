-- Nachgeladene Meshes aus den tatsächlichen Kirmesgruppen müssen denselben
-- lokalen Abstand zu ihrem Drehpunkt behalten wie die Ersatzteile.
local Attrappe = require("./attrappe")
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local w = Attrappe.neu()
local Kirmes = w.lade("src/client/Nacht/Kirmes")
local map = r.deserializeModel(fs.readFile("karte/Kirmes.rbxm"))[1]

for _, name in { "KarussellScheibe", "RiesenradRad", "TorfluegelLinks", "TorfluegelRechts", "KassiererGesicht" } do
	local m = assert(map:FindFirstChild(name, true), name .. " fehlt")
	local ruhe = m.PrimaryPart.CFrame
	local derzeit = ruhe * r.CFrame.Angles(0, math.pi / 2, 0)
	local nachher = ruhe * r.CFrame.Angles(0, math.pi, 0)
	local registriert
	local modell = {
		DescendantAdded = {
			Connect = function(_, fn)
				registriert = fn
			end,
		},
		GetPivot = function()
			return derzeit
		end,
	}
	Kirmes.bindeBauteilNachlauf(modell, ruhe)
	assert(registriert, "Neue Teile werden an den bewegten Modellen beobachtet")
	local n = 0
	for _, o in m:GetDescendants() do
		if o:IsA("Model") and o:GetAttribute("Bauteil") and o:FindFirstChild("Platz") then
			local platz = o.Platz.CFrame
			local orig = nil
			local spaeter
			local d = {
				Anchored = true,
				CFrame = platz,
				IsA = function(_, art)
					return art == "MeshPart"
				end,
				IsDescendantOf = function(_, eltern)
					return eltern == modell
				end,
				GetAttribute = function(_, attr)
					return if attr == "BauteilRuhe" then orig else nil
				end,
				GetAttributeChangedSignal = function()
					return {
						Once = function(_, fn)
							spaeter = fn
						end,
					}
				end,
			}
			local richtig = nachher * ruhe:ToObjectSpace(platz)
			-- Gerade und ungerade Nummern prüfen beide Replikationsreihenfolgen.
			n += 1
			if n % 2 == 0 then
				orig = platz
			end
			registriert(d)
			if n % 2 == 1 then
				assert(spaeter, "Verspätetes Originalattribut wird erwartet")
				orig = platz
				spaeter()
			end
			local ausgerichtet = nachher * derzeit:ToObjectSpace(d.CFrame)
			assert((ausgerichtet.Position - richtig.Position).Magnitude < 0.001, name .. " hat versetzte Meshteile")
			assert((ausgerichtet.LookVector - richtig.LookVector).Magnitude < 0.001, name .. " hat verdrehte Meshteile")
			assert((ausgerichtet.UpVector - richtig.UpVector).Magnitude < 0.001, name .. " hat verdrehte Meshachsen")
			registriert(d)
			assert(
				(d.CFrame.Position - (derzeit * ruhe:ToObjectSpace(platz)).Position).Magnitude < 0.001,
				"Doppelte Einblendung verschiebt das Mesh"
			)
		end
	end
	assert(n > 0, name .. ": Test braucht ein reales Austauschbauteil")
	print(name, n, "reale Bauteile bleiben an ihrem Drehpunkt")
end
