-- Deutsch und Französisch. Regel: Jeder Text, den man im Spiel sieht, steht hier in beiden Sprachen.
-- Im Code und in der Karte steht immer der deutsche Text, gezeigt wird Sprache.t(text).
-- Zahlen werden durch # ersetzt. Teile zwischen „ • “, „ / “ und „ · “ werden einzeln übersetzt.
local M = { aktuell = "de", SPRACHEN = { "de", "fr" } }

local FR = {
	["Gelbe Sicherung am Empfang"] = "Fusible jaune à l’accueil",
	["Gelbe Sicherungen suchen"] = "Cherche les fusibles jaunes",
	["Lärm lockt Alan an."] = "Le bruit attire Alan.",
	["Sicherungen #/#"] = "Fusibles #/#",
	["Eingesetzt #/#"] = "Installés #/#",
	["Zutaten #/#"] = "Ingrédients #/#",
	["Such am Empfang."] = "Cherche à l’accueil.",
	["Such im Stromraum."] = "Cherche dans la salle électrique.",
	["Such in der Umkleide."] = "Cherche au vestiaire.",
	["Such am Fließband."] = "Cherche près du tapis roulant.",
	["Such im Museum."] = "Cherche au musée.",
	["Such im Treppenhaus."] = "Cherche dans l’escalier.",
	["Such im Büro."] = "Cherche au bureau.",
	["Such im Labor."] = "Cherche au labo.",
	["Such im Keller."] = "Cherche à la cave.",
	["Such im Formenraum."] = "Cherche dans la salle des moules.",
	["Such im Kühlraum."] = "Cherche dans la chambre froide.",
	["Such im Lager."] = "Cherche dans l’entrepôt.",
	["Such in der Packhalle."] = "Cherche dans la salle d’emballage.",
	["Zum Kasten im Stromraum"] = "Au boîtier de la salle électrique",
	["Zum Rolltor im Treppenhaus"] = "Au rideau de fer dans l’escalier",
	["Zieh an der Kette."] = "Tire sur la chaîne.",
	["Halte die Kette fest."] = "Tiens la chaîne.",
	["Zieh den Hebel."] = "Tire le levier.",
	["Geh durch und zieh den Hebel."] = "Passe et tire le levier.",
	["Sicherung in der Kammer holen"] = "Prends le fusible dans la réserve",
	-- Besonderheit der Nacht
	["Echo im Blech"] = "Écho métallique",
	["Dosen klingen zweimal."] = "Les boîtes résonnent deux fois.",
	["Expressguss"] = "Moulage express",
	["Schlüssel nach # s"] = "Clé après # s",
	["Offene Lieferung"] = "Livraison ouverte",
	["Alle Zutaten auch außerhalb des Tresors"] = "Tout se trouve aussi hors du coffre",
	["Lieferschein"] = "Bon de livraison",
	["Kakao (Packhalle)"] = "Cacao (salle d'emballage)",
	["Milch (Keller)"] = "Lait (cave)",
	["Zucker (Labor)"] = "Sucre (labo)",
	-- Schichtzettel nach der Runde
	["Gemeinsam eine Statue befreit!"] = "Ensemble, vous avez libéré une statue !",
	["# Statuen befreit. Wer wischt die Schokolade weg?"] = "# statues libérées. Qui essuie le chocolat ?",
	["# Dosen. Wer räumt das auf?"] = "# boîtes. Qui va ranger tout ça ?",
	["Kurze Schicht. Der Kaffee ist noch warm."] = "Courte nuit. Le café est encore chaud.",
	["Sicherungen: #/#. Es knistert schon."] = "Fusibles : #/#. Ça grésille déjà.",
	["Der Strom läuft. Die Stromrechnung auch."] = "Le courant passe. La facture aussi.",
	["Zutaten: #/#. Das wird noch ein Kuchen."] = "Ingrédients : #/#. Bientôt un gâteau !",
	["Kessel # ist voll. Genascht hat natürlich niemand."] = "La cuve # est pleine. Personne n'a goûté, bien sûr.",
	["Der Schlüssel lag schon bereit. So nah!"] = "La clé était déjà prête. Si près du but !",
	["Den Schlüssel hattet ihr schon. Fast Feierabend!"] = "La clé était déjà à vous. Presque fini !",
	["Das Tor stand schon offen. Alan mag keinen Durchzug."] = "Le portail était ouvert. Alan déteste les courants d'air.",
	["Feierabend! Alan putzt heute allein."] = "Fini pour ce soir ! Alan nettoie tout seul.",
	-- Ottos Heft und die freiwillige Herausforderung
	["Ottos Heft"] = "Le carnet d’Otto",
	["Nachtwache Otto"] = "Otto, gardien de nuit",
	["Das Heft klemmt. Versuch es gleich noch einmal."] = "Le carnet est coincé. Réessaie dans un instant.",
	["Noch leer. Die Zettel liegen in der Fabrik."] = "Encore vide. Les notes sont dans l’usine.",
	["Du hast alle meine Zettel gefunden. Dann hat mir wenigstens einer geglaubt."] = "Tu as trouvé toutes mes notes. Au moins une personne m’a cru.",
	["NACHT ÜBERSTANDEN"] = "NUIT SURMONTÉE",
	["Herausforderung"] = "Défi",
	["Keine Raumtipps, am Tor weniger Zeit. Nur wenn alle wollen."] = "Sans indices, moins de temps au portail. Si tous sont d’accord.",
	["Keine Raumtipps, am Tor weniger Zeit."] = "Sans indices, moins de temps au portail.",
	["Keine Raumtipps."] = "Sans indices de salle.",
	["Normale Nacht"] = "Nuit normale",
	["Nicht alle wollten die Herausforderung."] = "Tout le monde ne voulait pas du défi.",
	-- Alans falsche Antwort aus dem Rohr
	["Eine Nacht. Gutes Geld."] = "Une nuit. Bien payé.",
	["Hihihi …"] = "Hi hi hi…",
	-- Bildreihe
	["Bilder sind unterwegs!"] = "Images envoyées !",
	["Nicht angekommen. Tipp die Bilder noch einmal."] = "Pas reçu. Touche encore les images.",
	["Bilder im Labor → Tresor im Büro"] = "Images au labo → coffre au bureau",
	["Ruf die vier Bilder."] = "Envoie les quatre images.",
	["Merke dir die Bilder."] = "Mémorise les images.",
	["Stell die Bilder ein."] = "Règle les images.",
	["Zutat aus dem Tresor holen"] = "Prends l’ingrédient dans le coffre",
	["Oben in Kessel # füllen"] = "Verse en haut dans la cuve #",
	["Klopfen"] = "Frapper",
	["Schon halb frei!"] = "La moitié est faite !",
	["Bleib bei der Statue."] = "Reste près de la statue.",
	["Nimm das freie Rad!"] = "Prends la manivelle libre !",
	["Klopf von innen!"] = "Frappe de l’intérieur !",
	["Hilfe gerufen"] = "Appel envoyé",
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
	["Genau darauf hat er gewartet."] = "C'est exactement ce qu'il attendait.",
	["Werk #"] = "Usine #",
	["Vor vielen Jahren"] = "Il y a longtemps",
	["Überspringen »"] = "Passer  »",
	["Gleich geht es los …"] = "Ça commence bientôt …",
	["WERK"] = "USINE",
	["MORGEN ERÖFFNUNG!"] = "OUVERTURE DEMAIN !",
	["CHOCO-ALAN"] = "CHOCO-ALAN",
	["NACHTWACHE GESUCHT Eine Nacht. Gutes Geld. Keine Fragen zu Kessel #. Gez. A."] = "ON CHERCHE\nUN GARDIEN\n\nUne nuit.\nBien payé.\nPas de questions\nsur la cuve #.\n\nSigné : A.",
	["Zettel"] = "Note",
	["Lesen"] = "Lire",
	["Zettel #/#"] = "Notes #/#",
	["Alle Zettel gefunden. Jetzt kennst du die Wahrheit."] = "Toutes les notes trouvées. Tu connais la vérité.",
	["Die Anzeige war von ihm. Er brauchte dich für das Tor."] = "L'annonce venait de lui. Il avait besoin de toi pour la porte.",
	["Nachtwache Otto, erste Nacht"] = "Otto, gardien, première nuit",
	["Nachtwache Otto, zweite Nacht"] = "Otto, gardien, deuxième nuit",
	["Nachtwache Otto, dritte Nacht"] = "Otto, gardien, troisième nuit",
	["Nachtwache Otto, vierte Nacht"] = "Otto, gardien, quatrième nuit",
	["Nachtwache Otto, fünfte Nacht"] = "Otto, gardien, cinquième nuit",
	["Nachtwache Otto, letzte Nacht"] = "Otto, gardien, dernière nuit",
	["Der Direktor"] = "Le directeur",
	["Leichtes Geld! Auf dem Sockel steht eine Figur aus Schokolade. Ich glaube, sie hat gerade gelächelt."] = "De l'argent facile ! Il y a une figure en chocolat sur le socle. Je crois qu'elle vient de sourire.",
	["In den Spinden hängen noch die Jacken der anderen Wachen. Keiner hat seine abgeholt."] = "Les vestes des autres gardiens sont encore dans les casiers. Personne n'est venu les chercher.",
	["Gestern hat Alan auf den alten Fotos zur Seite geschaut. Heute schaut er auf jedem Foto mich an."] = "Hier, sur les vieilles photos, Alan regardait sur le côté. Aujourd'hui, il me regarde sur chaque photo.",
	["Die Statuen sind keine Figuren. Eine trägt die Uhr der letzten Nachtwache. Sie tickt noch."] = "Les statues ne sont pas des figures. L'une porte la montre du dernier gardien. Elle marche encore.",
	["Ich habe den Torschlüssel in Schokolade gegossen. Nur Rezept # holt ihn heraus. Alan darf nie nach draußen!"] = "J'ai coulé la clé de la porte dans du chocolat. Seule la recette # peut la libérer. Alan ne doit jamais sortir !",
	["Alan kann Rezept # nicht kochen. Alles klebt an seinen Händen fest. Er bräuchte einen Menschen dafür."] = "Alan ne peut pas faire la recette #. Tout colle à ses mains. Il lui faudrait un humain.",
	["Der Direktor ist seit Jahren weg. Wer hat dann die Anzeige geschrieben? Unten steht nur ein A."] = "Le directeur est parti depuis des années. Alors, qui a écrit l'annonce ? En bas, il y a juste un A.",
	["Alan hat uns hergeholt! Wer zu langsam ist, bleibt bei ihm. Wer es schafft, macht ihm das Tor auf."] = "C'est Alan qui nous a fait venir ! Les lents restent avec lui. Celui qui réussit lui ouvre la porte.",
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
	["Ein Freund kann dich retten. Sonst kostet es in # s ein Leben."] = "Un ami peut te sauver. Sinon, dans # s, tu perds une vie.",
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
	-- Alan entkommen
	["Alan passt nicht durch"] = "Alan ne passe pas dessous",
	["Gitter runter!"] = "Baisse la grille !",
	["Macht Alan benommen"] = "Ça assomme Alan",
	["Dampf ablassen!"] = "Lâche la vapeur !",
	["Losreißen!"] = "Libère-toi !",
	["Schnell, drück!"] = "Vite, appuie !",
	["Alan hat dich! Reiß dich los!"] = "Alan te tient ! Libère-toi !",
	["Losgerissen! Lauf!"] = "Tu es libre ! Cours !",
	["Er ist benommen. Lauf!"] = "Il est sonné. Cours !",
	["Rote Hebel an den Türen halten ihn auf!"] = "Les leviers rouges près des portes l'arrêtent !",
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
	["Spieluhr aufziehen"] = "Remonter la boîte à musique",
	["In # Sekunden klappert es hier. Schleich weg!"] = "Ça va claquer ici dans # secondes. File en douce !",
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
	["Der Aufzug ist voll. Gleich ist er wieder da."] = "L’ascenseur est plein. Il revient bientôt.",
	["Der Aufzug ist voll. In # s ist er wieder da."] = "L’ascenseur est plein. Il revient dans # s.",
	["Der Aufzug ist in # s wieder da."] = "L’ascenseur revient dans # s.",
	["Die Tür ist voll. In # s geht sie wieder auf."] = "C’est complet. La porte rouvre dans # s.",
	["Die Tür geht in # s wieder auf."] = "La porte rouvre dans # s.",
	["WIEDER DA IN # s"] = "RETOUR DANS # s",
	["VOLL · # s"] = "COMPLET · # s",
	["BALD GEÖFFNET"] = "BIENTÔT OUVERT",
	["DIE FABRIK"] = "L’USINE",
	["HASANS KIRMES"] = "LA KERMESSE DE HASAN",
	["ROANS NACHSITZEN"] = "LA RETENUE DE ROAN",
	["RITAS PUPPENHAUS"] = "LA MAISON DE RITA",
	["TEST: KUNSTSTUNDE"] = "ESSAI : COURS DE DESSIN",
	["ZUR LOBBY"] = "RETOUR AU LOBBY",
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
