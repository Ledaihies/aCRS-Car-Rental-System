const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find BR-74 row
function findRow(brCode) {
    const regex = new RegExp(`(<w:tr\\b[\\s\\S]*?\\b${brCode}\\b[\\s\\S]*?<\\/w:tr>)`, 'i');
    const m = xml.match(regex);
    if (!m) return null;
    return {
        raw: m[1],
        text: m[1].replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim()
    };
}

['BR-74', 'BR-82', 'BR-84', 'BR-88', 'BR-89'].forEach(code => {
    const r = findRow(code);
    console.log(`\n=== ROW ${code} ===`);
    if (r) {
        console.log(r.text);
    } else {
        console.log('Not found');
    }
});
