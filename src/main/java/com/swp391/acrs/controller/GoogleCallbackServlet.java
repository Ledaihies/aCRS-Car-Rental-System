package com.swp391.acrs.controller;

import com.swp391.acrs.dao.UserDAO;
import com.swp391.acrs.model.GoogleAccount;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.GoogleAuthConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * URL Mapping: /auth/google, /auth/google/callback
 * Chức năng: Đăng nhập bằng tài khoản Google (OAuth 2.0). Tiếp nhận Auth Code từ Google, lấy thông tin cá nhân và tạo tài khoản Customer nếu chưa tồn tại.
 * DAO & Tables: UserDAO -> Bảng Users (lưu GoogleId).
 */
@WebServlet(name = "GoogleCallbackServlet", value = "/oauth2/callback/google")
public class GoogleCallbackServlet extends HttpServlet {

    private UserDAO userDAO;
    private HttpClient httpClient;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        httpClient = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(10))
                .build();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html; charset=UTF-8");

        String error = req.getParameter("error");
        if (error != null && !error.isEmpty()) {
            req.setAttribute("errorMessage", "Đăng nhập Google đã bị hủy hoặc từ chối.");
            req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
            return;
        }

        String code = req.getParameter("code");
        if (code == null || code.trim().isEmpty()) {
            req.setAttribute("errorMessage", "Không nhận được mã xác thực (Authorization Code) từ Google.");
            req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
            return;
        }

        try {
            // 1. Đổi Authorization Code lấy Access Token từ Google
            String accessToken = exchangeCodeForAccessToken(req, code);
            if (accessToken == null || accessToken.isEmpty()) {
                req.setAttribute("errorMessage", "Không thể lấy Access Token từ Google.");
                req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
                return;
            }

            // 2. Gọi Google UserInfo API để lấy thông tin tài khoản người dùng
            GoogleAccount googleAccount = fetchGoogleUserInfo(accessToken);
            if (googleAccount == null || googleAccount.getEmail() == null) {
                req.setAttribute("errorMessage", "Không thể truy xuất thông tin tài khoản từ Google.");
                req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
                return;
            }

            // 3. Xử lý logic Cơ sở dữ liệu (Tạo mới hoặc Đăng nhập)
            User user = handleUserAuthentication(googleAccount);

            if (user == null) {
                req.setAttribute("errorMessage", "Lỗi tạo tài khoản từ Google. Vui lòng thử lại!");
                req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
                return;
            }

            // Kiểm tra trạng thái tài khoản
            if ("Locked".equalsIgnoreCase(user.getAccountStatus())) {
                req.setAttribute("errorMessage", "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.");
                req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
                return;
            }

            if ("Inactive".equalsIgnoreCase(user.getAccountStatus())) {
                req.setAttribute("errorMessage", "Tài khoản của bạn không còn hoạt động.");
                req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
                return;
            }

            // 4. Khởi tạo Session đăng nhập thành công
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            session.setAttribute("roleId", user.getRoleId());
            session.setAttribute("fullName", user.getFullName());
            if (googleAccount.getPicture() != null) {
                session.setAttribute("avatarUrl", googleAccount.getPicture());
            }
            session.setMaxInactiveInterval(30 * 24 * 60 * 60); // Duy trì 30 ngày cho Google Login

            // 5. Phân quyền chuyển hướng
            redirectByRole(req, user, resp);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMessage", "Đã xảy ra lỗi trong quá trình xử lý đăng nhập Google: " + e.getMessage());
            req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
        }
    }

    /**
     * Gửi POST request tới https://oauth2.googleapis.com/token để đổi code lấy Access Token
     */
    private String exchangeCodeForAccessToken(HttpServletRequest req, String code) throws Exception {
        String redirectUri = GoogleAuthConfig.getRedirectUri(req);

        String formParams = "code=" + URLEncoder.encode(code, StandardCharsets.UTF_8)
                + "&client_id=" + URLEncoder.encode(GoogleAuthConfig.GOOGLE_CLIENT_ID, StandardCharsets.UTF_8)
                + "&client_secret=" + URLEncoder.encode(GoogleAuthConfig.GOOGLE_CLIENT_SECRET, StandardCharsets.UTF_8)
                + "&redirect_uri=" + URLEncoder.encode(redirectUri, StandardCharsets.UTF_8)
                + "&grant_type=authorization_code";

        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(GoogleAuthConfig.GOOGLE_TOKEN_URL))
                .header("Content-Type", "application/x-www-form-urlencoded")
                .timeout(Duration.ofSeconds(15))
                .POST(HttpRequest.BodyPublishers.ofString(formParams))
                .build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

        if (response.statusCode() == 200) {
            return extractJsonString(response.body(), "access_token");
        } else {
            System.err.println("Lỗi đổi token từ Google (HTTP " + response.statusCode() + "): " + response.body());
        }
        return null;
    }

    /**
     * Gửi GET request tới https://www.googleapis.com/oauth2/v3/userinfo để lấy profile
     */
    private GoogleAccount fetchGoogleUserInfo(String accessToken) throws Exception {
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(GoogleAuthConfig.GOOGLE_USER_INFO_URL))
                .header("Authorization", "Bearer " + accessToken)
                .timeout(Duration.ofSeconds(15))
                .GET()
                .build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

        if (response.statusCode() == 200) {
            String body = response.body();
            GoogleAccount acc = new GoogleAccount();
            String id = extractJsonString(body, "sub");
            if (id == null) {
                id = extractJsonString(body, "id");
            }
            acc.setId(id);
            acc.setEmail(extractJsonString(body, "email"));
            acc.setName(extractJsonString(body, "name"));
            acc.setGivenName(extractJsonString(body, "given_name"));
            acc.setFamilyName(extractJsonString(body, "family_name"));
            acc.setPicture(extractJsonString(body, "picture"));
            acc.setEmailVerified(extractJsonBoolean(body, "email_verified"));
            return acc;
        } else {
            System.err.println("Lỗi lấy UserInfo từ Google (HTTP " + response.statusCode() + "): " + response.body());
        }
        return null;
    }

    /**
     * Xử lý User trong DB:
     * - Case 1: Đã tồn tại với GoogleId -> Đăng nhập
     * - Case 2: Đã tồn tại với Email -> Tự động liên kết GoogleId
     * - Case 3: Người dùng mới -> Đăng ký mới vào bảng Users
     */
    private User handleUserAuthentication(GoogleAccount googleAcc) {
        // 1. Kiểm tra theo GoogleId
        User user = userDAO.getUserByGoogleId(googleAcc.getId());
        if (user != null) {
            return user;
        }

        // 2. Kiểm tra theo Email
        user = userDAO.getUserByEmail(googleAcc.getEmail());
        if (user != null) {
            // Tự động liên kết tài khoản Google với tài khoản email đã có
            userDAO.linkGoogleAccount(user.getUserId(), googleAcc.getId());
            user.setGoogleId(googleAcc.getId());
            user.setEmailVerified(true);
            return user;
        }

        // 3. Người dùng mới hoàn toàn -> Đăng ký
        String displayName = googleAcc.getName();
        if (displayName == null || displayName.trim().isEmpty()) {
            displayName = googleAcc.getEmail().split("@")[0];
        }
        return userDAO.registerGoogleUser(displayName, googleAcc.getEmail(), googleAcc.getId());
    }

    /**
     * Phân quyền chuyển trang sau đăng nhập
     */
    private void redirectByRole(HttpServletRequest req, User user, HttpServletResponse resp) throws IOException {
        String ctx = req.getContextPath();
        switch (user.getRoleId()) {
            case 1 -> resp.sendRedirect(ctx + "/admin");
            case 2 -> resp.sendRedirect(ctx + "/manager/vehicles");
            case 3 -> resp.sendRedirect(ctx + "/staff");
            default -> resp.sendRedirect(ctx + "/home");
        }
    }

    // =========================================================================
    // HÀM TIỆN ÍCH PARSE JSON THUẦN (100% JAVA CHUẨN, KHÔNG CẦN FILE JAR NGOÀI)
    // =========================================================================

    private static String extractJsonString(String json, String key) {
        if (json == null) return null;
        Pattern pattern = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"((?:\\\\\"|[^\"])*)\"");
        Matcher matcher = pattern.matcher(json);
        if (matcher.find()) {
            return unescapeJson(matcher.group(1));
        }
        return null;
    }

    private static boolean extractJsonBoolean(String json, String key) {
        if (json == null) return false;
        Pattern pattern = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*(true|false)");
        Matcher matcher = pattern.matcher(json);
        if (matcher.find()) {
            return Boolean.parseBoolean(matcher.group(1));
        }
        return false;
    }

    private static String unescapeJson(String input) {
        if (input == null) return null;
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < input.length(); i++) {
            char c = input.charAt(i);
            if (c == '\\' && i + 1 < input.length()) {
                char next = input.charAt(i + 1);
                switch (next) {
                    case '"' -> { sb.append('"'); i++; }
                    case '\\' -> { sb.append('\\'); i++; }
                    case '/' -> { sb.append('/'); i++; }
                    case 'b' -> { sb.append('\b'); i++; }
                    case 'f' -> { sb.append('\f'); i++; }
                    case 'n' -> { sb.append('\n'); i++; }
                    case 'r' -> { sb.append('\r'); i++; }
                    case 't' -> { sb.append('\t'); i++; }
                    case 'u' -> {
                        if (i + 5 < input.length()) {
                            try {
                                String hex = input.substring(i + 2, i + 6);
                                sb.append((char) Integer.parseInt(hex, 16));
                                i += 5;
                            } catch (NumberFormatException e) {
                                sb.append(c);
                            }
                        } else {
                            sb.append(c);
                        }
                    }
                    default -> sb.append(c);
                }
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }
}
