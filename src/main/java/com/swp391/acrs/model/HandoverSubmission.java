package com.swp391.acrs.model;

import java.time.Instant;

/**
 * Dữ liệu staff gửi khi giao xe trên MÀN GỘP (kiểm tra + bàn giao trong một bước).
 * Không còn tách phiếu kiểm tra riêng: một lần xác nhận vừa ghi nhận tình trạng xe,
 * vừa kích hoạt hợp đồng.
 *
 * @param bookingId   booking đang giao
 * @param staffId     nhân viên thực hiện
 * @param vehicleId   biển số xe thực tế giao (có thể khác xe đặt ban đầu nếu đổi trong bãi)
 * @param odo         chỉ số ODO khi giao (km)
 * @param fuel        mức nhiên liệu / pin khi giao (0-100%)
 * @param exteriorOk  ngoại thất đạt (không trầy xước, móp méo bất thường)
 * @param interiorOk  nội thất sạch sẽ, không mùi
 * @param lightsOk    đèn, còi, gạt mưa hoạt động bình thường
 * @param tiresOk     lốp đủ áp suất, lốp sơ cua và đồ nghề đầy đủ
 * @param docsHanded  đã bàn giao giấy tờ xe cho khách
 * @param keysHanded  đã bàn giao chìa khóa cho khách
 * @param notes       ghi chú (ví dụ: trầy xước có sẵn từ trước)
 */
public record HandoverSubmission(int bookingId, int staffId, int vehicleId, int odo, int fuel,
                                 boolean exteriorOk, boolean interiorOk, boolean lightsOk, boolean tiresOk,
                                 boolean docsHanded, boolean keysHanded, String notes) {

    public HandoverSubmission {
        notes = notes == null ? "" : notes.trim();
    }

    /** Kiểm tra đầu vào không cần database. ODO còn được đối chiếu lại với xe trong transaction. */
    public void validate() {
        if (bookingId < 1 || staffId < 1 || vehicleId < 1)
            throw new IllegalArgumentException("Booking, xe hoặc nhân viên không hợp lệ.");
        if (odo < 0)
            throw new IllegalArgumentException("Số Km (ODO) không hợp lệ.");
        if (fuel < 0 || fuel > 100)
            throw new IllegalArgumentException("Mức nhiên liệu / pin phải từ 0 đến 100%.");
        if (!(exteriorOk && interiorOk && lightsOk && tiresOk))
            throw new IllegalArgumentException("Xe chưa đạt đủ các mục kiểm tra tình trạng. Không thể bàn giao.");
        if (!(docsHanded && keysHanded))
            throw new IllegalArgumentException("Xác nhận đã bàn giao chìa khóa và giấy tờ xe cho khách.");
        if (notes.length() > 1000)
            throw new IllegalArgumentException("Ghi chú tối đa 1000 ký tự.");
    }

    /**
     * Nội dung cột ExteriorCondition, giữ đúng định dạng "PRECHECK/1|PASSED|..." để phần còn lại
     * của hệ thống (PreHandoverChecklist.storedOutcome) đọc được kết quả là PASSED.
     */
    public String exteriorText() {
        return "PRECHECK/1|PASSED|" + Instant.now()
                + "\nNgoại thất: OK\nĐèn/còi/gạt mưa: OK";
    }

    /** Nội dung cột InteriorCondition. */
    public String interiorText() {
        return "Nội thất: OK; Lốp & phụ kiện: OK";
    }
}
