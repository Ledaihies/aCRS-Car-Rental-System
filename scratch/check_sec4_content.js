const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Find all 4.1.xx headings
const sec4Regex = /<w:p[^>]*>.*?4\.1\.(\d+)\s+([^<]+)<\/w:t>.*?<\/w:p>/gs;
let match;
const ucs = [];
while ((match = sec4Regex.exec(xml)) !== null) {
    ucs.push({
        num: match[1],
        title: match[2],
        index: match.index
    });
}

console.log(`Found ${ucs.length} UC specs in Section 4.`);

for (let i = 0; i < ucs.length; i++) {
    const start = ucs[i].index;
    const end = (i + 1 < ucs.length) ? ucs[i + 1].index : xml.indexOf('Section 5', start);
    const ucBlock = xml.substring(start, end !== -1 ? end : start + 50000);
    const cleanText = ucBlock.replace(/<[^>]+>/g, ' ');

    const issues = [];
    if (/tiền mặt/i.test(cleanText)) issues.push('tiền mặt');
    if (/\bcash\b/i.test(cleanText)) issues.push('cash');
    if (/cleaning\s+status/i.test(cleanText) || /routed to cleaning/i.test(cleanText) || /status.*cleaning/i.test(cleanText)) issues.push('cleaning status');
    if (/30[\s-]day.*fine/i.test(cleanText) || /giữ cọc 30 ngày/i.test(cleanText)) issues.push('30-day fine hold');
    if (/trip review/i.test(cleanText) || /review.*rating/i.test(cleanText)) issues.push('trip review');

    if (issues.length > 0) {
        console.log(`UC${ucs[i].num} (${ucs[i].title}): issues -> ${issues.join(', ')}`);
    }
}
