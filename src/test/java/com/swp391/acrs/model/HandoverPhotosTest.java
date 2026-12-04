package com.swp391.acrs.model;

import org.junit.jupiter.api.Test;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

class HandoverPhotosTest {
    static Map<String,String> allAngles() {
        Map<String,String> m=new HashMap<>();
        for(String angle:HandoverPhotos.VEHICLE_ANGLES) m.put(angle,"handover/1/"+angle+".jpg");
        return m;
    }

    @Test void anglesMatchDatabaseConstraint() {
        assertEquals(List.of("Front","Rear","LeftSide","RightSide","Interior", "Undercarriage", "Engine"),HandoverPhotos.VEHICLE_ANGLES);
    }
    @Test void acceptsCompleteSet() {
        assertDoesNotThrow(()->new HandoverPhotos("c.jpg", "g.jpg", "d.jpg", "k.jpg", "s.png", allAngles()).validate());
    }
    @Test void requiresCitizenIdAndLicense() {
        for(String blank:Arrays.asList(null,"","   ")) {
            assertThrows(IllegalArgumentException.class,()->new HandoverPhotos(blank, "g.jpg", "d.jpg", "k.jpg", "s.png", allAngles()).validate());
            assertThrows(IllegalArgumentException.class,()->new HandoverPhotos("c.jpg", blank, "d.jpg", "k.jpg", "s.png", allAngles()).validate());
        }
    }
    @Test void requiresDepositReceiptSignedContract() {
        for(String blank:Arrays.asList(null,"","   ")) {
            assertThrows(IllegalArgumentException.class,()->new HandoverPhotos("c.jpg", "g.jpg", blank, "k.jpg", "s.png", allAngles()).validate());
            assertThrows(IllegalArgumentException.class,()->new HandoverPhotos("c.jpg", "g.jpg", "d.jpg", blank, "s.png", allAngles()).validate());
        }
        assertDoesNotThrow(()->new HandoverPhotos("c.jpg", "g.jpg", "d.jpg", "k.jpg", null, allAngles()).validate());
    }
    @Test void requiresEveryVehicleAngle() {
        for(String angle:HandoverPhotos.VEHICLE_ANGLES) {
            Map<String,String> m=allAngles(); m.put(angle," ");
            assertThrows(IllegalArgumentException.class,()->new HandoverPhotos("c.jpg", "g.jpg", "d.jpg", "k.jpg", "s.png", m).validate(),angle);
            m.remove(angle);
            assertThrows(IllegalArgumentException.class,()->new HandoverPhotos("c.jpg", "g.jpg", "d.jpg", "k.jpg", "s.png", m).validate(),angle);
        }
    }
    @Test void nullVehicleMapIsTreatedAsEmpty() {
        HandoverPhotos p=new HandoverPhotos("c.jpg", "g.jpg", "d.jpg", "k.jpg", "s.png", null);
        assertTrue(p.vehicleImages().isEmpty());
        assertThrows(IllegalArgumentException.class,p::validate);
    }
    @Test void vehicleImagesAreDefensivelyCopied() {
        Map<String,String> m=allAngles();
        HandoverPhotos p=new HandoverPhotos("c.jpg", "g.jpg", "d.jpg", "k.jpg", "s.png", m);
        m.clear();
        assertEquals(7,p.vehicleImages().size());
        assertThrows(UnsupportedOperationException.class,()->p.vehicleImages().put("Front","x"));
    }
}
