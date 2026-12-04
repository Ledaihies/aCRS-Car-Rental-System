const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');
const brSection = xml.substring(5510825, 5510825 + 500000);
const rowRegex = /<w:tr(?: [^>]*)?>([\s\S]*?)<\/w:tr>/g;
let rMatch, idx = 0;
const allBrs = [];

while ((rMatch = rowRegex.exec(brSection)) !== null && idx < 86) {
    const cells = (rMatch[1].match(/<w:tc(?: [^>]*)?>[\s\S]*?<\/w:tc>/g) || []).map(c => {
        return (c.match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || []).map(t => t.replace(/<[^>]+>/g, '')).join('').trim();
    });
    if (cells.length >= 2) {
        allBrs.push({ id: cells[0], def: cells[1] });
    }
    idx++;
}

console.log('Total BRs parsed:', allBrs.length);
fs.writeFileSync('scratch/all_brs_dump.json', JSON.stringify(allBrs, null, 2), 'utf8');
allBrs.forEach(b => console.log(`${b.id}: ${b.def}`));
