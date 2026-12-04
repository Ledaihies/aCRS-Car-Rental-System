package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;
import javax.imageio.ImageIO;
import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.util.Base64;
import static org.junit.jupiter.api.Assertions.*;

/** UC30: chữ ký canvas phải là PNG thật, đúng kích thước và có nét vẽ. */
public class SignatureImageTest {
    /** Ảnh 600x200 nền trắng giống canvas trên form; signed=false là canvas trống. */
    public static String signedPng(boolean signed) { return png(600,200,signed); }

    static String png(int w,int h,boolean signed) {
        try {
            BufferedImage img=new BufferedImage(w,h,BufferedImage.TYPE_INT_ARGB);
            Graphics2D g=img.createGraphics();
            g.setColor(Color.WHITE); g.fillRect(0,0,w,h);
            if(signed) { g.setColor(Color.BLACK); g.setStroke(new BasicStroke(3)); g.drawLine(20,h/2,w-20,h/3); g.drawLine(40,20,60,h-20); }
            g.dispose();
            ByteArrayOutputStream out=new ByteArrayOutputStream();
            ImageIO.write(img,"png",out);
            return SignatureImage.PREFIX+Base64.getEncoder().encodeToString(out.toByteArray());
        } catch(Exception e) { throw new IllegalStateException(e); }
    }

    @Test void acceptsDrawnSignature() {
        byte[] png=SignatureImage.decode(signedPng(true));
        assertEquals(".png",UploadStorage.extension(png));
    }
    @Test void rejectsBlankCanvas() {
        assertThrows(IllegalArgumentException.class,()->SignatureImage.decode(signedPng(false)));
        assertThrows(IllegalArgumentException.class,()->SignatureImage.decode(null));
        assertThrows(IllegalArgumentException.class,()->SignatureImage.decode("  "));
    }
    @Test void rejectsNonPngOrMalformedData() {
        assertThrows(IllegalArgumentException.class,()->SignatureImage.decode("data:image/jpeg;base64,/9j/4AAQ"));
        assertThrows(IllegalArgumentException.class,()->SignatureImage.decode("data:image/png;base64,@@@"));
        String jpgAsPng=SignatureImage.PREFIX+Base64.getEncoder().encodeToString(new byte[]{(byte)0xFF,(byte)0xD8,(byte)0xFF,0,0,0,0,0,0,0});
        assertThrows(IllegalArgumentException.class,()->SignatureImage.decode(jpgAsPng));
    }
    @Test void rejectsWrongSizeOrOversizedPayload() {
        assertThrows(IllegalArgumentException.class,()->SignatureImage.decode(png(50,50,true)));
        assertThrows(IllegalArgumentException.class,()->SignatureImage.decode(SignatureImage.PREFIX+"A".repeat(SignatureImage.MAX_BYTES*2)));
    }
}
