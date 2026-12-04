const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

const pos = xml.lastIndexOf('BR-88');
console.log('Last BR-88 pos:', pos);

const before = xml.substring(pos - 2000, pos);
const matches = [...before.matchAll(/<w:tr\b[^>]*>/g)];
const lastMatch = matches[matches.length - 1];
const actualTrStart = pos - 2000 + lastMatch.index;
const trEnd = xml.indexOf('</w:tr>', pos) + 7;
const fullRow = xml.substring(actualTrStart, trEnd);

let br89Row = fullRow;
// Replace cell 0 label
br89Row = br89Row.replace('BR-88', 'BR-89');

// Replace cell 1 text
const tcMatches = [...br89Row.matchAll(/<w:tc\b[^>]*>[\s\S]*?<\/w:tc>/g)];
const cell1 = tcMatches[1][0];
const prEnd = cell1.indexOf('</w:tcPr>');
const tcPr = prEnd !== -1 ? cell1.substring(0, prEnd + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';

const br89Text = "Automated Fleet Periodic 10,000 km Maintenance Threshold, Rental Booking Lock, and Technical Acceptance Sign-Off: Fleet periodic maintenance is strictly enforced on a fixed 10,000 km ODO cycle (without a 6-month time delay rule). When an Available vehicle's current odometer reaches or exceeds its next maintenance milestone (CurrentOdo >= NextMaintenanceOdo or remaining km <= 0), the system automatically blocks customer rental bookings, search availability, and rental extensions, transitioning the vehicle status to 'Maintenance' (Bảo dưỡng (Đã khóa thuê)). Staff dispatches the vehicle to authorized partner garages for technical servicing. Upon completion, Staff conducts physical inspection, records verified ODO and garage invoice amounts, uploads photographic proof of the invoice, and executes technical sign-off to restore vehicle status to 'Available'.";

const escaped = br89Text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');

const para = `<w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:widowControl w:val="0"/><w:rPr><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr><w:r w:rsidDel="00000000" w:rsidR="00000000" w:rsidRPr="00000000"><w:rPr><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escaped}</w:t></w:r></w:p>`;

const newCell1 = tcPr + para + '</w:tc>';
br89Row = br89Row.replace(cell1, newCell1);

xml = xml.substring(0, trEnd) + br89Row + xml.substring(trEnd);
fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('BR-89 successfully appended to Business Rules table!');
