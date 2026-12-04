const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find all UC specifications in Section 4
const ucRegex = /<w:p\b[^>]*>(?:(?!<\/w:p>)[\s\S])*?(4\.1\.\d+[\s\S]*?)<\/w:p>/gi;
let m;
const ucs = [];
while ((m = ucRegex.exec(xml)) !== null) {
    const text = m[1].replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
    ucs.push({ pos: m.index, text });
}

console.log('Total 4.1.xx headings found in document:', ucs.length);
ucs.forEach(u => console.log(u.text));
