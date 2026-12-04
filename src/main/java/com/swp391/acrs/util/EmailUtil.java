package com.swp391.acrs.util;

import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

/**
 * EmailUtil - Tiện ích gửi email thực tế qua Gmail SMTP (SSL/TLS cổng 465)
 * Không phụ thuộc thư viện ngoài, hoạt động trực tiếp trên JDK 17+.
 */
public class EmailUtil {

    // =========================================================================
    // CẤU HÌNH TÀI KHOẢN GMAIL GỬI OTP (GMAIL + MẬT KHẨU ỨNG DỤNG 16 KÝ TỰ)
    // Cách lấy Mật khẩu ứng dụng (App Password):
    // 1. Vào https://myaccount.google.com/security -> Bật "Xác minh 2 bước" (2-Step Verification)
    // 2. Truy cập https://myaccount.google.com/apppasswords
    // 3. Tạo mật khẩu ứng dụng (16 ký tự) và dán vào hằng số SMTP_APP_PASSWORD bên dưới.
    // =========================================================================
    public static final String SMTP_HOST = "smtp.gmail.com";
    public static final int SMTP_PORT = 465;

    // Điền địa chỉ Gmail dùng để gửi thư và Mật khẩu ứng dụng (16 ký tự) tại đây:
    public static final String SMTP_EMAIL = System.getenv("ACRS_SMTP_EMAIL") != null
            ? System.getenv("ACRS_SMTP_EMAIL")
            : "your-email@gmail.com";

    public static final String SMTP_APP_PASSWORD = System.getenv("ACRS_SMTP_PASSWORD") != null
            ? System.getenv("ACRS_SMTP_PASSWORD")
            : "xxxx xxxx xxxx xxxx";

    private EmailUtil() {
    }

    /**
     * Kiểm tra xem đã cấu hình tài khoản Gmail gửi đi hay chưa.
     */
    public static boolean isConfigured() {
        return SMTP_EMAIL != null
                && !SMTP_EMAIL.isBlank()
                && !SMTP_EMAIL.equalsIgnoreCase("your-email@gmail.com")
                && SMTP_APP_PASSWORD != null
                && !SMTP_APP_PASSWORD.isBlank()
                && !SMTP_APP_PASSWORD.equalsIgnoreCase("xxxx xxxx xxxx xxxx");
    }

