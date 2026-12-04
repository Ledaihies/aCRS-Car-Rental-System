const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');
const paragraphs = xml.match(/<w:p\b[\s\S]*?<\/w:p>/g) || [];

console.log('=== PARAGRAPHS 4240 to 4280 ===');
for (let i = 4240; i <= 4280 && i < paragraphs.length; i++) {
    const text = paragraphs[i].replace(/<[^>]+>/g, '').trim();
    if (text) {
        console.log(`[P${i}] ${text}`);
    }
}
