const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function findContext(keyword) {
    console.log(`\n=== Keyword: "${keyword}" ===`);
    const regex = new RegExp(`([^.!?\\n<]{0,100}${keyword}[^.!?\\n<]{0,100})`, 'gi');
    let m;
    let count = 0;
    while ((m = regex.exec(xml)) !== null && count < 20) {
        console.log(`[${count}] ${m[1].trim()}`);
        count++;
    }
}

findContext('cash');
findContext('Cleaning');
findContext('traffic fine');
findContext('phạt nguội');
