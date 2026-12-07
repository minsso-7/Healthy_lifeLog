<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

    <%@ page import="health.DailyHealthLogDao" %>
    
    <%
    request.setCharacterEncoding("UTF-8");
    
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendError(405);
        return;
    }
    
    
    Integer loginUserId = (Integer) session.getAttribute("userId");
    
    if (loginUserId == null) {

        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );

        return;
    }

    
    String healthLogIdStr = request.getParameter("health_log_id");
    
    int health_log_id = 0;

    try{
    	
    	health_log_id = Integer.parseInt(healthLogIdStr);
    	
    	if (health_log_id <= 0) {
            throw new IllegalArgumentException();
        }
    }catch(Exception e){
    	
    	
    	%>
        <script>
            alert("잘못된 접근입니다.");
            location.href = "health_list.jsp";
        </script>
    	
    	<%
    	return;
    	
    }
    
    DailyHealthLogDao dao = new DailyHealthLogDao();
    
    boolean result = dao.deleteDailyHealthLog(health_log_id, loginUserId);
    
    if(result){
    	 response.sendRedirect("health_list.jsp");
         return;

    }else{
    	
    	%>
    	
    	<script>
            alert("건강 기록 삭제에 실패했습니다.");
            location.href = "health_list.jsp";
        </script>
    	
    	
    	<%
    }
    %>