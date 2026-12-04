const fs = require('fs');

const path = 'scratch/update_jsp_views.js';
let content = fs.readFileSync(path, 'utf8');

// Replace any ${ that does not have a backslash before it
content = content.replace(/(?<!\\)\$\{/g, '\\${');

fs.writeFileSync(path, content, 'utf8');
console.log('Fixed update_jsp_views.js with node');
