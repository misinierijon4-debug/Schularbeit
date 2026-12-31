-- Deutsch und Französisch. Regel: Jeder Text, den man im Spiel sieht, steht hier in beiden Sprachen.
-- Im Code und in der Karte steht immer der deutsche Text, gezeigt wird Sprache.t(text).
-- Zahlen werden durch # ersetzt. Teile zwischen „ • “, „ / “ und „ · “ werden einzeln übersetzt.
local M = { aktuell = "de", SPRACHEN = { "de", "fr" } }

local FR = {
	["Die Rohre gluckern? Ab in den Spind!"] = "Les tuyaux font du bruit ? Cache-toi !",
	["Halt im Spind die Luft an, wenn er lauscht."] = "Retiens ton souffle dans le casier quand il écoute.",
	["Er hört dich, wenn du rennst."] = "Il t'entend quand tu cours.",
	["Versteck dich erst, wenn Alan dich nicht mehr sieht."] = "Attends qu'Alan te perde de vue avant de te cacher.",
	["Lauf um eine Ecke und versteck dich."] = "Tourne au coin et cache-toi.",
	["Welle! Bleib im Spind."] = "Vague ! Reste dans le casier.",
	["Welle! Hier bist du sicher."] = "Vague ! Ici, tu es en sécurité.",
	["Welle! Spind oder Steg!"] = "Vague ! Casier ou passerelle !",
	["Spind schmilzt!"] = "Le casier fond !",
	["Dreh dich um! Leuchte den Geist an!"] = "Retourne-toi et éclaire le fantôme !",
	["Alan hat dich gehört! Licht aus für"] = "Alan t'a entendu ! Lampe éteinte pendant",
	["Die Wand bricht! Folge den roten Pfeilen!"] = "Le mur casse ! Suis les flèches rouges !",
	["Rohr platzt! Bleib bei den Pfeilen!"] = "Le tuyau éclate ! Suis les flèches !",
	["Kisten kippen! Am Band entlang!"] = "Les caisses tombent ! Longe le tapis !",
	["Spind gesperrt"] = "Casier bloqué",

	-- Vorspann, Schlussbild und Sätze zur Geschichte
	["Morgen sollte Eröffnung sein."] = "Demain, c'était l'ouverture.",
	["Choco-Alan war das Maskottchen. Ganz aus Schokolade."] = "Choco-Alan était la mascotte. Tout en chocolat.",
	["Rezept #: Schokolade, die niemals schmilzt."] = "Recette # : un chocolat qui ne fond jamais.",
	["Dann lief Kessel # über."] = "Puis la cuve # a débordé.",
	["Und Alan machte die Augen auf."] = "Et Alan a ouvert les yeux.",
	["Er will nie wieder allein sein. Wen er fängt, der bleibt."] = "Il ne veut plus être seul. Qui il attrape reste ici.",
	["Heute Nacht"] = "Cette nuit",
	["Der Sockel ist leer."] = "Le socle est vide.",
	["Er weiß, dass du da bist."] = "Il sait que tu es là.",
	["Noch eine Nacht."] = "Encore une nuit.",
	["Du bist draußen."] = "Tu es dehors.",
	["Das Tor war für ihn zu. Du hast es geöffnet."] = "La porte était fermée pour lui. Tu l'as ouverte.",
	["Ohne Strom bleibt das Tor zu."] = "Sans courant, la porte reste fermée.",
	["Der Schlüssel steckt in einer Form. Nur Rezept # löst sie."] = "La clé est dans un moule. Seule la recette # l'ouvre.",
	["Der Direktor hat den Schlüssel vor Alan versteckt."] = "Le directeur a caché la clé pour qu'Alan ne la trouve pas.",
	["Er weiß, dass du gehen willst."] = "Il sait que tu veux partir.",
	["Werk #"] = "Usine #",
	["Vor vielen Jahren"] = "Il y a longtemps",
	["Überspringen »"] = "Passer  »",
	["Gleich geht es los …"] = "Ça commence bientôt …",
	["WERK"] = "USINE",
	["MORGEN ERÖFFNUNG!"] = "OUVERTURE DEMAIN !",
	["CHOCO-ALAN"] = "CHOCO-ALAN",
	["NACHTWACHE GESUCHT Eine Nacht. Gutes Geld. Keine Fragen zu Kessel #."] = "ON CHERCHE\nUN GARDIEN\n\nUne nuit.\nBien payé.\nPas de questions\nsur la cuve #.",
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
	["Alan hat dich gesehen! Lauf!"] = "Alan t'a vu ! Cours !",
	["Er kommt. Versteck dich!"] = "Il arrive. Cache-toi !",
	["Das Rohr platzt gleich. Weg hier!"] = "Le tuyau va éclater. Va-t'en !",
	-- Zusammenspielen
	["Komm her!"] = "Viens ici !",
	["Alan ist hier!"] = "Alan est là !",
	["Hilfe!"] = "À l'aide !",
	["Hab was gefunden!"] = "J'ai trouvé un truc !",
	["Tipp oben rechts auf die Namen, um zu rufen."] = "Touche les noms en haut à droite pour appeler.",
	["Die letzte liegt hinter dem Rolltor im Treppenhaus"] = "Le dernier est derrière le rideau de fer, à l'escalier",
	["Kakao (Tresor im Büro)"] = "Cacao (coffre-fort du bureau)",
	["Milch (Tresor im Büro)"] = "Lait (coffre-fort du bureau)",
	["Zucker (Tresor im Büro)"] = "Sucre (coffre-fort du bureau)",
	["Tresor"] = "Coffre-fort",
	["Kurbel"] = "Manivelle",
	["Kurbeln"] = "Tourner",
	["ALARM • An die Kurbeln neben dem Tor!"] = "ALARME • Aux manivelles, à côté du portail !",
	["Das Tor kreischt! Alan hält sich die Ohren zu. Schnell an die Kurbeln!"] = "Le portail hurle ! Alan se bouche les oreilles. Vite, aux manivelles !",
	["An der zweiten Kurbel ist noch Platz: Zu zweit geht es doppelt so schnell!"] = "La deuxième manivelle est libre : à deux, ça va deux fois plus vite !",
	["Code eingeben"] = "Entrer le code",
	["Die Bilder stehen auf der Tafel im Labor."] = "Les dessins sont au tableau du labo.",
	["Hebel ziehen"] = "Tirer le levier",
	["Falsch! Das hat Alan gehört!"] = "Raté ! Alan a entendu !",
	["hält fest"] = "tient bon",
	["Rolltor"] = "Rideau de fer",
	["Hochhalten"] = "Soulever",
	["Loslassen"] = "Lâcher",
	["Hebel"] = "Levier",
	["Umlegen"] = "Baisser",
	["ERSATZTEILE"] = "PIÈCES",
	["ZU SCHWER FÜR EINEN"] = "TROP LOURD\nTOUT SEUL",
	["Halt fest! Jetzt muss schnell jemand durch!"] = "Tiens bon ! Que quelqu'un passe vite !",
	["Halt fest, bis die Kette einrastet!"] = "Tiens bon jusqu'à ce que la chaîne se bloque !",
	["Eingerastet! Schnell durch, es fällt gleich wieder zu!"] = "Bloqué ! Passe vite, il va retomber !",
	["T: deinen Freunden etwas zurufen."] = "T : appeler tes amis.",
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
	-- Lobby
	["FREI"] = "LIBRE",
	["#/#"] = "#/#",
	["# s"] = "# s",
	["PERSONALEINGANG"] = "ENTRÉE DU PERSONNEL",
	["SO GEHT ES LOS Geht zusammen in einen Aufzug. Wartet, bis er losfährt."] = "POUR COMMENCER\nEntrez ensemble dans\nun ascenseur.\nAttendez le départ.",
	["BIS ZU # PERSONEN Allein: # Sekunden Zu zweit: # Sekunden Zu viert: # Sekunden"] = "JUSQU'À # PERSONNES\nSeul : # secondes\nÀ deux : # secondes\nÀ quatre : # secondes",
	["Geht zusammen in einen Aufzug"] = "Entrez ensemble dans un ascenseur",
	["Start in # s"] = "Départ dans # s",
	["Warte hier auf deine Freunde"] = "Attends tes amis ici",
	["Ihr seid #"] = "Vous êtes #",
	["Dieser Aufzug ist voll. Nimm einen anderen."] = "Cet ascenseur est plein. Prends-en un autre.",
	["Der Aufzug fährt los …"] = "L'ascenseur démarre…",
	["Zurück zur Lobby …"] = "Retour au lobby…",
	["Einen Moment noch …"] = "Encore un instant…",
	["Der Wechsel klappt noch nicht. Neuer Versuch."] = "Ça ne marche pas encore. Nouvel essai.",
	["Das hat nicht geklappt. Versuch es gleich noch einmal."] = "Ça n'a pas marché. Réessaie dans un instant.",
	["Warte auf deine Freunde #/#"] = "On attend tes amis #/#",
	["Noch eine Nacht?"] = "Encore une nuit ?",
	["Ohne Wahl geht es gleich weiter"] = "Sans choix, ça continue tout seul",
	["Nochmal"] = "Rejouer",
	["Zur Lobby"] = "Retour au lobby",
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
