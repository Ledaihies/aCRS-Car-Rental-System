const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_extracted/word/document.xml', 'utf8');

// Simple regex parser to extract paragraphs and their style / text
const pRegex = /<w:p(?: [^>]*)?>([\s\S]*?)<\/w:p>/g;
let match;
let paragraphs = [];
let headings = [];

while ((match = pRegex.exec(xml)) !== null) {
    const pContent = match[1];
    
    // Check style
    const styleMatch = pContent.match(/<w:pStyle w:val="([^"]+)"\/>/);
    const style = styleMatch ? styleMatch[1] : '';
    
    // Extract text
    const tRegex = /<w:t(?: [^>]*)?>([^<]*)<\/w:t>/g;
    let tMatch;
    let text = '';
    while ((tMatch = tRegex.exec(pContent)) !== null) {
        text += tMatch[1];
    }
    
    if (text.trim()) {
        paragraphs.push({ style, text: text.trim() });
        if (style.toLowerCase().includes('heading') || style.toLowerCase().includes('title') || /^(1|2|3|4|5|6|7|8|9|uc|use case)/i.test(text.trim())) {
            headings.push({ style, text: text.trim() });
        }
    }
}

console.log('Total non-empty paragraphs:', paragraphs.length);
console.log('Sample headings:');
headings.slice(0, 50).forEach(h => console.log(`[${h.style}] ${h.text}`));

// Save all headings / table of contents to a file
fs.writeFileSync('scratch/srs_headings.json', JSON.stringify(headings, null, 2), 'utf8');

// Also search for specific keywords: "UC", "Use Case", "Đặc tả", "Actor", "Staff", "Manager"
const ucLines = paragraphs.filter(p => /UC|Use Case|Đặc tả|Chức năng|Yêu cầu/i.test(p.text));
console.log('\nTotal lines mentioning UC/Use Case:', ucLines.length);
fs.writeFileSync('scratch/srs_uc_lines.json', JSON.stringify(ucLines.slice(0, 100), null, 2), 'utf8');
