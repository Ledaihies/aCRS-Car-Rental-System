package com.swp391.acrs.dao;

import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.util.HashSet;
import java.util.Set;

public class CustomerProfileDAO extends DBContext {

    private static volatile Set<String> cachedColumns = null;

    private Set<String> getCustomerProfileTableColumns(Connection con) {
        if (cachedColumns != null) {
            return cachedColumns;
        }
        Set<String> columns = new HashSet<>();
        try (PreparedStatement ps = con.prepareStatement("SELECT TOP 0 * FROM CustomerProfiles");
             ResultSet rs = ps.executeQuery()) {
            ResultSetMetaData md = rs.getMetaData();
            for (int i = 1; i <= md.getColumnCount(); i++) {
                columns.add(md.getColumnName(i).toLowerCase());
            }
            cachedColumns = columns;
        } catch (Exception e) {
            // Fallback: basic columns
            columns.add("customerid");
            columns.add("userid");
            columns.add("citizenid");
            columns.add("createdat");
        }
        return columns;
    }

    public CustomerProfile getCustomerProfileByUserId(int userId) {
        String sql = "SELECT * FROM CustomerProfiles WHERE UserId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    CustomerProfile profile = new CustomerProfile();
                    profile.setCustomerId(rs.getInt("CustomerId"));
                    profile.setUserId(rs.getInt("UserId"));
                    profile.setCitizenId(rs.getString("CitizenId"));
                    profile.setCreatedAt(rs.getTimestamp("CreatedAt"));

                    Set<String> cols = getCustomerProfileTableColumns(con);
                    if (cols.contains("address")) {
                        profile.setAddress(rs.getString("Address"));
                    }
                    if (cols.contains("dateofbirth")) {
                        profile.setDateOfBirth(rs.getString("DateOfBirth"));
                    }
                    if (cols.contains("driverlicensenumber")) {
                        profile.setDriverLicenseNumber(rs.getString("DriverLicenseNumber"));
                    }
                    if (cols.contains("driverlicenseexpirydate")) {
                        profile.setDriverLicenseExpiryDate(rs.getString("DriverLicenseExpiryDate"));
                    }
                    if (cols.contains("driverlicensefronturl")) {
                        profile.setDriverLicenseFrontUrl(rs.getString("DriverLicenseFrontUrl"));
                    } else if (cols.contains("driverlicenseurl")) {
                        profile.setDriverLicenseFrontUrl(rs.getString("DriverLicenseUrl"));
                    }
                    if (cols.contains("driverlicensebackurl")) {
                        profile.setDriverLicenseBackUrl(rs.getString("DriverLicenseBackUrl"));
                    }

                    return profile;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public User getUserByCustomerId(int customerId) {
        String sql = "SELECT u.* FROM Users u "
                + "INNER JOIN CustomerProfiles cp ON u.UserId = cp.UserId "
                + "WHERE cp.CustomerId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User u = new User();
                    u.setUserId(rs.getInt("UserId"));
                    u.setRoleId(rs.getInt("RoleId"));
                    u.setFullName(rs.getString("FullName"));
                    u.setEmail(rs.getString("Email"));
                    u.setPhoneNumber(rs.getString("PhoneNumber"));
                    u.setPasswordHash(rs.getString("PasswordHash"));
                    u.setGoogleId(rs.getString("GoogleId"));
                    u.setEmailVerified(rs.getBoolean("IsEmailVerified"));
                    u.setAccountStatus(rs.getString("AccountStatus"));
                    u.setLockoutUntil(rs.getTimestamp("LockoutUntil"));
                    u.setCreatedAt(rs.getTimestamp("CreatedAt"));
                    return u;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateCustomerProfile(CustomerProfile customerProfile) {
        String sql = "UPDATE CustomerProfiles SET CitizenId = ? WHERE UserId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, customerProfile.getCitizenId());
            ps.setInt(2, customerProfile.getUserId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean createCustomerProfile(CustomerProfile customerProfile) {
        String sql = "INSERT INTO CustomerProfiles (UserId, CitizenId) VALUES (?, ?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerProfile.getUserId());
            ps.setString(2, customerProfile.getCitizenId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Updates customer account information and customer profile in one atomic transaction,
     * recording audit log (postcondition of UC11).
     * Automatically adapts if additional columns are present in the table.
     */
    public boolean updateCustomerAccountProfile(int userId, String fullName, String phoneNumber,
                                                String citizenId, String address, String dob,
                                                String licenseNumber, String licenseExpiry,
                                                String licenseFrontUrl, String licenseBackUrl,
                                                String ipAddress) throws Exception {
        String updateUserSql = "UPDATE Users SET FullName = ?, PhoneNumber = ? WHERE UserId = ? AND RoleId = 4";

        String auditSql = "INSERT INTO AuditLogs (UserId, Action, EntityName, RecordId, IpAddress) "
                + "VALUES (?, 'UPDATE_CUSTOMER_PROFILE', 'CustomerProfiles', ?, ?)";

        try (Connection connection = getConnection()) {
            connection.setAutoCommit(false);
            try {
                // 1. Update Users table
                try (PreparedStatement updateUser = connection.prepareStatement(updateUserSql)) {
                    updateUser.setString(1, fullName);
                    updateUser.setString(2, phoneNumber);
                    updateUser.setInt(3, userId);
                    if (updateUser.executeUpdate() != 1) {
                        connection.rollback();
                        return false;
                    }
                }

                // 2. Check if extra columns exist in CustomerProfiles
                Set<String> cols = getCustomerProfileTableColumns(connection);
                boolean hasExtraCols = cols.contains("address") || cols.contains("dateofbirth")
                        || cols.contains("driverlicensenumber");

                if (hasExtraCols) {
                    // Update/Merge with extended columns
                    StringBuilder mergeSql = new StringBuilder();
                    mergeSql.append("MERGE CustomerProfiles AS target ");
                    mergeSql.append("USING (SELECT ? AS UserId, ? AS CitizenId, ? AS Address, ? AS DateOfBirth, ? AS DriverLicenseNumber) AS source ");
                    mergeSql.append("ON target.UserId = source.UserId ");
                    mergeSql.append("WHEN MATCHED THEN UPDATE SET ");
                    mergeSql.append("  CitizenId = source.CitizenId, Address = source.Address, DateOfBirth = source.DateOfBirth, DriverLicenseNumber = source.DriverLicenseNumber ");
                    mergeSql.append("WHEN NOT MATCHED THEN INSERT (UserId, CitizenId, Address, DateOfBirth, DriverLicenseNumber) ");
                    mergeSql.append("VALUES (source.UserId, source.CitizenId, source.Address, source.DateOfBirth, source.DriverLicenseNumber);");

                    try (PreparedStatement mergeStmt = connection.prepareStatement(mergeSql.toString())) {
                        mergeStmt.setInt(1, userId);
                        mergeStmt.setString(2, citizenId);
                        mergeStmt.setString(3, address != null ? address : "");
                        mergeStmt.setString(4, dob != null ? dob : "");
                        mergeStmt.setString(5, licenseNumber != null ? licenseNumber : "");
                        mergeStmt.executeUpdate();
                    }
                } else {
                    // Standard merge with CitizenId
                    String mergeProfileSql = "MERGE CustomerProfiles AS target "
                            + "USING (SELECT ? AS UserId, ? AS CitizenId) AS source "
                            + "ON target.UserId = source.UserId "
                            + "WHEN MATCHED THEN UPDATE SET CitizenId = source.CitizenId "
                            + "WHEN NOT MATCHED THEN INSERT (UserId, CitizenId) VALUES (source.UserId, source.CitizenId);";

                    try (PreparedStatement mergeProfile = connection.prepareStatement(mergeProfileSql)) {
                        mergeProfile.setInt(1, userId);
                        mergeProfile.setString(2, citizenId);
                        mergeProfile.executeUpdate();
                    }
                }

                // 3. Record AuditLog (Postcondition)
                try (PreparedStatement audit = connection.prepareStatement(auditSql)) {
                    audit.setInt(1, userId);
                    audit.setInt(2, userId);
                    audit.setString(3, ipAddress);
                    audit.executeUpdate();
                }

                connection.commit();
                return true;
            } catch (SQLException exception) {
                connection.rollback();
                throw exception;
            } finally {
                connection.setAutoCommit(true);
            }
        }
    }

    public CustomerProfile getOrCreateCustomerProfile(int userId, String citizenId) {
        CustomerProfile profile = getCustomerProfileByUserId(userId);
        if (profile != null) {
            if (citizenId != null && !citizenId.trim().isEmpty() && !citizenId.trim().equals(profile.getCitizenId())) {
                profile.setCitizenId(citizenId.trim());
                updateCustomerProfile(profile);
            }
            return profile;
        }

        String safeCitizenId = (citizenId != null && !citizenId.trim().isEmpty()) ? citizenId.trim() : "CHUA_CAP_NHAT";
        String sql = "INSERT INTO CustomerProfiles (UserId, CitizenId, CreatedAt) " +
                     "OUTPUT INSERTED.CustomerId, INSERTED.CreatedAt " +
                     "VALUES (?, ?, SYSDATETIME())";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, safeCitizenId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    CustomerProfile newProfile = new CustomerProfile();
                    newProfile.setCustomerId(rs.getInt("CustomerId"));
                    newProfile.setUserId(userId);
                    newProfile.setCitizenId(safeCitizenId);
                    newProfile.setCreatedAt(rs.getTimestamp("CreatedAt"));
                    return newProfile;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}