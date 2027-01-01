-- Der echte Konstruktionscode mit den 29 Mesh-Namen der vorhandenen
-- modelle/ChocoAlan.glb. Keine fremden/publizierten Modelle herunterladen.
local r, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local V, C = r.Vector3.new, r.CFrame.new
local namen = {
	"Head_AugeL",
	"Head_AugeR",
	"Head_Gesicht",
	"Head_GlutL",
	"Head_GlutR",
	"Head_Haare1",
	"Head_Haare2",
	"Head_Haare3",
	"Head_Haare4",
	"Head_Haare5",
	"Head_Haare6",
	"Head_Haare7",
	"Head_Haarkappe",
	"Head_Schmelze",
	"Head_Zaehne",
	"Head_Zunge",
	"LeftArm_Aermel",
	"LeftArm_Hand",
	"LeftLeg_Hose",
	"LeftLeg_Schuh",
	"RightArm_Aermel",
	"RightArm_Hand",
	"RightLeg_Hose",
	"RightLeg_Schuh",
	"Torso_Becken",
	"Torso_Jacke",
	"Torso_Kapuze",
	"Torso_Kordeln",
	"Torso_Reissverschluss",
}
local grund = {
	"Head_Gesicht",
	"Head_GlutL",
	"LeftArm_Aermel",
	"LeftArm_Hand",
	"LeftLeg_Hose",
	"LeftLeg_Schuh",
	"RightArm_Aermel",
	"RightArm_Hand",
	"RightLeg_Hose",
	"RightLeg_Schuh",
	"Torso_Jacke",
}
local ort = {
	Head_GlutL = V(-0.2099, 4.6560, -0.8111),
	LeftLeg_Schuh = V(-0.3803, 0.2342, -0.1346),
	RightLeg_Schuh = V(0.3762, 0.2307, -0.1396),
}
local function baue(liste, fall)
	local m = r.Instance.new("Model")
	for _, n in liste do
		local p = r.Instance.new("MeshPart")
		p.Name = n
		p.MeshId = "rbxassetid://1"
		p.CFrame = C(ort[n] or V(0, 2, 0))
		p.Parent = m
		if n == "Torso_Jacke" and fall == "unsichtbar" then
			p.Transparency = 1
		end
		if n == "Torso_Jacke" and fall == "ohneMesh" then
			p.MeshId = ""
		end
		if n == "LeftArm_Hand" and fall == "nichtKlonbar" then
			p.Archivable = false
		end
		if n == "RightLeg_Schuh" and fall == "gleich" then
			p.CFrame = C(ort.LeftLeg_Schuh)
		end
	end
	return m
end
local lager = r.Instance.new("Folder")
local monster = r.Instance.new("Folder")
monster.Name = "Monster"
monster.Parent = lager
local ersatz = r.Instance.new("Model")
ersatz.Name = "ChocoAlan"
ersatz.Parent = monster
local fall, abrufe = "teilsatz", 0
local insert = {
	LoadAsset = function()
		abrufe += 1
		return if fall == "teilsatz"
			then baue({ "Head_GlutL", "LeftLeg_Schuh", "RightLeg_Schuh" })
			else baue(namen, fall)
	end,
}
local figur = luau.load(fs.readFile("src/server/Figur.luau"), {
	environment = {
		game = {
			GetService = function(_, n)
				return if n == "InsertService"
					then insert
					else {
						WaitForChild = function(_, kind)
							return assert(lager:FindFirstChild(kind))
						end,
					}
			end,
		},
		task = { wait = function() end },
		Vector3 = r.Vector3,
		CFrame = r.CFrame,
		Color3 = r.Color3,
		Instance = r.Instance,
		Enum = r.Enum,
	},
})()
local unvoll = baue({ "Head_GlutL", "LeftLeg_Schuh", "RightLeg_Schuh" })
assert(not pcall(figur.bauen, unvoll), "Auge/Schuhe allein wurden zum Monster")
for _, f in { "unsichtbar", "ohneMesh", "nichtKlonbar", "gleich" } do
	assert(not pcall(figur.bauen, baue(namen, f)), "Fehlerhafter Rig akzeptiert: " .. f)
end
local function sichtbar(m)
	local n = 0
	for _, p in m:GetDescendants() do
		if p:IsA("MeshPart") and p.Transparency < 1 then
			n += 1
		end
	end
	return n
end
assert(sichtbar(figur.bauen(baue(namen))) == 29, "Vollständiges Original verliert sichtbare Teile")
assert(sichtbar(figur.bauen(baue(grund))) == #grund, "Dekorative Zusatzteile dürfen fehlen")
assert(
	not figur.laden() and monster:FindFirstChild("ChocoAlan") == ersatz and abrufe == 3,
	"Teilimport ersetzt Arbeitsfigur"
)
fall = "voll"
assert(figur.laden() and monster:FindFirstChild("ChocoAlan") ~= ersatz)
assert(sichtbar(monster.ChocoAlan) == 29 and #monster:GetChildren() == 1)
print(
	"Alan-Import: vollständige 29 Original-Meshnamen, 11 Kernteile, fehlerhafte/teilweise/wiederholte Importe und sicherer Ersatz geprüft."
)
