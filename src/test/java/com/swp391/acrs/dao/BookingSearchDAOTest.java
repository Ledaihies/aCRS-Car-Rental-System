package com.swp391.acrs.dao;

import com.swp391.acrs.model.BookingSearchCriteria;
import org.junit.jupiter.api.Test;
import java.lang.reflect.Proxy;
import java.math.BigDecimal;
import java.sql.*;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** UC24: câu SQL tra cứu được dựng đúng phạm vi địa điểm, bộ lọc và tham số bind (không nối chuỗi đầu vào). */
class BookingSearchDAOTest {
    static class Database {
        final List<String> sql=new ArrayList<>();
        final List<Map<Integer,Object>> params=new ArrayList<>();
        int opened, total=1;
        BigDecimal rentalPaid=BigDecimal.TEN;
        Connection connection() {
            opened++;
            return (Connection)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{Connection.class},(p,m,a)->
                    m.getName().equals("prepareStatement") ? statement((String)a[0]) : null);
        }
        PreparedStatement statement(String text) {
            sql.add(text); Map<Integer,Object> bound=new TreeMap<>(); params.add(bound);
            return (PreparedStatement)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{PreparedStatement.class},(p,m,a)-> {
                switch(m.getName()) {
                    case "setObject": case "setInt": case "setString": bound.put((Integer)a[0],a[1]); return null;
                    case "executeQuery": return rows(text);
                    default: return null;
                }
            });
        }
        ResultSet rows(String text) {
            Map<String,Object> row=new LinkedHashMap<>();
            row.put("BookingCode","BK001"); row.put("TotalAmount",BigDecimal.TEN); row.put("DepositAmount",BigDecimal.ONE);
            row.put("RentalPaid",rentalPaid); row.put("DepositPaid",BigDecimal.ONE);
            row.put("PickupsToday",2); row.put("ReturnsToday",1); row.put("InspectedToday",3);
            List<String> keys=new ArrayList<>(row.keySet()); int[] index={0};
            ResultSetMetaData meta=(ResultSetMetaData)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSetMetaData.class},(p,m,a)->
                    m.getName().equals("getColumnCount") ? keys.size() : m.getName().equals("getColumnLabel") ? keys.get((Integer)a[0]-1) : null);
            return (ResultSet)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSet.class},(p,m,a)-> {
                switch(m.getName()) {
                    case "next": return index[0]++==0;
                    case "getMetaData": return meta;
                    case "getObject": return row.get(keys.get((Integer)a[0]-1));
                    case "getInt": return a[0] instanceof Integer ? total : row.get(a[0]);
                    case "getBigDecimal": return row.get(a[0]);
                    default: return null;
                }
            });
        }
        BookingSearchDAO dao() { return new BookingSearchDAO() { @Override public Connection getConnection() { return connection(); } }; }
    }

    static BookingSearchCriteria criteria(String q,String status,String from,String to,String page) {
        return BookingSearchCriteria.parse(q,status,from,to,page);
    }

    @Test void emptyScopeReturnsNothingWithoutTouchingDatabase() throws Exception {
        Database db=new Database();
        BookingSearchDAO.Result r=db.dao().search(criteria("","","","","1"),Set.of(),false);
        assertEquals(0,r.total()); assertTrue(r.rows().isEmpty()); assertEquals(0,db.opened);
    }
    @Test void noFiltersOnlyRestrictsByLocationAndPages() throws Exception {
        Database db=new Database(); db.total=45;
        BookingSearchDAO.Result r=db.dao().search(criteria("","","","","3"),new LinkedHashSet<>(List.of("A","B")),false);
        assertEquals(45,r.total()); assertEquals(1,r.rows().size());
        String count=db.sql.get(0);
        assertTrue(count.startsWith("SELECT COUNT(*)"));
        assertTrue(count.contains("b.PickupLocation IN (?,?)"));
        assertFalse(count.contains("LIKE")); assertFalse(count.contains("BookingStatus=?"));
        assertEquals(Map.of(1,"A",2,"B"),db.params.get(0));
        // trang 3 → OFFSET 40, FETCH 20
        assertEquals(Map.of(1,"A",2,"B",3,40,4,BookingSearchCriteria.PAGE_SIZE),db.params.get(1));
    }
    @Test void allLocationsSkipsLocationFilter() throws Exception {
        Database db=new Database();
        db.dao().search(criteria("","","","","1"),Set.of(),true);
        assertFalse(db.sql.get(0).contains("PickupLocation IN"));
        assertTrue(db.params.get(0).isEmpty());
    }
    @Test void keywordIsBoundAsEscapedLikePatternForSixColumns() throws Exception {
        Database db=new Database();
        db.dao().search(criteria("50%_off","","","","1"),Set.of("A"),false);
        String count=db.sql.get(0);
        assertTrue(count.contains("cp.CitizenId LIKE ? ESCAPE '!'"));
        assertTrue(count.contains("v.LicensePlate LIKE ? ESCAPE '!'"));
        assertFalse(count.contains("50%_off")); // không nối chuỗi trực tiếp vào SQL
        Map<Integer,Object> p=db.params.get(0);
        assertEquals(7,p.size());
        for(int i=2;i<=7;i++) assertEquals("%50!%!_off%",p.get(i));
    }
    @Test void statusAndInclusiveDateRangeAreBound() throws Exception {
        Database db=new Database();
        db.dao().search(criteria("","Confirmed","2026-09-25","2026-09-26","1"),Set.of(),true);
        String count=db.sql.get(0);
        assertTrue(count.contains("b.BookingStatus=?")&&count.contains("b.PickupDateTime>=?")&&count.contains("b.PickupDateTime<?"));
        Map<Integer,Object> p=db.params.get(0);
        assertEquals("Confirmed",p.get(1));
        assertEquals(Timestamp.valueOf("2026-09-25 00:00:00"),p.get(2));
        assertEquals(Timestamp.valueOf("2026-09-27 00:00:00"),p.get(3)); // hết ngày 26 vẫn được tính
    }
    @Test void paymentCompleteFlagComparesPaidAgainstAmounts() throws Exception {
        Database paid=new Database();
        assertEquals(true,paid.dao().search(criteria("","","","","1"),Set.of(),true).rows().get(0).get("PaymentComplete"));
        Database partial=new Database(); partial.rentalPaid=new BigDecimal("9.99");
        assertEquals(false,partial.dao().search(criteria("","","","","1"),Set.of(),true).rows().get(0).get("PaymentComplete"));
    }
    @Test void todayStatsBindsLocationsForEachCounter() throws Exception {
        Database db=new Database();
        Map<String,Integer> stats=db.dao().todayStats(new LinkedHashSet<>(List.of("A","B")),false);
        assertEquals(Map.of("pickups",2,"returns",1,"inspected",3),stats);
        assertEquals(6,db.params.get(0).size());
        assertEquals(List.of("A","B","A","B","A","B"),new ArrayList<>(db.params.get(0).values()));
        Database all=new Database();
        all.dao().todayStats(Set.of(),true);
        assertFalse(all.sql.get(0).contains("PickupLocation IN")); assertTrue(all.params.get(0).isEmpty());
    }
}
