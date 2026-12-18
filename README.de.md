# Ethos Bitmap Editor

Ein Bitmap-Editor als einzelne HTML-Datei (läuft komplett im Browser) zum Erstellen der Label-Bilder für unser eigenes FrSky-Ethos-Widget — Schalterbeschriftungen, Pfeile und Anmerkungen, direkt über ein Referenzbild des Widgets gezeichnet.

Die Oberfläche gibt es auf Deutsch und Englisch (umschaltbar über die Buttons **DE** / **EN** in der Werkzeugleiste); dieses Dokument bezieht sich auf die deutsche Oberfläche. Die englische Version dieses Dokuments liegt in [README.md](README.md).

## Warum

Unser Ethos-Widget zeigt kleine Grafiken auf dem Sender-Display (z. B. Beschriftungen für Schalter, Hinweistexte, Pfeile, die auf Bedienelemente zeigen). Diese Bilder müssen exakt zur Pixelgröße des Widgets passen und in einem Format vorliegen, das Ethos tatsächlich laden kann. Dieser Editor existiert, damit jeder im Team eine einzelne HTML-Datei öffnen, das Label zeichnen und eine Bitmap exportieren kann, die einfach funktioniert — ohne Bildbearbeitungsprogramm und ohne manuelle Formatkonvertierung.

## Überblick

Der Editor läuft komplett im Browser (kein Build-Schritt, kein Server — einfach die `.html`-Datei öffnen). Es gibt drei Bereiche:

- **Links** — **Leinwand**-Größe/Hintergrund, **Vorlagen (Templates)**, **Projekt** speichern/laden und **Export**.
- **Mitte** — die Zeichenfläche mit Werkzeugleiste (Sprachumschalter, Werkzeuge, Zoom).
- **Rechts** — **Eigenschaften** des/der ausgewählten Elemente sowie eine Liste der **Elemente**.

## Controls (Zeichenwerkzeuge)

Die Werkzeugleiste bietet sechs Werkzeuge:

- **Wähl.** — Element per Klick auswählen (laut Hinweistext in der Leiste: "Shift+Klick = Mehrfachauswahl · Ziehen im Leerraum = Rahmenauswahl"). Ausgewählte Formen zeigen Anfasspunkte zum Verändern der Größe; die Pfeiltasten verschieben die Auswahl um 1px.
- **Linie** / **Pfeil** — durch Ziehen zeichnen. Im Eigenschaften-Panel lassen sich **Pfeilspitzen** auf "Einseitig (nur Ende)" oder "Beidseitig" stellen, sowie **Gebogen (Kreisbogen)** aktivieren — dabei ersetzen numerische Felder für **Startwinkel (°)** / **Bogenlänge (°)** die Endpunkt-Anfasser. Nützlich, um von einer bestimmten Richtung auf einen Schalter zu zeigen (0° = rechts, 90° = unten, negative Bogenlänge = gegen den Uhrzeigersinn).
- **Kreis** und **Rechteck** — durch Ziehen zeichnen; beide unterstützen "Fläche füllen (mit Füllfarbe unten)" mit getrennter **Rahmenfarbe** / **Füllfarbe**.
- **Text** — per Klick platzieren. Eigenschaften umfassen **Textinhalt**, **Schriftgröße**, **Schriftart**, **Ausrichtung**, "fett", Drehung in 90°-Schritten ("Um 90° drehen") und **Hochkant (Buchstaben untereinander)** für Labels, die von oben nach unten gelesen werden.

Jedes Element hat rechts ein Live-**Eigenschaften**-Panel (Position, Größe, Farbe, Strichstärke usw.), das per Eingabe oder über die kleinen Farbfelder bearbeitet wird — eine feste Palette, abgestimmt auf Farben, die bereits in den Referenz-Bitmaps geprüft wurden, damit Exporte innerhalb sicherer RGB565-Werte bleiben.

Bei Mehrfachauswahl (zwei oder mehr Elemente) wechselt das Panel in den Mehrfachauswahl-Modus mit:

- **Ausrichten** (Links / Mitte H / Rechts / Oben / Mitte V / Unten) und **Verteilen** (Horiz. verteilen / Vert. verteilen).
- **Gruppieren** / **Gruppierung aufheben**, damit eine Gruppe von Formen (z. B. ein Label + zugehöriger Zeigepfeil) sich danach gemeinsam verschieben und auswählen lässt.
- **Alle duplizieren** und **Alle löschen** für die gesamte Auswahl auf einmal.

Die üblichen Tastenkürzel funktionieren ebenfalls: Strg/Cmd+C/X/V zum Kopieren/Ausschneiden/Einfügen, Entf/Rücktaste zum Löschen, Pfeiltasten zum Verschieben.

## Vorlagen (Templates)

