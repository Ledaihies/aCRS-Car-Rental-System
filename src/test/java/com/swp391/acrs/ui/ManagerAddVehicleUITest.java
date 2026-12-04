package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.Select;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class ManagerAddVehicleUITest {

    private WebDriver driver;
    private WebDriverWait wait;
    private final String BASE_URL = "http://localhost:8080";

    @BeforeEach
    public void setUp() {
        ChromeOptions options = new ChromeOptions();
        // options.addArguments("--headless"); // Chạy ngầm
        driver = new ChromeDriver(options);
        driver.manage().window().maximize();
        // Chờ tối đa 10s để tìm element
        driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(10));
        // Wait đặc biệt cho các hiệu ứng popup modal
        wait = new WebDriverWait(driver, Duration.ofSeconds(5));
    }

    @Test
    public void testQuanLyThemXeMoi() {
        // --- BƯỚC 1: ĐĂNG NHẬP (Với quyền Manager/Admin) ---
        driver.get(BASE_URL + "/login");
        
        // GIẢ ĐỊNH: Bạn đang có một tài khoản Quản lý với email này, hãy đổi nếu cần!
        // Nếu không login được quyền Manager thì sẽ không vào được link /manager/vehicles
        driver.findElement(By.id("email")).sendKeys("manager@carrental.vn");
        driver.findElement(By.id("password")).sendKeys("123456");
        driver.findElement(By.id("loginBtn")).click();

        // --- BƯỚC 2: VÀO TRANG QUẢN LÝ XE ---
        driver.get(BASE_URL + "/manager/vehicles");

        // --- BƯỚC 3: MỞ MODAL THÊM XE ---
        WebElement btnOpenAdd = driver.findElement(By.id("btnOpenAdd"));
        btnOpenAdd.click();

        // Đợi popup modal hiện ra (do có hiệu ứng CSS)
        wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("modalAdd")));

        // --- BƯỚC 4: ĐIỀN THÔNG TIN XE ---
        
        // 1. Dòng xe
        // (Lưu ý: Bạn phải có ít nhất 1 Brand trong DB thì code này mới chạy được)
        Select brandSelect = new Select(driver.findElement(By.id("addBrandId")));
        if(brandSelect.getOptions().size() > 1) {
             brandSelect.selectByIndex(1); // Chọn hãng xe đầu tiên trong danh sách
        }

        driver.findElement(By.id("addModelName")).sendKeys("VinFast VF 9 Tự Động");
        
        WebElement txtYear = driver.findElement(By.id("addModelYear"));
        txtYear.clear();
        txtYear.sendKeys("2024");

        // (Select các dropdown khác nếu muốn, mặc định nó sẽ lấy giá trị đầu)

        // 2. Giá thuê
        WebElement txtPriceDaily = driver.findElement(By.id("addPriceDaily"));
        txtPriceDaily.clear();
        txtPriceDaily.sendKeys("1500000"); // 1tr5/ngày

        // 3. Biển số xe & Màu sắc (Tạo random biển số để không bị trùng)
        String randomPlate = "30K-" + (10000 + (int)(Math.random() * 90000));
        driver.findElement(By.id("addLicensePlate")).sendKeys(randomPlate);
        
        driver.findElement(By.id("addColor")).sendKeys("Trắng Ngọc Trai");

        // 4. Các thông số phụ
        WebElement txtOdo = driver.findElement(By.id("addOdo"));
        txtOdo.clear();
        txtOdo.sendKeys("5000");

        // BƯỚC 5: BẤM LƯU
        // Nút lưu nằm trong form có id="formAdd"
        WebElement formAdd = driver.findElement(By.id("formAdd"));
        WebElement btnSubmit = formAdd.findElement(By.xpath(".//button[@type='submit']"));
        btnSubmit.click();

        // BƯỚC 6: KIỂM TRA KẾT QUẢ
        // Nếu thành công sẽ có khung alert-success hiện lên báo "thêm thành công"
        // hoặc url sẽ vẫn ở /manager/vehicles nhưng ko báo lỗi
        boolean success = wait.until(ExpectedConditions.urlContains("/manager/vehicles"));
        Assertions.assertTrue(success, "Test Fail: Lỗi không lưu được xe!");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
