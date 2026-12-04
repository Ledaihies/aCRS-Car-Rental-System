const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function getUcSpec(ucNum) {
    const reg = new RegExp(`(<w:p\\b[^>]*>(?:(?!<\\/w:p>)[\\s\\S])*?4\\.1\\.${ucNum}\\b[\\s\\S]*?<\\/w:p>)`, 'i');
    const m = xml.match(reg);
    if (!m) return null;
    const start = xml.indexOf(m[0]);
    const nextReg = /<w:p\b[^>]*>(?:(?!<\/w:p>)[\s\S])*?4\.1\.\d+\b[\s\S]*?<\/w:p>/gi;
    nextReg.lastIndex = start + m[0].length;
    const nextM = nextReg.exec(xml);
    const end = nextM ? nextM.index : start + 35000;
    const raw = xml.substring(start, end);
    return {
        start,
        end,
        raw,
        text: raw.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim()
    };
}

const ucsToAudit = [12, 14, 34, 35, 40, 41, 43, 44, 45, 60, 65, 66, 70, 71, 72, 73];
ucsToAudit.forEach(n => {
    const s = getUcSpec(n);
    console.log(`\n============================= UC${n} AUDIT =============================`);
    if (s) {
        console.log(`Length: ${s.raw.length} bytes`);
        console.log(s.text.substring(0, 700) + '...\n');
    } else {
        console.log('NOT FOUND');
    }
});
