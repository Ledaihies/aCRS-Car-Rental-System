package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class VehicleSearchUITest {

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

    @Test
    @Order(1)
    public void testTimKiemXeTheoTuKhoa() {
        // 1. Mở trang Danh sách xe
        driver.get(BASE_URL + "/vehicles");

        // 2. Tìm ô nhập từ khóa tìm kiếm (dựa vào name="keyword")
        WebElement txtKeyword = driver.findElement(By.name("keyword"));
        txtKeyword.sendKeys("Honda"); // Test thử tìm chữ Honda (bạn có thể đổi thành Toyota, Mazda...)

        // 3. Bấm nút Submit form lọc
        WebElement btnFilter = driver.findElement(By.xpath("//button[@type='submit' and contains(text(), 'Áp dụng bộ lọc')]"));
        btnFilter.click();

        // 4. Kiểm tra URL có chứa tham số keyword=Honda hay không
        Assertions.assertTrue(driver.getCurrentUrl().contains("keyword=Honda"), "Test Fail: Không tìm thấy tham số trên URL");
    }

    @Test
    @Order(2)
    public void testClickXemChiTietXe() {
        driver.get(BASE_URL + "/vehicles");

        // Tìm nút "Chi tiết" đầu tiên trên màn hình danh sách xe
        // Ở file jsp: <a href=".../vehicle-detail?id=..." class="btn btn-outline">Chi tiết</a>
        java.util.List<WebElement> detailButtons = driver.findElements(By.xpath("//a[contains(@href, 'vehicle-detail')]"));
        
        if(detailButtons.size() > 0) {
            // Nếu có xe, click vào nút "Chi tiết" của xe đầu tiên
            detailButtons.get(0).click();
            
            // Kiểm tra xem đã chuyển hướng sang trang chi tiết chưa
            Assertions.assertTrue(driver.getCurrentUrl().contains("vehicle-detail"), "Test Fail: Không chuyển sang trang Chi Tiết Xe được");
        } else {
            System.out.println("Không có xe nào trên lưới để test click.");
        }
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
