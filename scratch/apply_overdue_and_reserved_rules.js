const fs = require('fs');

// 1. Patch BookingDAO.java
let bookingDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/BookingDAO.java', 'utf8');

const oldCancelMethod = `    public int cancelExpiredPendingBookings() {
        String sql = "UPDATE Bookings SET BookingStatus = 'Cancelled' " +
                     "WHERE BookingStatus = 'PendingPayment' AND PaymentHoldExpiresAt <= SYSDATETIME()";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }`;

const newCancelMethod = `    /**
     * Tự động đồng bộ trạng thái đơn và phương tiện theo quy tắc:
     * 1. Xe quá ngày trả mà khách vẫn chưa đến nhận (No-show):
     *    - Đơn Confirmed có ReturnDateTime < SYSDATETIME() và chưa từng được giao xe (không có PreHandover):
     *      -> Chuyển đơn sang 'Cancelled'.
     *    - Xe được giải phóng hoàn toàn và chuyển về trạng thái 'Available' (Sẵn sàng) để cho thuê lại.
     * 2. Trong thời gian giao trả (hoặc có lịch hẹn hợp lệ) mà khách chưa đến nhận:
     *    - Xe được giữ ở trạng thái 'Reserved' (Đặt trước), không cho người khác thuê đè.
     * 3. Hết thời gian giữ chỗ thanh toán 15 phút (PendingPayment):
     *    - Tự động hủy đơn và giải phóng xe.
     */
    public int syncOverdueBookingsAndVehicles() {
        String sql = """
            BEGIN TRANSACTION;

            -- 1. Hủy các đơn PendingPayment hết hạn giữ chỗ 15 phút
            UPDATE dbo.Bookings 
            SET BookingStatus = 'Cancelled' 
            WHERE BookingStatus = 'PendingPayment' 
              AND PaymentHoldExpiresAt <= SYSDATETIME();

            -- 2. Hủy các đơn Confirmed đã quá ngày trả xe mà khách không đến nhận (No-show)
            UPDATE b
            SET b.BookingStatus = 'Cancelled'
            FROM dbo.Bookings b
            WHERE b.BookingStatus = 'Confirmed'
              AND b.ReturnDateTime < SYSDATETIME()
              AND NOT EXISTS (
                  SELECT 1 FROM dbo.InspectionReports ir 
                  WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'PreHandover'
              );

            -- 3. Cập nhật trạng thái xe đang được đặt trước (trong thời gian giao trả mà chưa nhận xe)
            UPDATE v
            SET v.VehicleStatus = 'Reserved'
            FROM dbo.Vehicles v
            WHERE v.VehicleStatus = 'Available'
              AND EXISTS (
                  SELECT 1 FROM dbo.Bookings b
                  WHERE b.VehicleId = v.VehicleId
                    AND b.BookingStatus = 'Confirmed'
                    AND b.PickupDateTime <= SYSDATETIME()
                    AND b.ReturnDateTime >= SYSDATETIME()
                    AND NOT EXISTS (
                        SELECT 1 FROM dbo.InspectionReports ir 
                        WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'PreHandover'
                    )
              );

            -- 4. Chuyển xe về trạng thái 'Available' (Sẵn sàng) nếu đã hết hạn hoặc không còn đơn đặt trước nào
            UPDATE v
            SET v.VehicleStatus = 'Available'
            FROM dbo.Vehicles v
            WHERE v.VehicleStatus = 'Reserved'
              AND NOT EXISTS (
                  SELECT 1 FROM dbo.Bookings b
                  WHERE b.VehicleId = v.VehicleId
                    AND (
                        (b.BookingStatus = 'PendingPayment' AND b.PaymentHoldExpiresAt > SYSDATETIME())
                        OR (b.BookingStatus = 'Confirmed' AND b.ReturnDateTime >= SYSDATETIME())
                        OR (b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL)
                    )
              );

            COMMIT TRANSACTION;
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public int cancelExpiredPendingBookings() {
        return syncOverdueBookingsAndVehicles();
    }`;

