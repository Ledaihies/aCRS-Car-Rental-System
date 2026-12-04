const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const regex = /(?:2-hour|2 hour|2 gi[oờ]|buffer|turnaround)/gi;
let m;
let count = 0;
while ((m = regex.exec(xml)) !== null) {
    count++;
    const s = Math.max(0, m.index - 120);
    const e = Math.min(xml.length, m.index + 120);
    console.log(`[${count}] at pos ${m.index}:`);
    console.log(xml.substring(s, e).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' '));
    console.log('');
}
