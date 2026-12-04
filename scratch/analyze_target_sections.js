const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function findUcText(ucNum) {
    const startPattern = new RegExp(`(?:4\\.\\d+\\.\\d+|UC\\s*${ucNum})[\\s\\S]*?UC\\s*${ucNum}\\b`, 'i');
    const idx = xml.search(startPattern);
    if (idx === -1) return null;
    // find next UC
    const nextIdx = xml.indexOf('Created By', idx + 200);
    const endIdx = xml.indexOf('Created By', nextIdx + 20);
    const slice = xml.substring(idx, endIdx !== -1 ? endIdx : idx + 4000);
    return slice.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
}

console.log('=== TARGET UCS INSPECTION ===');
[34, 35, 40, 41, 60, 65, 66, 73].forEach(n => {
    const t = findUcText(n);
    console.log(`\n--- UC${n} ---`);
    if (t) {
        console.log(t.substring(0, 500) + '...');
    } else {
        console.log('Not found');
    }
});
