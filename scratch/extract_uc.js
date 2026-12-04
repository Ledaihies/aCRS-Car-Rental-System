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

// Find index of "3.2 Use Cases (UC)" and "4. Use Case Specification"
let startIdx32 = -1;
let startIdx4 = -1;
let endIdx4 = -1;

paragraphs.forEach((p, i) => {
    if (p.includes('3.2 Use Cases') || p.includes('3.2. Use Cases')) startIdx32 = i;
    if (p.includes('4. Use Case Specification') || p.includes('4. Use case specification')) startIdx4 = i;
    if (p.includes('5. System Functionalities') || p.includes('5. System functionalities')) endIdx4 = i;
});

console.log({ startIdx32, startIdx4, endIdx4 });

if (startIdx32 !== -1 && startIdx4 !== -1) {
    const sec32 = paragraphs.slice(startIdx32, startIdx4);
    fs.writeFileSync('scratch/srs_sec32.txt', sec32.join('\n'), 'utf8');
    console.log('Saved sec32, lines:', sec32.length);
}

if (startIdx4 !== -1 && endIdx4 !== -1) {
    const sec4 = paragraphs.slice(startIdx4, endIdx4);
    fs.writeFileSync('scratch/srs_sec4.txt', sec4.join('\n'), 'utf8');
    console.log('Saved sec4, lines:', sec4.length);
}
