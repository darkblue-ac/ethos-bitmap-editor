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

Jedes Element hat rechts ein Live-**Eigenschaften**-Panel (Position, Größe, Farbe, Strichstärke usw.), das per Eingabe oder über die kleinen Farbfelder bearbeitet wird — eine feste Palette aus kräftigen Farben: Schwarz, Weiß (Schalter), Grün #00f900 (Taster), Gelb #ffef00, Orange #ff9300 (proportional) und Blau #0096ff. Alle bleiben auch in RGB565 kräftig.

Bei Mehrfachauswahl (zwei oder mehr Elemente) wechselt das Panel in den Mehrfachauswahl-Modus mit:

- **Ausrichten** (Links / Mitte H / Rechts / Oben / Mitte V / Unten) und **Verteilen** (Horiz. verteilen / Vert. verteilen).
- **Gruppieren** / **Gruppierung aufheben**, damit eine Gruppe von Formen (z. B. ein Label + zugehöriger Zeigepfeil) sich danach gemeinsam verschieben und auswählen lässt.
- **Alle duplizieren** und **Alle löschen** für die gesamte Auswahl auf einmal.

Die üblichen Tastenkürzel funktionieren ebenfalls: Strg/Cmd+C/X/V zum Kopieren/Ausschneiden/Einfügen, Entf/Rücktaste zum Löschen, Pfeiltasten zum Verschieben.

**Spiegeln**: ⇋ spiegelt links/rechts, ⇵ oben/unten, immer an der Bildmitte; betroffen ist die Auswahl, ohne Auswahl alles. Texte bleiben lesbar.

**Rückgängig/Wiederholen**: Cmd/Strg+Z macht den letzten Schritt rückgängig, Cmd/Strg+Shift+Z (oder Strg+Y) stellt ihn wieder her; dazu gibt es die Buttons ↶ und ↷ oben. Beim Öffnen einer Vorlage oder eines Modellfelds beginnt der Verlauf neu.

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

## Funken & Modelle

Die App startet mit **Funken & Modelle** (zurück dorthin über den Button oben links). Dort verwaltest du alle Bilder pro Funke und Modell in einem Arbeitsordner:

```
EthosBitmaps/
├─ pixel-bitmap-designer.html
├─ templates/        Vorlagen (<Name>.json + Grundbild)
├─ radios/           eine JSON pro Funke: Bildschirme und Layouts
└─ models/<Funke>/<Modell>/
     model.json      welches Layout, welches Feld welche Datei hat
     <feld>.json     bearbeitbares Projekt
     <feld>.bmp      fertige RGB565-Bitmap für die Funke
```

