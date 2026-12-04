const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');
const paragraphs = xml.match(/<w:p\b[\s\S]*?<\/w:p>/g) || [];

console.log('=== ALL UCS IN DOCUMENT ===');
const ucList = [];
paragraphs.forEach((p, idx) => {
    const text = p.replace(/<[^>]+>/g, '').trim();
    const m = text.match(/^(?:4\.\d+\.\d+\s+)?UC\s*(\d+)[\s:–—-]+(.*)$/i);
    if (m) {
        ucList.push({ idx, uc: parseInt(m[1], 10), title: m[2].trim(), full: text });
    }
});

// Also check 4.1.xx patterns
paragraphs.forEach((p, idx) => {
    const text = p.replace(/<[^>]+>/g, '').trim();
    const m = text.match(/^4\.\d+\.(\d+)\s+(.*)$/);
    if (m && !text.includes('UC')) {
        const num = parseInt(m[1], 10);
        // check if not already in ucList with this idx
        if (!ucList.some(u => u.idx === idx || Math.abs(u.idx - idx) <= 3)) {
            ucList.push({ idx, uc: num, title: m[2].trim(), full: text });
        }
    }
});

ucList.sort((a,b) => a.idx - b.idx);
ucList.forEach(u => console.log(`[P${u.idx}] UC${u.uc}: ${u.title}`));
