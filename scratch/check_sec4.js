const fs = require('fs');

const sec4 = fs.readFileSync('scratch/srs_sec4.txt', 'utf8');
const lines = sec4.split('\n');

const specs = [];
lines.forEach(l => {
    const m = l.match(/^(4\.\d+(?:\.\d+)?)\s*(.*)/);
    if (m) {
        specs.push({ num: m[1], title: m[2].trim() });
    }
});

console.log('Total specs found:', specs.length);
specs.forEach(s => console.log(`${s.num}: ${s.title}`));