bookingDao = bookingDao.replace(/\r\n/g, '\n');
if (bookingDao.includes(oldCancelMethod.replace(/\r\n/g, '\n'))) {
    bookingDao = bookingDao.replace(oldCancelMethod.replace(/\r\n/g, '\n'), newCancelMethod.replace(/\r\n/g, '\n'));
    fs.writeFileSync('src/main/java/com/swp391/acrs/dao/BookingDAO.java', bookingDao.replace(/\n/g, '\r\n'), 'utf8');
    console.log('BOOKING_DAO_PATCHED');
} else {
    console.log('BOOKING_DAO_OLD_METHOD_NOT_FOUND');
}

// 2. Patch StaffStationDashboardDAO.java
let stationDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/StaffStationDashboardDAO.java', 'utf8');
stationDao = stationDao.replace(/\r\n/g, '\n');
stationDao = stationDao.replace(
    'public Snapshot load(LocalDate day, Set<String> locations, boolean allLocations) throws Exception {',
    'public Snapshot load(LocalDate day, Set<String> locations, boolean allLocations) throws Exception {\n        new BookingDAO().syncOverdueBookingsAndVehicles();'
);
stationDao = stationDao.replace(
    'WHERE b.BookingStatus = N\'Confirmed\' AND b.PickupDateTime < ?',
    'WHERE b.BookingStatus = N\'Confirmed\' AND b.ReturnDateTime >= SYSDATETIME() AND b.PickupDateTime < ?'
);
fs.writeFileSync('src/main/java/com/swp391/acrs/dao/StaffStationDashboardDAO.java', stationDao.replace(/\n/g, '\r\n'), 'utf8');
console.log('STAFF_STATION_DASHBOARD_DAO_PATCHED');

// 3. Patch BookingSearchDAO.java
let searchDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/BookingSearchDAO.java', 'utf8');
searchDao = searchDao.replace(/\r\n/g, '\n');
searchDao = searchDao.replace(
    'public Result search(BookingSearchCriteria f, Set<String> locations, boolean allLocations, boolean contractOnly) throws Exception {\n        if (!allLocations && locations.isEmpty()) return new Result(List.of(), 0);',
    'public Result search(BookingSearchCriteria f, Set<String> locations, boolean allLocations, boolean contractOnly) throws Exception {\n        new BookingDAO().syncOverdueBookingsAndVehicles();\n        if (!allLocations && locations.isEmpty()) return new Result(List.of(), 0);'
);
fs.writeFileSync('src/main/java/com/swp391/acrs/dao/BookingSearchDAO.java', searchDao.replace(/\n/g, '\r\n'), 'utf8');
console.log('BOOKING_SEARCH_DAO_PATCHED');

// 4. Patch StaffDashboardDAO.java
let staffDashDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/StaffDashboardDAO.java', 'utf8');
staffDashDao = staffDashDao.replace(/\r\n/g, '\n');
staffDashDao = staffDashDao.replace(
    '"AND (b.BookingStatus != \'Confirmed\' OR v.VehicleStatus IN (\'Available\', \'Reserved\')) ";',
    '"AND (b.BookingStatus != \'Confirmed\' OR (v.VehicleStatus IN (\'Available\', \'Reserved\') AND b.ReturnDateTime >= SYSDATETIME())) ";'
);
fs.writeFileSync('src/main/java/com/swp391/acrs/dao/StaffDashboardDAO.java', staffDashDao.replace(/\n/g, '\r\n'), 'utf8');
console.log('STAFF_DASHBOARD_DAO_PATCHED');

