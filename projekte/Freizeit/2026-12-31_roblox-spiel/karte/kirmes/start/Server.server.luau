-- Startet den Prototyp der Kirmes als eigenen Ort. Dieses Skript steckt nur in kirmes.project.json,
-- im fertigen Spiel kommt es nicht vor. Deshalb läuft dort nichts von selbst los.
-- Die 3D-Modelle fehlen hier mit Absicht: Ihre Nummern in Ausstattung.luau zeigen noch auf die alten, umgedrehten Hochladungen.
local Kirmes = game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("Kirmes")
local karte = workspace:WaitForChild("Kirmes")
require(Kirmes:WaitForChild("Buden")).oeffne(karte)
require(Kirmes:WaitForChild("Runde")).start(karte, { warten = 30 })
