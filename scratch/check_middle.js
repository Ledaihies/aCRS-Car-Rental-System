const fs = require('fs');

const path = 'src/main/webapp/views/manager/manager-maintenance.jsp';
let content = fs.readFileSync(path, 'utf8');
let norm = content.replace(/\r\n/g, '\n');

// Find where report table ends
const marker1 = '<div class="pagination-bar" style="border-top:1px solid #e2e8f0; margin-top:16px;">';
const idx1 = norm.indexOf(marker1);

if (idx1 === -1) {
    console.error('Marker 1 not found');
    process.exit(1);
}

// Find createModal
const marker2 = '<!-- Modal tạo lịch -->';
const idx2 = norm.indexOf(marker2);

if (idx2 === -1) {
    console.error('Marker 2 not found');
    process.exit(1);
}

const middle = norm.substring(idx1, idx2);
console.log('--- MIDDLE CONTENT TO BE REPLACED ---');
console.log(middle);
console.log('--- END MIDDLE CONTENT ---');
