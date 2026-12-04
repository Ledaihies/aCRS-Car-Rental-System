const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_extracted/word/document.xml', 'utf8');

// Find 4.1.70 table and inspect row 0 and row 1 and row 7 (Normal flow)
const idx = xml.indexOf('4.1.70');
const tblStart = xml.indexOf('<w:tbl>', idx);
const tblEnd = xml.indexOf('</w:tbl>', tblStart) + 8;
const tblXml = xml.substring(tblStart, tblEnd);

// Extract row 0
const r0End = tblXml.indexOf('</w:tr>') + 7;
console.log('Row 0 XML:');
console.log(tblXml.substring(0, r0End));

// Extract row 1
const r1Start = r0End;
const r1End = tblXml.indexOf('</w:tr>', r1Start) + 7;
console.log('\nRow 1 XML:');
console.log(tblXml.substring(r1Start, r1End));

// Extract row 7 (Normal flow)
const trs = tblXml.split('</w:tr>');
console.log('\nNormal Flow Row (row 7):');
console.log(trs[7] + '</w:tr>');
