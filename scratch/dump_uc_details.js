const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function printUc(num) {
    const regex = new RegExp(`(<w:p\\b[^>]*>(?:(?!<\\/w:p>)[\\s\\S])*?UC\\s*${num}\\s*[-–—][\\s\\S]*?<\\/w:p>)`, 'i');
    const m = xml.match(regex);
    if (!m) return;
    const startPos = xml.indexOf(m[0]);
    const nextRegex = /<w:p\b[^>]*>(?:(?!<\/w:p>)[\s\S])*?UC\s*\d+\s*[-–—][\s\S]*?<\/w:p>/gi;
    nextRegex.lastIndex = startPos + m[0].length;
    const nextM = nextRegex.exec(xml);
    const endPos = nextM ? nextM.index : startPos + 15000;
    const text = xml.substring(startPos, endPos).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
    console.log(`\n=================== UC${num} FULL ===================\n` + text + '\n');
}

[35, 40, 41, 60, 65, 66, 73].forEach(printUc);