    /**
     * Gửi email chứa mã xác thực OTP khôi phục mật khẩu.
     *
     * @param toEmail  Địa chỉ email người nhận
     * @param fullName Họ tên người nhận
     * @param otpCode  Mã OTP 6 chữ số
     * @return true nếu gửi thành công, false nếu có lỗi SMTP
     */
    public static boolean sendOtpEmail(String toEmail, String fullName, String otpCode) {
        if (!isConfigured()) {
            System.err.println("[EmailUtil] Chưa cấu hình SMTP_EMAIL và SMTP_APP_PASSWORD trong EmailUtil.java");
            return false;
        }

        String cleanAppPassword = SMTP_APP_PASSWORD.replace(" ", "").trim();
        String senderEmail = SMTP_EMAIL.trim();
        String recipient = toEmail.trim();
        String displayName = (fullName != null && !fullName.isBlank()) ? fullName.trim() : recipient;

        String subject = "[aCRS Car Rental] Mã xác thực OTP đặt lại mật khẩu: " + otpCode;
        String htmlBody = buildOtpHtmlTemplate(displayName, otpCode);

        SSLSocketFactory factory = (SSLSocketFactory) SSLSocketFactory.getDefault();
        try (SSLSocket socket = (SSLSocket) factory.createSocket(SMTP_HOST, SMTP_PORT)) {
            socket.setSoTimeout(15000);

            BufferedReader reader = new BufferedReader(
                    new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            PrintWriter writer = new PrintWriter(
                    new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8), true);

            // 1. Đọc lời chào 220 từ Gmail SMTP
            expectResponse(reader, "220");

            // 2. EHLO
            sendCommand(writer, "EHLO localhost");
            expectResponse(reader, "250");

            // 3. AUTH LOGIN
            sendCommand(writer, "AUTH LOGIN");
            expectResponse(reader, "334");

            sendCommand(writer, Base64.getEncoder().encodeToString(senderEmail.getBytes(StandardCharsets.UTF_8)));
            expectResponse(reader, "334");

            sendCommand(writer, Base64.getEncoder().encodeToString(cleanAppPassword.getBytes(StandardCharsets.UTF_8)));
            expectResponse(reader, "235");

            // 4. MAIL FROM & RCPT TO
            sendCommand(writer, "MAIL FROM:<" + senderEmail + ">");
            expectResponse(reader, "250");

            sendCommand(writer, "RCPT TO:<" + recipient + ">");
            expectResponse(reader, "250");

            // 5. DATA
            sendCommand(writer, "DATA");
            expectResponse(reader, "354");

            String encodedSubject = "=?UTF-8?B?"
                    + Base64.getEncoder().encodeToString(subject.getBytes(StandardCharsets.UTF_8))
                    + "?=";
            String encodedBody = Base64.getMimeEncoder(76, new byte[]{'\r', '\n'})
                    .encodeToString(htmlBody.getBytes(StandardCharsets.UTF_8));

            writer.print("From: \"aCRS Car Rental\" <" + senderEmail + ">\r\n");
            writer.print("To: <" + recipient + ">\r\n");
            writer.print("Subject: " + encodedSubject + "\r\n");
            writer.print("MIME-Version: 1.0\r\n");
            writer.print("Content-Type: text/html; charset=UTF-8\r\n");
            writer.print("Content-Transfer-Encoding: base64\r\n");
            writer.print("\r\n");
            writer.print(encodedBody + "\r\n");
            writer.print(".\r\n");
            writer.flush();

            expectResponse(reader, "250");

            // 6. QUIT
            sendCommand(writer, "QUIT");
            return true;
        } catch (Exception e) {
            System.err.println("[EmailUtil] Lỗi khi gửi email OTP tới " + toEmail + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    private static void sendCommand(PrintWriter writer, String command) {
        writer.print(command + "\r\n");
        writer.flush();
    }

    private static void expectResponse(BufferedReader reader, String expectedCode) throws IOException {
        String line;
        while ((line = reader.readLine()) != null) {
            if (line.length() >= 4 && line.charAt(3) == '-') {
                // Dòng tiếp diễn của phản hồi nhiều dòng (VD: 250-...)
                continue;
            }
            if (!line.startsWith(expectedCode)) {
                throw new IOException("SMTP trả về mã lỗi không mong đợi (cần " + expectedCode + "): " + line);
            }
            return;
        }
        throw new IOException("Kết nối SMTP bị đóng đột ngột khi chờ mã " + expectedCode);
    }

    private static String buildOtpHtmlTemplate(String fullName, String otpCode) {
        return "<!DOCTYPE html>"
                + "<html lang='vi'><head><meta charset='UTF-8'></head>"
                + "<body style='margin:0;padding:24px;background-color:#F4F4F5;font-family:Arial,sans-serif;color:#18181B;'>"
                + "<div style='max-width:520px;margin:0 auto;background:#FFFFFF;border-radius:12px;overflow:hidden;border:1px solid #E4E4E7;'>"
                + "  <div style='background:#111827;padding:24px 32px;color:#FFFFFF;'>"
                + "    <h2 style='margin:0;font-size:22px;letter-spacing:-0.5px;'>aCRS. Car Rental</h2>"
                + "    <p style='margin:6px 0 0;color:#9CA3AF;font-size:13px;'>Hệ thống Đặt &amp; Quản lý Thuê xe Tự lái</p>"
                + "  </div>"
                + "  <div style='padding:32px;'>"
                + "    <p style='margin:0 0 12px;font-size:15px;'>Xin chào <strong>" + escapeHtml(fullName) + "</strong>,</p>"
                + "    <p style='margin:0 0 20px;font-size:14px;line-height:1.6;color:#52525B;'>"
                + "      Chúng tôi nhận được yêu cầu đặt lại mật khẩu cho tài khoản của bạn trên hệ thống <strong>aCRS</strong>. "
                + "      Vui lòng sử dụng mã xác thực OTP gồm 6 chữ số dưới đây để tiếp tục:"
                + "    </p>"
                + "    <div style='background:#EFF6FF;border:1.5px dashed #3B82F6;border-radius:10px;padding:20px;text-align:center;margin:24px 0;'>"
                + "      <span style='display:block;font-size:12px;text-transform:uppercase;color:#1D4ED8;font-weight:bold;margin-bottom:6px;'>Mã xác thực OTP của bạn</span>"
                + "      <span style='font-size:32px;font-weight:800;letter-spacing:8px;color:#1E40AF;font-family:monospace;'>" + otpCode + "</span>"
                + "    </div>"
                + "    <p style='margin:0 0 8px;font-size:13px;color:#71717A;'>"
                + "      • Mã OTP này có hiệu lực trong vòng <strong>10 phút</strong>.<br>"
                + "      • Tuyệt đối không chia sẻ mã này cho bất kỳ ai."
                + "    </p>"
                + "  </div>"
                + "  <div style='background:#FAFAFA;padding:16px 32px;border-top:1px solid #E4E4E7;font-size:12px;color:#A1A1AA;text-align:center;'>"
                + "    © 2026 aCRS Car Rental System. Nếu bạn không yêu cầu đặt lại mật khẩu, vui lòng bỏ qua email này."
                + "  </div>"
                + "</div>"
                + "</body></html>";
    }

    private static String escapeHtml(String input) {
        if (input == null) return "";
        return input.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;");
    }
}

