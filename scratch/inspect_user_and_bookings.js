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

async function inspect() {
    try {
        let pool = await sql.connect(config);
        
        // 1. Find user "Hiếu Lê"
        let users = await pool.request().query(`
            SELECT u.UserId, u.FullName, u.Email, u.RoleId, cp.CustomerId
            FROM Users u
            LEFT JOIN CustomerProfiles cp ON u.UserId = cp.UserId
            WHERE u.FullName LIKE N'%Hiếu%' OR u.Email LIKE '%hieu%'
        `);
        console.log('Users matching "Hiếu":');
        console.table(users.recordset);

        // 2. All users in database
        let allUsers = await pool.request().query(`
            SELECT TOP 10 u.UserId, u.FullName, u.Email, cp.CustomerId
            FROM Users u
            LEFT JOIN CustomerProfiles cp ON u.UserId = cp.UserId
            ORDER BY u.UserId DESC
        `);
        console.log('Recent 10 users:');
        console.table(allUsers.recordset);

        // 3. Inspect bookings mentioned
        let bks = await pool.request().query(`
            SELECT b.BookingId, b.BookingCode, b.CustomerId, b.VehicleId, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime
            FROM Bookings b
            WHERE b.BookingCode IN ('BK-TEST-QUYETTOAN', 'BK-TEST-TRAXE', 'BK-20261013-099', 'BK-260301-002', 'BK-260810-045')
               OR b.BookingCode LIKE '%QK8P%'
        `);
        console.log('Bookings:');
        console.table(bks.recordset);

        // 4. Incident cases
        let cases = await pool.request().query(`
            SELECT c.CaseId, c.BookingId, b.BookingCode, b.CustomerId
            FROM IncidentDamageCases c
            LEFT JOIN Bookings b ON c.BookingId = b.BookingId
        `);
        console.log('IncidentDamageCases:');
        console.table(cases.recordset);

        pool.close();
    } catch (err) {
        console.error(err);
    }
}

inspect();
