const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

// Search for text mentions of "kiểm kê", "lot inspection", "lưu bãi", "cuối ngày", "DailyLot"
const terms = [
    'kiểm kê',
    'lưu bãi',
    'cuối ngày',
    'DailyLot',
    'lot inspection',
    'bảo dưỡng',
    '10.000',
    '10,000',
    'sự cố',
    'hư hỏng',
    'thiệt hại',
    'duyệt sự cố',
    'vòng đời',
    'chi tiết khách hàng',
    'BR-70',
    'BR-71',
    'BR-72',
    'BR-73',
    'BR-74',
    'BR-75',
    'BR-76',
    'BR-77',
    'BR-78',
    'BR-79',
    'BR-80',
    'UC'
];

console.log('=== TERM SEARCH IN SRS_backup.docx ===');
terms.forEach(t => {
    let count = 0;
    const re = new RegExp(t, 'gi');
    const m = xml.match(re);
    if (m) count = m.length;
    console.log(`- "${t}": ${count} matches`);
});

// Let's check sections or UCs that mention "kiểm kê" or "lưu bãi"
const paragraphs = xml.match(/<w:p\b[\s\S]*?<\/w:p>/g) || [];
console.log('\nTotal paragraphs:', paragraphs.length);

const lotParas = [];
paragraphs.forEach((p, idx) => {
    const text = p.replace(/<[^>]+>/g, '');
    if (/kiểm kê|lưu bãi|cuối ngày/i.test(text)) {
        lotParas.push({ idx, text });
    }
});
console.log('\nParagraphs with kiểm kê / lưu bãi / cuối ngày:', lotParas.length);
lotParas.slice(0, 30).forEach(lp => {
    console.log(`[P${lp.idx}] ${lp.text.trim()}`);
});
