package com.swp391.acrs.util;

import jakarta.servlet.http.HttpServletRequest;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * Cấu hình và tiện ích cho Google OAuth 2.0 (aCRS)
 */
public class GoogleAuthConfig {

    public static final String GOOGLE_CLIENT_ID = System.getenv("ACRS_GOOGLE_CLIENT_ID") != null
            ? System.getenv("ACRS_GOOGLE_CLIENT_ID")
            : "YOUR_GOOGLE_CLIENT_ID";
    public static final String GOOGLE_CLIENT_SECRET = System.getenv("ACRS_GOOGLE_CLIENT_SECRET") != null
            ? System.getenv("ACRS_GOOGLE_CLIENT_SECRET")
            : "YOUR_GOOGLE_CLIENT_SECRET";

    // URL các endpoint của Google OAuth
    public static final String GOOGLE_AUTH_URL = "https://accounts.google.com/o/oauth2/v2/auth";
    public static final String GOOGLE_TOKEN_URL = "https://oauth2.googleapis.com/token";
    public static final String GOOGLE_USER_INFO_URL = "https://www.googleapis.com/oauth2/v3/userinfo";

    // Scope yêu cầu quyền: openid, email, profile
    public static final String GOOGLE_SCOPE = "openid email profile";

    /**
     * Kiểm tra xem đã cấu hình Google OAuth credentials qua biến môi trường hay chưa.
     */
    public static boolean isConfigured() {
        return GOOGLE_CLIENT_ID != null
                && !GOOGLE_CLIENT_ID.isBlank()
                && !GOOGLE_CLIENT_ID.equals("YOUR_GOOGLE_CLIENT_ID")
                && GOOGLE_CLIENT_SECRET != null
                && !GOOGLE_CLIENT_SECRET.isBlank()
                && !GOOGLE_CLIENT_SECRET.equals("YOUR_GOOGLE_CLIENT_SECRET");
    }

    /**
     * Xác định URL redirect động dựa theo request hiện tại
     * (Hỗ trợ cả khi deploy dạng /aCRS_war_exploded lẫn root context /)
     */
    public static String getRedirectUri(HttpServletRequest request) {
        String scheme = request.getScheme();             // http
        String serverName = request.getServerName();     // localhost
        int serverPort = request.getServerPort();        // 8080
        String contextPath = request.getContextPath();   // /aCRS_war_exploded hoặc ""

        StringBuilder url = new StringBuilder();
        url.append(scheme).append("://").append(serverName);

        if ((scheme.equals("http") && serverPort != 80) || (scheme.equals("https") && serverPort != 443)) {
            url.append(":").append(serverPort);
        }

        url.append(contextPath).append("/oauth2/callback/google");
        return url.toString();
    }

    /**
     * Tạo đường link chuyển hướng người dùng đến màn hình đăng nhập Google
     */
    public static String buildGoogleAuthUrl(HttpServletRequest request, String state) {
        String redirectUri = getRedirectUri(request);
        return GOOGLE_AUTH_URL + "?"
                + "client_id=" + URLEncoder.encode(GOOGLE_CLIENT_ID, StandardCharsets.UTF_8)
                + "&redirect_uri=" + URLEncoder.encode(redirectUri, StandardCharsets.UTF_8)
                + "&response_type=code"
                + "&scope=" + URLEncoder.encode(GOOGLE_SCOPE, StandardCharsets.UTF_8)
                + "&state=" + URLEncoder.encode(state != null ? state : "", StandardCharsets.UTF_8)
                + "&prompt=select_account";
    }
}