// 5. Patch PreHandoverInspectionDAO.java
let preHandoverDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/PreHandoverInspectionDAO.java', 'utf8');
preHandoverDao = preHandoverDao.replace(/\r\n/g, '\n');
preHandoverDao = preHandoverDao.replace(
    'if(!Boolean.TRUE.equals(b.get("ready")))throw new IllegalArgumentException("Xe chưa sẵn sàng hoặc đang bảo dưỡng. Liên hệ người phụ trách để đổi xe trước khi kiểm tra.");',
    `if(!Boolean.TRUE.equals(b.get("ready")))throw new IllegalArgumentException("Xe chưa sẵn sàng hoặc đang bảo dưỡng. Liên hệ người phụ trách để đổi xe trước khi kiểm tra.");
        Object retDateObj = b.get("ReturnDateTime");
        if (retDateObj instanceof java.util.Date rd && rd.before(new java.util.Date())) {
            throw new IllegalArgumentException("Đơn đặt xe đã quá hạn ngày trả mà khách không đến nhận xe (No-show). Xe đã được giải phóng về trạng thái Sẵn sàng để cho thuê.");
        }`
);
fs.writeFileSync('src/main/java/com/swp391/acrs/dao/PreHandoverInspectionDAO.java', preHandoverDao.replace(/\n/g, '\r\n'), 'utf8');
console.log('PRE_HANDOVER_INSPECTION_DAO_PATCHED');

// 6. Patch StaffStationDashboardServlet.java
let stationServlet = fs.readFileSync('src/main/java/com/swp391/acrs/controller/StaffStationDashboardServlet.java', 'utf8');
stationServlet = stationServlet.replace(/\r\n/g, '\n');
stationServlet = stationServlet.replace(
    'LocalDate today = LocalDate.now(clock);',
    'new com.swp391.acrs.dao.BookingDAO().syncOverdueBookingsAndVehicles();\n        LocalDate today = LocalDate.now(clock);'
);
fs.writeFileSync('src/main/java/com/swp391/acrs/controller/StaffStationDashboardServlet.java', stationServlet.replace(/\n/g, '\r\n'), 'utf8');
console.log('STAFF_STATION_DASHBOARD_SERVLET_PATCHED');

// 7. Patch VehicleHandoverServlet.java
let handoverServlet = fs.readFileSync('src/main/java/com/swp391/acrs/controller/VehicleHandoverServlet.java', 'utf8');
handoverServlet = handoverServlet.replace(/\r\n/g, '\n');
handoverServlet = handoverServlet.replace(
    'User user=session.getAttribute("user") instanceof User u?u:null;',
    'new com.swp391.acrs.dao.BookingDAO().syncOverdueBookingsAndVehicles();\n        User user=session.getAttribute("user") instanceof User u?u:null;'
);
fs.writeFileSync('src/main/java/com/swp391/acrs/controller/VehicleHandoverServlet.java', handoverServlet.replace(/\n/g, '\r\n'), 'utf8');
console.log('VEHICLE_HANDOVER_SERVLET_PATCHED');

// 8. Patch station-dashboard.jsp
let dashJsp = fs.readFileSync('src/main/webapp/WEB-INF/views/staff/station-dashboard.jsp', 'utf8');
dashJsp = dashJsp.replace(/\r\n/g, '\n');

// Add currNow bean if not present
if (!dashJsp.includes('id="currNow"')) {
    dashJsp = dashJsp.replace(
        '<c:url var="logoutUrl" value="/logout"/>',
        '<c:url var="logoutUrl" value="/logout"/>\n<jsp:useBean id="currNow" class="java.util.Date"/>'
    );
}

// Replace status column in station-dashboard.jsp
const oldStatusBlock = `<td class="px-6 py-4">
                                                    <c:choose>
                                                        <c:when test="\${b.BookingStatus == 'Confirmed'}"><span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-blue-100 text-blue-800">Chờ giao xe</span></c:when>
                                                        <c:when test="\${b.BookingStatus == 'InProgress'}">
                                                            <c:choose>
                                                                <c:when test="\${not empty b.ActualReturnDateTime or not empty b.ReturnSignature}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-800">
                                                                        <i class="fa-solid fa-circle-check text-emerald-600 mr-1 text-[10px]"></i> Đã trả xe
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-emerald-100 text-emerald-800">Đang thuê</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:when>
                                                        <c:when test="\${b.BookingStatus == 'Completed'}"><span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-800">Hoàn tất</span></c:when>
                                                        <c:when test="\${b.BookingStatus == 'Cancelled'}"><span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-red-100 text-red-800">Đã hủy</span></c:when>
                                                        <c:otherwise><span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-700">Chờ thanh toán</span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="px-6 py-4 text-right">
                                                    <div class="inline-flex items-center gap-2">
                                                        <c:if test="\${b.BookingStatus == 'Confirmed'}">
                                                            <c:url var="handoverUrl" value="/staff/handover"><c:param name="bookingId" value="\${b.BookingId}"/></c:url>
                                                            <a href="<c:out value='\${handoverUrl}'/>" class="px-3 py-1.5 bg-gray-900 text-white rounded-md text-xs font-semibold hover:bg-black">
                                                                Giao xe
                                                            </a>
                                                        </c:if>`;

