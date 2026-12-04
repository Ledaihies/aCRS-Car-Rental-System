const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find all paragraphs with BR-xx
const brList = [];
const pRegex = /<w:p(?: [^>]*)?>([\s\S]*?)<\/w:p>/g;
let m;
while ((m = pRegex.exec(xml)) !== null) {
    const text = (m[1].match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || [])
        .map(t => t.replace(/<[^>]+>/g, '')).join('').trim();
    if (/\bBR[-_ ]?\d{1,3}\b/i.test(text)) {
        // Extract BR number
        const matches = text.match(/\bBR[-_ ]?(\d{1,3})\b/gi);
        brList.push({ text, matches });
    }
}

console.log('Total paragraphs with BR:', brList.length);

// Let's find where Business Rules are defined (usually a table or list of BRs)
// Check if there is a section "Business Rules" or "BR-" definitions
const brDefs = new Map();
brList.forEach(item => {
    // If paragraph looks like "BR-01: ..." or "BR-01 - ..."
    const match = item.text.match(/^(BR[-_ ]?\d{1,3})\s*[:–-]\s*(.+)/i);
    if (match) {
        brDefs.set(match[1].toUpperCase(), match[2]);
    }
});

console.log('\nDirect BR definitions found:', brDefs.size);
for (const [id, def] of brDefs.entries()) {
    console.log(`${id}: ${def.substring(0, 100)}`);
}
