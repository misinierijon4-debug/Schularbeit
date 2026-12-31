-- Deutsch und Französisch. Regel: Jeder Text, den man im Spiel sieht, steht hier in beiden Sprachen.
-- Im Code und in der Karte steht immer der deutsche Text, gezeigt wird Sprache.t(text).
-- Zahlen werden durch # ersetzt. Teile zwischen „ • “, „ / “ und „ · “ werden einzeln übersetzt.
local M = { aktuell = "de", SPRACHEN = { "de", "fr" } }

local FR = {
	-- Aufgaben
	["Nimm eine Taschenlampe am Empfang"] = "Prends une lampe à l'accueil",
	["Sucht # Sicherungen"] = "Trouvez # fusibles",
	["Bleibt zusammen"] = "Restez ensemble",
	["Sicherungen finden #/#"] = "Trouver les fusibles #/#",
	["Zum Kasten an der Ostwand im Stromraum #/#"] = "Au boîtier du mur est, salle électrique #/#",
	["Zum Kasten an der Ostwand im Stromraum"] = "Au boîtier du mur est, salle électrique",
	["Eingesetzt #"] = "Installés : #",
	["Kakao (Lager)"] = "Cacao (entrepôt)",
	["Milch (Kühlraum)"] = "Lait (chambre froide)",
	["Zucker (Formenraum)"] = "Sucre (salle des moules)",
	["Zum Kessel #"] = "Va à la cuve #",
	["Treppe hoch und Zutaten einfüllen"] = "Monte l'escalier et verse les ingrédients",
	["Guss kühlt ab"] = "Le chocolat refroidit",
	["Zur Presse im Formenraum"] = "Va à la presse, salle des moules",
	["Goldenen Schlüssel an der Presse nehmen"] = "Prends la clé dorée à la presse",
	["ALARM"] = "ALARME",
	["Mit dem Schlüssel zum Haupttor im Empfang!"] = "Avec la clé, cours au portail de l'accueil !",
	["Durchs offene Tor auf den Vorplatz!"] = "Passe le portail et sors dans la cour !",
	["Geschafft! Ihr seid aus der Fabrik entkommen."] = "Bravo ! Vous vous êtes échappés de l'usine.",
	["Alle sind zu Schokolade geworden."] = "Tout le monde est devenu du chocolat.",
	["AUFGABE"] = "MISSION",
	-- Hinweise
	["Neue Runde in Kürze"] = "Nouvelle partie dans un instant",
	["Zu Schokolade geworden"] = "Changé en chocolat",
	["Zu Schokolade geworden. Ein Freund kann dich retten."] = "Changé en chocolat. Un ami peut te sauver.",
	["Im Spind. Bleib still."] = "Dans le casier. Ne bouge pas.",
	["Im Spind. F zum Verlassen."] = "Dans le casier. F pour sortir.",
	["Stell dich # Sekunden neben die Statue"] = "Reste # secondes à côté de la statue",
	["F Licht Shift Rennen C Schleichen E Benutzen"] = "F Lampe    Shift Courir    C Se faufiler    E Utiliser",
	["frei"] = "libre",
	["versteckt"] = "caché",
	["braucht Hilfe"] = "a besoin d'aide",
	["wird befreit #%"] = "libération #%",
	-- Batterie
	["Batterie"] = "Pile",
	["Einlegen"] = "Mettre",
	["Batterie leer. Such eine neue!"] = "Pile vide. Trouves-en une autre !",
	["Die Batterie wird schwach."] = "La pile faiblit.",
	-- Dosen
	["Blechdose"] = "Boîte de conserve",
	["Werfen"] = "Lancer",
	["Wirf sie weg, dann geht er dorthin."] = "Lance-la : il ira voir là-bas.",
	["G: werfen. Er geht dorthin."] = "G : lancer. Il ira voir là-bas.",
	-- Luft anhalten
	["Halt die Luft an!"] = "Retiens ton souffle !",
	["Leertaste halten: Luft anhalten!"] = "Maintiens Espace : retiens ton souffle !",
	["Er geht weiter ..."] = "Il s'éloigne ...",
	["Luft"] = "Souffle",
	-- Ereignisse
	["Er lauscht. Beweg dich nicht!"] = "Il écoute. Ne bouge plus !",
	["Er hat dich gehört!"] = "Il t'a entendu !",
	["Er kommt. Versteck dich!"] = "Il arrive. Cache-toi !",
	["Das Rohr platzt gleich. Weg hier!"] = "Le tuyau va éclater. Va-t'en !",
	-- Benutzen
	["Taschenlampe"] = "Lampe de poche",
	["Nehmen"] = "Prendre",
	["Mitnehmen"] = "Ramasser",
	["Einpacken"] = "Prendre",
	["Sicherung"] = "Fusible",
	["Spind"] = "Casier",
	["Verstecken"] = "Se cacher",
	["Sicherungskasten"] = "Boîtier électrique",
	["Einsetzen"] = "Installer",
	["Kessel #"] = "Cuve #",
	["Zutaten einfüllen"] = "Verser les ingrédients",
	["Goldener Schlüssel"] = "Clé dorée",
	["Haupttor"] = "Portail",
	["Aufschließen"] = "Ouvrir",
	["Kakao"] = "Cacao",
	["Milch"] = "Lait",
	["Zucker"] = "Sucre",
	-- Schilder
	["KAKAO"] = "CACAO",
	["MILCH"] = "LAIT",
	["ZUCKER"] = "SUCRE",
	["ZUTATEN"] = "INGRÉDIENTS",
	["↑ KESSEL #"] = "↑  CUVE #",
	["KESSEL #"] = "CUVE #",
	["KESSEL Nº #"] = "CUVE Nº #",
	["NICHT ÖFFNEN"] = "NE PAS OUVRIR",
	["LAGER"] = "ENTREPÔT",
	["KÜHLRAUM"] = "CHAMBRE FROIDE",
	["PRESSE"] = "PRESSE",
	["FORMEN"] = "MOULES",
	["BAND"] = "CONVOYEUR",
	["UMKLEIDE"] = "VESTIAIRE",
	["⚡ HAUPTSTROM"] = "⚡  COURANT",
	["STROM"] = "ÉLECTRICITÉ",
	["FEINSTE KAKAO #"] = "CACAO FIN\n#",
	["NOTAUSGANG ↘"] = "SORTIE   ↘",
	["WERK #"] = "USINE #",
	["EMPFANG"] = "ACCUEIL",
	["PRODUKTION"] = "PRODUCTION",
	["HAUPTTOR"] = "PORTAIL",
	["ZU"] = "FERMÉ",
	-- Wandschriften und Schilder der umgebauten Räume
	["KAKAOWERK #"] = "CHOCOLATERIE #",
	["VERMISST"] = "DISPARU",
	["NACHTSCHICHT #"] = "ÉQUIPE DE NUIT #",
	["NICHT EINSCHALTEN"] = "NE PAS ALLUMER",
	["ER HÖRT DICH"] = "IL\nT'ENTEND",
	["BAND NIE STOPPEN"] = "NE JAMAIS ARRÊTER",
	["HALT STILL"] = "NE BOUGE PAS",
	["Nr. #"] = "Nº #",
	["SIE FRIEREN NICHT"] = "ILS N'ONT PAS FROID",
	["ZÄHL DIE SÄCKE"] = "COMPTE LES SACS",
	-- Schilder im Anbau
	["Kakao (Lager / Packhalle)"] = "Cacao (entrepôt / salle d'emballage)",
	["Milch (Kühlraum / Keller)"] = "Lait (chambre froide / cave)",
	["Zucker (Formenraum / Labor)"] = "Sucre (salle des moules / labo)",
	["MUSEUM"] = "MUSÉE",
	["TREPPENHAUS"] = "ESCALIER",
	["PACKHALLE"] = "EMBALLAGE",
	["LABOR"] = "LABO",
	["DIREKTION"] = "DIRECTION",
	["KELLER"] = "CAVE",
	["NUR FÜR PERSONAL"] = "RÉSERVÉ AU PERSONNEL",
	["WILLKOMMEN IM MUSEUM"] = "BIENVENUE AU MUSÉE",
	["HAUSORDNUNG #. Bleibt bei der Gruppe. #. Nichts anfassen. #. Zählt euch am Ende noch einmal nach."] = "RÈGLEMENT\n\n#. Restez en groupe.\n#. Ne touchez à rien.\n#. À la fin, recomptez-vous\nencore une fois.",
	["# Das Ei wird fertig"] = "#\nL'œuf est terminé",
	["# Kessel # wird gebaut"] = "#\nConstruction de la cuve #",
	["# Die Fabrik öffnet"] = "#\nL'usine ouvre",
	["GUSSFORM Nº #"] = "MOULE Nº #",
	["NIKOLAUSHASE misslungen"] = "LAPIN DE NOËL\nraté",
	["FUNDSACHEN bitte abholen"] = "OBJETS TROUVÉS\nà récupérer",
	["PRALINEN seit #"] = "PRALINES\ndepuis #",
	["DER NEUE #"] = "LE NOUVEAU\n#",
	["FAMILIE HASE #"] = "FAMILLE LAPIN\n#",
	["OSTERHASE #"] = "LAPIN DE PÂQUES\n#",
	["ERWACHSENE #,– KINDER FREI"] = "ADULTES\n#,–\n\nENFANTS\nGRATUIT",
	["KASSE"] = "CAISSE",
	["kommt noch"] = "à venir",
	["DAS GRÖSSTE SCHOKOLADEN-EI DER WELT Bitte nicht klopfen!"] = "LE PLUS GRAND ŒUF\nEN CHOCOLAT DU MONDE\nNe pas frapper !",
	["REZEPT # Er hat sich bewegt."] = "RECETTE #\nIl a bougé.",
	["REZEPT # zu weich"] = "RECETTE #\ntrop mou",
	["P"] = "P",
	-- Bleibt gleich
	["Nº #"] = "Nº #",
	["K"] = "K",
}

