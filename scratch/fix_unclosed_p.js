const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

// Find the snippet with <w:p/><w:p>
const badSnippet = xml.substring(xml.indexOf('Tab 1 - Lịch sử khách thuê') - 50, xml.indexOf('Legacy end-of-day daily lot inventory is completely removed') + 150);
console.log('Bad snippet:\n', badSnippet);

const targetText = xml.substring(xml.indexOf('Tab 1 - Lịch sử khách thuê'), xml.indexOf('(Legacy end-of-day daily lot inventory is completely removed in accordance with BR-82).') + '(Legacy end-of-day daily lot inventory is completely removed in accordance with BR-82).'.length);

const cleanText = "Tab 1 - Lịch sử khách thuê (Rental History): Chronological rental contracts, booking code, renter name, contact number, pickup/return datetime, service staff, and total amount. Tab 2 - Sự cố &amp; Hư hỏng đã gặp (Incidents &amp; Damage History): Compact data table displaying renter name, incident details, issue category, estimated/approved cost, and current status, without photo clutter. Tab 3 - Lịch sử bảo dưỡng &amp; Đăng kiểm (Maintenance &amp; Inspection History): Combined technical records of 10,000 km periodic servicing (servicing ODO, next due ODO, invoice amount, garage receipt) and statutory registration inspections. (Legacy end-of-day daily lot inventory is completely removed in accordance with BR-82).";

xml = xml.replace(targetText, cleanText);
fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('[OK] Cleaned paragraph tags in UC66 text');
