package com.swp391.acrs.util;

import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.util.UUID;

public class FileUploadUtil {

    public static final long MAX_FILE_SIZE = 5 * 1024 * 1024;

    public static String saveFile(Part part, String realAppPath, String subFolder) throws IOException {
        if (part == null || part.getSize() == 0) {
            return null;
        }

        String submittedFileName = part.getSubmittedFileName();
        if (submittedFileName == null || submittedFileName.trim().isEmpty()) {
            return null;
        }

        String fileName = Paths.get(submittedFileName).getFileName().toString();
        String ext = "";
        int dotIndex = fileName.lastIndexOf('.');
        if (dotIndex >= 0) {
            ext = fileName.substring(dotIndex).toLowerCase();
        }

        String uniqueFileName = UUID.randomUUID().toString().substring(0, 8) + "_" + System.currentTimeMillis() + ext;

        String uploadDirPath = realAppPath + File.separator + "uploads" + File.separator + subFolder;
        File uploadDir = new File(uploadDirPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        String fullPath = uploadDirPath + File.separator + uniqueFileName;
        part.write(fullPath);

        return "uploads/" + subFolder + "/" + uniqueFileName;
    }
}
