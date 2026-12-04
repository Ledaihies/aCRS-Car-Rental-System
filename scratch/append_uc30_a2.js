const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

const targetStr = 'Staff updates the inspection record before capturing the signed physical contract photograph.</w:t></w:r></w:sdtContent></w:sdt><w:r w:rsidDel="00000000" w:rsidR="00000000" w:rsidRPr="00000000"><w:rPr><w:rtl w:val="0"/></w:rPr></w:r></w:p>';

const a2Xml = `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
    `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
    `<w:t xml:space="preserve">A2 — Emergency Vehicle Swap (Đổi xe tại bãi): If vehicle is found mechanically defective, unready, or customer requests an eligible change before departure, Staff clicks &quot;Đổi xe sự cố&quot; (/staff/vehicle-swap), selects an available vehicle of the same model/category, logs the reason, reassigns the booking without changing rental pricing, and resumes handover with the replacement vehicle.</w:t></w:r></w:p>`;

if (xml.includes(targetStr)) {
    xml = xml.replace(targetStr, targetStr + a2Xml);
    fs.writeFileSync(xmlPath, xml, 'utf8');
    console.log('Successfully appended A2 to UC30!');
} else {
    console.error('Could not find targetStr for UC30');
}
