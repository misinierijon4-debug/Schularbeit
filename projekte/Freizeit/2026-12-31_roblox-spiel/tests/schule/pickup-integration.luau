local neueWelt = require("./welt")
local z = neueWelt.neu(7)
local server = z.welt.lade("src/server/Nachsitzen/Start")
local p = z.welt.spieler("Kreide", 0, 0)
p.UserId = 1
local srv = server.neu({
	karte = z.map,
	remote = { FireClient = function() end },
	spielerListe = function()
		return { p }
	end,
	uhr = function()
		return z.welt.zeit
	end,
	geschafft = function() end,
	sammler = function()
		return {}
	end,
})
srv.starteRunde()
srv.regeln().zustand().kreide[1] = 1
srv.schritt(0)
assert(p:GetAttribute("Kreide") == 1, "korrekter Anfangsstand")
z.umgebung.nimmKreide = srv.nimmSchulKreide
local k = z.dinge("Fundkiste")[1]
z.hin(p, k)
z.tippe(p, k)
srv.schritt(0)
assert(p:GetAttribute("Kreide") == 3, "Fundkiste-Kreide am Servertick erhalten")
local spinde = z.welt.lade("src/server/Schule/Spinde").liste()
z.welt.laufe(1)
for _, s in spinde do
	if s.inhalt == "Kreide" then
		z.hin(p, s.ding)
		z.tippe(p, s.ding)
		assert(s.fund, "Spind mit Kreide offen")
		z.hin(p, s.fund)
		z.tippe(p, s.fund)
		srv.schritt(0)
		assert(p:GetAttribute("Kreide") == 4, "Spind-Kreide am Servertick erhalten")
		print("✓ Echte Fundkiste und echter Spind: 1 → 3 → 4 nach Serverticks")
		break
	end
end
