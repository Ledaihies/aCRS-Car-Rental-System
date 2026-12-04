const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');
const matches = [];
const regex = /admin\/customers|Customer Account|Quản lý Khách hàng|Tài khoản Khách hàng/gi;
let m;
while ((m = regex.exec(xml)) !== null) {
    const start = Math.max(0, m.index - 100);
    const end = Math.min(xml.length, m.index + 200);
    matches.push(xml.substring(start, end).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim());
}
console.log('Matches:', matches.length);
matches.forEach((txt, idx) => console.log(`[${idx}] ${txt}`));
