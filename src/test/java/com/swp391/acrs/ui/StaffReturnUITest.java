package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class StaffReturnUITest {

    private WebDriver driver;
    private final String BASE_URL = "http://localhost:8080";

    // MÃ BOOKING DÙNG ĐỂ TEST TRẢ XE (BẠN PHẢI SỬA LẠI MÃ NÀY)
    // Mã này phải là mã của một xe đang trong trạng thái "Đang thuê" (Rented)
    private final String TEST_BOOKING_CODE = "BK-12345"; 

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
        // Sửa lại thành tài khoản Staff của bạn
        driver.findElement(By.id("email")).sendKeys("staff1@carrental.vn");
        driver.findElement(By.id("password")).sendKeys("123456");
        driver.findElement(By.id("loginBtn")).click();
        
        try { Thread.sleep(2000); } catch (InterruptedException e) {}
        Assertions.assertFalse(driver.getCurrentUrl().endsWith("/login"), "Lỗi: Không đăng nhập được Staff");
    }

    @Test
    @Order(1)
    public void testTraCuuVaNghiemThuTraXe() {
        loginAsStaff();

        // 1. Vào trang Nghiệm thu trả xe
        driver.get(BASE_URL + "/staff/return-inspection");

        // 2. Nhập mã Booking cần trả
        WebElement txtSearch = driver.findElement(By.name("bookingCode"));
        txtSearch.clear();
        txtSearch.sendKeys(TEST_BOOKING_CODE);
        
        // Bấm nút Tải thông tin
        driver.findElement(By.xpath("//button[@type='submit' and contains(., 'Tải thông tin')]")).click();

        // Đợi load xong dữ liệu
        try { Thread.sleep(2000); } catch (InterruptedException e) {}

        // Kiểm tra xem có lấy được thông tin xe không (Nếu mã booking sai sẽ văng lỗi ở đây)
        boolean hasReturnForm = driver.findElements(By.id("returnInspectionForm")).size() > 0;
        
        if (!hasReturnForm) {
            Assertions.fail("Test Fail: Không tìm thấy form trả xe! (Có thể do mã BK-" + TEST_BOOKING_CODE + " không tồn tại hoặc xe chưa được Giao)");
        }

        // 3. Điền thông tin nghiệm thu
        // Cập nhật số ODO (ví dụ tăng thêm 50km)
        WebElement txtOdo = driver.findElement(By.id("returnOdo"));
        int currentOdo = Integer.parseInt(txtOdo.getAttribute("value"));
        txtOdo.clear();
        txtOdo.sendKeys(String.valueOf(currentOdo + 50));

        // Tích các checkbox nghiệm thu
        // (Nếu web của bạn có yêu cầu tick checkbox để submit thì thao tác ở đây)
        
        // Bấm nút Submit (Nghiệm thu)
        // Lưu ý: Cần tìm đúng ID hoặc XPath của nút Submit trong trang return của bạn
        // driver.findElement(By.xpath("//button[@form='returnInspectionForm']")).click();
        
        System.out.println("Đã tìm thấy form trả xe và điền thông số ODO thành công!");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
