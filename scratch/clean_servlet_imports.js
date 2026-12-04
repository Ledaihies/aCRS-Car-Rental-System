const fs = require('fs');

const servletPath = 'src/main/java/com/swp391/acrs/controller/VehicleMaintenanceServlet.java';
let content = fs.readFileSync(servletPath, 'utf8');

let norm = content.replace(/\r\n/g, '\n');

norm = norm.replace("import com.swp391.acrs.util.FileUploadUtil;\n", "");
norm = norm.replace("import jakarta.servlet.annotation.MultipartConfig;\n", "");
norm = norm.replace("import jakarta.servlet.http.Part;\n", "");
norm = norm.replace("@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 10 * 1024 * 1024, maxRequestSize = 20 * 1024 * 1024)\n", "");

const updated = norm.replace(/\r?\n/g, '\r\n');
fs.writeFileSync(servletPath, updated, 'utf8');
console.log('Cleaned up VehicleMaintenanceServlet.java');
