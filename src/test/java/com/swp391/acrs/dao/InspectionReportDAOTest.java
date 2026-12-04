package com.swp391.acrs.dao;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
class InspectionReportDAOTest {
 @Test void acceptsBoundaryReadings() {
  assertDoesNotThrow(()->InspectionReportDAO.validateReadings(1,2,0,0,""));
  assertDoesNotThrow(()->InspectionReportDAO.validateReadings(1,2,100,100,"x".repeat(1000)));
 }
 @Test void rejectsInvalidReadingsAndIds() {
  for(int[] v:new int[][]{{0,2,0,0},{1,-1,0,0},{1,2,-1,0},{1,2,0,-1},{1,2,0,101}})
   assertThrows(IllegalArgumentException.class,()->InspectionReportDAO.validateReadings(v[0],v[1],v[2],v[3],""));
 }
 @Test void rejectsOversizedNotes() {
  assertThrows(IllegalArgumentException.class,()->InspectionReportDAO.validateReadings(1,2,0,0,"x".repeat(1001)));
 }
}
