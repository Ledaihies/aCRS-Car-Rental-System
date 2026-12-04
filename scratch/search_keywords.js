const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const keywords = ['cash', 'tiền mặt', 'Cleaning', 'cleaning', '30 days', '30 ngày', 'phạt nguội', 'traffic fine', '6 months', '6 tháng'];
keywords.forEach(kw => {
    let count = 0;
    let pos = 0;
    let occurrences = [];
    while ((pos = xml.toLowerCase().indexOf(kw.toLowerCase(), pos)) !== -1) {
        count++;
        const start = Math.max(0, pos - 80);
        const end = Math.min(xml.length, pos + 80);
        const snippet = xml.substring(start, end).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ');
        occurrences.push({ pos, snippet });
        pos += kw.length;
    }
    console.log(`Keyword "${kw}": found ${count} occurrences`);
    occurrences.slice(0, 5).forEach((occ, i) => console.log(`   [${i+1}] (pos ${occ.pos}) ...${occ.snippet}...`));
});
