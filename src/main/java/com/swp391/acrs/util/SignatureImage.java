package com.swp391.acrs.util;

import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.Base64;
import javax.imageio.ImageIO;

/**
 * Chữ ký khách vẽ trên canvas (UC30), gửi lên dưới dạng data URL PNG.
 * Đây chỉ là ảnh chữ ký tay theo checklist, không phải chứng thư số.
 * Server tự giải mã và kiểm tra: đúng PNG, kích thước hợp lý, có nét vẽ (không chấp nhận canvas trống).
 */
public final class SignatureImage {
    static final String PREFIX = "data:image/png;base64,";
    public static final int MAX_BYTES = 512 * 1024;
    static final int MIN_WIDTH = 200, MIN_HEIGHT = 80, MAX_WIDTH = 2000, MAX_HEIGHT = 1000;
    /** Số điểm ảnh có mực tối thiểu; một chấm/nét vô tình không được xem là chữ ký. */
    static final int MIN_INK_PIXELS = 150;

    private SignatureImage() {
    }

    /** Trả về byte PNG đã kiểm tra; ném IllegalArgumentException với thông báo cho Staff. */
    public static byte[] decode(String dataUrl) {
        if (dataUrl == null || dataUrl.isBlank()) throw new IllegalArgumentException("Khách hàng chưa ký xác nhận.");
        if (!dataUrl.startsWith(PREFIX)) throw new IllegalArgumentException("Dữ liệu chữ ký không hợp lệ.");
        String base64 = dataUrl.substring(PREFIX.length());
        if (base64.length() > (MAX_BYTES / 3 + 1) * 4) throw new IllegalArgumentException("Dữ liệu chữ ký quá lớn.");
        byte[] png;
        try { png = Base64.getDecoder().decode(base64); }
        catch (IllegalArgumentException e) { throw new IllegalArgumentException("Dữ liệu chữ ký không hợp lệ."); }
        if (!".png".equals(UploadStorage.extension(png))) throw new IllegalArgumentException("Dữ liệu chữ ký không hợp lệ.");
        BufferedImage image;
        try { image = ImageIO.read(new ByteArrayInputStream(png)); }
        catch (IOException e) { image = null; }
        if (image == null) throw new IllegalArgumentException("Dữ liệu chữ ký không hợp lệ.");
        int w = image.getWidth(), h = image.getHeight();
        if (w < MIN_WIDTH || h < MIN_HEIGHT || w > MAX_WIDTH || h > MAX_HEIGHT)
            throw new IllegalArgumentException("Kích thước vùng ký không hợp lệ.");
        if (inkPixels(image) < MIN_INK_PIXELS) throw new IllegalArgumentException("Chữ ký đang trống. Đề nghị khách ký lại.");
        return png;
    }

    /** Điểm ảnh có mực: không trong suốt và không gần màu trắng (canvas có thể nền trắng hoặc trong suốt). */
    static int inkPixels(BufferedImage image) {
        int count = 0;
        for (int y = 0; y < image.getHeight(); y++)
            for (int x = 0; x < image.getWidth(); x++) {
                int argb = image.getRGB(x, y);
                int a = argb >>> 24, r = (argb >> 16) & 0xFF, g = (argb >> 8) & 0xFF, b = argb & 0xFF;
                if (a > 64 && r + g + b < 600) count++;
            }
        return count;
    }
}
