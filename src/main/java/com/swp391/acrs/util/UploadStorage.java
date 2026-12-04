package com.swp391.acrs.util;

import java.io.*;
import java.nio.file.*;
import java.util.*;

/**
 * Lưu ảnh upload ra thư mục ngoài webapp để không mất khi redeploy.
 * Khóa lưu trong database có dạng "handover/{bookingId}/{uuid}.jpg"; không bao giờ là đường dẫn tuyệt đối.
 * Thư mục gốc: system property / context param "acrs.uploadDir", mặc định ~/acrs-uploads.
 */
public class UploadStorage {
    public static final long MAX_IMAGE_BYTES = 5L * 1024 * 1024;
    private final Path root;

    public UploadStorage(String configuredRoot) {
        String dir = configuredRoot != null && !configuredRoot.isBlank() ? configuredRoot
                : System.getProperty("acrs.uploadDir", System.getProperty("user.home") + File.separator + "acrs-uploads");
        this.root = Paths.get(dir).toAbsolutePath().normalize();
    }

    /** Đọc tối đa 5 MB, chỉ nhận JPEG/PNG theo chữ ký file (không tin Content-Type của trình duyệt). */
    public String saveImage(InputStream in, String folder) throws IOException {
        byte[] data = in.readNBytes((int) MAX_IMAGE_BYTES + 1);
        if (data.length > MAX_IMAGE_BYTES) throw new IllegalArgumentException("Ảnh vượt quá 5 MB.");
        return save(data, folder);
    }

    public String save(byte[] data, String folder) throws IOException {
        String ext = extension(data);
        if (ext == null) throw new IllegalArgumentException("Chỉ nhận ảnh JPG hoặc PNG.");
        if (!folder.matches("[a-z]+/\\d+")) throw new IllegalArgumentException("Thư mục lưu không hợp lệ.");
        String key = folder + "/" + UUID.randomUUID() + ext;
        Path target = resolve(key);
        Files.createDirectories(target.getParent());
        Files.write(target, data, StandardOpenOption.CREATE_NEW);
        return key;
    }

    /** Trả về null nếu khóa không hợp lệ hoặc trỏ ra ngoài thư mục gốc. */
    public Path resolve(String key) {
        if (key == null || !key.matches("[a-z]+/\\d+/[0-9a-f-]{36}\\.(jpg|png)")) return null;
        Path path = root.resolve(key).normalize();
        return path.startsWith(root) ? path : null;
    }

    public void deleteQuietly(Collection<String> keys) {
        for (String key : keys) {
            Path path = resolve(key);
            try { if (path != null) Files.deleteIfExists(path); } catch (IOException ignored) { }
        }
    }

    static String extension(byte[] d) {
        if (d.length > 3 && (d[0] & 0xFF) == 0xFF && (d[1] & 0xFF) == 0xD8 && (d[2] & 0xFF) == 0xFF) return ".jpg";
        if (d.length > 8 && (d[0] & 0xFF) == 0x89 && d[1] == 'P' && d[2] == 'N' && d[3] == 'G') return ".png";
        return null;
    }
}
