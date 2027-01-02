-- Ottos Heft in der Lobby: zeigt nur die Zettel, die man selbst gelesen hat. Es verrät nicht, was in den anderen steht.
-- Blättern mit den Daumen links und rechts. Weglaufen oder das Kreuz schließt es, sonst ist nichts davon zu sehen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local t = require(shared:WaitForChild("Sprache")).t
local Zettel = require(shared:WaitForChild("Zettel"))
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local PAPIER, TINTE = Color3.fromRGB(222, 208, 172), Color3.fromRGB(44, 30, 22)
local STEMPEL, DUNKEL = Color3.fromRGB(150, 34, 24), Color3.fromRGB(20, 12, 8)
local CREME, BERNSTEIN = Color3.fromRGB(243, 227, 200), Color3.fromRGB(240, 185, 90)
local WEITE = 16
local M = {}

local Naechte = require(shared:WaitForChild("Naechte"))

-- Die Seiten: vorn der Umschlag, dann „Die Spur“ (vier Tafelfächer + Fundstücke), dann die eigenen Zettel
function M.seiten(stand)
	local eigene = {}
	for _, nr in stand.zettel or {} do
		if Zettel[nr] then
			table.insert(eigene, { von = Zettel[nr].von, text = Zettel[nr].text })
		end
	end
	local anzahl = #eigene
	local vorn = `Zettel {anzahl}/{#Zettel}`
	if stand.klemmt and anzahl == 0 and not stand.sieg then
		vorn = "Das Heft klemmt. Versuch es gleich noch einmal."
	elseif anzahl == 0 then
		vorn = "Noch leer. Die Zettel liegen in der Fabrik."
	end
	-- Seite „Die Spur“: vier Fächer der Schokoladentafel, Fundstücke und Ottos Sätze je geschaffter Nacht
	local geschafft, stuecke = {}, {}
	for _, k in stand.geschafft or {} do
		geschafft[k] = true
	end
	for _, k in stand.stuecke or {} do
		stuecke[k] = true
	end
	if stand.sieg then
		geschafft.Fabrik = true
		stuecke.Fabrik = true
	end
	local stueckZahl = 0
	local spurZeilen = {}
	local ottoSeiten = {}
	for _, eintrag in Naechte.hauptnaechte() do
		local n = eintrag.nacht :: any
		local hatStueck = stuecke[n.schluessel] == true
		local fertig = geschafft[n.schluessel] == true
		if hatStueck then
			stueckZahl += 1
		end
		local fach = hatStueck and "[■]" or "[ ]"
		if fertig then
			table.insert(spurZeilen, `{fach} {eintrag.nr}. {t(n.fundstueck)}`)
			table.insert(ottoSeiten, { von = "Die Spur", text = n.otto })
		else
			table.insert(spurZeilen, `{fach} {eintrag.nr}. —`)
		end
	end
	if stand.ungesichert then
		vorn = t(vorn) .. "\n" .. t("Neue Funde sind noch nicht gespeichert.")
	end
	local alle = {
		{ von = "Ottos Heft", text = vorn, schonUebersetzt = stand.ungesichert, stempel = stand.sieg == true },
		{
			von = "Die Spur",
			text = `{t(`Tafel {stueckZahl}/4`)}\n` .. table.concat(spurZeilen, "\n"),
			schonUebersetzt = true,
		},
	}
	for _, s in ottoSeiten do
		table.insert(alle, s)
	end
	for _, s in eigene do
		table.insert(alle, s)
	end
	if anzahl == #Zettel then
		table.insert(alle, {
			von = "Nachtwache Otto",
			text = "Du hast alle meine Zettel gefunden. Dann hat mir wenigstens einer geglaubt.",
		})
	end
	return alle
end

local function neu(klasse, name, eltern, werte)
	local o = Instance.new(klasse)
	o.Name = name
	for k, v in werte do
		o[k] = v
	end
	o.Parent = eltern
	return o
end

