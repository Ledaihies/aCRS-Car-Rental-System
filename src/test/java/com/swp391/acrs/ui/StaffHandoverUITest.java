package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class StaffHandoverUITest {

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

    private void loginAsStaff() {
        driver.get(BASE_URL + "/login");
        driver.findElement(By.id("email")).sendKeys("staff1@carrental.vn");
        driver.findElement(By.id("password")).sendKeys("123456");
        driver.findElement(By.id("loginBtn")).click();
        
        try { Thread.sleep(2000); } catch (InterruptedException e) {}
        Assertions.assertFalse(driver.getCurrentUrl().endsWith("/login"), "Lỗi: Không đăng nhập được Staff");
    }

    @Test
    @Order(1)
    public void testThucHienGiaoXe() {
        loginAsStaff();

        // Vào trang Giao xe với mã Booking truyền trên URL
        // (Theo luồng thực tế của hệ thống, khi search ra đơn sẽ nhảy sang link này)
        driver.get(BASE_URL + "/staff/handover?bookingId=1"); // CẦN ĐỔI SỐ 1 THÀNH ID THẬT TRONG DB

        try { Thread.sleep(2000); } catch (InterruptedException e) {}

        // Kiểm tra xem có hiển thị form giao xe không
        boolean hasHandoverForm = driver.findElements(By.id("handoverForm")).size() > 0;
        
        if (!hasHandoverForm) {
            Assertions.fail("Test Fail: Không tìm thấy form Giao xe! (Có thể do Booking ID sai hoặc xe không đủ điều kiện giao)");
        }

        // Điền các trường bắt buộc để giao xe
        // 1. Check xác nhận CCCD
        driver.findElement(By.id("identityConfirmed")).click();
        
        // 2. Điền ODO hiện tại
        WebElement txtOdo = driver.findElement(By.name("odo"));
        txtOdo.sendKeys("5000"); // Nhập số km

        // 3. Tích các checkbox kiểm tra (c1 -> c8)
        driver.findElement(By.id("c1")).click();
        driver.findElement(By.id("c2")).click();
        driver.findElement(By.id("c3")).click();
        driver.findElement(By.id("c4")).click();
        driver.findElement(By.id("c5")).click();
        driver.findElement(By.id("c6")).click();
        driver.findElement(By.id("c7")).click();
        driver.findElement(By.id("c8")).click();

        // Nút Xác nhận giao xe sẽ sáng lên sau khi check hết
        WebElement btnSubmit = driver.findElement(By.id("handoverSubmit"));
        Assertions.assertTrue(btnSubmit.isEnabled(), "Test Fail: Nút Giao xe chưa được kích hoạt, có thể thiếu checkbox!");
        
        // btnSubmit.click(); // Mình khoan click thật để tránh hỏng dữ liệu của bạn, nếu muốn test thật bạn mở comment dòng này
        
        System.out.println("Kiểm tra form Giao xe thành công!");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
