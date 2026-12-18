// copies the editor page into the app (the page lives once, in the repository root)
const fs = require('fs'), path = require('path');
fs.mkdirSync(path.join(__dirname, 'app'), { recursive: true });
fs.copyFileSync(path.join(__dirname, '..', 'pixel-bitmap-designer.html'), path.join(__dirname, 'app', 'pixel-bitmap-designer.html'));
console.log('app/pixel-bitmap-designer.html aktualisiert');
