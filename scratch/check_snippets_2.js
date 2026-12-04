const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function checkSnippet(kw, len = 200) {
    const idx = xml.indexOf(kw);
    console.log(`\n--- KW: "${kw}" ---`);
    if (idx === -1) {
        console.log('NOT FOUND');
    } else {
        console.log(xml.substring(idx - 30, idx + len));
    }
}

checkSnippet('UC43 - Process Deposit Settlement');
checkSnippet('Staff, Manager');
checkSnippet('UC44 - Complete Rental Contract');
checkSnippet('UC46 - Check Extension Availability');
checkSnippet('Checks whether the vehicle schedule');