-- Liefert den französischen Text oder nil, wenn er noch fehlt
local function stueck(text)
	local schluessel = string.gsub(string.gsub(text, "^%s+", ""), "%s+$", "")
	schluessel = string.gsub(schluessel, "%s+", " ")
	local zahlen = {}
	schluessel = string.gsub(schluessel, "%d+", function(zahl)
		table.insert(zahlen, zahl)
		return "#"
	end)
	if schluessel == "" or schluessel == "#" then
		return text
	end
	local fr = FR[schluessel]
	if not fr then
		return nil
	end
	local i = 0
	return (string.gsub(fr, "#", function()
		i += 1
		return zahlen[i]
	end))
end

function M.franzoesisch(text)
	local ganz = stueck(text)
	if ganz then
		return ganz, true
	end
	local ergebnis, vollstaendig, stelle = "", true, 1
	while true do
		local beste, ende
		for _, zeichen in { "•", "/", "·" } do
			local a, b = string.find(text, "%s+" .. zeichen .. "%s+", stelle)
			if a and (not beste or a < beste) then
				beste, ende = a, b
			end
		end
		local teil = string.sub(text, stelle, beste and beste - 1 or -1)
		local fr = stueck(teil)
		vollstaendig = vollstaendig and fr ~= nil
		ergebnis ..= fr or teil
		if not beste then
			return ergebnis, vollstaendig
		end
		ergebnis ..= string.sub(text, beste, ende)
		stelle = ende + 1
	end
end

function M.t(text)
	if M.aktuell == "fr" then
		return (M.franzoesisch(text))
	end
	return text
end

return M