const newStatusBlock = `<td class="px-6 py-4">
                                                    <c:choose>
                                                        <c:when test="\${b.BookingStatus == 'Confirmed'}">
                                                            <c:choose>
                                                                <c:when test="\${not empty b.ReturnDateTime and b.ReturnDateTime.time < currNow.time}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-red-100 text-red-800" title="Quá ngày trả xe mà khách không đến nhận">
                                                                        <i class="fa-solid fa-triangle-exclamation mr-1 text-[10px]"></i> Quá ngày trả (Đã hủy)
                                                                    </span>
                                                                </c:when>
                                                                <c:when test="\${not empty b.PickupDateTime and b.PickupDateTime.time <= currNow.time}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-indigo-100 text-indigo-800" title="Khách chưa đến nhận xe, xe đang được đặt trước trong thời hạn hợp đồng">
                                                                        <i class="fa-solid fa-bookmark mr-1 text-[10px]"></i> Đặt trước (Chờ nhận)
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-blue-100 text-blue-800">
                                                                        <i class="fa-solid fa-calendar mr-1 text-[10px]"></i> Đặt trước
                                                                    </span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:when>
                                                        <c:when test="\${b.BookingStatus == 'InProgress'}">
                                                            <c:choose>
                                                                <c:when test="\${not empty b.ActualReturnDateTime or not empty b.ReturnSignature}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-800">
                                                                        <i class="fa-solid fa-circle-check text-emerald-600 mr-1 text-[10px]"></i> Đã trả xe
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-emerald-100 text-emerald-800">Đang thuê</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:when>
                                                        <c:when test="\${b.BookingStatus == 'Completed'}"><span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-800">Hoàn tất</span></c:when>
                                                        <c:when test="\${b.BookingStatus == 'Cancelled'}">
                                                            <c:choose>
                                                                <c:when test="\${not empty b.ReturnDateTime and b.ReturnDateTime.time < currNow.time}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-red-100 text-red-800" title="Tự động hủy do quá ngày trả mà khách không đến nhận xe (No-show)">
                                                                        <i class="fa-solid fa-ban mr-1 text-[10px]"></i> Đã hủy (Quá hạn nhận)
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-red-100 text-red-800">Đã hủy</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:when>
                                                        <c:otherwise><span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-700">Chờ thanh toán</span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="px-6 py-4 text-right">
                                                    <div class="inline-flex items-center gap-2">
                                                        <c:if test="\${b.BookingStatus == 'Confirmed' and (empty b.ReturnDateTime or b.ReturnDateTime.time >= currNow.time)}">
                                                            <c:url var="handoverUrl" value="/staff/handover"><c:param name="bookingId" value="\${b.BookingId}"/></c:url>
                                                            <a href="<c:out value='\${handoverUrl}'/>" class="px-3 py-1.5 bg-gray-900 text-white rounded-md text-xs font-semibold hover:bg-black">
                                                                Giao xe
                                                            </a>
                                                        </c:if>`;

if (dashJsp.includes(oldStatusBlock)) {
    dashJsp = dashJsp.replace(oldStatusBlock, newStatusBlock);
    fs.writeFileSync('src/main/webapp/WEB-INF/views/staff/station-dashboard.jsp', dashJsp.replace(/\n/g, '\r\n'), 'utf8');
    console.log('STATION_DASHBOARD_JSP_PATCHED');
} else {
    console.log('STATION_DASHBOARD_OLD_STATUS_BLOCK_NOT_FOUND');
}
