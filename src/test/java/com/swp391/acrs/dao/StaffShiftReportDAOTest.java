package com.swp391.acrs.dao;

import com.swp391.acrs.model.ShiftWindow;
import org.junit.jupiter.api.Test;
import java.lang.reflect.Proxy;
import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** Báo cáo ca cá nhân: chỉ lấy việc của chính staff trong khung giờ ca; nộp một lần mỗi ca; Manager duyệt / yêu cầu bổ sung. */
class StaffShiftReportDAOTest {
    final Map<String,List<Object>> bound=new LinkedHashMap<>();
    final List<String> writes=new ArrayList<>();
    String existingStatus; int updateRows=1; boolean committed, rolledBack, lotTableMissing;

    StaffShiftReportDAO dao() {
        return new StaffShiftReportDAO() { @Override public Connection getConnection() {
            return (Connection)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{Connection.class},(p,m,a)-> switch(m.getName()) {
                case "prepareStatement" -> statement(((String)a[0]).strip());
                case "commit" -> { committed=true; yield null; }
                case "rollback" -> { rolledBack=true; yield null; }
                default -> null;
            });
        } };
    }
    PreparedStatement statement(String sql) {
        List<Object> args=new ArrayList<>(); bound.put(sql,args);
        return (PreparedStatement)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{PreparedStatement.class},(p,m,a)-> {
            if(m.getName().startsWith("set")&&!m.getName().equals("setQueryTimeout")) args.add(a[1]);
            if(m.getName().equals("executeUpdate")) { writes.add(sql); return updateRows; }
            if(m.getName().equals("executeQuery")) {
                if(lotTableMissing&&sql.contains("DailyLotInspections")) throw new SQLException("Invalid object name","42S02",208);
                boolean statusRow=sql.startsWith("SELECT Status FROM StaffShiftReports")&&existingStatus!=null;
                int[] i={0};
                return (ResultSet)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSet.class},(x,y,z)-> switch(y.getName()) {
                    case "next" -> statusRow&&i[0]++==0;
                    case "getString" -> existingStatus;
                    case "getMetaData" -> Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSetMetaData.class},(q,w,e)->0);
                    default -> null;
                });
            }
            return null;
        });
    }
    String sql(String marker) { return bound.keySet().stream().filter(s->s.contains(marker)).findFirst().orElseThrow(); }

    static final ShiftWindow NIGHT=new ShiftWindow(LocalDate.of(2026,10,26),3);
    static final Timestamp START=Timestamp.valueOf("2026-10-26 22:00:00"), END=Timestamp.valueOf("2026-10-27 06:00:00");

    // ---- hoạt động trong ca ----
    @Test void everyActivityIsFilteredByThisStaffAndShiftWindow() throws Exception {
        dao().activity(7,NIGHT);
        assertEquals(7,bound.size());
        assertEquals(List.of(7,"PreHandover",START,END),bound.get(sql("b.ActualPickupDateTime IS NOT NULL")));
        assertEquals(List.of(7,"Return",START,END),bound.get(bound.keySet().stream().filter(s->s.startsWith("SELECT i.InspectionId")&&!s.contains("ActualPickupDateTime IS NOT NULL")).findFirst().orElseThrow()));
        assertEquals(List.of(START,END,7,7),bound.get(sql("FROM PaymentTransactions p")));
        assertEquals(List.of(7,START,END),bound.get(sql("ds.ProcessedByStaffId = ?")));
        assertEquals(List.of(7,START,END),bound.get(sql("c.RecordedByStaffId = ?")));
        assertEquals(List.of(7,START,END),bound.get(sql("d.StaffId = ?")));
        assertEquals(List.of(7,START,END),bound.get(sql("a.UserId = ?")));
    }
    @Test void moneyIsTiedToBookingsThisStaffHandledAndSkipsAutoDeductionRows() throws Exception {
        dao().activity(7,NIGHT);
        String pay=sql("FROM PaymentTransactions p");
        assertTrue(pay.contains("TransactionStatus = 'Success'"));
        assertTrue(pay.contains("NOT LIKE 'DED[_]%'")); // dòng khấu trừ cọc tự sinh không phải tiền thu
        assertTrue(pay.contains("i.StaffId = ? AND i.InspectionType = 'PreHandover'"));
        assertTrue(pay.contains("i.StaffId = ? AND i.InspectionType = 'Return'"));
    }
    @Test void missingLotInspectionTableCountsAsNoLotChecks() throws Exception {
        lotTableMissing=true;
        assertTrue(dao().activity(7,NIGHT).lotChecks().isEmpty());
    }
    @Test void activityTotals() {
        List<Map<String,Object>> one=List.of(Map.of("Amount",new BigDecimal("500000")));
        StaffShiftReportDAO.Activity a=new StaffShiftReportDAO.Activity(List.of(Map.of()),List.of(),
                List.of(Map.of("Amount",new BigDecimal("500000")),Map.of("Amount",new BigDecimal("200000"))),
                List.of(Map.of("RefundAmount",new BigDecimal("300000"))),one,List.of(Map.of()),List.of(Map.of(),Map.of()));
        assertEquals(1,a.handoverCount()); assertEquals(0,a.returnCount());
        assertEquals(new BigDecimal("700000"),a.collectedTotal()); assertEquals(new BigDecimal("300000"),a.refundTotal());
        assertEquals(new BigDecimal("500000"),a.chargeTotal());
        assertEquals(8,a.total());
        assertEquals(0,StaffShiftReportDAO.Activity.empty().total());
    }

    // ---- nộp ----
    static StaffShiftReportDAO.Activity sample() {
        return new StaffShiftReportDAO.Activity(List.of(Map.of(),Map.of()),List.of(Map.of()),List.of(Map.of("Amount",new BigDecimal("900000"))),
                List.of(),List.of(),List.of(),List.of());
    }
    @Test void firstSubmitInsertsSnapshotOfSystemNumbers() throws Exception {
        dao().submit(7,NIGHT,sample(),"  Đã nộp két 900k  ",START);
        assertTrue(committed);
        String insert=sql("INSERT INTO StaffShiftReports");
        assertEquals(List.of(2,1,new BigDecimal("900000"),BigDecimal.ZERO,4,"Đã nộp két 900k",START,7,java.sql.Date.valueOf("2026-10-26"),3),bound.get(insert));
    }
    @Test void resubmitAfterRevisionUpdatesSameRow() throws Exception {
        existingStatus="NeedsRevision";
        dao().submit(7,NIGHT,sample(),null,START);
        assertTrue(committed);
        assertTrue(writes.get(0).startsWith("UPDATE StaffShiftReports"));
        assertTrue(writes.get(0).contains("AND Status = N'NeedsRevision'"));
        assertNull(bound.get(writes.get(0)).get(5)); // ghi chú trống -> NULL
    }
    @Test void cannotSubmitTwiceWhilePendingOrApproved() {
        for(String s:List.of("Submitted","Approved")) {
            existingStatus=s; writes.clear(); rolledBack=false;
            Exception e=assertThrows(IllegalStateException.class,()->dao().submit(7,NIGHT,sample(),"x",START));
            assertTrue(e.getMessage().contains("đã được nộp"));
            assertTrue(writes.isEmpty()); assertTrue(rolledBack);
        }
    }
    @Test void noteLengthIsLimited() {
        assertThrows(IllegalArgumentException.class,()->dao().submit(7,NIGHT,sample(),"a".repeat(1001),START));
        assertTrue(bound.isEmpty());
    }

    // ---- Manager duyệt ----
    @Test void managerApprovesOnlyPendingReport() throws Exception {
        dao().review(12,2,"Approved","",START);
        String update=sql("UPDATE StaffShiftReports SET Status = ?");
        assertTrue(update.endsWith("AND Status = N'Submitted'"));
        assertEquals(Arrays.asList("Approved",2,START,null,12),bound.get(update));
    }
    @Test void revisionRequiresNoteAndReviewedTwiceFails() {
        assertThrows(IllegalArgumentException.class,()->dao().review(12,2,"NeedsRevision","  ",START));
        assertThrows(IllegalArgumentException.class,()->dao().review(12,2,"Deleted","x",START));
        updateRows=0;
        Exception e=assertThrows(IllegalStateException.class,()->dao().review(12,2,"NeedsRevision","Thiếu giải trình",START));
        assertTrue(e.getMessage().contains("không còn ở trạng thái chờ duyệt"));
    }
    @Test void tabCountsAlwaysHaveEveryStatusAndTotal() throws Exception {
        Map<String,Integer> counts=dao().statusCounts(LocalDate.of(2026,10,26));
        assertEquals(List.of("Submitted","NeedsRevision","Approved","All"),new ArrayList<>(counts.keySet()));
        assertEquals(0,counts.get("All"));
        assertEquals(List.of(java.sql.Date.valueOf("2026-10-26")),bound.get(sql("GROUP BY Status")));
        bound.clear();
        dao().statusCounts(null);
        assertFalse(sql("GROUP BY Status").contains("WHERE"));
    }
    @Test void nextPendingIsOldestSubmitted() throws Exception {
        assertNull(dao().nextPendingId());
        assertTrue(sql("SELECT TOP (1) ReportId").contains("WHERE Status = N'Submitted' ORDER BY SubmittedAt, ReportId"));
    }
    @Test void managerListFiltersByStatusAndDate() throws Exception {
        dao().list("Submitted",LocalDate.of(2026,10,26));
        String list=sql("SELECT TOP (200)");
        assertTrue(list.contains("x.Status = ?") && list.contains("x.ShiftDate = ?"));
        // chờ duyệt lên đầu, sau đó mới nộp trước -> duyệt xong báo cáo vẫn nằm trong danh sách "Tất cả"
        assertTrue(list.endsWith("ORDER BY CASE WHEN x.Status = N'Submitted' THEN 0 ELSE 1 END, x.SubmittedAt DESC"));
        assertEquals(List.of("Submitted",java.sql.Date.valueOf("2026-10-26")),bound.get(list));
        bound.clear();
        dao().list("",null);
        assertFalse(sql("SELECT TOP (200)").contains("x.Status = ?"));
    }
}
