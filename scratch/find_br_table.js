const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find where "BR-01" or "Business Rules" table header is located in Section 3
const posBR = xml.indexOf('BR-01');
console.log('First occurrence of BR-01 at pos:', posBR);

// Find rows around BR-70 to BR-88
const rows = xml.match(/<w:tr\b[\s\S]*?<\/w:tr>/g) || [];
console.log('Total rows:', rows.length);

const targetRows = [];
rows.forEach((r, idx) => {
    const text = r.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
    if (/BR-7[0-9]|BR-8[0-9]/i.test(text) && text.startsWith('BR-')) {
        targetRows.push({ idx, text });
    }
});

console.log('Target BR rows in BR table:', targetRows.length);
targetRows.forEach(tr => console.log(`[Row ${tr.idx}] ${tr.text}`));
