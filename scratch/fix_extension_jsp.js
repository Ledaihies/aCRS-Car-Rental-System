const fs = require('fs');
const jspPath = 'src/main/webapp/views/customer-rental-extension.jsp';
const content = fs.readFileSync(jspPath, 'utf8');

const p2Start = content.indexOf('<%@ page contentType', 10);
console.log('p2Start at char offset:', p2Start);

if (p2Start === -1) {
    console.error('No second page directive found!');
    process.exit(1);
}

let p2 = content.substring(p2Start);

// Clean up p2: Remove the 2-hour buffer logic from p2 as well!
// 1. In JS pillNextBooking:
p2 = p2.replace(
    "const maxExt = new Date(new Date(nextbooking.replace(' ', 'T')).getTime() - 2 * 3600 * 1000);",
    "const maxExt = new Date(nextbooking.replace(' ', 'T'));"
);
p2 = p2.replace(
    "pillNextBooking.innerText = 'Có khách đặt từ: ' + nextbookingformatted + ' (Gia hạn tối đa đến ' + formatDateTime(maxExt) + ' - Đệm 2h dọn xe BR-05)';",
    "pillNextBooking.innerText = 'Có khách đặt tiếp lúc: ' + nextbookingformatted + ' (Gia hạn tối đa đến ' + nextbookingformatted + ')';"
);

// 2. In JS conflict check:
const oldConflictBlock = `            if (nextbooking && nextbooking.trim() !== '') {
                const nextDate = new Date(nextbooking.replace(' ', 'T'));
                const maxAllowedDate = new Date(nextDate.getTime() - 2 * 3600 * 1000);
                if (newDate > maxAllowedDate) {
                    hasConflict = true;
                    conflictAlert.style.display = 'block';
                    conflictAlertMsg.innerText = 'Vi phạm quy định BR-05 (Đệm 2 giờ dọn dẹp vệ sinh xe): Xe này đã có khách đặt chuyến kế tiếp lúc ' + nextbookingformatted + '. Để đảm bảo 2 giờ dọn xe (BR-05), quý khách chỉ có thể gia hạn tối đa đến ' + formatDateTime(maxAllowedDate) + '.';
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                    submitBtn.style.cursor = 'not-allowed';
                }
                if (false && newDate > nextDate) {
                    hasConflict = true;
                    conflictAlert.style.display = 'block';
                    conflictAlertMsg.innerText = 'Xe biển số này đã có khách hàng khác đặt trước bắt đầu từ ' + nextbookingformatted 
                            + '. Quý khách chỉ có thể gia hạn trước thời điểm này.';
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                    submitBtn.style.cursor = 'not-allowed';
                }
            }`;

const newConflictBlock = `            if (nextbooking && nextbooking.trim() !== '') {
                const nextDate = new Date(nextbooking.replace(' ', 'T'));
                if (newDate > nextDate) {
                    hasConflict = true;
                    conflictAlert.style.display = 'block';
                    conflictAlertMsg.innerText = 'Xe biển số này đã có khách hàng khác đặt trước bắt đầu từ ' + nextbookingformatted 
                            + '. Quý khách chỉ có thể gia hạn trước thời điểm này.';
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                    submitBtn.style.cursor = 'not-allowed';
                }
            }`;

if (p2.includes("Vi phạm quy định BR-05 (Đệm 2 giờ dọn dẹp vệ sinh xe)")) {
    p2 = p2.replace(oldConflictBlock, newConflictBlock);
    console.log('Replaced oldConflictBlock in p2');
}

fs.writeFileSync(jspPath, p2, 'utf8');
console.log('Successfully wrote cleaned customer-rental-extension.jsp! New length:', p2.length);
