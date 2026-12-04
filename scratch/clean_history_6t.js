const fs = require('fs');
const file = 'src/main/webapp/views/manager/manager-maintenance.jsp';
let c = fs.readFileSync(file, 'utf8');
const isCRLF = c.includes('\r\n');
c = c.replace(/\r\n/g, '\n');

const target = `                        var nextInfo = '→ ' + Number(item.NextDueOdo || 0).toLocaleString('vi-VN') + ' km';
                        if (item.NextDueDate6M) {
                            nextInfo += '<br><small style="color:#15803d;"><i class="fa-solid fa-calendar-check"></i> 6T: ' + formatDate(item.NextDueDate6M) + '</small>';
                        }`;

const replacement = `                        var nextInfo = '→ ' + Number(item.NextDueOdo || 0).toLocaleString('vi-VN') + ' km';`;

if (c.includes(target)) {
    c = c.replace(target, replacement);
    if (isCRLF) c = c.replace(/\n/g, '\r\n');
    fs.writeFileSync(file, c, 'utf8');
    console.log('Successfully cleaned 6T in history table');
} else {
    console.error('Target not found');
}
