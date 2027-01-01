-- Legt Roan zweimal nach ReplicatedStorage: „RoanVorlage“ fürs Spiel und „RoanFilm“ ohne gemaltes Gesicht für die Filme.
-- Solange das Original nicht hochgeladen ist oder nicht lädt, steht dort die Ersatzfigur mit denselben Gelenken.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Zahlen = require(ReplicatedStorage.Shared.Nachsitzen.Zahlen)
local Ersatz = require(ReplicatedStorage.Shared.Nachsitzen.Ersatz)
local Skelett = require(ReplicatedStorage.Shared.Level.RoanBewegung).Skelett
local M = {}

local function original()
	local paket = game:GetService("InsertService"):LoadAsset(Zahlen.Roan.Modell)
	local modell = paket:FindFirstChildWhichIsA("Model") or paket
	local da = {}
	for _, o in modell:GetDescendants() do
		if o:IsA("Bone") then
			da[o.Name] = true
		elseif o:IsA("BasePart") then
			o.Anchored = true
			o.CanCollide, o.CanTouch, o.CanQuery = false, false, false
		end
	end
	for _, z in Skelett do
		assert(da[z[1]], "Gelenk fehlt: " .. z[1])
	end
	local mitte, groesse = modell:GetBoundingBox()
	modell:ScaleTo(modell:GetScale() * Zahlen.Roan.Hoch / groesse.Y)
	mitte, groesse = modell:GetBoundingBox()
	-- Kein Humanoid: Die Wurzel ist nur der Punkt, an dem das Handy ihn bewegt. Die Füße stehen 3 Studs darunter
	local wurzel = Instance.new("Part")
	wurzel.Name = "HumanoidRootPart"
	wurzel.Size = Vector3.new(1.4, 2, 1)
	wurzel.CFrame = CFrame.new(mitte.X, mitte.Y - groesse.Y / 2 + 3, mitte.Z)
	wurzel.Transparency, wurzel.Anchored = 1, true
	wurzel.CanCollide, wurzel.CanTouch, wurzel.CanQuery = false, false, false
	wurzel.Parent = modell
	modell.PrimaryPart = wurzel
	modell:SetAttribute("Bodenabstand", 3)
	modell.Name = "RoanVorlage"
	-- Für die Filme: nur der neutrale Schiefer bleibt, gemalt wird im Film
	local film = modell:Clone()
	film.Name = "RoanFilm"
	for _, o in film:GetDescendants() do
		if o:IsA("BasePart") then
			local art = string.match(o.Name, "_(.+)$")
			if art == "laecheln" or art == "strich" or art == "runde_augen" or art == "wisch" or art == "jagd" then
				o:Destroy()
			end
		end
	end
	return modell, film
end

function M.lege()
	local spiel, film
	if Zahlen.Roan.Modell ~= 0 then
		local ok, a, b = pcall(original)
		if ok then
			spiel, film = a, b
		else
			warn("Nachsitzen: Roan lädt nicht, die Ersatzfigur kommt:", a)
		end
	end
	if not spiel then
		spiel, film = Ersatz.baue(true), Ersatz.baue(false)
	end
	spiel.Parent, film.Parent = ReplicatedStorage, ReplicatedStorage
end
return M
