const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');
const sec4Xml = xml.substring(375070, 4170773);

// Look for UC specification headings or tables
// Usually each UC in Section 4 has a heading like "4.1.xx" or "UCxx - ..." or a table with "Use Case Name"
const ucSpecs = [];
const pRegex = /<w:p(?: [^>]*)?>([\s\S]*?)<\/w:p>/g;
let m;
while ((m = pRegex.exec(sec4Xml)) !== null) {
    const text = (m[1].match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || [])
        .map(t => t.replace(/<[^>]+>/g, '')).join('').trim();
    if (/^(4\.1\.\d+|UC\s*\d+)/i.test(text) && text.length < 120) {
        ucSpecs.push(text);
    }
}

console.log('Total UC specification headings found in Section 4:', ucSpecs.length);
ucSpecs.forEach(u => console.log(u));
