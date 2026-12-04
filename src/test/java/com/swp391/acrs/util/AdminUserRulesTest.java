package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

/** UC58/UC59: quy tắc phân quyền và khóa tài khoản của Admin (BR-70, BR-71). */
class AdminUserRulesTest {

    @Test
    void adminCannotLockThemself() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> AdminUserRules.validateStatusChange(1, 1, 1, "Locked", 5));
        assertTrue(e.getMessage().contains("BR-71"));
    }

    @Test
    void adminCanReactivateOwnStatusNoop() {
        assertDoesNotThrow(() -> AdminUserRules.validateStatusChange(1, 1, 1, "Active", 0));
    }

    @Test
    void lastActiveAdminCannotBeLockedByAnotherAdmin() {
        assertThrows(IllegalArgumentException.class,
                () -> AdminUserRules.validateStatusChange(7, 2, AdminUserRules.ROLE_ADMIN, "Locked", 0));
        assertDoesNotThrow(() -> AdminUserRules.validateStatusChange(7, 2, AdminUserRules.ROLE_ADMIN, "Locked", 1));
    }

    @Test
    void nonAdminCanBeLockedRegardlessOfAdminCount() {
        assertDoesNotThrow(() -> AdminUserRules.validateStatusChange(1, 9, AdminUserRules.ROLE_STAFF, "Locked", 0));
    }

    @Test
    void unknownStatusIsRejected() {
        assertThrows(IllegalArgumentException.class,
                () -> AdminUserRules.validateStatusChange(1, 9, 3, "Deleted", 1));
        assertThrows(IllegalArgumentException.class,
                () -> AdminUserRules.validateStatusChange(1, 9, 3, null, 1));
    }

    @Test
    void adminCannotRevokeOwnAdminRole() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> AdminUserRules.validateRoleChange(1, 1, 1, AdminUserRules.ROLE_MANAGER, 3));
        assertTrue(e.getMessage().contains("BR-71"));
    }

    @Test
    void lastAdminCannotBeDemoted() {
        assertThrows(IllegalArgumentException.class,
                () -> AdminUserRules.validateRoleChange(1, 2, AdminUserRules.ROLE_ADMIN, AdminUserRules.ROLE_STAFF, 0));
    }

    @Test
    void promotingStaffToManagerIsAllowed() {
        assertDoesNotThrow(() -> AdminUserRules.validateRoleChange(1, 5, AdminUserRules.ROLE_STAFF, AdminUserRules.ROLE_MANAGER, 0));
    }

    @Test
    void invalidRoleIdIsRejected() {
        assertThrows(IllegalArgumentException.class, () -> AdminUserRules.validateRoleChange(1, 5, 3, 0, 1));
        assertThrows(IllegalArgumentException.class, () -> AdminUserRules.validateRoleChange(1, 5, 3, 5, 1));
    }

    @Test
    void newUserEmailIsNormalized() {
        String email = AdminUserRules.validateNewUser("Nguyễn Văn A", "  Staff.A@ACRS.vn ", "0912345678", "abc12345", 3);
        assertEquals("staff.a@acrs.vn", email);
    }

    @Test
    void newUserInputIsValidated() {
        assertThrows(IllegalArgumentException.class, () -> AdminUserRules.validateNewUser("A", "a@b.vn", "0912345678", "abc12345", 3));
        assertThrows(IllegalArgumentException.class, () -> AdminUserRules.validateNewUser("Nguyen A", "not-an-email", "0912345678", "abc12345", 3));
        assertThrows(IllegalArgumentException.class, () -> AdminUserRules.validateNewUser("Nguyen A", "a@b.vn", "12345", "abc12345", 3));
        assertThrows(IllegalArgumentException.class, () -> AdminUserRules.validateNewUser("Nguyen A", "a@b.vn", "0912345678", "short1", 3));
        assertThrows(IllegalArgumentException.class, () -> AdminUserRules.validateNewUser("Nguyen A", "a@b.vn", "0912345678", "onlyletters", 3));
        assertThrows(IllegalArgumentException.class, () -> AdminUserRules.validateNewUser("Nguyen A", "a@b.vn", "0912345678", "abc12345", 9));
    }

    @Test
    void roleNamesMatchSeedData() {
        assertEquals("Admin", AdminUserRules.roleName(1));
        assertEquals("Manager", AdminUserRules.roleName(2));
        assertEquals("Staff", AdminUserRules.roleName(3));
        assertEquals("Customer", AdminUserRules.roleName(4));
    }
}
