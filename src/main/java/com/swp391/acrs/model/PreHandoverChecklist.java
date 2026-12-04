package com.swp391.acrs.model;

import java.io.Serializable;
import java.time.Instant;
import java.util.*;

/** Session draft; only a completed inspection is stored in the existing report table. */
public final class PreHandoverChecklist implements Serializable {
    public static final List<String> ITEMS=List.of("exterior","interior","tires","documents","safety","accessories");
    public static final List<String> ZONES=List.of("front","rear","left","right","roof","inside");
    private final int bookingId,staffId;
    private final String createdAt=Instant.now().toString();
    private final Map<String,String> values=new LinkedHashMap<>();
    private int revision;
    private String outcome="IN_PROGRESS";
    public PreHandoverChecklist(int bookingId,int staffId) { this.bookingId=bookingId;this.staffId=staffId; }
    public int getBookingId(){return bookingId;}
    public int getStaffId(){return staffId;}
    public String getCreatedAt(){return createdAt;}
    public Map<String,String> getValues(){return Collections.unmodifiableMap(values);}
    public int getRevision(){return revision;}
    public String getOutcome(){return outcome;}
    public void update(Map<String,String> input,int expectedRevision) {
        if(!outcome.equals("IN_PROGRESS")) throw new IllegalArgumentException("Phiếu đã hoàn tất, không thể sửa lại.");
        if(expectedRevision!=revision) throw new IllegalArgumentException("Phiếu đã thay đổi ở tab khác. Tải lại trang trước khi sửa.");
        Map<String,String> checked=new LinkedHashMap<>();
        for(String key:List.of("odo","fuel","exterior","interior","tires","documents","safety","accessories","damage","zones","reason","decision","confirmed")) {
            String value=Objects.toString(input.get(key),"").trim();
            int limit=(key.equals("damage")||key.equals("reason"))?600:100;
            if(value.length()>limit) throw new IllegalArgumentException("Nội dung nhập vượt quá giới hạn cho phép.");
            checked.put(key,value);
        }
        for(String key:ITEMS) if(!Set.of("","OK","ISSUE").contains(checked.get(key))) throw new IllegalArgumentException("Giá trị checklist không hợp lệ.");
        if(!checked.get("zones").isEmpty()) for(String zone:checked.get("zones").split(",")) if(!ZONES.contains(zone)) throw new IllegalArgumentException("Vị trí hư hại không hợp lệ.");
        if(!Set.of("","PASSED","FAILED").contains(checked.get("decision"))) throw new IllegalArgumentException("Kết quả không hợp lệ.");
        values.clear();values.putAll(checked);revision++;
    }
    public String validateCompletion(int currentOdo) {
        int odo=number("odo"),fuel=number("fuel");
        if(odo<currentOdo) throw new IllegalArgumentException("ODO không được nhỏ hơn số km hiện tại của xe ("+currentOdo+").");
        if(fuel<0||fuel>100) throw new IllegalArgumentException("Nhiên liệu phải từ 0 đến 100%.");
        for(String key:ITEMS) if(values.getOrDefault(key,"").isEmpty()) throw new IllegalArgumentException("Hãy ghi nhận đầy đủ 6 mục kiểm tra.");
        if(!values.getOrDefault("zones","").isEmpty()&&values.getOrDefault("damage","").isEmpty()) throw new IllegalArgumentException("Hãy mô tả hư hại tại các vị trí đã đánh dấu.");
        String result=values.getOrDefault("decision","");
        if(!Set.of("PASSED","FAILED").contains(result)) throw new IllegalArgumentException("Chọn kết quả Đạt hoặc Không đạt.");
        if(result.equals("PASSED") && ITEMS.stream().anyMatch(k->"ISSUE".equals(values.get(k)))) throw new IllegalArgumentException("Xe còn mục có vấn đề. Chọn Không đạt hoặc kiểm tra lại sau khi xử lý.");
        if(result.equals("FAILED")&&values.getOrDefault("reason","").isEmpty()) throw new IllegalArgumentException("Ghi rõ lý do không đạt.");
        if(!"on".equals(values.get("confirmed"))) throw new IllegalArgumentException("Hãy xác nhận đã kiểm tra trực tiếp cùng khách hàng.");
        return result;
    }
    public int number(String key) {
        try { int value=Integer.parseInt(values.getOrDefault(key,""));if(value<0)throw new NumberFormatException();return value; }
        catch(NumberFormatException e){throw new IllegalArgumentException("ODO và nhiên liệu phải là số nguyên không âm.");}
    }
    public void finish(String result) { if(!Set.of("PASSED","FAILED").contains(result))throw new IllegalArgumentException();outcome=result; }
    public String exteriorText(String result) {
        return "PRECHECK/1|"+result+"|"+createdAt+"\nNgoại thất: "+values.get("exterior")+"\nVị trí hư hại: "+values.get("zones");
    }
    public String interiorText() {
        return "Nội thất: "+values.get("interior")+"; Lốp: "+values.get("tires")+"; Giấy tờ: "+values.get("documents")+"; An toàn: "+values.get("safety")+"; Phụ kiện: "+values.get("accessories")+"\nLý do: "+values.get("reason");
    }
    public static String storedOutcome(String exterior) {
        if(exterior!=null && exterior.startsWith("PRECHECK/1|PASSED|"))return "PASSED";
        if(exterior!=null && exterior.startsWith("PRECHECK/1|FAILED|"))return "FAILED";
        return "RECORDED";
    }
}
