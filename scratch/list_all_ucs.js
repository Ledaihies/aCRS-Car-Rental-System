const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find all occurrences of tables or headings that define UCs
// Let's search for "UC\d+" patterns
const ucDefs = new Map();

// Regex for UC headings like "UC01 - View Home Page" or "UC1 - ..." or "4.1.xx"
const ucTitleRegex = /\b(UC\s*\d{1,3})\s*[-–:]\s*([^\r\n<]+)/gi;
let m;
while ((m = ucTitleRegex.exec(xml)) !== null) {
    const ucId = m[1].replace(/\s+/g, '').toUpperCase();
    const title = m[2].replace(/<[^>]+>/g, '').trim();
    if (!ucDefs.has(ucId)) {
        ucDefs.set(ucId, title);
    }
}

console.log('Total unique UCs found by title regex:', ucDefs.size);
for (const [id, title] of ucDefs.entries()) {
    console.log(`${id}: ${title}`);
}
