const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');
const brSection = xml.substring(5510825, 5510825 + 500000);
const rowRegex = /<w:tr(?: [^>]*)?>([\s\S]*?)<\/w:tr>/g;
let rMatch, idx = 0;
while ((rMatch = rowRegex.exec(brSection)) !== null && idx < 86) {
    const text = (rMatch[1].match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || []).map(t => t.replace(/<[^>]+>/g, '')).join(' ').trim();
    console.log('[' + idx + '] ' + text.substring(0, 100));
    idx++;
}
