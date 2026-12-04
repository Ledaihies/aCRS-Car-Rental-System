const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const pStart = xml.indexOf('UC35 - Complete Return Vehicle Inspection');
const pEnd = xml.indexOf('UC36', pStart);

const slice = xml.substring(pStart, pEnd !== -1 ? pEnd : pStart + 12000);
console.log('UC35 raw slice length:', slice.length);

// Let's print out the text of each paragraph in UC35
const paras = slice.match(/<w:p\b[\s\S]*?<\/w:p>/g) || [];
paras.forEach((p, i) => {
    console.log(`[P${i}] ${p.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim()}`);
});
