"""Aufruf: pip install lupa pillow; python3 ethos/test/livelabels_test.py
Mock-Test fuer LiveLabels main.lua mit echtem Lua 5.4 (lupa).
- storage als positionsbasierte Liste (Schreiben erst nach "Neustart" lesbar)
- lcd zeichnet in ein PIL-Bild
- form zeichnet die Struktur auf, Setter koennen aufgerufen werden
- Dateisystem unter ROOT (SD-Karte)
"""
import os, sys, shutil, json
from lupa.lua54 import LuaRuntime
from PIL import Image, ImageDraw, ImageFont

ROOT = '/tmp/sd'
HERE = os.path.dirname(os.path.abspath(__file__))
MAIN = os.path.join(HERE, '..', 'scripts', 'LiveLabels', 'main.lua')
EXDIR = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'fixtures', 'vorlagen')  # Vorlagen mit Beispieltexten
OUT = '/tmp/livelabels_shots'
FONT = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
FONT_PX = {'FONT_XXS': 9, 'FONT_XS': 11, 'FONT_S': 13, 'FONT_STD': 16, 'FONT_L': 20, 'FONT_XL': 26, 'FONT_XXL': 36,
           'FONT_XS_BOLD': 11, 'FONT_S_BOLD': 13, 'FONT_STD_BOLD': 16, 'FONT_L_BOLD': 20, 'FONT_XL_BOLD': 26}
FONT_B = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'

NOIMG = os.environ.get('NOIMG') == '1'   # 1 = Funke ohne Bildfunktionen simulieren
fails = []
def check(cond, msg):
    if not cond: fails.append(msg); print('FAIL', msg)
    else: print('ok  ', msg)


class Storage:
    def __init__(self): self.saved = []; self.pending = None; self.pos = 0; self.nil_writes = 0; self.labels = []
    def begin_write(self): self.pending = []; self.labels = []
    def write(self, k, v):
        if v is None: self.nil_writes += 1
        self.pending.append(v); self.labels.append(k)
    def read(self, k):
        v = self.saved[self.pos] if self.pos < len(self.saved) else None
        self.pos += 1; return v
    def reboot(self):
        if self.pending is not None: self.saved = self.pending; self.pending = None
        self.pos = 0


class Canvas:
    def __init__(self, w, h):
        self.img = Image.new('RGB', (w, h), (0, 0, 0)); self.d = ImageDraw.Draw(self.img)
        self.col = (255, 255, 255); self.font = 'FONT_STD'; self.w = w; self.h = h; self.texts = []
    def f(self): return ImageFont.truetype(FONT_B if self.font.endswith('_BOLD') else FONT, FONT_PX[self.font])


