const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

let pos = 0;
let idx = 0;
while ((pos = xml.toLowerCase().indexOf('cleaning', pos)) !== -1) {
    idx++;
    const start = Math.max(0, pos - 150);
    const end = Math.min(xml.length, pos + 150);
    const snippet = xml.substring(start, end).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ');
    console.log(`[${idx}] pos=${pos}:`);
    console.log(`   ${snippet}\n`);
    pos += 8;
}
