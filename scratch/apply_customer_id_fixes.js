const fs = require('fs');

// 1. CustomerIncidentServlet.java
const cisPath = 'src/main/java/com/swp391/acrs/controller/CustomerIncidentServlet.java';
let cis = fs.readFileSync(cisPath, 'utf8');
cis = cis.replaceAll(
    'int customerId = (profile != null) ? profile.getCustomerId() : user.getUserId();',
    'int customerId = (profile != null) ? profile.getCustomerId() : 0;'
);
fs.writeFileSync(cisPath, cis, 'utf8');
console.log('Updated CustomerIncidentServlet.java');

// 2. CustomerExtensionServlet.java
const cesPath = 'src/main/java/com/swp391/acrs/controller/CustomerExtensionServlet.java';
let ces = fs.readFileSync(cesPath, 'utf8');
ces = ces.replaceAll(
    'int customerId = (profile != null) ? profile.getCustomerId() : user.getUserId();',
    'int customerId = (profile != null) ? profile.getCustomerId() : 0;'
);
fs.writeFileSync(cesPath, ces, 'utf8');
console.log('Updated CustomerExtensionServlet.java');

// 3. IncidentDamageDAO.java
const iddPath = 'src/main/java/com/swp391/acrs/dao/IncidentDamageDAO.java';
let idd = fs.readFileSync(iddPath, 'utf8');

// Replace getCustomerActiveBookings
const oldActiveBookingsMethod = `    public List<CustomerBookingOption> getCustomerActiveBookings(int customerId) {
        List<CustomerBookingOption> list = new ArrayList<>();
        String sql = "select b.BookingId, b.BookingCode, b.BookingStatus, "
                + "coalesce(vm.ModelName, 'Xe thuê') as VehicleName, "
                + "coalesce(v.LicensePlate, 'Chưa gắn biển') as LicensePlate "
                + "from Bookings b "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "where (b.CustomerId = ? or b.CustomerId in (select CustomerId from CustomerProfiles where UserId = ?) or b.CustomerId in (select UserId from CustomerProfiles where CustomerId = ?)) "
                + "and b.BookingStatus = 'InProgress' "
                + "order by b.BookingId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ps.setInt(2, customerId);
            ps.setInt(3, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new CustomerBookingOption(
                            rs.getInt("BookingId"),
                            rs.getString("BookingCode"),
                            rs.getString("BookingStatus"),
                            rs.getString("VehicleName"),
                            rs.getString("LicensePlate")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // If no active bookings found, fallback to recent bookings of customer
        if (list.isEmpty() && customerId < 0) {
            String fallbackSql = "select top 5 b.BookingId, b.BookingCode, b.BookingStatus, "
                    + "coalesce(vm.ModelName, 'Xe thuê') as VehicleName, "
                    + "coalesce(v.LicensePlate, 'Chưa gắn biển') as LicensePlate "
                    + "from Bookings b "
                    + "left join Vehicles v on b.VehicleId = v.VehicleId "
                    + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                    + "where (b.CustomerId = ? or b.CustomerId in (select CustomerId from CustomerProfiles where UserId = ?) or b.CustomerId in (select UserId from CustomerProfiles where CustomerId = ?)) "
                    + "order by b.BookingId desc";
            try (Connection con = getConnection();
                    PreparedStatement ps = con.prepareStatement(fallbackSql)) {
                ps.setInt(1, customerId);
                ps.setInt(2, customerId);
                ps.setInt(3, customerId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        list.add(new CustomerBookingOption(
                                rs.getInt("BookingId"),
                                rs.getString("BookingCode"),
                                rs.getString("BookingStatus"),
                                rs.getString("VehicleName"),
                                rs.getString("LicensePlate")
                        ));
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return list;
    }`;

