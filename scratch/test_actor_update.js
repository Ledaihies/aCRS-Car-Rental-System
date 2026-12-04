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

function updateActorRow(rowXml, primaryActor, secondaryActor) {
    const tcMatches = [...rowXml.matchAll(/<w:tc\b[^>]*>[\s\S]*?<\/w:tc>/g)];
    if (tcMatches.length < 4) return rowXml;
    
    let cell1 = tcMatches[1][0];
    let cell3 = tcMatches[3][0];
    
    const p1 = makePara(primaryActor);
    const prEnd1 = cell1.indexOf('</w:tcPr>');
    const tcPr1 = prEnd1 !== -1 ? cell1.substring(0, prEnd1 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
    const newCell1 = tcPr1 + p1 + '</w:tc>';
    
    let newCell3 = cell3;
    if (secondaryActor !== undefined) {
        const p3 = makePara(secondaryActor);
        const prEnd3 = cell3.indexOf('</w:tcPr>');
        const tcPr3 = prEnd3 !== -1 ? cell3.substring(0, prEnd3 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        newCell3 = tcPr3 + p3 + '</w:tc>';
    }
    
    const start1 = rowXml.indexOf(cell1);
    const end1 = start1 + cell1.length;
    let res = rowXml.substring(0, start1) + newCell1 + rowXml.substring(end1);
    
    const start3 = res.indexOf(cell3);
    const end3 = start3 + cell3.length;
    res = res.substring(0, start3) + newCell3 + res.substring(end3);
    return res;
}

// Find UC43
const pRegex = /<w:p\b[^>]*>(?:(?!<\/w:p>)[\s\S])*?4\.1\.43(?:(?!<\/w:p>)[\s\S])*?<\/w:p>/g;
let m = pRegex.exec(xml);
const start = m.index + m[0].length;
const tblStart = xml.indexOf('<w:tbl', start);
const tblEnd = xml.indexOf('</w:tbl>', tblStart) + 8;
const tblXml = xml.substring(tblStart, tblEnd);

const trMatches = [...tblXml.matchAll(/<w:tr\b[^>]*>[\s\S]*?<\/w:tr>/g)];
const oldRow3 = trMatches[2][0];
const newRow3 = updateActorRow(oldRow3, 'Manager', 'Customer');

const newTblXml = tblXml.replace(oldRow3, newRow3);
xml = xml.substring(0, tblStart) + newTblXml + xml.substring(tblEnd);
fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('UC43 Actor updated successfully!');
