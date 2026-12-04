const fs = require('fs');

// 1. CustomerExtensionServlet.java
const servletPath = 'src/main/java/com/swp391/acrs/controller/CustomerExtensionServlet.java';
let servlet = fs.readFileSync(servletPath, 'utf8');
const oldMsg = 'Theo quy định BR-05, xe cần tối thiểu 2 giờ đệm dọn dẹp vệ sinh trước chuyến kế tiếp. Quý khách vui lòng chọn mốc thời gian trả xe cách lịch kế tiếp ít nhất 2 giờ.';
const newMsg = 'Quý khách vui lòng chọn mốc thời gian trả xe trước lịch đặt tiếp theo.';
if (servlet.includes(oldMsg)) {
    servlet = servlet.replace(oldMsg, newMsg);
    fs.writeFileSync(servletPath, servlet, 'utf8');
    console.log('Successfully updated CustomerExtensionServlet.java');
} else {
    console.warn('CustomerExtensionServlet.java does not include exact oldMsg');
}

// 2. customer-rental-extension.jsp
const jspPath = 'src/main/webapp/views/customer-rental-extension.jsp';
let jsp = fs.readFileSync(jspPath, 'utf8');
const oldJsp = `            if (nextbooking && nextbooking.trim() !== '') {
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

const newJsp = `            if (nextbooking && nextbooking.trim() !== '') {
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

if (jsp.includes('Vi phạm quy định BR-05 (Đệm 2 giờ dọn dẹp vệ sinh xe)')) {
    // Let's replace the whole block
    const blockStart = jsp.indexOf("if (nextbooking && nextbooking.trim() !== '') {");
    const blockEnd = jsp.indexOf("if (hasConflict) {", blockStart);
    const oldBlock = jsp.substring(blockStart, blockEnd);
    jsp = jsp.substring(0, blockStart) + newJsp + '\n            ' + jsp.substring(blockEnd);
    fs.writeFileSync(jspPath, jsp, 'utf8');
    console.log('Successfully updated customer-rental-extension.jsp');
} else {
    console.warn('customer-rental-extension.jsp does not have target text');
}
