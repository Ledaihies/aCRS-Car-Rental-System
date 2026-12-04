const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Extract text from paragraphs
function getParagraphs(xml) {
    const pRegex = /<w:p(?: [^>]*)?>([\s\S]*?)<\/w:p>/g;
    let match;
    let list = [];
    while ((match = pRegex.exec(xml)) !== null) {
        const pContent = match[1];
        const tMatches = pContent.match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || [];
        const text = tMatches.map(t => t.replace(/<[^>]+>/g, '')).join('');
        const styleMatch = pContent.match(/<w:pStyle w:val="([^"]+)"\/>/);
        const style = styleMatch ? styleMatch[1] : '';
        if (text.trim().length > 0) {
            list.push({ text: text.trim(), style });
        }
    }
    return list;
}

const paragraphs = getParagraphs(xml);
console.log('Total non-empty paragraphs:', paragraphs.length);

// Find all headings
const headings = paragraphs.filter(p => p.style.startsWith('Heading') || p.style.includes('Title') || /^(1\.|2\.|3\.|4\.|5\.|6\.|7\.|8\.|9\.|Chương|Mục)/.test(p.text));
console.log('\nSample Headings (first 30):');
headings.slice(0, 30).forEach(h => console.log(`[${h.style}] ${h.text}`));

// Find all UC occurrences
const ucMatches = [];
paragraphs.forEach((p, idx) => {
    if (/\bUC[-_ ]?\d{1,3}\b/i.test(p.text)) {
        ucMatches.push({ index: idx, style: p.style, text: p.text.substring(0, 100) });
    }
});
console.log('\nTotal paragraphs mentioning UC:', ucMatches.length);
console.log('\nSample UC paragraphs (first 20):');
ucMatches.slice(0, 20).forEach(u => console.log(`[${u.style}] (${u.index}) ${u.text}`));

// Find all BR occurrences
const brMatches = [];
paragraphs.forEach((p, idx) => {
    if (/\bBR[-_ ]?\d{1,3}\b/i.test(p.text)) {
        brMatches.push({ index: idx, style: p.style, text: p.text.substring(0, 100) });
    }
});
console.log('\nTotal paragraphs mentioning BR:', brMatches.length);
console.log('\nSample BR paragraphs (first 20):');
brMatches.slice(0, 20).forEach(b => console.log(`[${b.style}] (${b.index}) ${b.text}`));
