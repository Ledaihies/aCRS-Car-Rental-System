const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const pos = 354406;
const rowStart = xml.lastIndexOf('<w:tr', pos);
const rowEnd = xml.indexOf('</w:tr>', pos) + 7;
console.log('UC70 row:\n', xml.substring(rowStart, rowEnd));

const tblEnd = xml.indexOf('</w:tbl>', pos);
console.log('\nTbl end after UC70:', tblEnd);
console.log('Between rowEnd and tblEnd length:', tblEnd - rowEnd);
