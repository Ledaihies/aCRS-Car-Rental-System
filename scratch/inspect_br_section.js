const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');
const brSection = xml.substring(5510825, 5510825 + 500000);

// Find table rows in brSection
const rowRegex = /<w:tr(?: [^>]*)?>([\s\S]*?)<\/w:tr>/g;
let rMatch;
let rows = [];
while ((rMatch = rowRegex.exec(brSection)) !== null) {
    const rowContent = rMatch[1];
    const cellRegex = /<w:tc(?: [^>]*)?>([\s\S]*?)<\/w:tc>/g;
    let cMatch;
    let cells = [];
    while ((cMatch = cellRegex.exec(rowContent)) !== null) {
        const cellText = (cMatch[1].match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || [])
            .map(t => t.replace(/<[^>]+>/g, '')).join('').trim();
        cells.push(cellText);
    }
    if (cells.length > 0) {
        rows.push(cells);
    }
}

console.log('Total BR table rows found:', rows.length);
rows.slice(0, 30).forEach((r, i) => console.log(`[${i}] ${r.join(' | ')}`));
console.log('...');
rows.slice(-20).forEach((r, i) => console.log(`[${rows.length - 20 + i}] ${r.join(' | ')}`));
