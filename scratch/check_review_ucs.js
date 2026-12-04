const ucs = require('./sec32_ucs.json');
ucs.forEach(u => {
    const full = (u.name + ' ' + u.feature + ' ' + u.desc).toLowerCase();
    if (full.includes('review') || full.includes('rating') || full.includes('feedback')) {
        console.log('UC' + u.id + ': ' + u.name + ' [' + u.feature + '] -> ' + u.desc);
    }
});
