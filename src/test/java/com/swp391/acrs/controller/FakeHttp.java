package com.swp391.acrs.controller;

import com.swp391.acrs.model.User;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.ByteArrayInputStream;
import java.lang.reflect.*;
import java.util.*;

/** Request/response/session giả dựng bằng Proxy, đủ để chạy servlet mà không cần Tomcat hay database. */
final class FakeHttp {
    final Map<String,Object> session=new HashMap<>(), attributes=new HashMap<>();
    final Map<String,String> params=new HashMap<>(), headers=new HashMap<>();
    final Map<String,byte[]> parts=new LinkedHashMap<>();
    boolean noSession, oversizedUpload;
    int status=200; String redirect, forwardedTo, servletPath, method="GET";
    final java.io.StringWriter responseWriter = new java.io.StringWriter();

    String responseBody() { return responseWriter.toString(); }

    static User user(int id,int role) {
        User u=new User(); u.setUserId(id); u.setRoleId(role); u.setFullName("Nguyễn Staff"); return u;
    }
    FakeHttp loginStaff(String... locations) {
        session.put("user",user(3,3));
        session.put("staffPickupLocations",new ArrayList<>(List.of(locations)));
        return this;
    }

    HttpServletRequest request() {
        return proxy(HttpServletRequest.class,(m,a)-> switch(m.getName()) {
            case "getSession" -> a!=null&&a.length==1&&!(Boolean)a[0]&&noSession ? null : session();
            case "getParameter" -> params.get(a[0]);
            case "getMethod" -> method;
            case "getContextPath" -> "/aCRS";
            case "getServletPath" -> servletPath;
            case "getAttribute" -> attributes.get(a[0]);
            case "setAttribute" -> { attributes.put((String)a[0],a[1]); yield null; }
            case "getContentType" -> parts.isEmpty() ? null : "multipart/form-data; boundary=x";
            case "getParts" -> { if(oversizedUpload) throw new IllegalStateException("too large"); yield List.of(); }
            case "getPart" -> parts.containsKey(a[0]) ? part(parts.get(a[0])) : null;
            case "getRequestDispatcher" -> {
                String view=(String)a[0];
                yield proxy(RequestDispatcher.class,(x,y)->{ forwardedTo=view; return null; });
            }
            default -> null;
        });
    }

    HttpServletResponse response() {
        return proxy(HttpServletResponse.class,(m,a)-> switch(m.getName()) {
            case "setStatus" -> { status=(Integer)a[0]; yield null; }
            case "getStatus" -> status;
            case "sendRedirect" -> { redirect=(String)a[0]; yield null; }
            case "sendError" -> { status=(Integer)a[0]; yield null; }
            case "setHeader" -> { headers.put((String)a[0],(String)a[1]); yield null; }
            case "getWriter" -> new java.io.PrintWriter(responseWriter);
            case "setContentType", "setCharacterEncoding" -> null;
            default -> null;
        });
    }

    private HttpSession session() {
        noSession=false;
        return proxy(HttpSession.class,(m,a)-> switch(m.getName()) {
            case "getAttribute" -> session.get(a[0]);
            case "setAttribute" -> { session.put((String)a[0],a[1]); yield null; }
            case "removeAttribute" -> { session.remove(a[0]); yield null; }
            default -> null;
        });
    }

    private static Part part(byte[] data) {
        return proxy(Part.class,(m,a)-> switch(m.getName()) {
            case "getSize" -> (long)data.length;
            case "getInputStream" -> new ByteArrayInputStream(data);
            default -> null;
        });
    }

    /** Gọi init() để getServletContext()/log() hoạt động; initParams giả lập context-param trong web.xml. */
    static <T extends HttpServlet> T init(T servlet,Map<String,String> initParams) throws ServletException {
        ServletContext context=proxy(ServletContext.class,(m,a)-> m.getName().equals("getInitParameter") ? initParams.get(a[0]) : null);
        servlet.init(proxy(ServletConfig.class,(m,a)-> switch(m.getName()) {
            case "getServletContext" -> context;
            case "getServletName" -> servlet.getClass().getSimpleName();
            case "getInitParameterNames" -> Collections.emptyEnumeration();
            default -> null;
        }));
        return servlet;
    }

    /** Thay DAO (field final, tạo bằng new) bằng bản giả. */
    static void inject(Object target,String field,Object value) throws Exception {
        Field f=target.getClass().getDeclaredField(field);
        f.setAccessible(true);
        f.set(target,value);
    }

    interface Handler { Object handle(Method m,Object[] a) throws Throwable; }

    @SuppressWarnings("unchecked")
    static <T> T proxy(Class<T> type,Handler handler) {
        return (T)Proxy.newProxyInstance(FakeHttp.class.getClassLoader(),new Class[]{type},(p,m,a)-> {
            if(m.getName().equals("equals")) return p==a[0];
            if(m.getName().equals("hashCode")) return System.identityHashCode(p);
            if(m.getName().equals("toString")) return type.getSimpleName()+"Proxy";
            Object result=handler.handle(m,a);
            if(result==null&&m.getReturnType().isPrimitive()) {
                Class<?> r=m.getReturnType();
                if(r==boolean.class) return false;
                if(r==long.class) return 0L;
                if(r==int.class) return 0;
            }
            return result;
        });
    }
}
