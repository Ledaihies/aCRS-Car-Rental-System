const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const idx = xml.indexOf('A1 — No Damages Detected:');
console.log(xml.substring(idx - 100, idx + 600));
