-- Hier die Nummer eintragen, die Roblox nach dem Hochladen von toene/ChocoAlanToene.ogg zeigt.
-- Solange sie 0 ist, bleibt alles stumm und die alten Geräusche laufen weiter.
return {
	Nummer = 0,

	-- Lautstärke je Geräusch
	Laut = {
		Fabriknacht = 0.5,
		Atem = 1,
		Kichern = 1,
		Schritt = 0.9,
		Herzschlag = 0.9,
		Jagdmusik = 0.6,
		Alarm = 0.4,
		Tropfen = 0.6,
		Presse = 0.9,
		Schreck = 0.6,
		Schrei = 1,
		Statue = 0.7,
		Befreit = 0.8,
	},
	WenigerGrusel = 0.35, -- alles leiser, dazu kein Schrei, kein Kichern und keine Jagdmusik
}
