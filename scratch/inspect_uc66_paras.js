const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const pStart = xml.indexOf('UC66 - View Vehicle Rental History');
const pEnd = xml.indexOf('UC67', pStart);

const slice = xml.substring(pStart, pEnd !== -1 ? pEnd : pStart + 12000);
console.log('UC66 raw slice length:', slice.length);

const paras = slice.match(/<w:p\b[\s\S]*?<\/w:p>/g) || [];
paras.forEach((p, i) => {
    console.log(`[P${i}] ${p.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim()}`);
});
