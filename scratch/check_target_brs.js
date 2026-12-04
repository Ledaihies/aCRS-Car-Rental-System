const fs = require('fs');
const path = require('path');
const brsPath = path.join(__dirname, 'all_brs_dump.json');
const brs = JSON.parse(fs.readFileSync(brsPath, 'utf8'));

const targetCodes = ['BR-05', 'BR-53', 'BR-60', 'BR-64', 'BR-76', 'BR-77', 'BR-80', 'BR-81', 'BR-82', 'BR-83', 'BR-84', 'BR-85'];
brs.forEach(b => {
    if (targetCodes.includes(b.code)) {
        console.log(`=== ${b.code} (${b.name}) ===`);
        console.log(`Scope: ${b.scope}`);
        console.log(`Desc: ${b.description}\n`);
    }
});
