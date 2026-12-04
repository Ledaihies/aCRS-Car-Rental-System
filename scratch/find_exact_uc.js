const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function getUcContent(ucNum) {
    // Look for paragraph with "UC <ucNum> -" or "UC<ucNum> -"
    const regex = new RegExp(`(<w:p\\b[^>]*>(?:(?!<\\/w:p>)[\\s\\S])*?UC\\s*${ucNum}\\s*[-–—][\\s\\S]*?<\\/w:p>)`, 'i');
    const m = xml.match(regex);
    if (!m) return null;
    
    const startPos = xml.indexOf(m[0]);
    // find next UC header
    const nextRegex = /<w:p\b[^>]*>(?:(?!<\/w:p>)[\s\S])*?UC\s*\d+\s*[-–—][\s\S]*?<\/w:p>/gi;
    nextRegex.lastIndex = startPos + m[0].length;
    const nextM = nextRegex.exec(xml);
    const endPos = nextM ? nextM.index : startPos + 10000;
    
    const slice = xml.substring(startPos, endPos);
    return {
        startPos,
        endPos,
        raw: slice,
        text: slice.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim()
    };
}

[34, 35, 40, 41, 60, 65, 66, 73].forEach(n => {
    const uc = getUcContent(n);
    console.log(`\n=================== UC${n} ===================`);
    if (uc) {
        console.log(`Length: ${uc.raw.length} chars (pos ${uc.startPos}..${uc.endPos})`);
        console.log(uc.text.substring(0, 400) + '...\n');
    } else {
        console.log('Not found');
    }
});
