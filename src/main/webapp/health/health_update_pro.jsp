<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="health.DailyHealthLogDto" %>
<%@ page import="health.DailyHealthLogDao" %>

<%
	request.setCharacterEncoding("UTF-8");

	if (!"POST".equalsIgnoreCase(request.getMethod())) {
    response.sendError(405);
    return;
	}

	Integer loginUserId = (Integer) session.getAttribute("userId");
	
	if(loginUserId == null){
		response.sendRedirect(request.getContextPath() + "/user/login.jsp");
		return;
	}
	
	String healthLogIdStr = request.getParameter("health_log_id");
	String weightStr = request.getParameter("weight");
	String waterStr = request.getParameter("water_ml");
	String sleepStr = request.getParameter("sleep_hours");
	String conditionStr = request.getParameter("condition_score");
	String memo = request.getParameter("memo");
	
	int health_log_id = 0;
	Double weight = null;
	int water_ml = 0;
	double sleep_hours = 0.0;
	int condition_score = 3;
	
	try{
		health_log_id = Integer.parseInt(healthLogIdStr);
		
		if(health_log_id <= 0) {
			throw new IllegalArgumentException();
		}
		
		if(weightStr != null && !weightStr.trim().isEmpty()){
			weight = Double.parseDouble(weightStr);
			
			if(!Double.isFinite(weight) || weight <=0 || weight > 999.99){
				throw new IllegalArgumentException();
			}
		}
		
		// 물섭취량 int로 변경
		water_ml = Integer.parseInt(waterStr);
		
		//수면시간 double로 변경
		sleep_hours = Double.parseDouble(sleepStr);
		
		//컨디션 int로 변경
		condition_score = Integer.parseInt(conditionStr);
		
		//물섭취량 음수 입력 불가
		if(water_ml < 0){
			throw new IllegalArgumentException();
		}
		
		//수면시간 0~24시간 사이
		if(!Double.isFinite(sleep_hours) || sleep_hours < 0 || sleep_hours > 24){
			throw new IllegalArgumentException();
		}
		
		//컨디션 점수 1~5 사이
		if(condition_score <1 || condition_score > 5){
			throw new IllegalArgumentException();
		}
		
		//메모는 최대 500자까지 입력 가능
		if(memo != null && memo.length() > 500){
		    throw new IllegalArgumentException();
		}
		
	}catch(Exception e){
		
		
		
		%>
		
		  <script>
            alert("입력한 건강 기록을 다시 확인해 주세요.");
            history.back();
        </script>
		
		<%
		
		return;
	}
	
		DailyHealthLogDto dto = new DailyHealthLogDto();
		
	    dto.setHealth_log_id(health_log_id);
	    dto.setUser_id(loginUserId);
	    dto.setWeight(weight);
	    dto.setWater_ml(water_ml);
	    dto.setSleep_hours(sleep_hours);
	    dto.setCondition_score(condition_score);
	    dto.setMemo(memo);
		
	    
	    DailyHealthLogDao dao = new DailyHealthLogDao();
	    
	    //update 성공시 true
	    boolean result = dao.updateDailyHealthLog(dto);
	    
	    if(result){
	    	
	    	   response.sendRedirect("health_list.jsp");
	           return;

	       } else {
	    	   %>
	    	   
	     <script>
            alert("건강 기록 수정에 실패했습니다.");
            history.back();
        </script>
	    	   
	    	   
	    	   <%
	    }
%>