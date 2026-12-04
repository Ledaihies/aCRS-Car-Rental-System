package com.swp391.acrs.dao;

import org.junit.jupiter.api.Test;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** UC30-32: dữ liệu cho biên bản bàn giao in A4. */
class HandoverEvidenceDAOTest {
    private static Map<String,Object> img(String angle,String key) { return Map.of("PhotoAngle",angle,"ImageUrl",key); }

    @Test void printImagesKeepsFourExteriorAnglesInOrder() {
        HandoverEvidenceDAO.Evidence e=new HandoverEvidenceDAO.Evidence(Map.of(),null,List.of(
                img("Interior","handover/1/i.jpg"),img("RightSide","handover/1/r.jpg"),img("Front","handover/1/f.jpg"),
                img("Engine","handover/1/e.jpg"),img("Rear","handover/1/b.jpg"),img("LeftSide","handover/1/l.jpg")),null,List.of());
        assertEquals(List.of("Front","Rear","LeftSide","RightSide"),new ArrayList<>(e.printImages().keySet()));
        assertEquals("handover/1/f.jpg",e.printImages().get("Front"));
    }

    @Test void printImagesSkipsMissingAngles() {
        HandoverEvidenceDAO.Evidence e=new HandoverEvidenceDAO.Evidence(Map.of(),null,List.of(img("Front","handover/1/f.jpg"),img("Rear"," ")),null,List.of());
        assertEquals(Map.of("Front","handover/1/f.jpg"),e.printImages());
    }

    @Test void conditionTextDropsMachineHeader() {
        assertEquals("Ngoại thất: OK · Đèn/còi/gạt mưa: OK",
                HandoverEvidenceDAO.conditionText("PRECHECK/1|PASSED|2026-10-26T01:00:00Z\nNgoại thất: OK\r\nĐèn/còi/gạt mưa: OK"));
        assertEquals("Trầy nhẹ cửa trái",HandoverEvidenceDAO.conditionText(" Trầy nhẹ cửa trái "));
        assertEquals("",HandoverEvidenceDAO.conditionText("PRECHECK/1|PASSED|x"));
        assertNull(HandoverEvidenceDAO.conditionText(null));
    }
}
