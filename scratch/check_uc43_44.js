const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function printUcDetailed(ucNum) {
    const reg = new RegExp(`(<w:p\\b[^>]*>(?:(?!<\\/w:p>)[\\s\\S])*?4\\.1\\.${ucNum}\\b[\\s\\S]*?<\\/w:p>)`, 'i');
    const m = xml.match(reg);
    if (!m) return;
    const start = xml.indexOf(m[0]);
    const nextReg = /<w:p\b[^>]*>(?:(?!<\/w:p>)[\s\S])*?4\.1\.\d+\b[\s\S]*?<\/w:p>/gi;
    nextReg.lastIndex = start + m[0].length;
    const nextM = nextReg.exec(xml);
    const end = nextM ? nextM.index : start + 35000;
    const raw = xml.substring(start, end);
    const text = raw.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
    console.log(`\n=================== UC${ucNum} ===================\n` + text);
}

printUcDetailed(43);
printUcDetailed(44);
