const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function getUcBlock(ucNum) {
    const reg = new RegExp(`(<w:p\\b[^>]*>(?:(?!<\\/w:p>)[\\s\\S])*?4\\.1\\.${ucNum}\\b[\\s\\S]*?<\\/w:p>)`, 'i');
    const m = xml.match(reg);
    if (!m) return null;
    const start = xml.indexOf(m[0]);
    // find next 4.1.xx heading
    const nextReg = /<w:p\b[^>]*>(?:(?!<\/w:p>)[\s\S])*?4\.1\.\d+\b[\s\S]*?<\/w:p>/gi;
    nextReg.lastIndex = start + m[0].length;
    const nextM = nextReg.exec(xml);
    const end = nextM ? nextM.index : start + 30000;
    const raw = xml.substring(start, end);
    return {
        start,
        end,
        raw,
        text: raw.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim()
    };
}

const targetUcs = [12, 14, 34, 35, 40, 41, 43, 44, 45, 60, 65, 66, 70, 71, 72, 73];
targetUcs.forEach(n => {
    const b = getUcBlock(n);
    console.log(`\n=================== UC${n} ===================`);
    if (b) {
        console.log(`Pos: ${b.start}..${b.end}, Length: ${b.raw.length}`);
        console.log(b.text.substring(0, 500) + '...');
    } else {
        console.log('NOT FOUND');
    }
});
