const sql = require('mssql');

const config = {
    user: 'sa',
    password: 'sa123456',
    server: 'localhost',
    port: 1433,
    database: 'CarRentalDB',
    options: {
        encrypt: false,
        trustServerCertificate: true
    }
};

async function check() {
    try {
        let pool = await sql.connect(config);
        
        // 1. Vehicles with images vs without images
        let noImg = await pool.request().query(`
            SELECT v.VehicleId, v.LicensePlate, vm.ModelName, v.Status
            FROM Vehicles v
            JOIN VehicleModels vm ON v.ModelId = vm.ModelId
            WHERE v.VehicleId NOT IN (SELECT VehicleId FROM VehicleImages)
        `);
        console.log('Vehicles WITHOUT images:', noImg.recordset.length);
        console.table(noImg.recordset);

        let hasImg = await pool.request().query(`
            SELECT v.VehicleId, v.LicensePlate, vm.ModelName, v.Status,
                   (SELECT COUNT(*) FROM VehicleImages vi WHERE vi.VehicleId = v.VehicleId) as ImageCount
            FROM Vehicles v
            JOIN VehicleModels vm ON v.ModelId = vm.ModelId
            WHERE v.VehicleId IN (SELECT VehicleId FROM VehicleImages)
        `);
        console.log('Vehicles WITH images:', hasImg.recordset.length);
        console.table(hasImg.recordset);

        // 2. Check bookings on vehicles without images
        let noImgBookings = await pool.request().query(`
            SELECT b.BookingId, b.BookingCode, b.VehicleId, b.BookingStatus
            FROM Bookings b
            WHERE b.VehicleId NOT IN (SELECT VehicleId FROM VehicleImages)
        `);
        console.log('Bookings on vehicles without images:', noImgBookings.recordset.length);
        console.table(noImgBookings.recordset);

        // 3. Check station assignments
        let staffStations = await pool.request().query(`
            SELECT sa.AssignmentId, sa.StaffId, u.FullName, u.Email, s.StationName
            FROM StaffStationAssignments sa
            JOIN Users u ON sa.StaffId = u.UserId
            JOIN Stations s ON sa.StationId = s.StationId
        `);
        console.table(staffStations.recordset);

        await pool.close();
    } catch (err) {
        console.error(err);
    }
}

check();
