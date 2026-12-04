const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find table rows in Section 3.2 or general document
const rows = xml.match(/<w:tr\b[\s\S]*?<\/w:tr>/g) || [];
console.log('Total table rows in document:', rows.length);

const brRows = [];
rows.forEach((r, idx) => {
    const text = r.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
    const m = text.match(/\b(BR[-_ ]?\d{1,3})\b/i);
    if (m) {
        brRows.push({ idx, br: m[1].toUpperCase(), text });
    }
});

console.log('Total BR rows found:', brRows.length);
brRows.forEach(br => {
    console.log(`[Row ${br.idx}] ${br.br}: ${br.text.substring(0, 140)}...`);
});
