#!/usr/bin/env python3
"""Schreibt templates/Live*.json in den Editor (Block liveBuiltin) und nach desktop/defaults/templates.

templates/ ist die Quelle. Nach jeder Änderung an einer Live-Vorlage ausführen:
    python3 tools/embed_live.py
"""
import glob, json, os, re, shutil

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
HTML = os.path.join(ROOT, 'pixel-bitmap-designer.html')

items = []
for f in sorted(glob.glob(os.path.join(ROOT, 'templates', 'Live*.json'))):
    name = os.path.basename(f)
    with open(f, encoding='utf-8') as fh:
        items.append({'name': name[:-5], 'doc': json.load(fh)})
    shutil.copyfile(f, os.path.join(ROOT, 'desktop', 'defaults', 'templates', name))

data = json.dumps(items, ensure_ascii=False, separators=(',', ':')).replace('</', '<\\/')
with open(HTML, encoding='utf-8') as fh:
    html = fh.read()
html, n = re.subn(r'(<script type="application/json" id="liveBuiltin">).*?(</script>)',
                  lambda m: m.group(1) + data + m.group(2), html, flags=re.S)
assert n == 1, 'Block liveBuiltin nicht gefunden'
with open(HTML, 'w', encoding='utf-8') as fh:
    fh.write(html)
print(len(items), 'Live-Vorlagen eingebettet')
