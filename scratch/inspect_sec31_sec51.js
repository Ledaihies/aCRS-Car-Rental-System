const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Search for Actor 3 and Actor 4 in Section 3.1
const actorRegex = /<w:tr\b[\s\S]*?Staff[\s\S]*?<\/w:tr>/gi;
let m;
console.log('=== ACTORS IN SECTION 3.1 ===');
while ((m = actorRegex.exec(xml)) !== null) {
    const text = m[0].replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
    if (text.includes('Human actor') && text.includes('Staff')) {
        console.log('Staff Actor Row:\n', text);
    }
    if (text.includes('Human actor') && text.includes('Manager')) {
        console.log('Manager Actor Row:\n', text);
    }
}

// Search for Section 5.1 Screen Inventory mentions of lot inspection or manager
console.log('\n=== SECTION 5.1 SCREEN INVENTORY ===');
const scrRegex = /<w:tr\b[\s\S]*?(?:lot-reports|Báo cáo xe lưu bãi|Kiểm kê|DailyLot)[\s\S]*?<\/w:tr>/gi;
while ((m = scrRegex.exec(xml)) !== null) {
    const text = m[0].replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
    console.log('Screen row:', text);
}