def make_runtime(st, srcvals, fm, mname):
    lua = LuaRuntime(unpack_returned_tuples=True)
    g = lua.globals()
    state = {'canvas': None, 'widget_def': None, 'dirty': 0, 'invalid': 0, 'form': []}

    # Fonts
    for n in FONT_PX: g[n] = n
    g.LEFT, g.CENTERED, g.RIGHT = 0, 1, 2
    g.CATEGORY_ALWAYS_ON, g.CATEGORY_NONE = 'ON', 'NONE'
    g.CATEGORY_FLIGHT_VALUE, g.CURRENT_FLIGHT_MODE = 'FV', 'CFM'

    # lcd
    def C(): return state['canvas']
    lcd = lua.table()
    lcd.RGB = lambda r, gg, b: (int(r) << 16) | (int(gg) << 8) | int(b)
    def color(v): v = int(v); C().col = ((v >> 16) & 255, (v >> 8) & 255, v & 255)
    lcd.color = color
    def font(f): C().font = f
    lcd.font = font
    def gts(t):
        bb = C().f().getbbox(str(t)); return bb[2] - bb[0], FONT_PX[C().font] + 3
    lcd.getTextSize = gts
    lcd.getWindowSize = lambda: (C().w, C().h)
    def inval(*a): state['invalid'] += 1
    lcd.invalidate = inval
    lcd.drawFilledTriangle = lambda a, b, c, d, e, f: C().d.polygon([(a, b), (c, d), (e, f)], fill=C().col)
    lcd.drawLine = lambda a, b, c, d: C().d.line([(a, b), (c, d)], fill=C().col)
    lcd.drawFilledRectangle = lambda x, y, w, h: C().d.rectangle([x, y, x + w - 1, y + h - 1], fill=C().col)
    lcd.drawRectangle = lambda x, y, w, h: C().d.rectangle([x, y, x + w - 1, y + h - 1], outline=C().col)
    lcd.drawFilledCircle = lambda x, y, r: C().d.ellipse([x - r, y - r, x + r, y + r], fill=C().col)
    lcd.drawCircle = lambda x, y, r: C().d.ellipse([x - r, y - r, x + r, y + r], outline=C().col)
    def dtext(x, y, t, fl=0):
        c = C(); f = c.f(); t = str(t); w = f.getbbox(t)[2]
        if fl == 1: x -= w / 2
        elif fl == 2: x -= w
        c.d.text((x, y), t, font=f, fill=c.col); c.texts.append((t, c.col))
    lcd.drawText = dtext
    # Bilder: Bitmap in Farbe. Maske wie auf der echten Funke: dunkle Stellen werden in lcd.color
    # eingefaerbt (Deckung = 255 - Helligkeit, Alpha wird ignoriert; durchsichtig gespeichertes Schwarz deckt also)
    def loadBitmap(p):
        real = ROOT + p
        if not os.path.exists(real): return None
        state.setdefault('loaded', []).append(p)
        return Image.open(real).convert('RGB')
    def drawBitmap(x, y, bmp, *a): C().img.paste(bmp, (int(x), int(y)))
    def loadMask(p):
        real = ROOT + p
        if not os.path.exists(real): return None
        im = Image.open(real).convert('RGBA'); return Image.eval(Image.merge('RGB', im.split()[:3]).convert('L'), lambda v: 255 - v)
    def drawMask(x, y, m):
        col = Image.new('RGB', m.size, C().col); C().img.paste(col, (int(x), int(y)), m)
        state['masks'] = state.get('masks', 0) + 1
    if not NOIMG:
        lcd.loadBitmap = loadBitmap; lcd.drawBitmap = drawBitmap; lcd.loadMask = loadMask; lcd.drawMask = drawMask
    g.lcd = lcd

    # storage
    stg = lua.table(); stg.write = st.write; stg.read = st.read; g.storage = stg

    # Quellen
    def make_src(c, m, o):
        s = lua.table(); key = f'{c}:{m}'
        s.category = lambda self: c; s.member = lambda self: m; s.options = lambda self: o
        if c == 'FV':
            s.value = lambda self: fm['idx']; s.stringValue = lambda self: fm['name']
        else:
            s.value = lambda self: srcvals.get(key, 0)
        s.key = key
        return s
    sysT = lua.table()
    sysT.getLocale = lambda: 'de'
    def listFiles(p):
        real = ROOT + p
        return lua.table_from(sorted(os.listdir(real)) if os.path.isdir(real) else [])
    sysT.listFiles = listFiles
    def getSource(t):
        if isinstance(t, str): return make_src('NAME', t, 0)   # Ethos: Quelle per Name, z. B. "SA"
        return make_src(t['category'], t['member'], t['options'] or 0)
    sysT.getSource = getSource
    def reg(d): state['widget_def'] = d
    sysT.registerWidget = reg
    g.system = sysT
    g._mksrc = make_src

    mdl = lua.table()
    mdl.name = lambda: mname[0]
    def dirty(): state['dirty'] += 1
    mdl.dirty = dirty
    g.model = mdl

    # form: Felder mitschreiben
    form = lua.table()
    def addLine(label, *a): ln = lua.table(); ln.label = label; state['form'].append(('line', label)); return ln
    def field(kind):
        def fn(line, rect, *args):
            rec = {'kind': kind, 'label': line.label if line is not None else None, 'args': args}
            state['form'].append(rec); return lua.table()
        return fn
    form.addLine = addLine
    for k in ['addChoiceField', 'addSourceField', 'addBooleanField', 'addTextField', 'addStaticText', 'addSwitchField', 'addButton']:
        form[k] = field(k)
    def addPanel(title):
        p = lua.table(); state['form'].append(('panel', title))
        p.addLine = lambda self, label: addLine(label); p.open = lambda self, v: None
        return p
    form.addExpansionPanel = addPanel
    def clear(): state['form'].clear()
    form.clear = clear
    g.form = form

    # Dateizugriff auf ROOT umbiegen
    lua.execute(f'''
      local R = "{ROOT}"
      local _open, _loadfile = io.open, loadfile
      io.open = function(p, m) return _open(R .. p, m) end
      loadfile = function(p, m, e) if e then return _loadfile(R .. p, m, e) end return _loadfile(R .. p, m) end
    ''')
    return lua, state


