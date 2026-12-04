package com.swp391.acrs.model;
import org.junit.jupiter.api.Test;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;
class PreHandoverChecklistTest {
 static Map<String,String> valid(){Map<String,String> v=new HashMap<>();for(String k:PreHandoverChecklist.ITEMS)v.put(k,"OK");v.put("odo","15000");v.put("fuel","0");v.put("decision","PASSED");v.put("confirmed","on");return v;}
 @Test void recordsPassedChecklistAndCreationMetadata(){var d=new PreHandoverChecklist(1,3);d.update(valid(),0);assertEquals("PASSED",d.validateCompletion(15000));assertTrue(d.exteriorText("PASSED").contains(d.getCreatedAt()));assertEquals(3,d.getStaffId());}
 @Test void allowsSavingIncompleteDraftButNotCompleting(){var d=new PreHandoverChecklist(1,3);d.update(Map.of("damage","Vết xước cũ"),0);assertThrows(IllegalArgumentException.class,()->d.validateCompletion(0));assertEquals("Vết xước cũ",d.getValues().get("damage"));}
 @Test void rejectsMissingCheckAndInconsistentPass(){for(String state:List.of("","ISSUE")){var d=new PreHandoverChecklist(1,3);var v=valid();v.put("tires",state);d.update(v,0);assertThrows(IllegalArgumentException.class,()->d.validateCompletion(0));}}
 @Test void failedResultNeedsReason(){var d=new PreHandoverChecklist(1,3);var v=valid();v.put("decision","FAILED");v.put("tires","ISSUE");d.update(v,0);assertThrows(IllegalArgumentException.class,()->d.validateCompletion(0));v.put("reason","Lốp nứt");d.update(v,1);assertEquals("FAILED",d.validateCompletion(0));}
 @Test void rejectsBackwardsOdoAndInvalidFuel(){for(String[] values:new String[][]{{"14999","50"},{"15000","101"},{"15000","-1"},{"abc","50"}}){var d=new PreHandoverChecklist(1,3);var v=valid();v.put("odo",values[0]);v.put("fuel",values[1]);d.update(v,0);assertThrows(IllegalArgumentException.class,()->d.validateCompletion(15000));}}
 @Test void damageRequiresDescription(){var d=new PreHandoverChecklist(1,3);var v=valid();v.put("zones","front,left");d.update(v,0);assertThrows(IllegalArgumentException.class,()->d.validateCompletion(0));v.put("damage","Xước cũ, đã đối chiếu");d.update(v,1);assertEquals("PASSED",d.validateCompletion(0));}
 @Test void blocksStaleTabsAndEditingCompletedDraft(){var d=new PreHandoverChecklist(1,3);d.update(valid(),0);assertThrows(IllegalArgumentException.class,()->d.update(Map.of(),0));assertEquals("15000",d.getValues().get("odo"));d.finish("PASSED");assertThrows(IllegalArgumentException.class,()->d.update(valid(),1));}
 @Test void rejectsOversizedAndUnknownValuesWithoutOverwritingDraft(){var d=new PreHandoverChecklist(1,3);d.update(valid(),0);for(var input:List.of(Map.of("reason","x".repeat(601)),Map.of("zones","unknown"),Map.of("tires","fake"))){assertThrows(IllegalArgumentException.class,()->d.update(input,1));assertEquals(1,d.getRevision());}}
 @Test void legacyReportsAreNotAssumedPassed(){assertEquals("RECORDED",PreHandoverChecklist.storedOutcome("Ngoại thất OK"));assertEquals("FAILED",PreHandoverChecklist.storedOutcome("PRECHECK/1|FAILED|2026"));}
}
