const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

const oldA1Title = '<w:t xml:space="preserve">A1 — No Damages Detected:</w:t>';
const newA1Title = '<w:t xml:space="preserve">A1 — Clean Return (Zero Damages &amp; Zero Incidents):</w:t>';

const oldA1Body = '<w:t xml:space="preserve"> Vehicle is returned in identical condition with full fuel</w:t>';
const newA1Body = '<w:t xml:space="preserve"> Vehicle is returned in identical condition with zero damage and no customer incident reports. The system automatically sets vehicle status directly to &#39;Available&#39; (Sẵn sàng) at the station lot (provided current ODO &lt; 10,000 km maintenance milestone). If new damages are detected or in-trip incidents were reported by the customer, the system automatically transitions vehicle status to &#39;Maintenance&#39; (Bảo dưỡng) with detailed reasons logged and locks the vehicle from customer bookings until repaired (BR-84).</w:t>';

if (xml.includes(oldA1Title) && xml.includes(oldA1Body)) {
    xml = xml.replace(oldA1Title, newA1Title);
    xml = xml.replace(oldA1Body, newA1Body);
    fs.writeFileSync(xmlPath, xml, 'utf8');
    console.log('[OK] Successfully updated UC35 A1 & A2 text!');
} else {
    console.warn('[WARN] Could not find A1 title or body');
}
