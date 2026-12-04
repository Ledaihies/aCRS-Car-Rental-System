package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class TransactionPagesUITest {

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

    private void login(String email, String password) {
        driver.get(BASE_URL + "/login");
        driver.findElement(By.id("email")).sendKeys(email);
        driver.findElement(By.id("password")).sendKeys(password);
        driver.findElement(By.id("loginBtn")).click();
        
        try { Thread.sleep(2000); } catch (InterruptedException e) {}
    }

    @Test
    @Order(1)
    public void testMoTrangGiaoXe() {
        // Giao xe là chức năng của Staff
        login("staff1@carrental.vn", "123456");

        driver.get(BASE_URL + "/staff/handover");
        try { Thread.sleep(1500); } catch (InterruptedException e) {}

        // Kiểm tra xem có bị văng lỗi hay load được trang không
        // Trang Giao xe chuẩn phải có chữ "Bắt đầu từ một booking" hoặc "Thủ tục giao xe"
        String currentUrl = driver.getCurrentUrl();
        Assertions.assertTrue(currentUrl.contains("handover"), "Test Fail: Không mở được trang Giao xe.");
        System.out.println("✅ Đã mở thành công trang Giao xe!");
    }

    @Test
    @Order(2)
    public void testMoTrangTraXe() {
        // Trả xe là chức năng của Staff
        login("staff1@carrental.vn", "123456");

        driver.get(BASE_URL + "/staff/return-inspection");
        try { Thread.sleep(1500); } catch (InterruptedException e) {}

        String currentUrl = driver.getCurrentUrl();
        Assertions.assertTrue(currentUrl.contains("return-inspection"), "Test Fail: Không mở được trang Trả xe.");
        System.out.println("✅ Đã mở thành công trang Trả xe!");
    }

    @Test
    @Order(3)
    public void testMoTrangThanhToan() {
        // Thanh toán là chức năng của Customer
        login("nguyenvantest2@gmail.com", "Daihocfpt");

        // Giả lập hệ thống truyền dữ liệu từ trang Chi tiết xe sang trang Checkout qua Parameter
        // (Chú ý: Cần có xe ID = 1 trong Database của bạn, nếu không web sẽ báo lỗi)
        String checkoutUrl = BASE_URL + "/checkout?vehicleId=1&pickupDate=2024-12-01&returnDate=2024-12-03&rentalDays=2&rentalAmount=2000000&depositAmount=5000000&totalAmount=7000000";
        driver.get(checkoutUrl);
        
        try { Thread.sleep(1500); } catch (InterruptedException e) {}

        // Kiểm tra URL và xem trang có render form thanh toán VNPay không
        String currentUrl = driver.getCurrentUrl();
        Assertions.assertTrue(currentUrl.contains("checkout"), "Test Fail: Không mở được trang Thanh toán.");
        
        // Kiểm tra form nhập liệu
        boolean hasForm = driver.findElements(By.id("bookingForm")).size() > 0;
        Assertions.assertTrue(hasForm, "Test Fail: Load được trang nhưng không hiện Form Thanh Toán (Có thể do lỗi ID xe không tồn tại)");
        
        System.out.println("✅ Đã mở thành công trang Thanh toán (Checkout)!");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
