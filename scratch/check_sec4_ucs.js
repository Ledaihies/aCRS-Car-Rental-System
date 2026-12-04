const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find all 4.1.xx or 4.xx or UCxx headings in Section 4
// Let's find Section 4 start
const sec4Start = xml.indexOf('4. Use Case Specification');
const sec5Start = xml.indexOf('5. System Functionalities');

console.log('sec4Start:', sec4Start, 'sec5Start:', sec5Start);
const sec4Xml = xml.substring(sec4Start, sec5Start);

// Look for tables or headings in sec4Xml
const pRegex = /<w:p(?: [^>]*)?>([\s\S]*?)<\/w:p>/g;
let m;
const sec4Headings = [];
while ((m = pRegex.exec(sec4Xml)) !== null) {
    const text = (m[1].match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || [])
        .map(t => t.replace(/<[^>]+>/g, '')).join('').trim();
    if (/\b(4\.\d+|UC[-_ ]?\d+)\b/i.test(text) && text.length < 100) {
        sec4Headings.push(text);
    }
}

console.log('Total UC specification headings in Section 4:', sec4Headings.length);
sec4Headings.forEach(h => console.log(h));
