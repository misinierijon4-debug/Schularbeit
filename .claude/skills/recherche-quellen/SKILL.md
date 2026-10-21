---
name: recherche-quellen
description: Seriöse Recherche für Schularbeiten – vertrauenswürdige Quellen finden, Fakten gegenprüfen, Quellenverzeichnis und Zitate korrekt anlegen, Bildrechte (Creative Commons, Wikimedia) klären. Nutzen, wenn für ein Referat, eine Präsentation, ein Handout oder eine Ausarbeitung Informationen gesammelt oder Quellen angegeben werden müssen.
---

# Recherche & Quellen

## Grundregel

**Nichts erfinden.** Keine ausgedachten Zahlen, Zitate, Studien, Autoren oder URLs.
Jede Aussage in der fertigen Arbeit muss sich einer Quelle in `quellen.md` zuordnen
lassen. Was sich nicht belegen lässt, wird weggelassen oder dem Nutzer als unsicher gemeldet.
Wenn keine Websuche verfügbar ist, das offen sagen und Quellen nur nennen, wenn sie
sicher existieren – der Nutzer soll sie dann selbst öffnen und prüfen.

## Quellen bewerten

Bevorzugt (in dieser Reihenfolge, je nach Fach):
1. Offizielle/staatliche Stellen: Statistisches Bundesamt (Destatis), Statistik Austria,
   Bundesamt für Statistik (CH), Eurostat, Bundesministerien, Umweltbundesamt, RKI, WHO, UN.
2. Bildungsangebote: Bundeszentrale für politische Bildung (bpb.de), planet-schule.de,
   Landeszentralen, LeMO (Deutsches Historisches Museum), Museen, Universitäten.
3. Fachliteratur, Schulbücher, wissenschaftliche Übersichtsartikel.
4. Qualitätsmedien (Tagesschau, ZDF, Deutschlandfunk, ORF, SRF, Spiegel, Zeit, FAZ, SZ …).
5. Wikipedia **nur als Einstieg**: die dort verlinkten Belege lesen und diese zitieren.

Vermeiden: Foren, Blogs ohne Autor, Social Media, Hausaufgaben-Portale, KI-generierte
Seiten, Werbung/Herstellerseiten (außer als Beispiel für Werbung).

Prüffragen pro Quelle: Wer schreibt (Expertise)? Wann (aktuell genug)? Warum (Interesse,
Werbung, Meinung)? Wird belegt? Wichtige Zahlen und überraschende Aussagen mit
**einer zweiten unabhängigen Quelle** gegenprüfen.

## Notizen (`recherche.md`)

Fakten stichpunktartig, jeweils mit Quellenkürzel:

```
- Die Berliner Mauer war ca. 155 km lang (rund um West-Berlin). [Q3]
- „Das tritt nach meiner Kenntnis … sofort, unverzüglich.“ – G. Schabowski, 9.11.1989 [Q1]
```

Wörtliche Zitate exakt übernehmen und als Zitat kennzeichnen; alles andere in eigenen
Worten zusammenfassen (kein Copy-Paste ganzer Absätze).

## Quellenverzeichnis (`quellen.md`)

Gibt die Schule eine Zitierweise vor, diese verwenden. Sonst dieses einfache Schema:

- **Internetquelle:** Autor/Herausgeber (Jahr): *Titel der Seite*. URL (abgerufen am TT.MM.JJJJ).
- **Buch:** Nachname, Vorname (Jahr): *Titel*. Ort: Verlag, S. xx.
- **Zeitungsartikel:** Autor (Datum): Titel. In: *Zeitung*. URL (abgerufen am …).
- **Video:** Urheber (Jahr): *Titel* [Video]. Plattform. URL (abgerufen am …).

Mit Kürzel `[Q1]`, `[Q2]` … durchnummerieren, damit Folien und Notizen darauf verweisen.

## Bilder & Medien

- Nur Bilder mit klarer Lizenz: **Wikimedia Commons** (Lizenz auf der Dateiseite prüfen),
  Unsplash, Pexels, Pixabay, gemeinfreie Werke, eigene Fotos/Grafiken.
- CC-Lizenzen erfordern die **TULLU**-Angabe: **T**itel, **U**rheber, **L**izenz (mit Link),
  **L**izenz-**U**rsprungsort (Quelle). Beispiel:
  „Berlin Wall 1989“ von J. Doe, CC BY-SA 4.0, via Wikimedia Commons.
- Kurzer Bildnachweis klein auf der Folie, vollständig im Quellenverzeichnis.
- Diagramme lieber selbst aus belegten Daten erstellen (Quelle der Daten angeben) als
  fremde Grafiken zu kopieren.
- Lade Bilder herunter in `build/` des Projekts und notiere die Herkunft sofort in `quellen.md`.

## Ergebnis an den Nutzer

Kurz zusammenfassen: wichtigste Erkenntnisse, Anzahl und Art der Quellen, Unsicherheiten
oder widersprüchliche Angaben (mit Empfehlung, wie damit umgehen).
