const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function inspectUcField(ucNum, fieldName, len = 500) {
    const reg = new RegExp(`(<w:p\\b[^>]*>(?:(?!<\\/w:p>)[\\s\\S])*?4\\.1\\.${ucNum}\\b[\\s\\S]*?<\\/w:p>)`, 'i');
    const m = xml.match(reg);
    if (!m) return console.log(`UC${ucNum} not found`);
    const start = xml.indexOf(m[0]);
    const fIdx = xml.indexOf(fieldName, start);
    if (fIdx === -1 || fIdx > start + 35000) return console.log(`Field "${fieldName}" not found in UC${ucNum}`);
    console.log(`\n--- UC${ucNum} Field: "${fieldName}" ---`);
    console.log(xml.substring(fIdx - 40, fIdx + len));
}

inspectUcField(12, 'Preconditions');
inspectUcField(12, 'Normal Flow');
inspectUcField(14, 'Normal Flow');
inspectUcField(43, 'Primary Actor');
inspectUcField(43, 'Description');
inspectUcField(44, 'Primary Actor');
inspectUcField(44, 'Normal Flow');
inspectUcField(46, 'Normal Flow');
inspectUcField(65, 'Description');
inspectUcField(65, 'Normal Flow');