function M.neu(gui, me, modell)
	local api = {}
	local seiten, seite, teil = nil, 1, nil
	local bild = neu("Frame", "Heft", gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(468, 230),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 5,
	})
	local blatt = neu("Frame", "Blatt", bild, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(336, 230),
		BackgroundColor3 = PAPIER,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 5,
	})
	neu("UICorner", "Rund", blatt, { CornerRadius = UDim.new(0, 4) })
	local function zeile(name, groesse, schrift, y, hoch)
		return neu("TextLabel", name, blatt, {
			Position = UDim2.fromOffset(20, y),
			Size = UDim2.new(1, -40, 0, hoch),
			BackgroundTransparency = 1,
			Font = schrift,
			TextSize = groesse,
			TextColor3 = TINTE,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = "",
			ZIndex = 6,
		})
	end
	local von = zeile("Von", 13, Enum.Font.GothamBold, 16, 18)
	von.Size = UDim2.new(1, -72, 0, 18) -- rechts oben sitzt das Kreuz
	local inhalt = zeile("Inhalt", 18, Enum.Font.SpecialElite, 46, 146)
	local nummer = zeile("Seite", 12, Enum.Font.GothamMedium, 204, 16)
	local stempel = neu("TextLabel", "Stempel", blatt, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(196, 146),
		Size = UDim2.fromOffset(232, 44),
		Rotation = -9,
		BackgroundTransparency = 1,
		Font = Enum.Font.SpecialElite,
		TextSize = 20,
		TextColor3 = STEMPEL,
		Text = "",
		Visible = false,
		ZIndex = 6,
	})
	neu("UIStroke", "Rand", stempel, {
		Color = STEMPEL,
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})

	local function zeige()
		local s = seiten[seite]
		von.Text = t(s.von)
		inhalt.Text = s.schonUebersetzt and s.text or t(s.text)
		stempel.Text = t("NACHT ÜBERSTANDEN")
		stempel.Visible = s.stempel == true
		nummer.Text = #seiten > 1 and `{seite}/{#seiten}` or ""
		bild.Zurueck.Visible = seite > 1
		bild.Weiter.Visible = seite < #seiten
		bild.Visible = true
	end
	local function schliesse()
		seiten = nil
		bild.Visible = false
	end
	local function knopf(name, zeichen, ort, farbe, fn)
		local k = neu("TextButton", name, bild, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = ort,
			Size = UDim2.fromOffset(52, 52),
			BackgroundColor3 = DUNKEL,
			Font = Enum.Font.GothamBold,
			TextSize = 22,
			TextColor3 = farbe,
			Text = zeichen,
			ZIndex = 7,
		})
		neu("UICorner", "Rund", k, { CornerRadius = UDim.new(1, 0) })
		k.Activated:Connect(fn)
	end
	local function blaettere(um)
		return function()
			if seiten and seiten[seite + um] then
				seite += um
				zeige()
				Geraeusch.spiele("Schalter", nil, 0.25, 2.6)
			end
		end
	end
	knopf("Zurueck", "◀", UDim2.new(0, 26, 0.5, 0), CREME, blaettere(-1))
	knopf("Weiter", "▶", UDim2.new(1, -26, 0.5, 0), CREME, blaettere(1))
	knopf("Zu", "X", UDim2.new(0.5, 164, 0, 6), BERNSTEIN, schliesse)

	-- Den Griff hängt der Server an den Aushang. Seine Schrift kommt aus der gewählten Sprache
	local griffe = {}
	local function beschrifte()
		for griff in griffe do
			griff.ObjectText, griff.ActionText = t("Ottos Heft"), t("Lesen")
		end
	end
	local function merke(o)
		if o.Name == "Heftgriff" then
			griffe[o] = true
			teil = o.Parent
			beschrifte()
		end
	end
	local verbindungen = {
		modell.DescendantAdded:Connect(merke),
		me:GetAttributeChangedSignal("Sprache"):Connect(beschrifte),
	}
	for _, o in modell:GetDescendants() do
		merke(o)
	end
	local weg = false
	task.spawn(function()
		local remote = ReplicatedStorage:WaitForChild("Heft")
		if weg then
			return
		end
		table.insert(
			verbindungen,
			remote.OnClientEvent:Connect(function(_, stand)
				if seiten or me:GetAttribute("Reise") then
					return
				end
				seiten, seite = M.seiten(stand), 1
				zeige()
				Geraeusch.spiele("Schalter", nil, 0.25, 2.6)
			end)
		)
	end)
	-- Weggelaufen oder abgefahren: zu
	function api.schritt()
		if not seiten then
			return
		end
		local wurzel = me.Character and me.Character.PrimaryPart
		if
			not wurzel
			or not teil
			or me:GetAttribute("Reise")
			or me:GetAttribute("Portal")
			or (wurzel.Position - teil.Position).Magnitude > WEITE
		then
			schliesse()
		end
	end
	function api.schluss()
		weg = true
		for _, v in verbindungen do
			v:Disconnect()
		end
	end
	return api
end
return M