def setup_sd():
    shutil.rmtree(ROOT, ignore_errors=True)
    os.makedirs(ROOT + '/scripts/LiveLabels/vorlagen')
    os.makedirs(ROOT + '/scripts/LiveLabelsModelle')
    shutil.copy(MAIN, ROOT + '/scripts/LiveLabels/main.lua')
    shutil.copytree(EXDIR, ROOT + '/scripts/LiveLabels/vorlagen', dirs_exist_ok=True)


def select_tpl(wd, w, S, name):
    """Format der Vorlage waehlen, dann die Vorlage (wie ein Nutzer im Menue)."""
    import re
    txt = open(f'{ROOT}/scripts/LiveLabels/vorlagen/{name}.lua', encoding='utf-8').read()
    m = re.search(r'w=(\d+), h=(\d+)', txt)
    S['form'].clear(); wd.configure(w)
    fch = find(S['form'], 'addChoiceField', 'Format')
    if fch:
        fc = fch['args'][0]
        FMT = {'100x228': 'Xlite-Panel', '198x100': 'Xlite-Gimbals', '320x240': 'XE-Top', '592x100': 'XE-Gimbals'}
        keys = [str(fc[i][1]).split(' ')[0] for i in range(1, len(fc) + 1)]
        k = f'{m.group(1)}x{m.group(2)}'
        fch['args'][2](keys.index(FMT.get(k, k)) + 1)
    ch = find(S['form'], 'addChoiceField', 'Vorlage')
    if ch is None:   # nur eine Vorlage im Format: wird ohne Auswahl genommen
        assert w.tplName == name, (w.tplName, name)
        return [name]
    LBL = {'PanelLinks': 'Links', 'PanelRechts': 'Rechts', 'Knueppel': 'Links', 'KnueppelSp': 'Rechts'}
    c = ch['args'][0]
    names = [c[i][1] for i in range(1, len(c) + 1)]
    ch['args'][2](names.index(LBL.get(name, name)) + 1)
    return names


def find(form, kind, label=None, n=0):
    hits = [r for r in form if isinstance(r, dict) and r['kind'] == kind and (label is None or r['label'] == label)]
    return hits[n] if n < len(hits) else None


