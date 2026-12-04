package com.swp391.acrs.ui;

import org.junit.jupiter.api.*;
import org.openqa.selenium.*;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.Select;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class ManagerVehicleCrudUITest {

    private WebDriver driver;
    private WebDriverWait wait;
    private final String BASE_URL = "http://localhost:8080";
    
    // Lưu lại biển số xe vừa tạo để Edit và Delete có thể tìm thấy đúng nó
    private static String testLicensePlate; 

    @BeforeEach
    public void setUp() {
        ChromeOptions options = new ChromeOptions();
        // options.addArguments("--headless"); 
        driver = new ChromeDriver(options);
        driver.manage().window().maximize();
        driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(10));
        wait = new WebDriverWait(driver, Duration.ofSeconds(5));
    }

    private void loginAsManager() {
        driver.get(BASE_URL + "/login");
        driver.findElement(By.id("email")).sendKeys("manager@carrental.vn");
        driver.findElement(By.id("password")).sendKeys("123456");
        driver.findElement(By.id("loginBtn")).click();
        try { Thread.sleep(1500); } catch (InterruptedException e) {}
    }

    @Test
    @Order(1)
    public void testThemXeMoi() {
        loginAsManager();
        driver.get(BASE_URL + "/manager/vehicles");

        WebElement btnOpenAdd = driver.findElement(By.id("btnOpenAdd"));
        btnOpenAdd.click();
        wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("modalAdd")));

        // Điền các trường Required
        Select brandSelect = new Select(driver.findElement(By.id("addBrandId")));
        if(brandSelect.getOptions().size() > 1) {
             brandSelect.selectByIndex(1);
        }

        driver.findElement(By.id("addModelName")).sendKeys("Test Car 2026");
        
        WebElement txtYear = driver.findElement(By.id("addModelYear"));
        txtYear.clear();
        txtYear.sendKeys("2026");

        WebElement txtPriceDaily = driver.findElement(By.id("addPriceDaily"));
        txtPriceDaily.clear();
        txtPriceDaily.sendKeys("1500000"); 

        testLicensePlate = "30K-" + (10000 + (int)(Math.random() * 90000));
        driver.findElement(By.id("addLicensePlate")).sendKeys(testLicensePlate);
        
        driver.findElement(By.id("addColor")).sendKeys("Đen Bóng");

        WebElement formAdd = driver.findElement(By.id("formAdd"));
        formAdd.findElement(By.xpath(".//button[@type='submit']")).click();

        boolean success = wait.until(ExpectedConditions.urlContains("/manager/vehicles"));
        Assertions.assertTrue(success, "Lỗi thêm xe!");
        System.out.println("✅ Thêm xe mới thành công! Biển số: " + testLicensePlate);
    }

    @Test
    @Order(2)
    public void testSuaThongTinXe() {
        Assumptions.assumeTrue(testLicensePlate != null, "Phải chạy test Thêm xe trước để có biển số!");
        loginAsManager();
        driver.get(BASE_URL + "/manager/vehicles");

        // Tìm hàng (tr) có chứa biển số xe vừa thêm
        WebElement row = driver.findElement(By.xpath("//tr[contains(., '" + testLicensePlate + "')]"));
        
        // Bấm nút sửa trong hàng đó
        WebElement btnEdit = row.findElement(By.xpath(".//button[contains(@onclick, 'openEditModal')]"));
        btnEdit.click();
        
        wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("modalEdit")));
        
        // Sửa màu sắc
        WebElement editColor = driver.findElement(By.id("editColor"));
        editColor.clear();
        editColor.sendKeys("Trắng Ngọc Trai (Đã sửa)");
        
        // Cập nhật ODO
        WebElement editOdo = driver.findElement(By.id("editOdo"));
        editOdo.clear();
        editOdo.sendKeys("1500");

        WebElement formEdit = driver.findElement(By.id("formEdit"));
        formEdit.findElement(By.xpath(".//button[@type='submit']")).click();
        
        try { Thread.sleep(1500); } catch (InterruptedException e) {}
        Assertions.assertTrue(driver.getCurrentUrl().contains("/manager/vehicles"), "Lỗi sửa xe!");
        System.out.println("✅ Sửa thông tin xe thành công!");
    }

    @Test
    @Order(3)
    public void testXoaXe() {
        Assumptions.assumeTrue(testLicensePlate != null, "Phải chạy test Thêm xe trước để có biển số!");
        loginAsManager();
        driver.get(BASE_URL + "/manager/vehicles");

        WebElement row = driver.findElement(By.xpath("//tr[contains(., '" + testLicensePlate + "')]"));
        
        // Bấm nút xóa trong hàng đó
        WebElement formDelete = row.findElement(By.xpath(".//form[.//input[@value='delete']]"));
        WebElement btnDelete = formDelete.findElement(By.xpath(".//button[@type='submit']"));
        btnDelete.click();
        
        // Xác nhận popup Javascript Confirm
        Alert alert = wait.until(ExpectedConditions.alertIsPresent());
        alert.accept();
        
        try { Thread.sleep(1500); } catch (InterruptedException e) {}
        
        // Kiểm tra xem xe còn trên trang không
        boolean isDeleted = driver.findElements(By.xpath("//tr[contains(., '" + testLicensePlate + "')]")).isEmpty();
        Assertions.assertTrue(isDeleted, "Lỗi xóa xe: Xe vẫn còn trong danh sách!");
        System.out.println("✅ Xóa xe thành công!");
    }

    @AfterEach
    public void tearDown() {
        if (driver != null) {
            driver.quit();
        }
    }
}
