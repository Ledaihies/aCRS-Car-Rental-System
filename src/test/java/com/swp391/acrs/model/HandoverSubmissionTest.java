package com.swp391.acrs.model;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class HandoverSubmissionTest {
    static HandoverSubmission of(int odo,int fuel,boolean ext,boolean intr,boolean lights,boolean tires,
                                 boolean docs,boolean keys,String notes) {
        return new HandoverSubmission(1,3,2,odo,fuel,ext,intr,lights,tires,docs,keys,notes);
    }
    static HandoverSubmission complete() { return of(15000,100,true,true,true,true,true,true,"ok"); }

    @Test void acceptsCompleteSubmission() {
        assertDoesNotThrow(()->complete().validate());
        assertDoesNotThrow(()->of(0,0,true,true,true,true,true,true,null).validate());
    }
    @Test void rejectsFailedConditionChecks() {
        assertThrows(IllegalArgumentException.class,()->of(15000,100,false,true,true,true,true,true,"").validate());
        assertThrows(IllegalArgumentException.class,()->of(15000,100,true,true,true,false,true,true,"").validate());
    }
    @Test void rejectsWhenNotHandedOver() {
        assertThrows(IllegalArgumentException.class,()->of(15000,100,true,true,true,true,false,true,"").validate());
        assertThrows(IllegalArgumentException.class,()->of(15000,100,true,true,true,true,true,false,"").validate());
    }
    @Test void rejectsInvalidReadings() {
        assertThrows(IllegalArgumentException.class,()->of(-1,100,true,true,true,true,true,true,"").validate());
        assertThrows(IllegalArgumentException.class,()->of(15000,101,true,true,true,true,true,true,"").validate());
        assertThrows(IllegalArgumentException.class,()->of(15000,-1,true,true,true,true,true,true,"").validate());
    }
    @Test void rejectsBadIdsAndLongNotes() {
        assertThrows(IllegalArgumentException.class,()->new HandoverSubmission(0,3,2,1,50,true,true,true,true,true,true,"").validate());
        assertThrows(IllegalArgumentException.class,()->new HandoverSubmission(1,3,0,1,50,true,true,true,true,true,true,"").validate());
        assertThrows(IllegalArgumentException.class,()->of(15000,100,true,true,true,true,true,true,"x".repeat(1001)).validate());
    }
    @Test void exteriorTextKeepsPassedFormat() {
        assertTrue(complete().exteriorText().startsWith("PRECHECK/1|PASSED|"));
    }
}
