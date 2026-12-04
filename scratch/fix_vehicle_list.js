const fs = require('fs');

let content = fs.readFileSync('src/main/webapp/vehicle-list.jsp', 'utf8');

// Replace the vehicle status badge choose block
const oldBadge = /<c:choose>\s*<c:when test="\$\{car\.vehicleStatus eq 'Available'\}">\s*<span style="position: absolute; top: 12px; right: 12px; background: #16a34a; color: #fff; padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 700;">\s*Sẵn sàng\s*<\/span>\s*<\/c:when>[\s\S]*?<\/c:choose>/;

const newBadge = '<span style="position: absolute; top: 12px; right: 12px; background: #16a34a; color: #fff; padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 700;">\n                                            Sẵn sàng\n                                        </span>';

// Replace the checkout button choose block
const oldBtn = /<c:choose>\s*<c:when test="\$\{car\.vehicleStatus eq 'Available'\}">\s*<a href="\$\{pageContext\.request\.contextPath\}\/checkout\?vehicleId=\$\{car\.vehicleId\}&pickupDate=\$\{selectedPickupDate\}&returnDate=\$\{selectedReturnDate\}" class="btn btn-primary" style="padding: 8px 16px; font-size: 13px;">Thuê ngay<\/a>\s*<\/c:when>[\s\S]*?<\/c:choose>/;

const newBtn = '<a href="${pageContext.request.contextPath}/checkout?vehicleId=${car.vehicleId}&pickupDate=${selectedPickupDate}&returnDate=${selectedReturnDate}" class="btn btn-primary" style="padding: 8px 16px; font-size: 13px;">Thuê ngay</a>';

console.log('oldBadge matches:', oldBadge.test(content));
console.log('oldBtn matches:', oldBtn.test(content));

content = content.replace(oldBadge, newBadge);
content = content.replace(oldBtn, newBtn);

// Wrap inside <c:if test="${car.vehicleStatus eq 'Available'}">
const forEachStart = '<c:forEach var="car" items="${vehicleList}">';
const forEachEnd = '</c:forEach>';

// Find the forEach for car
const idxStart = content.indexOf(forEachStart);
const idxEnd = content.indexOf(forEachEnd, idxStart);

if (idxStart !== -1 && idxEnd !== -1) {
    const loopBody = content.substring(idxStart + forEachStart.length, idxEnd);
    const newLoopBody = '\n                                <c:if test="${car.vehicleStatus eq \'Available\'}">' + loopBody + '                                </c:if>\n                            ';
    content = content.substring(0, idxStart + forEachStart.length) + newLoopBody + content.substring(idxEnd);
    console.log('Successfully wrapped loop body with c:if');
}

fs.writeFileSync('src/main/webapp/vehicle-list.jsp', content, 'utf8');

// Now validate tag balance for JSTL tags: c:if, c:choose, c:when, c:otherwise, c:forEach
function validateTags(text) {
    const tags = ['c:if', 'c:choose', 'c:when', 'c:otherwise', 'c:forEach'];
    for (const tag of tags) {
        const openRegex = new RegExp('<' + tag + '(\\s+[^>]*)?>', 'g');
        const closeRegex = new RegExp('</' + tag + '>', 'g');
        const openMatches = (text.match(openRegex) || []).length;
        const closeMatches = (text.match(closeRegex) || []).length;
        console.log(`Tag <${tag}>: open=${openMatches}, close=${closeMatches}, balanced=${openMatches === closeMatches}`);
        if (openMatches !== closeMatches) {
            throw new Error(`Unbalanced tag <${tag}>: open=${openMatches}, close=${closeMatches}`);
        }
    }
}

validateTags(content);
console.log('ALL JSTL TAGS PERFECTLY BALANCED!');
