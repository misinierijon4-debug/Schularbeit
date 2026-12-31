-- Rennen: schnell, lange, ohne versehentlichen Abbruch. Das Bild wippt weich und steht danach wieder still.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Lauf = require("../src/shared/Lauf")
local w = cfg.Wippen
assert(cfg.Rennen >= 1.9 * cfg.Schritt and cfg.Ausdauer >= 10 and cfg.Rennen < cfg.Gefahren.WellenTempo)

-- Kraft: Am Stück so lange wie versprochen, dann eine kurze Pause, dann von selbst weiter
local function renne(dauer, flucht)
	local kraft, tempo, gerannt, erste, pause, laengste = cfg.Ausdauer, "Rennen", 0, nil, 0, 0
	for _ = 1, dauer / 0.15 do
		kraft = Lauf.kraft(cfg, kraft, 0.15, tempo == "Rennen", flucht)
		tempo = Lauf.tempo(cfg, tempo, true, kraft)
		if tempo == "Rennen" then
			gerannt += 0.15
			pause = 0
		else
			erste = erste or gerannt
			pause += 0.15
			laengste = math.max(laengste, pause)
		end
	end
	return erste or gerannt, laengste, gerannt / dauer
end
local amStueck, pause, anteil = renne(120, false)
assert(math.abs(amStueck - cfg.Ausdauer) < 0.4 and pause < 3.5 and anteil > 0.5, `{amStueck} {pause} {anteil}`)
assert(renne(120, true) > 1.9 * cfg.Ausdauer)
assert(Lauf.tempo(cfg, "Schritt", false, cfg.Ausdauer) == "Schritt", "Ohne Wunsch rennt niemand von selbst")
assert(Lauf.tempo(cfg, "Schleichen", true, cfg.Ausdauer) == "Schleichen")
-- Knopf: Wer in Panik mehrmals drückt, rennt weiter. Ein ruhiger zweiter Druck schaltet aus
assert(Lauf.druck(cfg, "Schritt", 0.1) == "Rennen" and Lauf.druck(cfg, "Schleichen", 9) == "Rennen")
assert(Lauf.druck(cfg, "Rennen", 0.2) == "Rennen" and Lauf.druck(cfg, "Rennen", 2) == "Schritt")
-- Wippen: klein, stetig und ohne Ruck, auch bei nur 20 Bildern in der Sekunde
local ax, ay, ak = Lauf.wippen(w, 0, 1)
for i = 1, 400 do
	local x, y, k = Lauf.wippen(w, Lauf.phase(w, cfg.Rennen * i / 20), 1)
	assert(math.abs(x) <= 0.2 and math.abs(y) <= 0.2 and math.abs(k) <= 1.5, "Das Bild schaukelt zu stark")
	assert(math.abs(x - ax) < 0.2 and math.abs(y - ay) < 0.3 and math.abs(k - ak) < 1.2, "Das Bild springt")
	ax, ay, ak = x, y, k
end
local takt = cfg.Rennen / w.Schrittlaenge
assert(takt > 2.4 and takt < 3.6, `{takt} Schritte in der Sekunde`)

-- Der echte Bildschirm-Code
local welt = require("./attrappe").neu()
local kamera =
	welt.neu("Camera", { CFrame = r.CFrame.new(0, 4, 0), FieldOfView = 70, CameraType = r.Enum.CameraType.Custom })
welt.workspace.CurrentCamera = kamera
local ich = welt.spieler("A", 0, 0)
ich:SetAttribute("Tempo", "Schritt")
local sicht = welt.lade("src/client/Sichtfeld").neu()
local gefuehl = welt.lade("src/client/Laufgefuehl").neu({ me = ich, cfg = cfg, sicht = sicht })
local wurzel = ich.Character.PrimaryPart
local function laufe(dauer, tempo)
	wurzel.AssemblyLinearVelocity = r.Vector3.new(0, 0, -tempo)
	local hoch, kippt, sprung, alt = 0, 0, 0, kamera.FieldOfView
	welt.laufe(dauer, function()
		gefuehl.schritt(0.03, kamera)
		sicht.schritt(0.03, kamera)
		kamera.CFrame = r.CFrame.new(0, 4, 0) -- so rechnet die Roblox-Kamera jedes Bild neu
		welt.bildschritte.Laufgefuehl()
		local _, y = gefuehl.versatz()
		hoch = math.max(hoch, math.abs(y))
		kippt = math.max(kippt, math.abs(kamera.CFrame.XVector.Y))
		sprung = math.max(sprung, math.abs(kamera.FieldOfView - alt))
		alt = kamera.FieldOfView
		return false
	end)
	return hoch, kippt, sprung
end
local hoch, kippt = laufe(2, cfg.Schritt)
assert(hoch == 0 and kippt == 0 and #welt.toene == 0 and kamera.FieldOfView == 70, "Beim Gehen bleibt alles ruhig")
ich:SetAttribute("Tempo", "Rennen")
local sprung
hoch, kippt, sprung = laufe(4, cfg.Rennen)
assert(hoch > 0.1 and kippt > 0.01 and sprung < 1.5, `{hoch} {kippt} {sprung}`)
assert(kamera.FieldOfView > 76 and kamera.FieldOfView < 79)
assert(#welt.toene >= 9 and #welt.toene <= 15, `{#welt.toene} Schritte in 4 Sekunden`)
-- Gegen eine Wand: kein Wippen, solange man nicht vorankommt
laufe(1.5, 0)
hoch, kippt = laufe(1, 0)
assert(hoch < 0.02 and kippt < 0.001)
for _, name in { "Statue", "Versteckt" } do
	laufe(2, cfg.Rennen)
	ich:SetAttribute(name, true)
	hoch, kippt = laufe(3, cfg.Rennen)
	assert(hoch == 0 and kippt == 0 and kamera.FieldOfView == 70, name .. ": Das Bild wippt")
	ich:SetAttribute(name, false)
end
-- Rennen und Luftanhalten kommen sich beim Sichtfeld nicht in die Quere
laufe(2, cfg.Rennen)
sicht.wunsch("Luft", -14)
ich:SetAttribute("Versteckt", true)
laufe(2, 0)
assert(kamera.FieldOfView < 57)
sicht.wunsch("Luft", 0)
laufe(3, 0)
assert(kamera.FieldOfView == 70, "Das Sichtfeld bleibt verstellt")
print(
	`Rennen: {cfg.Rennen} Studs/s, {amStueck} s am Stück, Pause höchstens {pause} s. Das Bild wippt weich und beruhigt sich.`
)
