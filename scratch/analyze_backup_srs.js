const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// 1. Search for highest UC numbers
const allUcs = new Set();
const ucMatches = xml.matchAll(/\bUC\s*(\d{1,3})\b/gi);
for (const m of ucMatches) {
    allUcs.add(parseInt(m[1], 10));
}
console.log('Unique UC numbers in document:', Array.from(allUcs).sort((a,b)=>a-b).join(', '));

// 2. Search for BR numbers
const allBrs = new Set();
const brMatches = xml.matchAll(/\bBR[-_ ]?(\d{1,3})\b/gi);
for (const m of brMatches) {
    allBrs.add(parseInt(m[1], 10));
}
console.log('\nUnique BR numbers in document:', Array.from(allBrs).sort((a,b)=>a-b).join(', '));

// 3. Check for keywords
const keywords = [
    'TripReview', 'TripReviews', 'Review', 'Cleaning', 'phạt nguội', '30 ngày', 
    'traffic fine', 'HoldUntilDate', 'cash', 'tiền mặt', 'inspection', 'đăng kiểm',
    'shift report', 'báo cáo ca', '10,000 km', 'maintenance'
];

console.log('\nKeyword check in document:');
keywords.forEach(kw => {
    const regex = new RegExp(kw, 'gi');
    const matches = xml.match(regex);
    console.log(` - "${kw}": ${matches ? matches.length : 0} occurrences`);
});
