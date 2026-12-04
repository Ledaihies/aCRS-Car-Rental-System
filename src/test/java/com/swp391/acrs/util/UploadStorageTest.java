package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import java.io.ByteArrayInputStream;
import java.nio.file.*;
import java.util.List;
import static org.junit.jupiter.api.Assertions.*;

class UploadStorageTest {
    static final byte[] PNG={(byte)0x89,'P','N','G',0x0D,0x0A,0x1A,0x0A,0,0};
    static final byte[] JPG={(byte)0xFF,(byte)0xD8,(byte)0xFF,(byte)0xE0,0};

    @Test void savesImagesByContentSignature(@TempDir Path dir) throws Exception {
        UploadStorage storage=new UploadStorage(dir.toString());
        String png=storage.save(PNG,"handover/12"), jpg=storage.saveImage(new ByteArrayInputStream(JPG),"handover/12");
        assertTrue(png.startsWith("handover/12/") && png.endsWith(".png"));
        assertTrue(jpg.endsWith(".jpg"));
        assertTrue(Files.isRegularFile(storage.resolve(png)));
        storage.deleteQuietly(List.of(png,jpg));
        assertFalse(Files.exists(storage.resolve(png)));
    }
    @Test void rejectsNonImagesAndOversizedFiles(@TempDir Path dir) {
        UploadStorage storage=new UploadStorage(dir.toString());
        assertThrows(IllegalArgumentException.class,()->storage.save("<svg/>".getBytes(),"handover/1"));
        byte[] big=new byte[(int)UploadStorage.MAX_IMAGE_BYTES+1];System.arraycopy(JPG,0,big,0,JPG.length);
        assertThrows(IllegalArgumentException.class,()->storage.saveImage(new ByteArrayInputStream(big),"handover/1"));
    }
    @Test void refusesKeysOutsideStorage(@TempDir Path dir) {
        UploadStorage storage=new UploadStorage(dir.toString());
        assertNull(storage.resolve("../secret.jpg"));
        assertNull(storage.resolve("handover/1/../../x.jpg"));
        assertNull(storage.resolve("https://storage.carrental.vn/contracts/bk0001_contract.jpg"));
        assertThrows(IllegalArgumentException.class,()->storage.save(PNG,"../1"));
    }
}
