const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

console.log('=== UC65 ROW IN SECTION 3.2 TABLE (pos 339800..341000) ===');
console.log(xml.substring(339800, 341200));

console.log('\n=== UC35 POSTCONDITIONS & STEPS (pos 2437000..2442000) ===');
const pStart = xml.indexOf('UC35 - Complete Return Vehicle Inspection');
console.log(xml.substring(pStart, pStart + 4500));
