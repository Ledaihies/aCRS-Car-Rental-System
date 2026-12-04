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

// 1. Update UC65 in Section 3.2 table
const idx65 = xml.indexOf('>65<');
if (idx65 !== -1) {
    const before65 = xml.substring(idx65 - 2000, idx65);
    const matches65 = [...before65.matchAll(/<w:tr\b[^>]*>/g)];
    const trStart65 = idx65 - 2000 + matches65[matches65.length - 1].index;
    const trEnd65 = xml.indexOf('</w:tr>', idx65) + 7;
    const row65 = xml.substring(trStart65, trEnd65);

    const tcMatches65 = [...row65.matchAll(/<w:tc\b[^>]*>[\s\S]*?<\/w:tc>/g)];
    if (tcMatches65.length >= 4) {
        // Cell 1: Name
        const cell1 = tcMatches65[1][0];
        const prEnd1 = cell1.indexOf('</w:tcPr>');
        const tcPr1 = prEnd1 !== -1 ? cell1.substring(0, prEnd1 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        const newCell1 = tcPr1 + makePara('Discontinued Daily Lot Inventory (Replaced by Event-Driven Fleet Maintenance)') + '</w:tc>';

        // Cell 3: Description
        const cell3 = tcMatches65[3][0];
        const prEnd3 = cell3.indexOf('</w:tcPr>');
        const tcPr3 = prEnd3 !== -1 ? cell3.substring(0, prEnd3 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        const newCell3 = tcPr3 + makePara('Documents the official discontinuation of legacy daily lot inventory checklists (/staff/lot-inspections, /manager/lot-reports) in accordance with BR-82. Fleet maintenance and technical readiness are now governed by event-driven touchpoints: pre-handover inspections (UC28), return inspections (UC35, BR-84), registration inspection monitoring (UC72, BR-88), and periodic 10,000 km maintenance tracking (UC73, BR-89).') + '</w:tc>';

        let newRow65 = row65.replace(cell1, newCell1);
        newRow65 = newRow65.replace(cell3, newCell3);
        xml = xml.substring(0, trStart65) + newRow65 + xml.substring(trEnd65);
        console.log('[UPDATED] UC65 in Section 3.2 table');
    }
}

// 2. Append UC73 to Section 3.2 table right after UC72
const idx72 = xml.indexOf('>72<');
if (idx72 !== -1) {
    const before72 = xml.substring(idx72 - 2000, idx72);
    const matches72 = [...before72.matchAll(/<w:tr\b[^>]*>/g)];
    const trStart72 = idx72 - 2000 + matches72[matches72.length - 1].index;
    const trEnd72 = xml.indexOf('</w:tr>', idx72) + 7;
    const row72 = xml.substring(trStart72, trEnd72);

    let row73 = row72;
    const tcMatches72 = [...row73.matchAll(/<w:tc\b[^>]*>[\s\S]*?<\/w:tc>/g)];
    if (tcMatches72.length >= 4) {
        // Cell 0: Number 73
        const cell0 = tcMatches72[0][0];
        const prEnd0 = cell0.indexOf('</w:tcPr>');
        const tcPr0 = prEnd0 !== -1 ? cell0.substring(0, prEnd0 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        const newCell0 = tcPr0 + makePara('73') + '</w:tc>';

        // Cell 1: Name
        const cell1 = tcMatches72[1][0];
        const prEnd1 = cell1.indexOf('</w:tcPr>');
        const tcPr1 = prEnd1 !== -1 ? cell1.substring(0, prEnd1 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        const newCell1 = tcPr1 + makePara('Manage Fleet Periodic 10,000 km Maintenance & Technical Acceptance Sign-Off') + '</w:tc>';

        // Cell 2: Module
        const cell2 = tcMatches72[2][0];
        const prEnd2 = cell2.indexOf('</w:tcPr>');
        const tcPr2 = prEnd2 !== -1 ? cell2.substring(0, prEnd2 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        const newCell2 = tcPr2 + makePara('Fleet Operations & Maintenance') + '</w:tc>';

        // Cell 3: Description
        const cell3 = tcMatches72[3][0];
        const prEnd3 = cell3.indexOf('</w:tcPr>');
        const tcPr3 = prEnd3 !== -1 ? cell3.substring(0, prEnd3 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        const newCell3 = tcPr3 + makePara("Manages the complete lifecycle of periodic 10,000 km fleet maintenance and technical repairs. Evaluates vehicle odometer against the 10,000 km cycle (without a 6-month rule). When an Available vehicle reaches or exceeds its maintenance milestone (CurrentOdo >= NextMaintenanceOdo or remaining km <= 0), the system automatically blocks customer rental bookings and sets vehicle status to 'Maintenance' (Bảo dưỡng (Đã khóa thuê) - BR-89). When servicing is completed, Staff conducts physical inspection, records verified ODO and garage bill amounts, uploads invoice proof, and executes technical sign-off to restore the vehicle to 'Available' status. Manager audits maintenance logs and expense analytics.") + '</w:tc>';

        row73 = row73.replace(cell0, newCell0);
        row73 = row73.replace(cell1, newCell1);
        row73 = row73.replace(cell2, newCell2);
        row73 = row73.replace(cell3, newCell3);

        xml = xml.substring(0, trEnd72) + row73 + xml.substring(trEnd72);
        console.log('[ADDED] UC73 into Section 3.2 table');
    }
}

fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('Section 3.2 table updated successfully!');
