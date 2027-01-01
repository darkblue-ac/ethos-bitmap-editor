# Ethos Bitmap Editor

A single-file, browser-based bitmap editor for creating the label images used in our custom FrSky Ethos widget — switch labels, arrows, and annotations drawn directly on top of a reference screenshot of the widget.

The UI is available in German and English (toggle with the **DE** / **EN** buttons in the toolbar); this document covers the English UI. A German version of this document is available in [README.de.md](README.de.md).

## Why

Our Ethos widget shows small graphics on the transmitter screen (e.g. labels for switches, callouts, arrows pointing at controls). These images have to match the widget's pixel dimensions exactly and be saved in a format Ethos can actually load. This editor exists so anyone on the team can open one HTML file, draw the label, and export a bitmap that just works — no image-editing software or manual format conversion needed.

## Overview

The editor runs entirely in the browser (no build step, no server — just open the `.html` file). It has three panels:

- **Left** — **Canvas** size/background, **Templates**, **Project** save/load, and **Export**.
- **Center** — the drawing canvas with a toolbar (language switch, tools, zoom).
- **Right** — **Properties** for the selected element(s) and a list of **Elements**.

## Controls (drawing tools)

The toolbar offers six tools:

- **Select** — click an element to select it ("Shift+click = multi-select · drag on empty space = box select", as the toolbar hint says). Selected shapes show drag handles for resizing; arrow keys nudge the selection by 1px.
- **Line** / **Arrow** — drag to draw. The properties panel lets you set **Arrowheads** to "Single (end only)" or "Double", and toggle **Curved (circular arc)** mode, which replaces the endpoint handles with numeric **Start angle (°)** / **Arc length (°)** fields — useful for pointing at a switch from a specific direction (0° = right, 90° = down, negative arc length = counter-clockwise).
- **Circle** and **Rectangle** — drag to draw; both support **Fill shape (using fill color below)** with separate **Border color** / **Fill color**.
- **Text** — click to place a text box. Properties include **Text content**, **Font size**, **Font family**, **Alignment**, **bold**, 90°-step rotation ("Rotate 90°"), and **Vertical (stacked letters)** mode for labels that read top-to-bottom.

Every element has a live **Properties** panel on the right (position, size, color, stroke width, etc.), editable by typing or via the small color swatches — a fixed palette of strong colors: black, white (switch), green #00f900 (button), yellow #ffef00, orange #ff9300 (proportional) and blue #0096ff. All of them stay strong in RGB565.

With two or more elements selected, the panel switches to multi-selection mode, offering:

- **Align** (Left / Center H / Right / Top / Center V / Bottom) and **Distribute** (Distribute H / Distribute V).
- **Group** / **Ungroup**, so a set of shapes (e.g. a label + its pointer arrow) moves and selects together afterwards.
- **Duplicate all** and **Delete all** for the whole selection at once.

Standard shortcuts also work: Ctrl/Cmd+C/X/V to copy/cut/paste, Delete/Backspace to remove, arrow keys to nudge.

**Mirror**: ⇋ mirrors left/right, ⇵ top/bottom, always at the image center; it affects the selection, or everything when nothing is selected. Texts stay readable.

**Undo/redo**: Cmd/Ctrl+Z undoes the last step, Cmd/Ctrl+Shift+Z (or Ctrl+Y) redoes it; the ↶ and ↷ buttons at the top do the same. Opening a template or a model field starts a fresh history.

## Templates

The idea behind templates is to draw once on top of a reference image (e.g. a screenshot of the widget or a specific control cluster) and reuse that layout for similar images later.

1. Click **"Choose templates folder…"** and pick a folder containing your reference images (PNG/JPG/BMP/etc.).
2. The editor shows a thumbnail grid of all images in that folder. Images that already have a saved layout are marked with a ★.
3. Clicking a thumbnail loads the image as the canvas background and — if present — restores all the shapes/text (position, color, font, everything) from a companion `.json` file of the same name.
4. After arranging your labels, enter a **Template name (filename without extension)** and click **"Save as template (incl. text fields)"** to write `<name>.json` next to the image — it "saves position/color/font of all current elements" as that file.

