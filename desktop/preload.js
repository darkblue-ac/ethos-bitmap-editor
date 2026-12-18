// Bridge between the editor page and the app: working-folder file access and a synchronous prompt().
const { contextBridge, ipcRenderer } = require('electron');

if (location.protocol === 'file:' && location.pathname.endsWith('prompt.html')) {
  const q = new URLSearchParams(location.search);
  contextBridge.exposeInMainWorld('ebPrompt', { answer: (v) => ipcRenderer.send('prompt:answer:' + q.get('id'), v) });
} else {
  contextBridge.exposeInMainWorld('ebNative', {
    platform: process.platform,
    info: () => ipcRenderer.invoke('ws:info'),
    pick: () => ipcRenderer.invoke('ws:pick'),
    createDefault: () => ipcRenderer.invoke('ws:createDefault'),
    reveal: () => ipcRenderer.invoke('ws:reveal'),
    list: (dir) => ipcRenderer.invoke('ws:list', dir),
    read: (p) => ipcRenderer.invoke('ws:read', p),
    write: (p, data) => ipcRenderer.invoke('ws:write', p, data),
    del: (p, recursive) => ipcRenderer.invoke('ws:delete', p, !!recursive),
    promptSync: (message, def) => ipcRenderer.sendSync('prompt:sync', message, def),
  });
}
