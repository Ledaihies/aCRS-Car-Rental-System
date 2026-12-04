package com.swp391.acrs.controller;
import org.junit.jupiter.api.Test;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.lang.reflect.Proxy;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;
class PreHandoverPreviewTest {
 static class Browser {
  Map<String,Object> sessionValues=new HashMap<>(),attributes=new HashMap<>();Map<String,String> parameters=new HashMap<>();int status=200;String redirect;boolean forwarded;
  HttpSession session=(HttpSession)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{HttpSession.class},(p,m,a)->{
   switch(m.getName()){case "getAttribute":return sessionValues.get(a[0]);case "setAttribute":sessionValues.put((String)a[0],a[1]);return null;case "removeAttribute":sessionValues.remove(a[0]);return null;default:return null;}});
  HttpServletRequest request(){return(HttpServletRequest)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{HttpServletRequest.class},(p,m,a)->{
   switch(m.getName()){case "getSession":return session;case "getParameter":return parameters.get(a[0]);case "getParameterValues":return parameters.containsKey(a[0])?new String[]{parameters.get(a[0])}:null;case "getParameterMap":Map<String,String[]> result=new HashMap<>();parameters.forEach((k,v)->result.put(k,new String[]{v}));return result;case "getContextPath":return "/aCRS";case "setAttribute":attributes.put((String)a[0],a[1]);return null;case "getAttribute":return attributes.get(a[0]);case "getRequestDispatcher":return Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{RequestDispatcher.class},(x,y,z)->{forwarded=true;return null;});default:return null;}});}
  HttpServletResponse response(){return(HttpServletResponse)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{HttpServletResponse.class},(p,m,a)->{if(m.getName().equals("setStatus"))status=(Integer)a[0];if(m.getName().equals("sendRedirect"))redirect=(String)a[0];return null;});}
 }
 @Test void previewCanStartSaveAndCompleteWithoutLoginOrDatabase()throws Exception{
  Browser b=new Browser();var servlet=new PreHandoverInspectionServlet();b.parameters.put("preview","1");servlet.doGet(b.request(),b.response());assertNotNull(b.attributes.get("booking"));
  b.parameters.put("csrf",(String)b.sessionValues.get("precheckCsrf"));b.parameters.put("action","start");b.parameters.put("eligibility","on");servlet.doPost(b.request(),b.response());assertEquals(200,b.status);assertTrue(b.redirect.contains("preview=1"));
  b.parameters.put("action","complete");b.parameters.put("revision","0");b.parameters.put("odo","15000");b.parameters.put("fuel","75");for(String k:com.swp391.acrs.model.PreHandoverChecklist.ITEMS)b.parameters.put(k,"OK");b.parameters.put("decision","PASSED");b.parameters.put("confirmed","on");servlet.doPost(b.request(),b.response());assertEquals("PASSED",((com.swp391.acrs.model.PreHandoverChecklist)b.sessionValues.get("precheck.preview")).getOutcome());
 }
 @Test void previewPostRequiresCsrf()throws Exception{Browser b=new Browser();b.parameters.put("preview","1");b.parameters.put("action","start");new PreHandoverInspectionServlet().doPost(b.request(),b.response());assertEquals(403,b.status);assertNull(b.sessionValues.get("precheck.preview"));}
 @Test void liveModeDoesNotReusePreviewAsStaffAuthentication()throws Exception{Browser b=new Browser();b.parameters.put("bookingId","1");b.parameters.put("action","complete");new PreHandoverInspectionServlet().doPost(b.request(),b.response());assertEquals(401,b.status);assertNull(b.attributes.get("booking"));}
}
