const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

let pos = 0;
while ((pos = xml.indexOf('Visual Vehicle Fleet Schedule', pos)) !== -1) {
    console.log('Found "Visual Vehicle Fleet Schedule" at', pos);
    pos += 30;
}
