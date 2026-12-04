const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function inspectAround(needle) {
    let pos = 0;
    while ((pos = xml.indexOf(needle, pos)) !== -1) {
        const start = Math.max(0, pos - 100);
        const end = Math.min(xml.length, pos + needle.length + 100);
        console.log(`=== Found "${needle}" at pos ${pos} ===`);
        console.log(xml.substring(start, end).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' '));
        pos += needle.length;
    }
}

// Let's inspect cleaning occurrences around UC4, UC13, UC45, UC55, UC69
console.log('--- Cleaning in UC4 ---');
inspectAround('4.1.4 View Vehicle Details');

console.log('--- Cleaning in UC45 ---');
inspectAround('4.1.45 Request Rental Extension');

console.log('--- Cash in UC59 ---');
inspectAround('4.1.59 Monitor Manager Dashboard');
