const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function printFirstRows(ucTitle) {
    const start = xml.indexOf(ucTitle);
    console.log(`\n=== FIRST 2000 CHARS OF ${ucTitle} ===`);
    console.log(xml.substring(start, start + 2500));
}

printFirstRows('UC43 - Process Deposit Settlement');
printFirstRows('UC44 - Complete Rental Contract');
printFirstRows('UC46 - Check Extension Availability');
