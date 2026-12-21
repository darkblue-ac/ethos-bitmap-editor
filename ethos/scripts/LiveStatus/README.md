# LiveStatus – Live-Anzeige für FrSky Ethos

LiveStatus zeigt eine Vorlage aus dem Ethos Bitmap Editor als Widget an:
Grafik, aktuelle Schalterstellung und Texte, die man pro Modell direkt an
der Funke beschriftet.

## Ablauf

1. **Vorlage im Editor bauen** (einmal pro Display und Funke)
   - Grafik wie gewohnt zeichnen.
   - Element wählen und rechts unter „Live“ einen **Geber** zuordnen, z. B.
     „Licht“. Art: Schalter, Taster oder proportional.
   - **Rolle** festlegen:
     - Text: *Beschriftung* (Überschrift) oder *Stellung oben/links, Mitte, unten/rechts*
     - Pfeil, Linie, Bogen: *Weg mit Marker* (Punkt = rastet,
       Schieber = proportional) oder *Symbol* (wird grau, wenn nicht belegt)
     - Kreis: *Symbol* oder *Drück-Anzeige* (leuchtet beim Drücken)
     - Linie: *Zeiger* (dreht sich mit dem Wert)
   - Haken **„Text auf der Funke pro Modell änderbar“** bei jedem Text, den man pro Modell
     umbenennen will. Texte ohne Haken bleiben fest.
   - Über die Vorschau unter der Elementliste kann man Stellungen und
     „nicht belegt“ durchprobieren.
   - **„Live-Vorlage für die Funke exportieren (ZIP)“** erzeugt ein ZIP, das
     man direkt auf die SD-Karte entpackt. Darin: `<Name>.lua` und ein Ordner
     `<Name>/` mit geglätteten Bildern (Hintergrund `bg.png` und je Geber-Form
     eine Maske, die die Funke grün, grau usw. einfärbt).
     Beim SD-ZIP-Export kommen alle Live-Vorlagen automatisch mit.
   - Bei änderbaren Texten kann man eine **max. Breite** angeben. Die Funke
     wählt die größte Schrift, die hineinpasst (leer = Breite des Textes im
     Editor + 20 %).

2. **Auf die SD-Karte**
   ```
   /scripts/LiveStatus/main.lua
   /scripts/LiveStatus/vorlagen/<Name>.lua
   /scripts/LiveStatus/vorlagen/<Name>/bg.png, e1.png, …
   ```

3. **An der Funke, pro Modell**
   - Widget „LiveStatus“ auf eine Bildschirmseite legen, Konfigurieren.
     Es gibt nur dieses eine Widget für alle Formate.
   - **Format** wählen (z. B. 320x240, 100x228, 198x100). Das Format, das
     genau auf die Widget-Fläche passt, steht oben und ist mit „passt“
     markiert.
   - **Vorlage** in diesem Format wählen.
   - Pro Geber: Schalter/Geber zuordnen, bei Bedarf Richtung umkehren,
     „Ohne Funktion (grau)“ wenn das Modell den Schalter nicht nutzt.
   - Die änderbaren Texte stehen direkt darunter.

## Wann wird was angezeigt?

- **Die Stellung des Schalters entscheidet.** Jede Stellung hat ihren Text;
  der aktive leuchtet grün, die anderen sind dunkelgrau. Proportionale Geber
  bleiben in ihrer Farbe, der Schieber wandert mit.
- **Flugphasen (optional):** Oben im Menü „Texte für“ eine Flugphase wählen.
  Dort eingetragene Texte gelten nur in dieser Phase; ein leeres Feld heißt
  „wie Standard“. Flugphasen erscheinen in der Liste, sobald sie einmal aktiv
  waren.
- Es gibt bewusst **keine kompletten Konfigurationen pro Flugphase**.
  Wer kompliziertere Logik braucht, baut sie in Ethos (Flugphasen,
  logische Schalter) und ordnet dem Geber den logischen Schalter zu.
- **Nicht belegt:** kein Geber zugeordnet oder „Ohne Funktion“ → keine
  Texte, alles grau. Mit Geber, aber „Ohne Funktion“, wird die Stellung
  trotzdem grau angezeigt.

## Speicher

Der Widget-Speicher von Ethos fasst nur ca. 200 Zeichen. LiveStatus legt dort
nur zwei Werte ab (Kennung und Vorlagenname). Alles andere steht in
`/scripts/LiveStatus/m_<kennung>.lua`. Wird ein Modell kopiert, merkt das Widget
das am Modellnamen und legt für die Kopie eine eigene Datei an.

## Grenzen (Stand 0.1)

- Noch nicht auf echter Hardware getestet, nur im Simulator-Test mit Lua 5.4.
- Feste Grafik und feste Texte kommen als geglättete Bilder. Änderbare Texte
  schreibt Ethos mit eigener Schrift (nicht Arial), Punkte und Schieber
  zeichnet das Widget live.
- Ist das Widget kleiner als die Vorlage, wird verkleinert. Dann zeichnet
  das Widget alles selbst (ohne Glättung), weil Bilder sich nicht skalieren.
- Kann Ethos die Bilder nicht laden, zeichnet das Widget ebenfalls selbst.
