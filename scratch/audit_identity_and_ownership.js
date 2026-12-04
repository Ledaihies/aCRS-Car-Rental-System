const fs = require('fs');
const path = require('path');

function walk(dir) {
    let results = [];
    for (const f of fs.readdirSync(dir)) {
        const full = path.join(dir, f);
        if (fs.statSync(full).isDirectory()) {
            results = results.concat(walk(full));
        } else if (full.endsWith('.java')) {
            results.push(full);
        }
    }
    return results;
}

const files = walk('src/main/java/com/swp391/acrs');

console.log('=== 1. CHECKING ALL CONTROLLERS FOR customerId / userId USAGE ===');
for (const file of files) {
    if (!file.includes('controller')) continue;
    const content = fs.readFileSync(file, 'utf8');
    const lines = content.split('\n');
    lines.forEach((line, idx) => {
        if (line.match(/customerId|getUserId|getCustomerProfile|CustomerProfile/i)) {
            console.log(`${path.basename(file)}:${idx + 1}: ${line.trim()}`);
        }
    });
}

console.log('\n=== 2. CHECKING ALL DAOs FOR CustomerId / UserId IN SQL ===');
for (const file of files) {
    if (!file.includes('dao')) continue;
    const content = fs.readFileSync(file, 'utf8');
    const lines = content.split('\n');
    lines.forEach((line, idx) => {
        if (line.match(/CustomerId|UserId|CustomerProfiles/i)) {
            console.log(`${path.basename(file)}:${idx + 1}: ${line.trim()}`);
        }
    });
}
