const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

function makePara(text) {
    const escaped = text
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
    return `<w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:widowControl w:val="0"/><w:rPr><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr><w:r w:rsidDel="00000000" w:rsidR="00000000" w:rsidRPr="00000000"><w:rPr><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escaped}</w:t></w:r></w:p>`;
}

function updateUCRow13(num, newBRText) {
    const pRegex = new RegExp('<w:p\\b[^>]*>(?:(?!<\\/w:p>)[\\s\\S])*?4\\.1\\.' + num + '(?:(?!<\\/w:p>)[\\s\\S])*?<\\/w:p>', 'g');
    let m = pRegex.exec(xml);
    if (!m) return;
    const start = m.index + m[0].length;
    const tblStart = xml.indexOf('<w:tbl', start);
    const tblEnd = xml.indexOf('</w:tbl>', tblStart) + 8;
    const tblXml = xml.substring(tblStart, tblEnd);
    const trMatches = [...tblXml.matchAll(/<w:tr\b[^>]*>[\s\S]*?<\/w:tr>/g)];
    const row13 = trMatches[12][0];
    const tcMatches = [...row13.matchAll(/<w:tc\b[^>]*>[\s\S]*?<\/w:tc>/g)];
    const valTc = tcMatches[1][0];

    const prEnd = valTc.indexOf('</w:tcPr>');
    const tcPr = prEnd !== -1 ? valTc.substring(0, prEnd + 9) : '<w:tc><w:tcPr><w:gridSpan w:val="3"/><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
    const newValTc = tcPr + makePara(newBRText) + '</w:tc>';
    const newRow13 = row13.replace(valTc, newValTc);
    const newTblXml = tblXml.replace(row13, newRow13);

    xml = xml.substring(0, tblStart) + newTblXml + xml.substring(tblEnd);
    console.log(`[UPDATED] UC${num} Row 13 to: ${newBRText}`);
}

updateUCRow13(38, 'BR-48, BR-85');
updateUCRow13(45, 'BR-55, BR-56, BR-57, BR-58, BR-77, BR-80, BR-88');

fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('Saved document.xml successfully!');
