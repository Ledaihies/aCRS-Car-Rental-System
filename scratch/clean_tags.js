const fs = require('fs');
let content = fs.readFileSync('src/main/webapp/vehicle-list.jsp', 'utf8');

// Replace double c:if with single c:if
content = content.replace(/<c:if test="\$\{car\.vehicleStatus eq 'Available'\}">\s*<c:if test="\$\{car\.vehicleStatus eq 'Available'\}">/, '<c:if test="${car.vehicleStatus eq \'Available\'}">');

// Replace double </c:if> with single </c:if>
content = content.replace(/<\/c:if>\s*<\/c:if>\s*<\/c:forEach>/, '</c:if>\n                            </c:forEach>');

fs.writeFileSync('src/main/webapp/vehicle-list.jsp', content, 'utf8');

const tags = ['c:if', 'c:choose', 'c:when', 'c:otherwise', 'c:forEach'];
for (const tag of tags) {
    const openMatches = (content.match(new RegExp('<' + tag + '(\\s+[^>]*)?>', 'g')) || []).length;
    const closeMatches = (content.match(new RegExp('</' + tag + '>', 'g')) || []).length;
    console.log(tag, 'open:', openMatches, 'close:', closeMatches, 'equal:', openMatches === closeMatches);
}
