// Ethos Bitmap Editor - desktop app (Mac + Windows) around pixel-bitmap-designer.html.
// The page talks to the working folder through the small, path-checked file API below (preload.js),
// so it works the same on every platform, also after sleep, without a server or a browser.
const { app, BrowserWindow, ipcMain, dialog, Menu, shell, protocol, net } = require('electron');
const path = require('path');
const fs = require('fs');
const { pathToFileURL } = require('url');

const APP_DIR = path.join(__dirname, 'app');
const DEFAULTS = app.isPackaged ? path.join(process.resourcesPath, 'defaults') : path.join(__dirname, 'defaults');
const SETTINGS = () => path.join(app.getPath('userData'), 'settings.json');

protocol.registerSchemesAsPrivileged([{ scheme: 'app', privileges: { standard: true, secure: true, supportFetchAPI: true } }]);

function loadSettings() { try { return JSON.parse(fs.readFileSync(SETTINGS(), 'utf8')); } catch (e) { return {}; } }
function saveSettings(s) { fs.mkdirSync(path.dirname(SETTINGS()), { recursive: true }); fs.writeFileSync(SETTINGS(), JSON.stringify(s, null, 2)); }
let settings = {};

// ---------- file access, only templates/, radios/, models/ inside the working folder ----------
function resolveSafe(rel) {
  const root = settings.folder;
  if (!root) throw new Error('Kein Arbeitsordner');
  rel = String(rel || '').replace(/\\/g, '/').replace(/^\/+|\/+$/g, '');
  if (rel === '') return root;
  const parts = rel.split('/');
  if (!/^(templates|radios|models)$/.test(parts[0]) || parts.some(p => p === '' || p === '.' || p === '..' || p.startsWith('.'))) throw new Error('Pfad nicht erlaubt: ' + rel);
  const full = path.resolve(root, ...parts);
  if (!full.startsWith(path.resolve(root) + path.sep)) throw new Error('Pfad nicht erlaubt: ' + rel);
  return full;
}
ipcMain.handle('ws:info', () => ({ folder: settings.folder || null, name: settings.folder ? path.basename(settings.folder) : '' }));
ipcMain.handle('ws:list', (e, dir) => {
  const full = resolveSafe(dir);
  if (!fs.existsSync(full)) return [];
  return fs.readdirSync(full, { withFileTypes: true })
    .filter(d => !d.name.startsWith('.') && (dir ? true : /^(templates|radios|models)$/.test(d.name)))
    .map(d => ({ name: d.name, kind: d.isDirectory() ? 'directory' : 'file' }));
});
ipcMain.handle('ws:read', (e, p) => { const f = resolveSafe(p); return fs.existsSync(f) && fs.statSync(f).isFile() ? fs.readFileSync(f) : null; });
ipcMain.handle('ws:write', (e, p, data) => {
  const f = resolveSafe(p);
  fs.mkdirSync(path.dirname(f), { recursive: true });
  const tmp = f + '.tmp' + process.pid;
  fs.writeFileSync(tmp, Buffer.from(data));
  fs.renameSync(tmp, f);
  return true;
});
ipcMain.handle('ws:delete', (e, p, recursive) => {
  const f = resolveSafe(p);
  if (!fs.existsSync(f)) return true;
  if (fs.statSync(f).isDirectory()) { if (recursive) fs.rmSync(f, { recursive: true, force: true }); }
  else fs.unlinkSync(f);
  return true;
});
function copyDefaults(target) {
  for (const sub of ['templates', 'radios']) {
    const src = path.join(DEFAULTS, sub);
    if (!fs.existsSync(src)) continue;
    fs.mkdirSync(path.join(target, sub), { recursive: true });
    for (const n of fs.readdirSync(src)) {
      const dst = path.join(target, sub, n);
      if (!fs.existsSync(dst)) fs.copyFileSync(path.join(src, n), dst);
    }
  }
  fs.mkdirSync(path.join(target, 'models'), { recursive: true });
}
function addNewDefaults(target) {
  const seen = new Set(settings.seenDefaults || []);
  const first = !settings.seenDefaults;
  for (const sub of ['templates']) {
    const src = path.join(DEFAULTS, sub);
    if (!fs.existsSync(src) || !fs.existsSync(path.join(target, sub))) continue;
    for (const n of fs.readdirSync(src)) {
      const key = sub + '/' + n;
      if (seen.has(key)) continue;
      seen.add(key);
      const dst = path.join(target, sub, n);
      // beim ersten Mal nur Live-Vorlagen ergänzen (die gab es vorher nicht), danach alles Neue
      if (!fs.existsSync(dst) && (!first || n.startsWith('Live'))) fs.copyFileSync(path.join(src, n), dst);
    }
  }
  settings.seenDefaults = [...seen]; saveSettings(settings);
}
function markDefaultsSeen() {
  const seen = new Set(settings.seenDefaults || []);
  for (const sub of ['templates']) { const src = path.join(DEFAULTS, sub); if (fs.existsSync(src)) for (const n of fs.readdirSync(src)) seen.add(sub + '/' + n); }
  settings.seenDefaults = [...seen]; saveSettings(settings);
}
ipcMain.handle('ws:pick', async (e) => {
  const win = BrowserWindow.fromWebContents(e.sender);
  const r = await dialog.showOpenDialog(win, { title: 'Arbeitsordner wählen', properties: ['openDirectory', 'createDirectory'] });
  if (r.canceled || !r.filePaths[0]) return null;
  settings.folder = r.filePaths[0]; saveSettings(settings);
  const empty = !['templates', 'radios', 'models'].some(s => fs.existsSync(path.join(settings.folder, s)));
  if (empty) {
    // a new, empty folder: ask whether it should start with the standard templates and example radios
    const r2 = await dialog.showMessageBox(win, { type: 'question', buttons: ['Mit Standard-Vorlagen', 'Leer lassen'], defaultId: 0, cancelId: 1,
      message: 'Der Ordner ist leer.', detail: 'Sollen die Standard-Vorlagen und die Beispiel-Funken (Tandem XE, X-Lite R2) hineinkopiert werden?' });
    if (r2.response === 0) copyDefaults(settings.folder);
    else for (const sub of ['templates', 'radios', 'models']) fs.mkdirSync(path.join(settings.folder, sub), { recursive: true });
    markDefaultsSeen();
  }
  return { folder: settings.folder, name: path.basename(settings.folder) };
});
ipcMain.handle('ws:createDefault', () => {
  const target = path.join(app.getPath('documents'), 'EthosBitmaps');
  fs.mkdirSync(target, { recursive: true });
  copyDefaults(target);
  settings.folder = target; saveSettings(settings);
  markDefaultsSeen();
  return { folder: target, name: path.basename(target) };
});
ipcMain.handle('ws:reveal', () => { if (settings.folder) shell.openPath(settings.folder); });

