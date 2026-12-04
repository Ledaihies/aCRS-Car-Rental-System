const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Section 3.2 table rows
const sec32Start = 164170;
const nextHeading = xml.indexOf('3.3 Use Case Diagrams', sec32Start);
const slice = xml.substring(sec32Start, nextHeading);
const rows = slice.match(/<w:tr(?: [^>]*)?>[\s\S]*?<\/w:tr>/g) || [];

const ucList = [];
rows.forEach((r, idx) => {
    if (idx === 0) return; // header
    const cells = (r.match(/<w:tc(?: [^>]*)?>[\s\S]*?<\/w:tc>/g) || []).map(c => {
        return (c.match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || []).map(t => t.replace(/<[^>]+>/g, '')).join('').trim();
    });
    if (cells.length >= 4) {
        ucList.push({ id: cells[0], name: cells[1], feature: cells[2], desc: cells[3] });
    }
});

console.log('Total UCs in Sec 3.2:', ucList.length);
fs.writeFileSync('scratch/sec32_ucs.json', JSON.stringify(ucList, null, 2), 'utf8');
ucList.forEach(u => console.log(`UC${u.id.padStart(2, '0')}: [${u.feature}] ${u.name}`));
