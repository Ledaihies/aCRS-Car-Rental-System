const fs = require('fs');

const xml = fs.readFileSync('scratch/srs_backup_extracted/word/document.xml', 'utf8');

function inspectSnippet(kw, len = 400) {
    const idx = xml.indexOf(kw);
    console.log(`\n--- KW: "${kw}" ---`);
    if (idx === -1) {
        console.log('NOT FOUND');
    } else {
        console.log('FOUND at pos:', idx);
        console.log(xml.substring(idx - 50, idx + len));
    }
}

inspectSnippet('Inspect Idle Station Vehicles &amp; Report Maintenance');
inspectSnippet('InspectionType = &#39;Return&#39;');
inspectSnippet('Accessory checklist');
inspectSnippet('A1 — No Damages Detected');
inspectSnippet('Formal approval by the Manager of repair charges');
inspectSnippet('Duyệt chi phí bồi thường');
inspectSnippet('Damage &amp; Incident Log');
