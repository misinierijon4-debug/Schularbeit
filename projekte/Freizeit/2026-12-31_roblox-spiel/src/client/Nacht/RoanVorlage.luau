-- Die sichtbare Spielkopie nutzt die echten, bereits importierten und sanitierten Bones.
-- Gleiche Ruhepose/Mathematik wie Monster/Roan und FilmNachsitzen, keine eigenen Mesh-Assets.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Posen = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoanPosen"))
local Roan = require(script.Parent.Parent:WaitForChild("Monster"):WaitForChild("Roan"))
local M = {}

function M.neu(modell: Model)
	local bones, teile = {}, {}
	for _, o in modell:GetDescendants() do
		if o:IsA("Bone") then
			o.Transform = CFrame.identity
			bones[o.Name] = o
		elseif o:IsA("BasePart") then
			o.Anchored, o.CanCollide, o.CanTouch, o.CanQuery = true, false, false, false
			teile[o.Name] = o
		elseif o:IsA("BaseScript") or o:IsA("Animator") then
			o:Destroy()
		end
	end
	assert(next(teile), "Roan ohne sichtbare Teile")
	local function punkt(n)
		return assert(bones[n], n).WorldCFrame.Position
	end
	-- Auf die projektspezifische, knapp acht Studs große Figur normieren.
	local mass = (punkt("Huefte") - punkt("Wurzel")).Magnitude / (Posen.ORT.Huefte - Posen.ORT.Wurzel).Magnitude
	assert(mass > 0.001 and mass < 100, "Roan: unplausible Groesse")
	modell:ScaleTo(modell:GetScale() / mass)
	-- Die Importachsen können verdreht sein. Die Skelettbasis aus vorhandenen
	-- Gelenkpunkten bestimmen statt eine feste Z-/Y-Drehung zu erraten.
	local rechts = (punkt("Oberschenkel.R") - punkt("Oberschenkel.L")).Unit
	local hoch = punkt("Huefte") - (punkt("Fuss.R") + punkt("Fuss.L")) / 2
	hoch = (hoch - rechts * hoch:Dot(rechts)).Unit
	local eigen = (Posen.ORT["Fuss.R"] + Posen.ORT["Fuss.L"]) / 2 - Posen.ORT.Huefte
	local basis = CFrame.fromMatrix(punkt("Wurzel"), rechts, hoch, rechts:Cross(hoch))
		* CFrame.Angles(math.atan2(eigen.Z, -eigen.Y), 0, 0)
	local versatz = basis:ToObjectSpace(modell:GetPivot())

	-- Ausschließlich vorhandene Gelenke und deren geprüfte RoanPosen verwenden.
	-- Keine physischen Spieler- oder Serverbewegungen auf dem Client.
	local knochen, ruhe, groesse = Roan.skelett(modell)
	local merk = Posen.gedaechtnis()
	local figur = setmetatable({ teile = teile, sichtbar = {} }, Roan)
	local strecke, seit = 0, 0
	return function(wurzel: CFrame, d: number, dt: number)
		modell:PivotTo(wurzel * versatz)
		strecke += d
		local zustand = if d / math.max(dt, 0.01) > 0.6 then "Jagd" else "Ruhe"
		seit = if merk.zustand == zustand then seit + dt else 0
		local vorgabe = Posen.schritt(merk, { zustand = zustand, seit = seit, strecke = strecke })
		for name, pose in Posen.gelenke(Posen.loese(vorgabe)) do
			local m = ruhe[name]
			knochen[name].Transform = m:Inverse() * (CFrame.new(pose.Position * groesse) * pose.Rotation) * m
		end
		figur:gesicht(Posen.gesicht(merk.gesicht, seit, merk.vorher), vorgabe.platte, vorgabe.klappe)
	end
end

return M