const newActiveBookingsMethod = `    public List<CustomerBookingOption> getCustomerActiveBookings(int customerId) {
        List<CustomerBookingOption> list = new ArrayList<>();
        if (customerId <= 0) return list;
        String sql = "select b.BookingId, b.BookingCode, b.BookingStatus, "
                + "coalesce(vm.ModelName, 'Xe thuê') as VehicleName, "
                + "coalesce(v.LicensePlate, 'Chưa gắn biển') as LicensePlate "
                + "from Bookings b "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "where b.CustomerId = ? "
                + "and b.BookingStatus = 'InProgress' "
                + "order by b.BookingId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new CustomerBookingOption(
                            rs.getInt("BookingId"),
                            rs.getString("BookingCode"),
                            rs.getString("BookingStatus"),
                            rs.getString("VehicleName"),
                            rs.getString("LicensePlate")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }`;

// Replace getCustomerCases
const oldCasesMethod = `    public List<IncidentDamageCase> getCustomerCases(int customerId) {
        List<IncidentDamageCase> list = new ArrayList<>();
        String sql = "select c.*, b.BookingCode, "
                + "vm.ModelName as CarName, v.LicensePlate "
                + "from IncidentDamageCases c "
                + "join Bookings b on c.BookingId = b.BookingId "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "where (b.CustomerId = ? or b.CustomerId in (select CustomerId from CustomerProfiles where UserId = ?) or b.CustomerId in (select UserId from CustomerProfiles where CustomerId = ?)) "
                + "order by c.CaseId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ps.setInt(2, customerId);
            ps.setInt(3, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToCase(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }`;

const newCasesMethod = `    public List<IncidentDamageCase> getCustomerCases(int customerId) {
        List<IncidentDamageCase> list = new ArrayList<>();
        if (customerId <= 0) return list;
        String sql = "select c.*, b.BookingCode, "
                + "vm.ModelName as CarName, v.LicensePlate "
                + "from IncidentDamageCases c "
                + "join Bookings b on c.BookingId = b.BookingId "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "where b.CustomerId = ? "
                + "order by c.CaseId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToCase(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }`;

if (idd.includes('where (b.CustomerId = ? or b.CustomerId in (select CustomerId from CustomerProfiles where UserId = ?)')) {
    idd = idd.replace(oldActiveBookingsMethod, newActiveBookingsMethod);
    idd = idd.replace(oldCasesMethod, newCasesMethod);
    fs.writeFileSync(iddPath, idd, 'utf8');
    console.log('Updated IncidentDamageDAO.java');
} else {
    console.warn('IncidentDamageDAO.java does not match target text');
}

// 4. RentalExtensionDAO.java
const redPath = 'src/main/java/com/swp391/acrs/dao/RentalExtensionDAO.java';
let red = fs.readFileSync(redPath, 'utf8');

const oldRed1 = `                    + "WHERE b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL "
                   + "AND (b.CustomerId = ? OR b.CustomerId IN (SELECT CustomerId FROM CustomerProfiles WHERE UserId = ?) "
                   + "     OR b.CustomerId IN (SELECT UserId FROM CustomerProfiles WHERE CustomerId = ?)) "
                   + "ORDER BY b.BookingId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ps.setInt(2, customerId);
            ps.setInt(3, customerId);`;

const newRed1 = `                    + "WHERE b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL "
                   + "AND b.CustomerId = ? "
                   + "ORDER BY b.BookingId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);`;

const oldRed2 = `                    + "WHERE (b.CustomerId = ? OR b.CustomerId IN (SELECT CustomerId FROM CustomerProfiles WHERE UserId = ?) "
                   + "       OR b.CustomerId IN (SELECT UserId FROM CustomerProfiles WHERE CustomerId = ?)) "
                   + "ORDER BY e.ExtensionId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ps.setInt(2, customerId);
            ps.setInt(3, customerId);`;

const newRed2 = `                    + "WHERE b.CustomerId = ? "
                   + "ORDER BY e.ExtensionId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);`;

if (red.includes('SELECT UserId FROM CustomerProfiles WHERE CustomerId = ?')) {
    red = red.replace(oldRed1, newRed1);
    red = red.replace(oldRed2, newRed2);
    fs.writeFileSync(redPath, red, 'utf8');
    console.log('Updated RentalExtensionDAO.java');
} else {
    console.warn('RentalExtensionDAO.java does not match target text');
}
