const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');
const paragraphs = xml.match(/<w:p\b[\s\S]*?<\/w:p>/g) || [];

// Let's print paragraphs around 4290 to 4315
console.log('=== PARAGRAPHS 4280 to 4320 ===');
for (let i = 4280; i <= 4320 && i < paragraphs.length; i++) {
    const text = paragraphs[i].replace(/<[^>]+>/g, '').trim();
    if (text) {
        console.log(`[P${i}] ${text}`);
    }
}
