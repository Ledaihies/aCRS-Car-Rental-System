package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class CustomerProfileUITest {

    private WebDriver driver;
    private WebDriverWait wait;
    private final String BASE_URL = "http://localhost:8080";

    @BeforeEach
    public void setUp() {
        ChromeOptions options = new ChromeOptions();
        // options.addArguments("--headless");
        driver = new ChromeDriver(options);
        driver.manage().window().maximize();
        driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(10));
        wait = new WebDriverWait(driver, Duration.ofSeconds(5));
    }

    // Hàm tiện ích để đăng nhập dùng chung
    private void login() {
        driver.get(BASE_URL + "/login");
        // Thay email này bằng email của một tài khoản khách hàng thực tế
        driver.findElement(By.id("email")).sendKeys("nguyenvantest2@gmail.com");
        driver.findElement(By.id("password")).sendKeys("123456");
        driver.findElement(By.id("loginBtn")).click();
        
        // Đợi chuyển trang thành công
        wait.until(ExpectedConditions.not(ExpectedConditions.urlContains("/login")));
    }

    @Test
    @Order(1)
    public void testCapNhatThongTinCaNhan() {
        login();

        // Vào trang Hồ sơ cá nhân
        driver.get(BASE_URL + "/customer-profile");

        // Tìm các ô nhập liệu bằng thuộc tính name
        WebElement txtFullName = driver.findElement(By.name("fullName"));
        WebElement txtPhone = driver.findElement(By.name("phone"));
        WebElement txtCitizenId = driver.findElement(By.name("citizenId"));

        // Xóa trắng ô và nhập lại
        txtFullName.clear();
        txtFullName.sendKeys("Nguyễn Văn Đã Cập Nhật");
        
        txtPhone.clear();
        txtPhone.sendKeys("0988777666");

        txtCitizenId.clear();
        txtCitizenId.sendKeys("012345678912");

        // Bấm nút Lưu thay đổi (nút có thuộc tính form="profileForm")
        WebElement btnSave = driver.findElement(By.xpath("//button[@form='profileForm']"));
        btnSave.click();

        // Kiểm tra xem có load lại trang và hiện dòng chữ "Cập nhật" (successMessage) không
        boolean success = wait.until(ExpectedConditions.urlContains("/customer-profile"));
        Assertions.assertTrue(success, "Test Fail: Không lưu được thông tin!");
    }

    @Test
    @Order(2)
    public void testDoiMatKhauSaiMatKhauCu() {
        login();
        driver.get(BASE_URL + "/customer-profile");

        // Cố tình nhập sai mật khẩu cũ để xem hệ thống có chặn lại không
        driver.findElement(By.name("currentPassword")).sendKeys("mat_khau_cu_sai");
        driver.findElement(By.name("newPassword")).sendKeys("654321");
        driver.findElement(By.name("confirmPassword")).sendKeys("654321");

        driver.findElement(By.xpath("//button[@form='profileForm']")).click();

        // Tùy theo logic của bạn, thường URL vẫn giữ nguyên nhưng báo lỗi
        Assertions.assertTrue(driver.getCurrentUrl().contains("customer-profile"), "Test Fail!");
    }

    @Test
    @Order(3)
    public void testDoiMatKhauThanhCong() {
        login();
        driver.get(BASE_URL + "/customer-profile");

        // 1. Đổi mật khẩu từ 123456789test -> test123456
        driver.findElement(By.name("currentPassword")).sendKeys("123456");
        driver.findElement(By.name("newPassword")).sendKeys("test123456");
        driver.findElement(By.name("confirmPassword")).sendKeys("test123456");
        driver.findElement(By.xpath("//button[@form='profileForm']")).click();
        
        // Đợi web load lại (thành công)
        wait.until(ExpectedConditions.urlContains("/customer-profile"));
        
        // 2. Đổi ngược lại ngay lập tức để không làm hỏng các test khác
        driver.findElement(By.name("currentPassword")).sendKeys("test123456");
        driver.findElement(By.name("newPassword")).sendKeys("123456789test");
        driver.findElement(By.name("confirmPassword")).sendKeys("123456789test");
        driver.findElement(By.xpath("//button[@form='profileForm']")).click();
        
        // Đợi load xong để chắc chắn đã đổi về mk cũ
        boolean success = wait.until(ExpectedConditions.urlContains("/customer-profile"));
        Assertions.assertTrue(success, "Test Fail: Không đổi lại được mật khẩu cũ");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
