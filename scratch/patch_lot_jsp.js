const fs = require('fs');

let content = fs.readFileSync('src/main/webapp/WEB-INF/views/staff/lot-inspections.jsp', 'utf8');

// 1. Patch the select box in the modal
const oldSelect = `<div id="incVehicleSelectBox" class="hidden">
                        <label class="block font-bold text-gray-700 mb-1.5">Chọn xe trong bãi phát hiện sự cố <span class="text-red-500">*</span></label>
                        <select id="incVehicleSelect" onchange="onSelectVehicleChanged(this)" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-xs font-semibold focus:ring-2 focus:ring-rose-500 focus:outline-none bg-white">
                            <option value="">-- Chọn phương tiện --</option>
                            <c:forEach items="\${vehicles}" var="veh">
                                <option value="\${veh.vehicleId}" data-plate="\${veh.licensePlate}" data-model="\${veh.modelName}" data-odo="\${veh.currentOdo}" data-fuel="\${veh.currentFuelPercent}">
                                    \${veh.licensePlate} - \${veh.modelName} (Đang đỗ \${veh.parkingLocation})
                                </option>
                            </c:forEach>
                        </select>
                    </div>`;

const newSelect = `<div id="incVehicleSelectBox" class="hidden">
                        <label class="block font-bold text-gray-700 mb-1.5">Chọn xe trong bãi phát hiện sự cố <span class="text-red-500">*</span></label>
                        <select id="incVehicleSelect" onchange="onSelectVehicleChanged(this)" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-xs font-semibold focus:ring-2 focus:ring-rose-500 focus:outline-none bg-white">
                            <option value="">-- Chọn phương tiện đang sẵn sàng tại bãi (\${totalInLot} xe) --</option>
                            <c:forEach items="\${not empty allAvailableVehicles ? allAvailableVehicles : vehicles}" var="veh">
                                <option value="\${veh.vehicleId}" data-plate="\${veh.licensePlate}" data-model="\${veh.modelName}" data-odo="\${veh.currentOdo}" data-fuel="\${veh.currentFuelPercent}">
                                    \${veh.licensePlate} - \${veh.modelName} (Sẵn sàng · \${veh.parkingLocation} · ODO: \${veh.currentOdo} km)
                                </option>
                            </c:forEach>
                        </select>
                    </div>`;

// 2. Patch tabs order to put "Tất cả xe" first or prominent
const oldTabs = `<div class="flex items-center gap-2">
                        <a href="?filter=stagnant" 
                           class="px-3 py-1.5 rounded-lg text-xs font-bold transition flex items-center gap-1.5 \${filter == 'stagnant' ? 'bg-amber-500 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-clock"></i> Cần kiểm tra (≥ 7 ngày) (\${stagnantCount})
                        </a>
                        <a href="?filter=urgent" 
                           class="px-3 py-1.5 rounded-lg text-xs font-bold transition flex items-center gap-1.5 \${filter == 'urgent' ? 'bg-rose-600 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-triangle-exclamation"></i> Khẩn cấp (> 14 ngày) (\${urgentCount})
                        </a>
                        <a href="?filter=all" 
                           class="px-3 py-1.5 rounded-lg text-xs font-medium transition \${filter == 'all' ? 'bg-gray-900 text-white' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            Tất cả xe trong bãi (\${totalInLot})
                        </a>
                    </div>`;

const newTabs = `<div class="flex items-center gap-2">
                        <a href="?filter=all" 
                           class="px-3 py-1.5 rounded-lg text-xs font-bold transition flex items-center gap-1.5 \${filter == 'all' ? 'bg-gray-900 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-car"></i> Tất cả xe sẵn sàng (\${totalInLot})
                        </a>
                        <a href="?filter=stagnant" 
                           class="px-3 py-1.5 rounded-lg text-xs font-bold transition flex items-center gap-1.5 \${filter == 'stagnant' ? 'bg-amber-500 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-clock"></i> Cần kiểm tra (≥ 7 ngày) (\${stagnantCount})
                        </a>
                        <a href="?filter=urgent" 
                           class="px-3 py-1.5 rounded-lg text-xs font-bold transition flex items-center gap-1.5 \${filter == 'urgent' ? 'bg-rose-600 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-triangle-exclamation"></i> Khẩn cấp (> 14 ngày) (\${urgentCount})
                        </a>
                        <a href="?filter=safe" 
                           class="px-3 py-1.5 rounded-lg text-xs font-medium transition flex items-center gap-1.5 \${filter == 'safe' ? 'bg-emerald-600 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-shield-halved"></i> Mới về bãi (< 7 ngày) (\${safeCount})
                        </a>
                    </div>`;

const normContent = content.replace(/\r\n/g, '\n');
const normOldSelect = oldSelect.replace(/\r\n/g, '\n');
const normNewSelect = newSelect.replace(/\r\n/g, '\n');
const normOldTabs = oldTabs.replace(/\r\n/g, '\n');
const normNewTabs = newTabs.replace(/\r\n/g, '\n');

let updated = normContent;
if (updated.includes(normOldSelect)) {
    updated = updated.replace(normOldSelect, normNewSelect);
    console.log('SELECT_UPDATED');
} else {
    console.log('OLD_SELECT_NOT_FOUND');
}

if (updated.includes(normOldTabs)) {
    updated = updated.replace(normOldTabs, normNewTabs);
    console.log('TABS_UPDATED');
} else {
    console.log('OLD_TABS_NOT_FOUND');
}

fs.writeFileSync('src/main/webapp/WEB-INF/views/staff/lot-inspections.jsp', updated.replace(/\n/g, '\r\n'), 'utf8');
console.log('JSP_SAVED');
