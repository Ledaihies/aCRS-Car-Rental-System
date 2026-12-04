const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find where Section 3.2 starts and ends
const sec32Start = xml.indexOf('3.2 Use Cases (UC)');
const sec33Start = xml.indexOf('3.3 Use Case Diagrams');

if (sec32Start !== -1 && sec33Start !== -1) {
    const sec32Xml = xml.substring(sec32Start, sec33Start);
    // Extract rows from any table in sec32Xml
    const rowRegex = /<w:tr(?: [^>]*)?>([\s\S]*?)<\/w:tr>/g;
    let rMatch;
    let count = 0;
    while ((rMatch = rowRegex.exec(sec32Xml)) !== null) {
        const rowContent = rMatch[1];
        const cellRegex = /<w:tc(?: [^>]*)?>([\s\S]*?)<\/w:tc>/g;
        let cMatch;
        let cells = [];
        while ((cMatch = cellRegex.exec(rowContent)) !== null) {
            const cellText = (cMatch[1].match(/<w:t(?: [^>]*)?>([\s\S]*?)<\/w:t>/g) || [])
                .map(t => t.replace(/<[^>]+>/g, '')).join('').trim();
            cells.push(cellText);
        }
        if (cells.length > 0) {
            console.log(cells.join(' | '));
            count++;
        }
    }
    console.log('\nTotal rows in Sec 3.2 table:', count);
} else {
    console.log('Sec 3.2 or 3.3 not found: start=', sec32Start, 'end=', sec33Start);
}
