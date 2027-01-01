-- Zusätzliche End-to-End-Unterbrechungen der Fabrik mit den echten Servermodulen.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local neu = require("./spielrunde")
local V, C = r.Vector3.new, r.CFrame.new
local function nutze(p, teil, offset)
	p.Character.PrimaryPart.CFrame = teil.CFrame + (offset or V(0, 0, 2))
	teil.ProximityPrompt.Triggered.feuere(p)
end
local function reset(s, p)
	local alt = p.Character
	local c = s.welt.neu("Model", { Name = "Neu" })
	local root = s.welt.neu("Part", { Name = "HumanoidRootPart", CFrame = C(1, 3, 20) })
	root.Parent, c.PrimaryPart = c, root
	s.welt.neu("Humanoid", { Health = 100 }).Parent = c
	c.Parent, p.Character = s.welt.workspace, c
	alt:Destroy()
	p.CharacterAdded.feuere(c)
	s.laufe(0.3)
	assert(not root.Anchored)
end
local function guss(s)
	local p = s.leute[1]
	local schritte = 0
	while s.phase() == "Ankommen" or s.phase() == "Strom" do
		schritte += 1
		assert(schritte <= 20, "Der Strom lässt sich nicht anschalten")
		local f = s.funde("Sicherung")[1]
		if f then
			s.benutze(f)
		end
		s.benutze(s.karte.Sicherungskasten, -3)
		s.laufe(0.1)
	end
	assert(s.phase() == "Rezept")
	for _, name in cfg.Zutaten do
		nutze(p, s.funde(name)[1])
	end
	nutze(p, s.karte.Kessel)
	assert(s.phase() == "Kuehlen")
end
local function schluessel(s)
	s.laufe(cfg.Kuehlzeit + 1)
	assert(s.phase() == "Schluessel")
	s.benutze(s.karte.Schluessel)
	assert(s.phase() == "Flucht")
	s.benutze(s.karte.Ausgang, 0, 3, -3)
	assert(s.karte:GetAttribute("TorStand") == 0)
end
local function finish(s)
	s.benutze(s.karte.Kurbel, 0, 3, -2.4)
	s.laufe(cfg.Duo.Kurbel.Zeit[4] + 0.4)
	assert(s.phase() == "Tor" and not s.leute[1]:GetAttribute("Haelt"))
	s.leute[1].Character.PrimaryPart.CFrame = C(0, 3, 34)
	s.laufe(0.5)
	assert(s.phase() == "Sieg")
end
for _, art in { "GussGehen", "GussReset", "KurbelGehen", "KurbelReset" } do
	local s = neu(2)
	local a = s.leute[1]
	guss(s)
	local bis = s.karte:GetAttribute("GussBis")
	if art == "GussGehen" then
		s.gehe(a)
	elseif art == "GussReset" then
		reset(s, a)
	end
	assert(s.karte:GetAttribute("GussBis") == bis)
	schluessel(s)
	if art == "KurbelReset" or art == "KurbelGehen" then
		s.benutze(s.karte.Kurbel, 0, 3, -2.4)
		assert(a:GetAttribute("Haelt") == "Kurbel")
		s.laufe(1.5)
		local stand = s.karte:GetAttribute("TorStand")
		assert(stand > 0 and stand < 1)
		if art == "KurbelReset" then
			reset(s, a)
		else
			s.gehe(a)
		end
		assert(not s.karte.Kurbel:GetAttribute("Halter") and s.karte:GetAttribute("TorStand") >= stand)
	end
	finish(s)
	print(art .. " ok")
end

-- Der einzige Lampenträger geht. Sie steht dem anderen sofort wieder zur Verfügung.
do
	local s = neu(2)
	local a, b = table.unpack(s.leute)
	s.benutze(s.karte.Taschenlampe)
	assert(a:GetAttribute("Lampe") and not b:GetAttribute("Lampe"))
	s.gehe(a)
	assert(s.karte.Taschenlampe.Transparency == 0 and s.karte.Taschenlampe.ProximityPrompt.Enabled)
	s.benutze(s.karte.Taschenlampe)
	assert(b:GetAttribute("Lampe") and b:GetAttribute("Batterie") == 100)
	print("Lampe ok")
end

-- Reale Hebetormarken im kleinen Testmodell, während der Halter geht.
do
	local fs = require("@lune/fs")
	local fabrik = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
	local s = neu(2, function(w, karte)
		for _, tag in { "Hebetor", "Kettenzug", "Torhebel", "Kammer" } do
			for _, part in fabrik:GetDescendants() do
				if part:HasTag(tag) then
					w.neu("Part", { Name = tag, CFrame = part.CFrame, Size = part.Size }, { tag }).Parent = karte
					break
				end
			end
		end
	end)
	local a, b = table.unpack(s.leute)
	s.benutze(s.karte.Kettenzug)
	assert(s.karte.Hebetor:GetAttribute("Zustand") == "gehalten")
	b.Character.PrimaryPart.CFrame = C(-112, 3, -9)
	s.gehe(a)
	assert(not s.karte.Kettenzug:GetAttribute("Halter"))
	assert(s.karte.Hebetor:GetAttribute("Zustand") == "zu")
	nutze(b, s.karte.Torhebel, V(0, -2, -2))
	assert(s.karte.Hebetor:GetAttribute("Zustand") == "offen")
	guss(s)
	schluessel(s)
	finish(s)
	print("Hebetor ok")
end
