const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const sec32Marker = '3.2 Use Cases (UC)';
const sec32Idx = xml.indexOf(sec32Marker);
console.log('Section 3.2 at index:', sec32Idx);

const sec32TblStart = xml.indexOf('<w:tbl>', sec32Idx);
const sec32TblEnd = xml.indexOf('</w:tbl>', sec32TblStart);
console.log('Section 3.2 tbl start:', sec32TblStart, 'tbl end:', sec32TblEnd);

// Find UC70 row before tblEnd
const uc70Idx = xml.lastIndexOf('Visual Vehicle Fleet Schedule', sec32TblEnd);
console.log('UC70 row in Sec 3.2 at:', uc70Idx);
if (uc70Idx !== -1) {
    const rowStart = xml.lastIndexOf('<w:tr', uc70Idx);
    const rowEnd = xml.indexOf('</w:tr>', uc70Idx) + 7;
    console.log('UC70 row XML:\n', xml.substring(rowStart, rowEnd));
}
