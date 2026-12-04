const fs = require('fs');
const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

const positions = [454498, 951467, 2632198, 3199117, 3459475, 4016450, 5525753, 5649747, 5685337];

positions.forEach(pos => {
    const start = Math.max(0, pos - 150);
    const end = Math.min(xml.length, pos + 150);
    console.log(`=== Position ${pos} ===`);
    console.log(xml.substring(start, end).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' '));
    console.log('');
});
