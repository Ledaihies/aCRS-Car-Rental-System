const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const pos = 4122773;
const tblStart = xml.indexOf('<w:tbl>', pos);
const tblEnd = xml.indexOf('</w:tbl>', tblStart) + 8;
console.log('UC70 table end in Section 4:', tblEnd);

const next500 = xml.substring(tblEnd, tblEnd + 600);
console.log('Next 500 chars after UC70 table:\n', next500);
