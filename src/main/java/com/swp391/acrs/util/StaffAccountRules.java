package com.swp391.acrs.util;

import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * UC58 - Quy tắc Manager quản lý tài khoản Staff (BR-67: tạo tài khoản và ca làm việc do Manager thực hiện).
 * Tách riêng khỏi Servlet/DAO để kiểm thử không cần DB.
 */
public final class StaffAccountRules {

    /** Manager chỉ bật / khóa tài khoản Staff; trạng thái "Inactive" để Admin xử lý. */
    public static final Set<String> STATUSES = Set.of("Active", "Locked");

    /** Ba ca làm việc chính của nhân viên bàn giao xe:
     * - Ca sáng (07:00 - 15:00)
     * - Ca tối (15:00 - 23:00 - có nhiệm vụ kiểm kê 1 lượt xe trong bãi)
     * - Ca đêm (23:00 - 07:00)
     */
    public static final Set<String> WORK_SHIFTS = Set.of("Ca sáng", "Ca tối", "Ca đêm");

    private static final String LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz";
    private static final String DIGITS = "23456789";
    private static final int TEMP_PASSWORD_LENGTH = 10;

    private StaffAccountRules() {
    }

    public static void validateStatus(String status) {
        if (status == null || !STATUSES.contains(status)) {
            throw new IllegalArgumentException("Trạng thái tài khoản không hợp lệ.");
        }
    }

    /**
     * Chuẩn hóa và kiểm tra ca làm việc của Staff. Mặc định là Ca sáng nếu để trống.
     */
    public static String normalizeWorkShift(String shift) {
        if (shift == null || shift.isBlank()) {
            return "Ca sáng";
        }
        String s = shift.trim();
        if (!WORK_SHIFTS.contains(s)) {
            throw new IllegalArgumentException("Ca làm việc không hợp lệ. Vui lòng chọn Ca sáng, Ca tối hoặc Ca đêm.");
        }
        return s;
    }

    /**
     * Chuẩn hóa danh sách trạm được chọn: bỏ trống, bỏ trùng, và chỉ chấp nhận trạm có thật.
     * Danh sách rỗng nghĩa là Staff phụ trách tất cả các bãi.
     */
    public static List<String> normalizeStations(String[] selected, Collection<String> allowed) {
        Set<String> result = new LinkedHashSet<>();
        if (selected != null) {
            for (String s : selected) {
                if (s == null || s.isBlank()) continue;
                String station = s.trim();
                if (!allowed.contains(station)) {
                    throw new IllegalArgumentException("Trạm \"" + station + "\" không tồn tại trong danh sách bãi xe.");
                }
                result.add(station);
            }
        }
        return new ArrayList<>(result);
    }

    /** Sinh mật khẩu tạm 10 ký tự, luôn có cả chữ và số, bỏ các ký tự dễ nhầm (0/O, 1/l/I). */
    public static String generateTempPassword(SecureRandom random) {
        char[] chars = new char[TEMP_PASSWORD_LENGTH];
        String all = LETTERS + DIGITS;
        for (int i = 0; i < chars.length; i++) {
            chars[i] = all.charAt(random.nextInt(all.length()));
        }
        // Bảo đảm có ít nhất một chữ và một số ở hai vị trí ngẫu nhiên khác nhau.
        int letterPos = random.nextInt(chars.length);
        int digitPos = (letterPos + 1 + random.nextInt(chars.length - 1)) % chars.length;
        chars[letterPos] = LETTERS.charAt(random.nextInt(LETTERS.length()));
        chars[digitPos] = DIGITS.charAt(random.nextInt(DIGITS.length()));
        return new String(chars);
    }
}
