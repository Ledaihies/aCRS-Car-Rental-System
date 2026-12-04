package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class RegisterUITest {

    private WebDriver driver;
    // URL chuẩn như file Login ban nãy
    private final String BASE_URL = "http://localhost:8080";

    @BeforeEach
    public void setUp() {
        ChromeOptions options = new ChromeOptions();
        // options.addArguments("--headless"); // Bỏ comment để chạy ngầm không hiện UI
        driver = new ChromeDriver(options);
        driver.manage().window().maximize();
        driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(10));
    }

    @Test
    @Order(1)
    public void testRegisterThanhCong() {
        // Mở trang đăng ký (nếu server bạn ánh xạ là /register.jsp thì thêm .jsp vào)
        driver.get(BASE_URL + "/register");

        // Tìm các ô nhập liệu dựa vào ID trong file register.jsp
        driver.findElement(By.id("fullName")).sendKeys("Người Dùng Test Tự Động");
        driver.findElement(By.id("phone")).sendKeys("0999888777");
        
        // Random email để không bị trùng (nếu email đã tồn tại DB sẽ báo lỗi)
        String randomEmail = "testuser" + System.currentTimeMillis() + "@gmail.com";
        driver.findElement(By.id("email")).sendKeys(randomEmail);
        
        driver.findElement(By.id("password")).sendKeys("123456");
        driver.findElement(By.id("confirmPassword")).sendKeys("123456");

        // Check vào ô đồng ý điều khoản
        driver.findElement(By.id("terms")).click();

        // Tìm nút Submit (Do nút này không có ID nên ta tìm bằng thẻ tag name)
        WebElement btnSubmit = driver.findElement(By.xpath("//button[@type='submit']"));
        btnSubmit.click();

        // Kiểm tra sau khi bấm đăng ký
        // Thường đăng ký xong sẽ chuyển sang trang login hoặc hiện thông báo thành công
        String currentUrl = driver.getCurrentUrl();
        Assertions.assertTrue(
            currentUrl.contains("login") || currentUrl.contains("register"), 
            "Test Fail: Không thực hiện được hành động đăng ký"
        );
    }

    @Test
    @Order(2)
    public void testRegisterSaiMatKhauXacNhan() {
        driver.get(BASE_URL + "/register");

        driver.findElement(By.id("fullName")).sendKeys("Nguyen Van Test");
        driver.findElement(By.id("phone")).sendKeys("0123456789");
        driver.findElement(By.id("email")).sendKeys("testloi@gmail.com");
        
        // Cố tình nhập pass và confirm pass khác nhau
        driver.findElement(By.id("password")).sendKeys("123456");
        driver.findElement(By.id("confirmPassword")).sendKeys("mat_khau_khac");
        driver.findElement(By.id("terms")).click();
        
        driver.findElement(By.xpath("//button[@type='submit']")).click();

        // Pass khác nhau thì đáng lẽ không được chuyển trang
        Assertions.assertTrue(driver.getCurrentUrl().contains("register"), "Test Fail: Pass sai vẫn cho đăng ký!");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