Two save paths, depending on browser support:
- Browsers with the **File System Access API** (e.g. Chrome/Edge) get read/write access to the folder, so saving writes the `.json` directly next to the image ("Your browser supports write access…").
- Other browsers only get read access via a folder picker; in that case saving triggers a normal file download, and you manually drop the `.json` into the templates folder yourself ("Your browser only allows read access to folders…").

Templates only store the vector elements (shapes/text), not the reference image itself — the image stays a separate file you provide, so the same layout logic can be reused across different reference pictures.

## Radios & models

The app starts in **Radios & models** (get back there with the button at the top left). It keeps every image per radio and model in one working folder:

```
EthosBitmaps/
├─ pixel-bitmap-designer.html
├─ templates/        templates (<name>.json + base image)
├─ radios/           one JSON per radio: screens and layouts
└─ models/<radio>/<model>/
     model.json      which layout, which field uses which file
     <field>.json    editable project
     <field>.bmp     finished RGB565 bitmap for the radio
```

- **Choose working folder** (Chrome/Edge): everything is written straight into the folder. The browser remembers it.
- **Desktop app (Mac and Windows, recommended)**: `desktop/` packages the same HTML with Electron. On first start you choose the working folder or create “EthosBitmaps” in Documents (for an empty folder it asks whether to add the standard templates and example radios). Everything is saved directly, the app remembers the folder. Download the `.dmg` (Mac) or `.exe` (Windows) from [Releases](https://github.com/darkblue-ac/ethos-bitmap-editor/releases/latest). The apps are unsigned: on first start “Open Anyway” (Mac, System Settings › Privacy & Security) or “More info › Run anyway” (Windows). Locally: `cd desktop && npm install && npm start`.
- **Mac app (recommended for Safari)**: put `mac/Ethos Bitmap Editor.app` next to the HTML in the working folder and double-click it. It starts a small server on this Mac only (127.0.0.1, using the preinstalled Perl) and opens the editor in the default browser. Every change is saved straight into the folder, no ZIP. About 15 minutes after the tab is closed the app quits by itself. On first launch macOS blocks the unsigned app: System Settings › Privacy & Security › “Open Anyway”.
- **Safari/Firefox** cannot write into folders. There, **Read folder…** copies the working folder into the browser. Everything stays saved in the browser (also after reloading). **Back up everything as ZIP** brings templates/, radios/ and models/ back to disk; **Load ZIP** reads such a backup again. Reading a folder or loading a ZIP again replaces the browser state completely. The editor shows how many changes are not on disk yet; **Save to disk (ZIP)** then downloads everything. Templates can be removed in the editor with **Delete**.
- **Radios**: name, screens (e.g. main display 800×480 and top display 320×240) and any number of **layouts** per screen. **Add examples** creates Tandem XE (11Lay, Top) and X-Lite R2 (XLITE).
- **Layout editor**: drag fields and resize them by their handles (grid 1/2/5/10 px), type x/y/w/h, set name and type (image or other widget), reorder, duplicate, mirror. System bar, footer, the original free area (0,95 · 800×316) and the overlaid area (0,58 · 800×365) are drawn in. The check reports overlaps and fields reaching into the header or footer.
- **Lua**: paste `system.registerLayout` (commented-out lines are ignored, a comment after a field becomes its name) or export the layout as `.lua`.
- **Models**: pick a layout per screen and set a **short code** (e.g. `actros`). Every field has a **short name** (e.g. `lu` for "links unten"); both can be changed. Click an image field, choose a matching template on the right (same size) or create an empty one, then **Edit**. In the editor, **Save to model** writes JSON and BMP. Field names can be overwritten here too.
- **Editor with a working folder**: with a working folder open, the editor is only for designing (templates and model fields). “Save/Load project” and the single export are hidden then; a single image is downloaded in the model via **Download this image only**.
- **Variants**: several images per model and position, e.g. depending on a switch (BmpPro switches by rule). In the field panel, **+ Variant** creates one, empty, from a template or as a copy of variant 1. Export: `<code>_<short>.bmp`, `<code>_<short>2.bmp`, … A variant name is for overview only.
- **Templates in the editor**: once the working folder is open, the left column lists all templates with previews. A click opens a template for editing (**Save template**, **Save as copy…**, **Rename…**). Renaming changes the files in `templates/` and the references in the models. **+ New template** creates an empty template of any size. While editing a model field, clicking a template puts its design into the field.
- **ZIP for the SD card** (one model or all models of a radio): copy its contents 1:1 onto the radio's SD card:

```
bitmaps/BmpPro/<code>_<short>.bmp   e.g. actros_lu.bmp, selectable in the BmpPro widget
scripts/Lay<key>/main.lua           one folder per layout, e.g. key XLITE -> scripts/LayXLITE/main.lua
```

  The Lua folder is the layout key with “Lay” in front, so it is the same on every radio using that key. The image folder can be changed per radio (default `bitmaps/BmpPro`). Short names save space in the BmpPro widget's storage.

## Live templates (LiveLabels)

Templates can show live switch positions on the radio. In the properties, **Live** assigns an element to a control (switch, button or proportional) and sets its role. **Export live template for the radio (ZIP)** creates a ZIP to copy to the SD card (folder `scripts/MT3D-LiveLabels/templates`, widget 0.23.0 or newer). The radio also needs the widget [MT3D LiveLabels](https://github.com/darkblue-ac/Ethos_Lua_LiveLabels), which has its own repository. **Included templates …** opens the templates that ship with the widget and can copy them to the working folder. **Details for the radio** sets the file name, the format name in the menu (e.g. XE-Top) and a label (e.g. Left), so a new radio needs no change to the widget.

The sources are `templates/Live*.json`. After changing one, run `python3 tools/embed_live.py` to update the editor and the desktop app.

## Save / Load project

Independent of templates, **"Save project (.json)"** dumps the entire current state (canvas size, background color, all elements, and the background image if one is loaded) into a single `.json` file, and **"Load project"** restores it. This is the general-purpose "save my work" option — use it for anything you want to resume later, regardless of whether it's tied to a template.

## Export format: why 16-bit RGB565 BMP

**"Export bitmap (16-bit RGB565 .bmp)"** renders the canvas at its exact pixel size and saves it as a 16-bit RGB565 `.bmp` with a `BITFIELDS` header (`BITMAPINFOHEADER` + explicit R/G/B bitmasks, bottom-up pixel rows padded to 4 bytes).

As the in-app note states: "This exact format is required for FrSky Ethos to read the bitmap correctly — a regular 24-bit BMP or PNG will not be recognized." Colors are converted per-pixel from 8-bit RGB to 5-6-5 bits (32/64/32 levels), which is also why the editor's default color palette is restricted to a handful of colors already verified to round-trip cleanly through RGB565.

### Edge smoothing

By default the checkbox **"Smooth edges (in-between colors rounded to 565)"** above the export button is on: shapes and text are anti-aliased as usual in the browser, and the in-between edge colors are rounded to the nearest RGB565 value, in the preview as well, so what you see is what gets exported. This adds extra colors to the file, and in front of a key color you get a fringe because the edge is blended with the background.

With it off, the editor draws with **hard edges**: every element is first drawn on its own layer and each pixel is then either dropped (less than half covered) or set to exactly one of the element's own colors. The bitmap then only contains the colors you actually used (background + element colors). This is the cleanest option for transparency via a key color, but edges look stair-stepped. The setting is saved with the project.

## Status

🚧 Work in progress.

## License

MIT