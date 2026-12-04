const fs = require('fs');

console.log('--- Checking customer-incident-report.jsp ---');
const rep = fs.readFileSync('src/main/webapp/views/customer-incident-report.jsp', 'utf8');
rep.split('\n').forEach((l, i) => {
    if (l.includes('bookingOptions') || l.includes('bookingId') || l.includes('BK-TEST') || l.includes('<select')) {
        console.log(`${i+1}: ${l.trim()}`);
    }
});

console.log('\n--- Checking customer-incident-history.jsp ---');
const hist = fs.readFileSync('src/main/webapp/views/customer-incident-history.jsp', 'utf8');
hist.split('\n').forEach((l, i) => {
    if (l.includes('incidentCases') || l.includes('BK-') || l.includes('Mercedes') || l.includes('Fortuner')) {
        console.log(`${i+1}: ${l.trim()}`);
    }
});