- **Arbeitsordner wählen** (Chrome/Edge): Alles wird direkt in den Ordner geschrieben. Der Browser merkt sich den Ordner.
- **Desktop-App (Mac und Windows, empfohlen)**: `desktop/` verpackt dieselbe HTML mit Electron. Beim ersten Start wählst du den Arbeitsordner oder legst „EthosBitmaps“ in Dokumente an (bei einem leeren Ordner fragt sie, ob Standard-Vorlagen und Beispiel-Funken hinein sollen). Alles wird direkt gespeichert, die App merkt sich den Ordner. Die `.dmg` (Mac) und die `.exe` (Windows) lädst du unter [Releases](https://github.com/darkblue-ac/ethos-bitmap-editor/releases/latest) herunter. Die Apps sind nicht signiert: beim ersten Start „Dennoch öffnen“ (Mac, Systemeinstellungen › Datenschutz & Sicherheit) bzw. „Weitere Informationen › Trotzdem ausführen“ (Windows). Lokal: `cd desktop && npm install && npm start`.
- **Mac-App (empfohlen für Safari)**: `mac/Ethos Bitmap Editor.app` neben die HTML in den Arbeitsordner legen und doppelklicken. Die App startet einen kleinen Server nur auf diesem Mac (127.0.0.1, mit dem vorinstallierten Perl) und öffnet den Editor im Standardbrowser. Jede Änderung wird sofort im Ordner gespeichert, ohne ZIP. Etwa 15 Minuten nach dem Schließen des Tabs beendet sich die App von selbst. Beim ersten Start blockt macOS die nicht signierte App: Systemeinstellungen › Datenschutz & Sicherheit › „Dennoch öffnen“.
- **Safari/Firefox** können nicht in Ordner schreiben. Dort liest **Ordner einlesen…** den Arbeitsordner in den Browser ein. Der Stand bleibt im Browser gespeichert (auch nach Neuladen). Mit **Alles als ZIP sichern** kommen templates/, radios/ und models/ zurück auf die Platte; **ZIP laden** liest so eine Sicherung wieder ein. Erneutes Einlesen oder ZIP laden ersetzt den Browser-Stand komplett. Oben im Editor steht, wie viele Änderungen noch nicht auf der Platte sind; **Auf Platte sichern (ZIP)** lädt dann den ganzen Stand herunter. Vorlagen lassen sich im Editor über **Löschen** entfernen.
- **Funken**: Name, Bildschirme (z. B. Hauptdisplay 800×480 und Top-Display 320×240) und beliebig viele **Layouts** pro Bildschirm. **Beispiele anlegen** legt Tandem XE (11Lay, Top) und X-Lite R2 (XLITE) an.
- **Layout-Editor**: Felder ziehen und an den Griffen in der Größe ändern (Raster 1/2/5/10 px), x/y/w/h eintippen, Name und Typ (Bild oder anderes Widget) setzen, Reihenfolge ändern, duplizieren, spiegeln. Systemleiste, Fußleiste, der original freie Bereich (0,95 · 800×316) und der überlagerte Bereich (0,58 · 800×365) sind eingezeichnet. Die Prüfung meldet Überlappungen und Felder, die in Kopf- oder Fußleiste ragen.
- **Lua**: `system.registerLayout` einfügen (auskommentierte Zeilen werden ignoriert, ein Kommentar hinter dem Feld wird zum Namen) oder das Layout als `.lua` ausgeben.
- **Modelle**: pro Bildschirm ein Layout wählen und ein **Kürzel** vergeben (z. B. `actros`). Jedes Feld hat einen **Kurznamen** (z. B. `lu` für „links unten“), beide lassen sich ändern. Ein Bildfeld anklicken, rechts eine passende Vorlage wählen (gleiche Größe) oder leer anlegen, dann **Bearbeiten**. Im Editor speichert **Im Modell speichern** JSON und BMP. Feldnamen lassen sich auch hier überschreiben.
- **Editor mit Arbeitsordner**: Ist ein Arbeitsordner offen, dient der Editor nur noch zum Gestalten (Vorlagen und Modellfelder). „Projekt speichern/laden“ und der Einzel-Export sind dann ausgeblendet; ein einzelnes Bild lädt man im Modell über **Nur dieses Bild herunterladen**.
- **Varianten**: Pro Modell und Position können mehrere Bilder hinterlegt werden, z. B. je nach Schalterstellung (BmpPro schaltet per Regel um). Im Feld rechts **+ Variante** anlegen, leer, aus einer Vorlage oder als Kopie von Variante 1. Export: `<kürzel>_<kurzname>.bmp`, `<kürzel>_<kurzname>2.bmp`, … Ein Name pro Variante dient nur der Übersicht.
- **Vorlagen im Editor**: Sobald der Arbeitsordner offen ist, zeigt die linke Spalte alle Vorlagen mit Vorschau. Ein Klick öffnet die Vorlage zum Bearbeiten (**Vorlage speichern**, **Als Kopie speichern…**, **Umbenennen…**). Umbenennen ändert die Dateien in `templates/` und die Verweise in den Modellen. **+ Neue Vorlage** legt eine leere Vorlage in beliebiger Größe an. Beim Bearbeiten eines Modellfelds setzt ein Klick auf eine Vorlage deren Gestaltung ins Feld.
- **ZIP für die SD-Karte** (pro Modell oder alle Modelle einer Funke): Der Inhalt wird 1:1 auf die SD-Karte der Funke kopiert:

```
bitmaps/BmpPro/<kürzel>_<kurzname>.bmp   z. B. actros_lu.bmp, vom BmpPro-Widget direkt auswählbar
scripts/Lay<Key>/main.lua                je Layout ein Ordner, z. B. Key XLITE -> scripts/LayXLITE/main.lua
```

  Der Lua-Ordner heißt wie der Layout-Key mit „Lay“ davor und ist damit bei allen Funken mit gleichem Key gleich. Der Bildordner lässt sich pro Funke ändern (Standard `bitmaps/BmpPro`). Kurze Namen sparen Platz im Speicher des BmpPro-Widgets.

## Live-Vorlagen (LiveLabels)

Vorlagen können Schalterstellungen live auf der Funke anzeigen. In den Eigenschaften ordnet **Live** ein Element einem Geber zu (Schalter, Taster oder proportional) und legt seine Rolle fest. **Live-Vorlage für die Funke exportieren (ZIP)** erzeugt ein ZIP für die SD-Karte (Ordner `scripts/MT3D-LiveLabels/templates`, Widget ab 0.23.0). Auf der Funke wird dazu das Widget [MT3D LiveLabels](https://github.com/darkblue-ac/Ethos_Lua_LiveLabels) gebraucht, das ein eigenes Repo hat. **Mitgelieferte Vorlagen …** öffnet die Vorlagen, die auch im Widget liegen, und kann sie in den Arbeitsordner übernehmen. Unter **Angaben für die Funke** stehen Dateiname, Formatname im Menü (z. B. XE-Top) und Bezeichnung (z. B. Links). So braucht eine neue Funke keine Änderung am Widget.

Die Quellen liegen in `templates/Live*.json`. Nach einer Änderung dort `python3 tools/embed_live.py` ausführen, das aktualisiert Editor und Desktop-App.

## Projekt speichern/laden

Unabhängig von Templates schreibt **"Projekt speichern (.json)"** den kompletten aktuellen Zustand (Leinwandgröße, Hintergrundfarbe, alle Elemente sowie das Hintergrundbild, falls geladen) in eine einzelne `.json`-Datei; **"Projekt laden"** stellt diesen wieder her. Das ist die allgemeine "meine Arbeit sichern"-Option — unabhängig davon, ob sie an ein Template gebunden ist.

## Export-Format: warum 16-Bit RGB565 BMP

**"Bitmap exportieren (16-Bit RGB565 .bmp)"** rendert die Leinwand in exakter Pixelgröße und speichert sie als 16-Bit RGB565-`.bmp` mit `BITFIELDS`-Header (`BITMAPINFOHEADER` + explizite R/G/B-Bitmasken, Pixelzeilen bottom-up, auf 4 Byte aufgefüllt).

Der Hinweistext in der App sagt es klar: "Dieses exakte Format wird zwingend benötigt, damit FrSky Ethos die Bitmap korrekt einlesen kann — ein normales 24-Bit-BMP oder PNG wird dort nicht erkannt." Farben werden pro Pixel von 8-Bit RGB auf 5-6-5 Bit (32/64/32 Stufen) umgerechnet — deshalb ist auch die Standardfarbpalette des Editors auf einige wenige Farben beschränkt, die bereits als sauber RGB565-tauglich verifiziert wurden.

### Kantenglättung

Standardmäßig ist der Schalter **"Kanten glätten (Zwischenfarben auf 565 gerundet)"** über dem Export-Button an: Formen und Text werden wie im Browser üblich geglättet, und die Zwischenfarben an den Kanten werden auf die nächste RGB565-Farbe gerundet, auch in der Vorschau, sodass man sieht, was exportiert wird. Dadurch kommen zusätzliche Farben in die Datei, und vor einer Schlüsselfarbe entsteht ein Saum, weil die Kante mit dem Hintergrund gemischt wird.

Schaltet man ihn aus, zeichnet der Editor mit **harten Kanten**: Jedes Element wird zuerst auf einer eigenen Ebene gezeichnet und jedes Pixel danach entweder verworfen (weniger als zur Hälfte bedeckt) oder auf genau eine der Farben des Elements gesetzt. Die Bitmap enthält dann nur die Farben, die tatsächlich verwendet wurden (Hintergrund + Elementfarben). Das ist am saubersten für Transparenz per Schlüsselfarbe, die Ränder sehen aber treppig aus. Die Einstellung wird mit dem Projekt gespeichert.

## Status

🚧 In Arbeit.

## Lizenz

MIT