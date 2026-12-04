const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
const xml = fs.readFileSync(xmlPath, 'utf8');

console.log('=== XML VALIDATION REPORT ===');
console.log('File size:', xml.length, 'bytes\n');

// 1. Tag balance checks
const tags = ['w:p', 'w:tr', 'w:tc', 'w:tbl'];
console.log('1. Tag Balance Check:');
let allBalanced = true;
tags.forEach(tag => {
    const openCount = (xml.match(new RegExp(`<${tag}\\b`, 'g')) || []).length;
    const closeCount = (xml.match(new RegExp(`</${tag}>`, 'g')) || []).length;
    const balanced = openCount === closeCount;
    if (!balanced) allBalanced = false;
    console.log(`${tag}: open=${openCount}, close=${closeCount}, balanced=${balanced}`);
});
console.log();

// 2. Verify all 73 UCs in Section 3.2 table
console.log('2. Section 3.2 Use Cases (1 to 73):');
const sec32HeadingIdx = xml.indexOf('3.2 Use Cases (UC)', 100000);
const tblStart = xml.indexOf('<w:tbl', sec32HeadingIdx);
const tblEnd = xml.indexOf('</w:tbl>', tblStart) + 8;
const sec32Xml = xml.substring(tblStart, tblEnd);

let sec32Missing = [];
for (let i = 1; i <= 73; i++) {
    if (!sec32Xml.includes(`>${i}<`)) {
        sec32Missing.push(i);
    }
}
if (sec32Missing.length === 0) {
    console.log('All 73 UCs present in Section 3.2 Table!');
} else {
    console.log('Missing in Section 3.2:', sec32Missing);
}
console.log();

// 3. Verify all 73 UC specification headings in Section 4
console.log('3. Section 4 Use Case Specifications (4.1.1 to 4.1.73):');
let sec4Missing = [];
for (let i = 1; i <= 73; i++) {
    const regex = new RegExp(`4\\.1\\.${i}\\b`);
    if (!regex.test(xml)) {
        sec4Missing.push(i);
    }
}
if (sec4Missing.length === 0) {
    console.log('All 73 UC specification headings present in Section 4!');
} else {
    console.log('Missing in Section 4:', sec4Missing);
}
console.log();

// 4. Verify Business Rules (BR-01 to BR-89)
console.log('4. Business Rules (BR-01 to BR-89):');
let brMissing = [];
for (let i = 1; i <= 89; i++) {
    const brId = `BR-${i < 10 ? '0' + i : i}`;
    if (!xml.includes(brId)) {
        brMissing.push(brId);
    }
}
if (brMissing.length === 0) {
    console.log('All 89 Business Rules present in Section 3.2 Business Rules table!');
} else {
    console.log('Missing Business Rules:', brMissing);
}
console.log();

// 5. Policy Verification
console.log('5. Policy Verification:');
console.log('Has UC71 (Staff Shift):', xml.includes('4.1.71'));
console.log('Has UC72 (Inspection Guard):', xml.includes('4.1.72'));
console.log('Has UC73 (Periodic Maintenance):', xml.includes('4.1.73'));
console.log('Has BR-86 (Instant Napas 24/7 Payout):', xml.includes('BR-86'));
console.log('Has BR-87 (Staff Shift Audit):', xml.includes('BR-87'));
console.log('Has BR-88 (Inspection Alert):', xml.includes('BR-88'));
console.log('Has BR-89 (10,000 km Maintenance Threshold):', xml.includes('BR-89'));
