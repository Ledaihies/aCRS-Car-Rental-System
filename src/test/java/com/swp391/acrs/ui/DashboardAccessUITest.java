package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class DashboardAccessUITest {

    private WebDriver driver;
    private final String BASE_URL = "http://localhost:8080";

    @BeforeEach
    public void setUp() {
        ChromeOptions options = new ChromeOptions();
        // options.addArguments("--headless");
        driver = new ChromeDriver(options);
        driver.manage().window().maximize();
        driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(10));
    }

    // Hàm tiện ích đăng nhập
    private void login(String email, String password) {
        driver.get(BASE_URL + "/login");
        driver.findElement(By.id("email")).sendKeys(email);
        driver.findElement(By.id("password")).sendKeys(password);
        driver.findElement(By.id("loginBtn")).click();
        
        try { Thread.sleep(2000); } catch (InterruptedException e) {}
        Assertions.assertFalse(driver.getCurrentUrl().endsWith("/login"), "Lỗi: Đăng nhập thất bại cho " + email);
    }

    @Test
    @Order(1)
    public void testTruyCapStaffDashboard() {
        // 1. Thay email và pass bằng tài khoản có Role = STAFF
        login("staff1@carrental.vn", "123456");

        // 2. Mở dashboard của Staff
        driver.get(BASE_URL + "/staff-dashboard");
        try { Thread.sleep(1500); } catch (InterruptedException e) {}

        // 3. Kiểm tra xem có bị đá ra hay văng lỗi 403 không
        String currentUrl = driver.getCurrentUrl();
        Assertions.assertTrue(currentUrl.contains("/staff-dashboard"), "Test Fail: Không vào được trang Staff Dashboard. URL hiện tại: " + currentUrl);
        
        System.out.println("Truy cập Staff Dashboard thành công!");
    }

    @Test
    @Order(2)
    public void testTruyCapManagerDashboard() {
        // 1. Thay email và pass bằng tài khoản có Role = MANAGER
        login("manager@carrental.vn", "123456");

        // 2. Mở dashboard của Manager
        driver.get(BASE_URL + "/manager/dashboard");
        try { Thread.sleep(1500); } catch (InterruptedException e) {}

        // 3. Kiểm tra xem có đúng url không
        String currentUrl = driver.getCurrentUrl();
        Assertions.assertTrue(currentUrl.contains("/manager/dashboard"), "Test Fail: Không vào được trang Manager Dashboard. URL hiện tại: " + currentUrl);
        
        System.out.println("Truy cập Manager Dashboard thành công!");
    }

    @Test
    @Order(3)
    public void testTruyCapAdminDashboard() {
        // 1. Thay email và pass bằng tài khoản có Role = ADMIN
        login("admin@carrental.vn", "123456" +
                "");

        // 2. Mở dashboard của Admin
        driver.get(BASE_URL + "/admin");
        try { Thread.sleep(1500); } catch (InterruptedException e) {}

        // 3. Kiểm tra xem có đúng url không
        String currentUrl = driver.getCurrentUrl();
        Assertions.assertTrue(currentUrl.contains("/admin"), "Test Fail: Không vào được trang Admin Dashboard. URL hiện tại: " + currentUrl);
        
        System.out.println("Truy cập Admin Dashboard thành công!");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
