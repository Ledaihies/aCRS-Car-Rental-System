package com.swp391.acrs.model;

import java.util.List;
import java.util.Map;

/**
 * Chứng từ staff thu trên màn giao xe: CCCD, GPLX của người nhận xe, biên lai thu cọc, ảnh hợp đồng đã ký
 * và các góc xe. Không ký điện tử trên màn hình: khách ký trên hợp đồng giấy và ảnh hợp đồng đó là chữ ký xác nhận.
 *
 * @param citizenIdImage      khóa ảnh CCCD (RentalContractEvidences.CitizenIdImageUrl)
 * @param licenseImage        khóa ảnh GPLX (RentalContractEvidences.LicenseImageUrl)
 * @param depositReceiptImage khóa ảnh biên lai thu cọc (RentalContractEvidences.DepositReceiptImageUrl)
 * @param contractImage       khóa ảnh hợp đồng đã ký (RentalContractEvidences.ContractImageUrl)
 * @param signatureImage      khóa ảnh chứa chữ ký khách, ghi vào InspectionReports.CustomerSignature của biên bản giao xe.
 *                            Biên bản mới: chính là ảnh hợp đồng đã ký (= contractImage). Biên bản cũ (trước khi bỏ
 *                            ký điện tử) có thể là ảnh PNG chữ ký canvas.
 * @param vehicleImages       PhotoAngle → khóa ảnh xe (InspectionImages)
 */
public record HandoverPhotos(String citizenIdImage, String licenseImage, String depositReceiptImage,
                             String contractImage, String signatureImage, Map<String, String> vehicleImages) {

    /** Các góc chụp xe bắt buộc. */
    public static final List<String> VEHICLE_ANGLES = List.of("Front", "Rear", "LeftSide", "RightSide", "Interior", "Undercarriage", "Engine");

    public HandoverPhotos {
        vehicleImages = vehicleImages == null ? Map.of() : Map.copyOf(vehicleImages);
    }

    public void validate() {
        if (isBlank(citizenIdImage)) throw new IllegalArgumentException("Thiếu ảnh CCCD của người nhận xe.");
        if (isBlank(licenseImage)) throw new IllegalArgumentException("Thiếu ảnh Bằng lái xe (GPLX).");
        if (isBlank(depositReceiptImage)) throw new IllegalArgumentException("Thiếu ảnh biên lai thu cọc.");
        if (isBlank(contractImage)) throw new IllegalArgumentException("Thiếu ảnh hợp đồng đã ký.");
        for (String angle : VEHICLE_ANGLES)
            if (isBlank(vehicleImages.get(angle)))
                throw new IllegalArgumentException("Thiếu ảnh xe: chụp đủ các góc và khoang máy/gầm.");
    }

    private static boolean isBlank(String s) { return s == null || s.isBlank(); }
}
