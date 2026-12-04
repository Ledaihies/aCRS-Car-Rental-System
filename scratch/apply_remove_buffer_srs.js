const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');
const originalLength = xml.length;
console.log('Original XML size:', originalLength);

// 1. Update BR-05
const br05Old = 'A mandatory 2-hour buffer window is systematically appended after every rental completion for turnaround and technical preparation before the next booking; however, the vehicle operational status is immediately updated to Available (the legacy intermediate Cleaning status is abolished).';
const br05New = 'Upon vehicle return completion, the vehicle operational status immediately transitions to \'Available\' and is instantly ready for rental without any mandatory 2-hour buffer or turnaround delay (the legacy 2-hour buffer and cleaning status are completely abolished).';

if (xml.includes(br05Old)) {
    xml = xml.replace(br05Old, br05New);
    console.log('Successfully updated BR-05 in Section 1');
} else {
    console.warn('Could not find br05Old');
}

// 2. Update BR-18
const br18Old = 'A vehicle is available only if no confirmed booking, active contract, or maintenance schedule overlaps with the requested rental period plus buffer.';
const br18New = 'A vehicle is available only if no confirmed booking, active contract, or maintenance schedule overlaps with the requested rental period. Returned vehicles become immediately available for subsequent rental without buffer delay.';

if (xml.includes(br18Old)) {
    xml = xml.replace(br18Old, br18New);
    console.log('Successfully updated BR-18 in Section 1');
} else {
    console.warn('Could not find br18Old');
}

// 3. Update BR-56
const br56Old = 'An extension request can only be approved if the vehicle has no conflicting future bookings during the extended period plus 2-hour buffer.';
const br56New = 'An extension request can only be approved if the vehicle has no conflicting future bookings during the extended period. The vehicle is immediately available for subsequent rental upon return without requiring a 2-hour buffer.';

if (xml.includes(br56Old)) {
    xml = xml.replace(br56Old, br56New);
    console.log('Successfully updated BR-56 in Section 1');
} else {
    console.warn('Could not find br56Old');
}

// 4. Update UC02/UC04 prose
const uc02Old = 'overlapping bookings, active rental contracts, or scheduled maintenance during the selected timeframe plus a mandatory 2-hour turnaround buffer (BR-05, BR-18).';
const uc02New = 'overlapping bookings, active rental contracts, or scheduled maintenance during the selected rental timeframe (BR-05, BR-18). Upon return, the vehicle transitions immediately to Available and is ready for rental.';

if (xml.includes(uc02Old)) {
    xml = xml.replace(uc02Old, uc02New);
    console.log('Successfully updated UC02/UC04 prose');
} else {
    console.warn('Could not find uc02Old');
}

// 5. Update UC12 prose
const uc12Old = 'during the requested rental timeframe, enforcing turnaround buffers and inspection limits.';
const uc12New = 'during the requested rental timeframe, enforcing scheduling overlap and statutory inspection limits.';

if (xml.includes(uc12Old)) {
    xml = xml.replace(uc12Old, uc12New);
    console.log('Successfully updated UC12 prose');
} else {
    console.warn('Could not find uc12Old');
}

// 6. Update UC13 prose
const uc13Old1 = 'The system adds a mandatory 2-hour technical turnaround buffer after the requested return time (BR-05).';
const uc13New1 = 'Upon trip return, the vehicle transitions immediately to Available status and becomes ready for customer rental without any mandatory buffer delay (BR-05).';

if (xml.includes(uc13Old1)) {
    xml = xml.replace(uc13Old1, uc13New1);
    console.log('Successfully updated UC13 prose 1');
} else {
    console.warn('Could not find uc13Old1');
}

const uc13Old2 = 'overlaps with the requested interval plus buffer (BR-18).';
const uc13New2 = 'overlaps with the requested interval (BR-18).';

if (xml.includes(uc13Old2)) {
    xml = xml.replace(uc13Old2, uc13New2);
    console.log('Successfully updated UC13 prose 2');
} else {
    console.warn('Could not find uc13Old2');
}

// Write back
fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('Saved modified document.xml!');