// ---------- window.prompt() (Electron has none): small modal window, answered synchronously ----------
ipcMain.on('prompt:sync', (e, message, def) => {
  const parent = BrowserWindow.fromWebContents(e.sender);
  const w = new BrowserWindow({ parent, modal: true, width: 440, height: 190, resizable: false, minimizable: false, maximizable: false,
    title: 'Ethos Bitmap Editor', backgroundColor: '#1e1f24', show: false,
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, sandbox: false } });
  w.setMenuBarVisibility(false);
  let done = false;
  const finish = (v) => { if (done) return; done = true; e.returnValue = v; if (!w.isDestroyed()) w.destroy(); };
  ipcMain.once('prompt:answer:' + w.webContents.id, (ev, v) => finish(v));
  w.on('closed', () => finish(null));
  w.loadFile(path.join(__dirname, 'prompt.html'), { query: { m: String(message || ''), d: def == null ? '' : String(def), id: String(w.webContents.id) } });
  w.once('ready-to-show', () => w.show());
});

// ---------- menu: edit commands go to text fields, or to the editor (undo, copy elements, ...) ----------
async function editCmd(win, cmd) {
  if (!win) return;
  const wc = win.webContents;
  const inField = await wc.executeJavaScript(`(()=>{const a=document.activeElement;return !!a&&(/^(INPUT|TEXTAREA|SELECT)$/.test(a.tagName)||a.isContentEditable)})()`);
  if (inField) { wc[cmd](); return; }
  wc.executeJavaScript(`window.__ebEdit && window.__ebEdit(${JSON.stringify(cmd)})`);
}
function buildMenu() {
  const isMac = process.platform === 'darwin';
  const ed = (label, cmd, acc) => ({ label, accelerator: acc, click: (m, w) => editCmd(w, cmd) });
  const tpl = [
    ...(isMac ? [{ label: app.name, submenu: [{ role: 'about', label: 'Über Ethos Bitmap Editor' }, { type: 'separator' }, { role: 'hide', label: 'Ausblenden' }, { role: 'hideOthers', label: 'Andere ausblenden' }, { type: 'separator' }, { role: 'quit', label: 'Beenden' }] }] : []),
    { label: 'Ablage', submenu: [
      { label: 'Arbeitsordner wählen…', click: (m, w) => w && w.webContents.executeJavaScript('window.__ebPickFolder && window.__ebPickFolder()') },
      { label: 'Arbeitsordner im ' + (isMac ? 'Finder' : 'Explorer') + ' zeigen', click: () => settings.folder && shell.openPath(settings.folder) },
      { type: 'separator' }, isMac ? { role: 'close', label: 'Fenster schließen' } : { role: 'quit', label: 'Beenden' }] },
    { label: 'Bearbeiten', submenu: [
      ed('Rückgängig', 'undo', 'CmdOrCtrl+Z'), ed('Wiederholen', 'redo', isMac ? 'Shift+Cmd+Z' : 'Ctrl+Y'), { type: 'separator' },
      ed('Ausschneiden', 'cut', 'CmdOrCtrl+X'), ed('Kopieren', 'copy', 'CmdOrCtrl+C'), ed('Einfügen', 'paste', 'CmdOrCtrl+V'),
      ed('Alles auswählen', 'selectAll', 'CmdOrCtrl+A')] },
    { label: 'Ansicht', submenu: [{ role: 'reload', label: 'Neu laden' }, { role: 'toggleDevTools', label: 'Entwicklerwerkzeuge' }, { type: 'separator' },
      { role: 'resetZoom', label: 'Originalgröße' }, { role: 'zoomIn', label: 'Vergrößern' }, { role: 'zoomOut', label: 'Verkleinern' }, { type: 'separator' }, { role: 'togglefullscreen', label: 'Vollbild' }] },
  ];
  Menu.setApplicationMenu(Menu.buildFromTemplate(tpl));
}