def main():
    os.makedirs(OUT, exist_ok=True)
    setup_sd()
    st = Storage(); srcvals = {}; fm = {'idx': 0, 'name': 'Normal'}; mname = ['Actros']
    lua, S = make_runtime(st, srcvals, fm, mname)
    chunk = lua.eval(f'loadfile("/scripts/LiveLabels/main.lua")')
    check(chunk is not None, 'main.lua laedt')
    mod = chunk(); mod.init()
    wd = S['widget_def']
    check(wd is not None and wd.key == 'livebld', 'Widget registriert')

    # --- neues Widget: create, write ohne read
    S['canvas'] = Canvas(100, 228)
    w = wd.create(); st.begin_write(); wd.write(w)
    check(list(st.pending) == ['', ''] and st.nil_writes == 0, 'write ohne read: 2 leere Werte, kein nil')
    wd.paint(w); S['canvas'].img.save(OUT + '/00_leer.png')

    # --- konfigurieren: Vorlage waehlen
    wd.configure(w)
    ch = find(S['form'], 'addChoiceField', 'Vorlage')
    check(ch is not None, 'Vorlagen-Auswahl vorhanden')
    choices = ch['args'][0]
    names = [choices[i][1] for i in range(1, len(choices) + 1)]
    print('   Vorlagen:', names)
    check(names == ['Links', 'Rechts'], 'nur passende Vorlagen (Xlite-Panel) gelistet, als Links/Rechts')
    fch = find(S['form'], 'addChoiceField', 'Format')
    fl = [str(fch['args'][0][i][1]) for i in range(1, len(fch['args'][0]) + 1)] if fch else []
    print('   Formate:', fl)
    check([x.split(' ')[0] for x in fl] == ['XE-Gimbals', 'XE-Top', 'Xlite-Gimbals', 'Xlite-Panel'] and fl[3].endswith(')'), 'Formate nach Namen sortiert, passendes markiert')
    ch['args'][2](names.index('Rechts') + 1)
    check(w.tplName == 'PanelRechts' and w.tpl is not None, 'Vorlage geladen')
    check(w.id == 'Actros_PanelRechts' and os.path.exists(f'{ROOT}/scripts/LiveLabelsModelle/{w.id}.lua'), f'Datendatei LiveLabelsModelle/<Modell>_<Vorlage>.lua angelegt ({w.id})')
    check(S['dirty'] >= 1, 'model.dirty() aufgerufen')
    panels = [r[1] for r in S['form'] if isinstance(r, tuple) and r[0] == 'panel']
    print('   Panels:', panels)
    check(panels[:4] == ['Licht', 'Getriebe', 'Hupe', 'Lautstärke'], 'Ein Bereich pro Geber, erst Schalter, dann Taster')

    # Quellen setzen: Licht = SA, Getriebe = SB, Lautstärke = S1, Hupe bleibt leer
    srcs = [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addSourceField']
    srcs[0]['args'][1](lua.globals()._mksrc('SW', 0, 0))
    srcs[1]['args'][1](lua.globals()._mksrc('SW', 1, 0))
    srcs[3]['args'][1](lua.globals()._mksrc('POT', 0, 0))
    # Texte aendern: Licht-Ueberschrift -> "Scheinw."; 1. Gang -> "Kriech"
    txts = [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addTextField']
    print('   Textfelder:', [t['label'] for t in txts])
    txts[1]['args'][1]('Scheinw.')
    txts[3]['args'][1]('Kriech')

    # Stellungen
    srcvals.update({'SW:0': -1024, 'SW:1': 0, 'POT:0': 600})
    wd.wakeup(w); check(S['invalid'] >= 1, 'wakeup invalidiert bei Aenderung')
    inv0 = S['invalid']; wd.wakeup(w); check(S['invalid'] == inv0, 'wakeup ohne Aenderung zeichnet nicht neu')
    S['canvas'] = Canvas(100, 228); wd.paint(w); S['canvas'].img.save(OUT + '/01_panel.png')
    T = dict(S['canvas'].texts)
    if not NOIMG: check(S.get('masks', 0) > 0 and S.get('loaded'), 'Hintergrundbild und Masken benutzt')
    check(T.get('an') == (255, 255, 255), 'Licht "an" aktiv weiss')
    check(T.get('aus') == (160, 160, 160), 'Licht "aus" inaktiv grau')
    check(T.get('Scheinw.') == (255, 255, 255), 'geaenderte Ueberschrift (weiss)')
    check('Hupe' not in T, 'Hupe ohne Quelle: kein Text')
    check(T.get('2. Gang') == (255, 255, 255) and T.get('Kriech') == (160, 160, 160), 'Getriebe Mitte aktiv')
    # Schalter, die -100/0/100 liefern (auf der Funke gesehen)
    srcvals['SW:1'] = 100; wd.wakeup(w); S['canvas'] = Canvas(100, 228); wd.paint(w); T1 = dict(S['canvas'].texts)
    check(T1.get('3. Gang') == (255, 255, 255), 'Schalter mit Werten -100..100 wird erkannt')
    srcvals['SW:1'] = 0; wd.wakeup(w)
    check(T.get('laut') == (255, 147, 0) and T.get('leise') == (160, 160, 160), 'Lautstaerke: laut aktiv orange')
    srcvals['POT:0'] = 20; wd.wakeup(w); S['canvas'] = Canvas(100, 228); wd.paint(w); Tm = dict(S['canvas'].texts)
    check(Tm.get('laut') == (160, 160, 160) and Tm.get('leise') == (160, 160, 160), 'Lautstaerke in der Mitte: kein Ende aktiv')
    srcvals['POT:0'] = 600; wd.wakeup(w)

    # "Aktiviert durch" je Geber: Default EIN, Schalter aus = alles sichtbar, aber grau
    mk = lua.globals()._mksrc
    S['form'].clear(); wd.configure(w)
    acts = [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addSwitchField' and r['label'] == 'Aktiviert durch']
    check(len(acts) == 4 and all(a['args'][0]().key == 'ON:None' for a in acts), f'Aktiviert durch je Geber, Default EIN ({len(acts)})')
    def shot():
        wd.wakeup(w); S['canvas'] = Canvas(100, 228); wd.paint(w); return S['canvas']
    GREY = (70, 70, 70)
    for a in (acts[1], acts[3]): a['args'][1](mk('SW', 20, 0))   # Getriebe und Lautstaerke
    srcvals['SW:20'] = 100; Ta = dict(shot().texts)
    check(Ta.get('2. Gang') == (255, 255, 255) and Ta.get('laut') == (255, 147, 0), 'Aktiviert durch: Schalter an = normal')
    srcvals['SW:20'] = -100; cv = shot(); Tb = dict(cv.texts); cv.img.save(OUT + '/03_abgeschaltet.png')
    check(all(Tb.get(k) == GREY for k in ('Kriech', '2. Gang', '3. Gang', 'laut', 'leise', 'Lautstärke')) and Tb.get('an') == (255, 255, 255),
          'Aktiviert durch: Schalter aus = Geber komplett grau, andere normal')
    bunt = [px for px in cv.img.crop((0, 100, 100, 224)).getdata() if max(px) - min(px) > 60]
    check(not bunt, 'abgeschaltet: auch Linie, Punkt und Schieber grau')
    marker = [px for px in cv.img.crop((0, 100, 100, 224)).getdata() if px == (130, 130, 130)]
    check(len(marker) > 15, 'abgeschaltet: Punkt/Schieber etwas heller abgesetzt')
    dat = open(f'{ROOT}/scripts/LiveLabelsModelle/{w.id}.lua').read()
    check('act' in dat and '20' in dat, 'Aktiviert durch gespeichert')
    S['form'].clear(); wd.configure(w)
    acts = [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addSwitchField' and r['label'] == 'Aktiviert durch']
    check(acts[1]['args'][0]().key == 'SW:20', 'Aktiviert durch wird angezeigt')
    acts[1]['args'][1](mk('ON', 0, 0)); acts[3]['args'][1](mk('ON', 0, 0))
    check(dict(shot().texts).get('2. Gang') == (255, 255, 255), 'zurueck auf EIN = wieder normal')
    S['form'].clear(); wd.configure(w)

    # Leerzeichen am Ende: getippt oder als "_"
    tf = [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addTextField']
    alt = tf[4]['args'][0]()
    for eingabe in ('1  ', '1__'):
        tf[4]['args'][1](eingabe)
        check('1  ' in dict(shot().texts), f'Leerzeichen am Ende bleiben ({eingabe!r})')
    check('"1__"' in open(f'{ROOT}/scripts/LiveLabelsModelle/{w.id}.lua').read(), 'Eingabe unveraendert gespeichert')
    tf[4]['args'][1](alt)

    # Varianten (wie BmpPro-Regeln): Standard + Varianten mit Flugphase/Schalter
    def cfg():
        S['form'].clear(); wd.configure(w)
    def press(text, n=0):
        hits = [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addButton' and r['args'][0].text == text]
        if len(hits) <= n: raise AssertionError('Knopf fehlt: ' + text)
        hits[n]['args'][0].press(); return True
    def tfields():
        return [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addTextField' and r['label'] != 'Name']
    def shown():
        wd.wakeup(w); S['canvas'] = Canvas(100, 228); wd.paint(w); return dict(S['canvas'].texts)
    fm.update({'idx': 1, 'name': 'Gelaende'}); wd.wakeup(w)
    cfg(); press('+ Variante')
    check(w.editVar == 1, 'Neue Variante wird gleich bearbeitet')
    find(S['form'], 'addBooleanField', 'Alle Flugphasen')['args'][1](False)
    phs = [r['label'] for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addBooleanField']
    print('   Flugphasen-Haken:', phs)
    check('   Gelaende' in phs and '   Normal' in phs, 'Flugphasen werden gesammelt')
    find(S['form'], 'addBooleanField', '   Gelaende')['args'][1](True)
    txts = tfields()
    print('   Textfelder Variante:', [t['label'] for t in txts][:5])
    check(txts[3]['args'][0]() == '(Standard)', 'Varianten-Feld startet mit (Standard)')
    txts[3]['args'][1]('Gel.')
    srcvals['SW:1'] = -1024
    T = shown()
    check(T.get('Gel.') == (255, 255, 255), 'Variante (Flugphase) aktiv in FM1')
    fm.update({'idx': 0, 'name': 'Normal'})
    T = shown()
    check(T.get('Kriech') == (255, 255, 255), 'FM0 zeigt Standardtext')
    # zweite Variante per Schalter
    cfg(); press('+ Variante')
    find(S['form'], 'addSwitchField', 'Aktiviert durch')['args'][1](lua.globals()._mksrc('SW', 9, 0))
    tfields()[3]['args'][1]('Sw.')
    srcvals['SW:9'] = -1024
    check(shown().get('Kriech') == (255, 255, 255), 'Schalter-Variante aus: Standard')
    srcvals['SW:9'] = 1024
    check(shown().get('Sw.') == (255, 255, 255), 'Schalter-Variante an: eigener Text')
    fm.update({'idx': 1, 'name': 'Gelaende'})
    check(shown().get('Gel.') == (255, 255, 255), 'beide aktiv: oberste Variante gewinnt')
    cfg(); press('^', 1)
    check(w.editVar == 1, 'Variante nach oben verschoben')
    check(shown().get('Sw.') == (255, 255, 255), 'nach Verschieben gewinnt die Schalter-Variante')
    tfields()[3]['args'][1]('')
    T = shown()
    check('Sw.' not in T and 'Kriech' not in T, 'leeres Feld in der Variante = leer')
    cfg(); tfields()[3]['args'][1]('(Standard)')
    T = shown(); check('Gel.' in T and '' not in T, '(Standard): Variante ohne eigene Texte greift nicht, nächste gilt')
    cfg(); tfields()[3]['args'][1]('Sw.')
    cfg(); press('X', 0)
    check(shown().get('Gel.') == (255, 255, 255), 'Schalter-Variante gelöscht, FM-Variante bleibt')
    srcvals['SW:9'] = 0
    fm.update({'idx': 0, 'name': 'Normal'}); wd.wakeup(w)

    # Ohne Funktion ergibt sich, wenn alle Texte eines Gebers leer sind
    S['form'].clear(); wd.configure(w)
    [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addButton'][0]['args'][0].press()
    S['form'].clear(); wd.configure(w)
    txts = [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addTextField']
    check(not [r for r in S['form'] if isinstance(r, dict) and r['kind'] == 'addBooleanField'], 'keine Haken Umkehren/Ohne Funktion mehr')
    txts = [t for t in txts if t['label'] != 'Name']
    print('   Textfelder:', [t['label'] for t in txts])
    for k in (3, 4, 5): txts[k]['args'][1]('')   # Getriebe: alle Texte leer
    wd.wakeup(w)
    S['canvas'] = Canvas(100, 228); wd.paint(w); T = dict(S['canvas'].texts)
    S['canvas'].img.save(OUT + '/02_panel_off.png')
    check('Kriech' not in T and '2. Gang' not in T and '1. Gang' not in T, 'Texte leer = ohne Funktion (keine Texte)')
    fm.update({'idx': 0, 'name': 'Normal'}); wd.wakeup(w)
    S['canvas'] = Canvas(100, 228); wd.paint(w); T = dict(S['canvas'].texts)

    # Schalter fest in der Vorlage (src = Name), ohne Auswahl in den Einstellungen
    lua.execute('local w = ...; w.tpl.ctl[1].src = "SA"; w.src["Licht"] = nil; w.tsrc = nil', w)
    srcvals['NAME:SA'] = 1024; wd.wakeup(w)
    S['canvas'] = Canvas(100, 228); wd.paint(w); T0 = dict(S['canvas'].texts)
    check(T0.get('aus') == (255, 255, 255) and T0.get('an') == (160, 160, 160), 'Schalter aus der Vorlage (SA) wirkt ohne Einstellung')
    lua.execute('local w = ...; w.tpl.ctl[1].src = nil; w.tsrc = nil', w)
    lua.execute('local w, s = ...; w.src["Licht"] = s', w, lua.globals()._mksrc('SW', 0, 0))
    wd.wakeup(w); S['canvas'] = Canvas(100, 228); wd.paint(w); T = dict(S['canvas'].texts)

    # --- Speichern + Neustart
    st.begin_write(); wd.write(w); st.reboot()
    check(list(st.saved) == [w.id, 'PanelRechts'], f'storage = [id, vorlage] ({list(st.saved)})')
    data = open(f'{ROOT}/scripts/LiveLabelsModelle/{w.id}.lua').read()
    print('   Datendatei:', len(data), 'Zeichen')
    lua2, S2 = make_runtime(st, srcvals, fm, mname)
    mod2 = lua2.eval('loadfile("/scripts/LiveLabels/main.lua")')(); mod2.init()
    wd2 = S2['widget_def']; w2 = wd2.create(); wd2.read(w2)
    check(w2.id == w.id and w2.tpl is not None, 'Nach Neustart: Vorlage + Daten geladen')
    wd2.wakeup(w2); S2['canvas'] = Canvas(100, 228); wd2.paint(w2); T2 = dict(S2['canvas'].texts)
    check(T2 == T, 'Nach Neustart gleiche Anzeige')
    check(st.nil_writes == 0, 'nie nil geschrieben')

    # --- Modell kopiert -> neue Datei
    mname[0] = 'Actros Kopie'; st.pos = 0
    lua3, S3 = make_runtime(st, srcvals, fm, mname)
    mod3 = lua3.eval('loadfile("/scripts/LiveLabels/main.lua")')(); mod3.init()
    wd3 = S3['widget_def']; w3 = wd3.create(); wd3.read(w3)
    check(w3.id == 'Actros_Kopie_PanelRechts' and os.path.exists(f'{ROOT}/scripts/LiveLabelsModelle/{w3.id}.lua'), f'Kopie bekommt eigene Datendatei ({w3.id})')
    # alte Datendatei (bis 0.8.1) wird weiter gelesen
    import shutil as _sh
    _sh.copy(f'{ROOT}/scripts/LiveLabelsModelle/{w3.id}.lua', f'{ROOT}/scripts/LiveLabels/m_a1b2c3.lua')
    st7 = Storage(); st7.saved = ['a1b2c3', 'PanelRechts']
    lua7, S7 = make_runtime(st7, srcvals, fm, mname)
    m7 = lua7.eval('loadfile("/scripts/LiveLabels/main.lua")')(); m7.init()
    wd7 = S7['widget_def']; w7 = wd7.create(); wd7.read(w7)
    n7 = lua7.eval('function(w) local n = 0; for _ in pairs(w.data.txt) do n = n + 1 end; return n end')(w7)
    check(w7.id == 'Actros_Kopie_PanelRechts_2' and n7 > 0, f'alte Datendatei m_<id>.lua gelesen und auf neuen Namen umgestellt ({w7.id}, {n7} Texte)')
    check(S3['dirty'] == 0, 'Kopie: kein model.dirty() waehrend read()')
    wd3.wakeup(w3)
    check(S3['dirty'] == 1, 'Kopie: model.dirty() im ersten wakeup, damit neue id gespeichert wird')
    # Daten aus dem frueheren Widget-Ordner /scripts/LiveBild/modelle werden uebernommen
    for nr, alt in enumerate(('LiveBild/modelle', 'LiveStatus/modelle', 'LiveStatusModelle')):
        os.makedirs(f'{ROOT}/scripts/{alt}', exist_ok=True)
        _sh.copy(f'{ROOT}/scripts/LiveLabelsModelle/{w3.id}.lua', f'{ROOT}/scripts/{alt}/Alt{nr}_PanelRechts.lua')
        st8 = Storage(); st8.saved = [f'Alt{nr}_PanelRechts', 'PanelRechts']
        lua8, S8 = make_runtime(st8, srcvals, fm, mname)
        m8 = lua8.eval('loadfile("/scripts/LiveLabels/main.lua")')(); m8.init()
        wd8 = S8['widget_def']; w8 = wd8.create(); wd8.read(w8)
        n8 = lua8.eval('function(w) local n = 0; for _ in pairs(w.data.txt) do n = n + 1 end; return n end')(w8)
        check(n8 > 0, f'Daten aus altem Ordner {alt} gelesen ({n8} Texte)')
    mname[0] = 'Actros'

    # --- alle Vorlagen in Originalgroesse und klein (Skalierung) rendern
    sizes = {'PanelRechts': (100, 228), 'PanelLinks': (100, 228), 'Knueppel': (198, 100), 'KnueppelSp': (198, 100),
             'Unten': (592, 100), 'XETop': (320, 240)}
    for name, (W, H) in sizes.items():
        for tag, sw in [('a', None), ('b', 'all')]:
            sv4 = {}
            lua4, S4 = make_runtime(Storage(), sv4, fm, mname)
            m4 = lua4.eval('loadfile("/scripts/LiveLabels/main.lua")')(); m4.init()
            wdx = S4['widget_def']; wx = wdx.create()
            S4['canvas'] = Canvas(W, H)
            select_tpl(wdx, wx, S4, name)
            srcf = [r for r in S4['form'] if isinstance(r, dict) and r['kind'] == 'addSourceField']
            vals = {}
            for i, r in enumerate(srcf):
                if sw == 'all' and i == 1: continue   # zweiter Geber ohne Quelle
                r['args'][1](lua4.globals()._mksrc('X', i, 0))
                vals[f'X:{i}'] = (1024 if sw == 'all' else 0) if i % 2 == 0 else (-700 if sw == 'all' else 0)
            # Live-Werte setzen
            S4['canvas'] = Canvas(W, H)
            sv4.update(vals)
            wdx.wakeup(wx); wdx.paint(wx)
            S4['canvas'].img.save(f'{OUT}/{name}_{tag}.png')
        print('   gerendert', name)
    # klein: Panel in 70x160
    lua5, S5 = make_runtime(Storage(), {}, fm, mname)
    m5 = lua5.eval('loadfile("/scripts/LiveLabels/main.lua")')(); m5.init()
    wd5 = S5['widget_def']; w5 = wd5.create(); S5['canvas'] = Canvas(70, 160)
    select_tpl(wd5, w5, S5, 'XETop')
    S5['canvas'] = Canvas(160, 120); wd5.paint(w5); S5['canvas'].img.save(OUT + '/XETop_klein.png')
    check(True, 'Skalierte Darstellung ohne Fehler')
    # Automatische Vorlagenwahl nach Widget-Groesse (0.7.1)
    for (W, H, want) in ((592, 100, 'Unten'), (320, 240, 'XETop'), (100, 228, None), (198, 100, None)):
        lua6, S6 = make_runtime(Storage(), {}, fm, mname)
        m6 = lua6.eval('loadfile("/scripts/LiveLabels/main.lua")')(); m6.init()
        wd6 = S6['widget_def']; w6 = wd6.create(); S6['canvas'] = Canvas(W, H)
        wd6.paint(w6); wd6.wakeup(w6)
        got = w6.tplName
        check(got == want, f'Auto-Vorlage {W}x{H}: {got} (erwartet {want})')
        if want:
            S6['canvas'] = Canvas(W, H); wd6.wakeup(w6); wd6.paint(w6)
            check(w6.id is not None, f'Auto-Vorlage {W}x{H} hat Modell-Id')

    print('\nFEHLER:', len(fails))
    for f in fails: print(' -', f)
    sys.exit(1 if fails else 0)


if __name__ == '__main__':
    main()