Die Idee hinter Templates: einmal über einem Referenzbild zeichnen (z. B. ein Screenshot des Widgets oder eines bestimmten Bedienelement-Clusters) und dieses Layout später für ähnliche Bilder wiederverwenden.

1. **"Vorlagen-Ordner wählen…"** klicken und einen Ordner mit Referenzbildern (PNG/JPG/BMP/etc.) auswählen.
2. Der Editor zeigt eine Thumbnail-Übersicht aller Bilder in diesem Ordner. Bilder mit bereits gespeichertem Layout sind mit ★ markiert.
3. Klick auf ein Thumbnail lädt das Bild als Leinwand-Hintergrund und stellt — falls vorhanden — alle Formen/Texte (Position, Farbe, Schrift, alles) aus einer gleichnamigen `.json`-Datei wieder her.
4. Nach dem Anordnen der Labels einen **Template-Namen (Dateiname ohne Endung)** eingeben und **"Als Template speichern (inkl. Textfelder)"** klicken, um `<Name>.json` neben das Bild zu schreiben — dabei werden "Position/Farbe/Schrift aller aktuellen Elemente" in dieser Datei gespeichert.

Zwei Speicherwege, je nach Browser-Unterstützung:
- Browser mit **File System Access API** (z. B. Chrome/Edge) erhalten Schreibzugriff auf den Ordner, sodass die `.json` direkt neben dem Bild abgelegt wird ("Dein Browser unterstützt Schreibzugriff…").
- Andere Browser erhalten nur Lesezugriff über eine Ordnerauswahl; hier löst Speichern einen normalen Datei-Download aus, den man die `.json` manuell in den Vorlagenordner legen muss ("Dein Browser erlaubt nur Lesezugriff auf Ordner…").

Templates speichern nur die Vektor-Elemente (Formen/Texte), nicht das Referenzbild selbst — das Bild bleibt eine separate Datei, sodass sich dieselbe Layout-Logik über verschiedene Referenzbilder hinweg wiederverwenden lässt.

## Projekt speichern/laden

Unabhängig von Templates schreibt **"Projekt speichern (.json)"** den kompletten aktuellen Zustand (Leinwandgröße, Hintergrundfarbe, alle Elemente sowie das Hintergrundbild, falls geladen) in eine einzelne `.json`-Datei; **"Projekt laden"** stellt diesen wieder her. Das ist die allgemeine "meine Arbeit sichern"-Option — unabhängig davon, ob sie an ein Template gebunden ist.

## Export-Format: warum 16-Bit RGB565 BMP

**"Bitmap exportieren (16-Bit RGB565 .bmp)"** rendert die Leinwand in exakter Pixelgröße und speichert sie als 16-Bit RGB565-`.bmp` mit `BITFIELDS`-Header (`BITMAPINFOHEADER` + explizite R/G/B-Bitmasken, Pixelzeilen bottom-up, auf 4 Byte aufgefüllt).

Der Hinweistext in der App sagt es klar: "Dieses exakte Format wird zwingend benötigt, damit FrSky Ethos die Bitmap korrekt einlesen kann — ein normales 24-Bit-BMP oder PNG wird dort nicht erkannt." Farben werden pro Pixel von 8-Bit RGB auf 5-6-5 Bit (32/64/32 Stufen) umgerechnet — deshalb ist auch die Standardfarbpalette des Editors auf einige wenige Farben beschränkt, die bereits als sauber RGB565-tauglich verifiziert wurden.

### Harte Kanten vs. Glättung

Standardmäßig zeichnet der Editor mit **harten Kanten**: Browser glätten Formen und Text immer, deshalb wird jedes Element zuerst auf einer eigenen Ebene gezeichnet und jedes Pixel danach entweder verworfen (weniger als zur Hälfte bedeckt) oder auf genau eine der Farben des Elements gesetzt. Die Bitmap enthält damit nur die Farben, die tatsächlich verwendet wurden (Hintergrund + Elementfarben). Das ist am saubersten für RGB565 und für Transparenz per Schlüsselfarbe. Die Ränder sehen dafür etwas treppig aus.

Der Schalter **"Kanten glätten (Zwischenfarben auf 565 gerundet)"** über dem Export-Button schaltet die Kantenglättung wieder ein. Die Zwischenfarben an den Kanten werden auf die nächste RGB565-Farbe gerundet, auch in der Vorschau, sodass man sieht, was exportiert wird. Dadurch kommen zusätzliche Farben in die Datei, und vor einer Schlüsselfarbe entsteht trotzdem ein Saum, weil die Kante mit dem Hintergrund gemischt wird. Die Einstellung wird mit dem Projekt gespeichert.

## Status

🚧 In Arbeit.

## Lizenz

MIT