function createWindow() {
  const win = new BrowserWindow({ width: 1500, height: 940, minWidth: 1000, minHeight: 640, backgroundColor: '#1e1f24', title: 'Ethos Bitmap Editor',
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, sandbox: false } });
  win.loadURL('app://local/pixel-bitmap-designer.html');
  // links to the web open in the normal browser
  win.webContents.setWindowOpenHandler(({ url }) => { if (/^https:/.test(url)) shell.openExternal(url); return { action: 'deny' }; });
  // ZIP / BMP downloads: ask where to save
  win.webContents.session.on('will-download', (e, item) => {
    const p = dialog.showSaveDialogSync(win, { defaultPath: path.join(app.getPath('downloads'), item.getFilename()) });
    if (p) item.setSavePath(p); else item.cancel();
  });
  return win;
}

app.whenReady().then(() => {
  settings = loadSettings();
  if (settings.folder && !fs.existsSync(settings.folder)) { delete settings.folder; saveSettings(settings); }
  // Neue Standard-Vorlagen einer neueren App-Version in den vorhandenen Arbeitsordner ergänzen.
  // Jede Datei wird nur einmal angeboten: was der Nutzer danach löscht, kommt nicht wieder.
  if (settings.folder) { try { addNewDefaults(settings.folder); } catch (e) { console.error(e); } }
  protocol.handle('app', (req) => {
    const u = new URL(req.url);
    const f = path.normalize(path.join(APP_DIR, decodeURIComponent(u.pathname)));
    if (!f.startsWith(APP_DIR)) return new Response('forbidden', { status: 403 });
    return net.fetch(pathToFileURL(f).toString());
  });
  buildMenu();
  createWindow();
  app.on('activate', () => { if (BrowserWindow.getAllWindows().length === 0) createWindow(); });
});
app.on('window-all-closed', () => { if (process.platform !== 'darwin') app.quit(); });
