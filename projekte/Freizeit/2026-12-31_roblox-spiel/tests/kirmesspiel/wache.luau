-- Ein einziger unbewegter Blick darf nicht genügen. Das zweite Handy kann einen seitlichen Schritt stoppen.
local Welt = require("./welt")
local V = require("@lune/roblox").Vector3.new
local s = Welt.neu({ "A", "B" })
local a, b = s.leute[1], s.leute[2]
s.start()
assert(a.Character.Humanoid.WalkSpeed * 7.5 < 20)
s.laufe(14)
assert(a.Character.Humanoid.WalkSpeed == 13)
s.setze(a, V(0, 3, 19), V(0, 0, -1))
s.setze(b, V(-8, 3, 21), V(0, 0, -1))
local letztes = 0
local function pruefeTon()
	while letztes < #s.post do
		letztes += 1
		local g = s.post[letztes]
		if g.name == "Ton" and g.p == a then
			assert(g.zeit - (s.zuletzt or s.a("Beginn")) < 9.9, "Zehn Sekunden ohne Hinweis")
			s.zuletzt = g.zeit
		end
	end
end
local flackern, seitlich, vorher = false, false, nil
s.laufe(45.7, function()
	pruefeTon()
	s.sage(a, "Blick", V(0, 0, -1))
	s.sage(a, "Halten", "Kurbeln")
	if s.welt.zeit > 25 then
		if s.a("Dunkel") then
			flackern = true
		end
		if flackern and not s.a("Dunkel") and vorher and (s.hasan() - vorher).Magnitude > 1 then
			seitlich = true
		end
		if not s.a("Dunkel") then
			vorher = s.hasan()
		end
	end
end)
assert(flackern and seitlich and s.welt.zeit - s.zuletzt < 9.9)
assert(not a:GetAttribute("Gefangen") and not b:GetAttribute("Gefangen"))
local function schauen()
	s.hin(b, s.hasan() + V(0, 2, 0))
end
s.laufe(1.25, schauen)
local ort = s.hasan()
s.laufe(0.4, schauen)
assert((s.hasan() - ort).Magnitude < 0.01 and s.welt.workspace.Hasan:GetAttribute("Still"))
s.sage(a, "Los")
assert(s.laufe(5, function()
	return a:GetAttribute("Gefangen") or b:GetAttribute("Gefangen")
end))
local gefangen = a:GetAttribute("Gefangen") and a or b
s.laufe(1)
local function maske()
	s.sage(gefangen, "Blick", (s.hasan() + V(0, 0.4, 0) - s.ort(gefangen)).Unit)
end
s.laufe(0.25, maske)
assert(s.welt.workspace.Hasan:GetAttribute("Still"))
s.laufe(1.4, maske)
assert(not s.welt.workspace.Hasan:GetAttribute("Still"))
print("Seitenschritt im Dunkeln, zweite Wache, Maskenblick und Abstände der Hörzeichen")
-- Wer das Handy am Pult festklemmt, wird ohne die zweite Wache tatsächlich erwischt.
local starr = Welt.neu({ "A", "B" })
starr.start()
starr.laufe(14)
local kurbler = starr.leute[1]
starr.setze(kurbler, V(0, 3, 19), V(0, 0, -1))
assert(
	starr.laufe(65, function()
		starr.sage(kurbler, "Blick", V(0, 0, -1))
		starr.sage(kurbler, "Halten", "Kurbeln")
		return kurbler:GetAttribute("Gefangen")
	end),
	"Starrer Blick gewinnt ohne Wache"
)
