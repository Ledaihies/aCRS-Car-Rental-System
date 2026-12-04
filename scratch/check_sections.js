const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_extracted/word/document.xml', 'utf8');

// Parse paragraphs
const pRegex = /<w:p(?: [^>]*)?>([\s\S]*?)<\/w:p>/g;
let match;
let paragraphs = [];

while ((match = pRegex.exec(xml)) !== null) {
    const pContent = match[1];
    const tRegex = /<w:t(?: [^>]*)?>([^<]*)<\/w:t>/g;
    let tMatch;
    let text = '';
    while ((tMatch = tRegex.exec(pContent)) !== null) {
        text += tMatch[1];
    }
    if (text.trim()) {
        paragraphs.push(text.trim());
    }
}

// Find all top level headings
const secHeadings = [];
paragraphs.forEach((p, idx) => {
    if (/^[1-9]\.\s+[A-Z]/.test(p) || /^[1-9]\.[0-9]+\s+[A-Z]/.test(p)) {
        secHeadings.push({ idx, text: p });
    }
});

console.log('Main Headings:');
console.table(secHeadings);
