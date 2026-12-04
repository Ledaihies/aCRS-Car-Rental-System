package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class LoginUITest {

    private WebDriver driver;
    // Đổi URL này nếu server Tomcat của bạn chạy port khác
    private final String BASE_URL = "http://localhost:8080";

    @BeforeEach
    public void setUp() {
        // Tùy chọn ẩn trình duyệt nếu không muốn nhìn thấy màn hình giật chớp
        ChromeOptions options = new ChromeOptions();
        // options.addArguments("--headless"); // Bỏ comment dòng này nếu muốn test ngầm
        
        driver = new ChromeDriver(options);
        driver.manage().window().maximize();
        driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(10));
    }

    @Test
    @Order(1)
    public void testLoginThanhCong() {
        driver.get(BASE_URL + "/login");

        // Dựa vào file login.jsp thật của bạn
        WebElement txtEmail = driver.findElement(By.id("email"));
        WebElement txtPassword = driver.findElement(By.id("password"));
        WebElement btnLogin = driver.findElement(By.id("loginBtn"));

        // Thay "admin@gmail.com" bằng email thật trong Database của bạn
        txtEmail.sendKeys("levantest@gmail.com");
        txtPassword.sendKeys("123456"); // Đảm bảo pass đúng nhé
        btnLogin.click();

        // Sau khi đăng nhập, web sẽ chuyển hướng
        // Chờ 2 giây để server xử lý
        try { Thread.sleep(2000); } catch (InterruptedException e) {}
        
        Assertions.assertFalse(driver.getCurrentUrl().endsWith("/login"), 
            "Test Fail: Đăng nhập thất bại (Vẫn kẹt ở trang login. Có thể sai pass hoặc email không tồn tại trong DB)");
    }

    @Test
    @Order(2)
    public void testLoginSaiMatKhau() {
        driver.get(BASE_URL + "/login");

        driver.findElement(By.id("email")).sendKeys("saiemail@gmail.com");
        driver.findElement(By.id("password")).sendKeys("mat_khau_sai");
        driver.findElement(By.id("loginBtn")).click();

        // Dựa vào id="error-alert" trong file login.jsp của bạn
        WebElement errorMsg = driver.findElement(By.id("error-alert"));
        Assertions.assertTrue(errorMsg.isDisplayed(), "Test Fail: Không hiện thông báo lỗi!");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
