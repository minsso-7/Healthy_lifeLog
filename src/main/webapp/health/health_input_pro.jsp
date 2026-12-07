<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@ page import="health.DailyHealthLogDto" %>
<%@ page import="health.DailyHealthLogDao" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.ZoneId" %>

<%
	request.setCharacterEncoding("UTF-8");

	if(!"POST".equalsIgnoreCase(request.getMethod())){
		response.sendError(405);
		return;
	}
	
	Integer loginUserId = (Integer) session.getAttribute("userId");
	
	if(loginUserId == null){
		response.sendRedirect(
				request.getContextPath() + "/user/login.jsp"
				);
		return;
	}
	
	String log_date = request.getParameter("log_date");
	String weightStr = request.getParameter("weight");
    String waterStr = request.getParameter("water_ml");
    String sleepStr = request.getParameter("sleep_hours");
    String conditionStr = request.getParameter("condition_score");
    String memo = request.getParameter("memo");
    
    Double weight = null;
    int water_ml = 0;
    
    double sleep_hours = 0.0;
    int condition_score = 3;
    
    try{
    	LocalDate inputDate = LocalDate.parse(log_date);
    	
    	LocalDate today = LocalDate.now(
    			ZoneId.of("Asia/Seoul")
    			);
    	
    	//미래 날짜 등록x
    	if(inputDate.isAfter(today)){
    		throw new IllegalArgumentException();
    	}
    	
    	log_date = inputDate.toString();
    	
    	if(weightStr != null && !weightStr.trim().isEmpty()){
    		weight = Double.parseDouble(weightStr);
    		
    		//체중 유효 범위 확인
    		if(!Double.isFinite(weight) || weight<=0 || weight >999.99){
    			throw new IllegalArgumentException();
    		}
    	}
    	
    	// 물섭취량을 int로 변경
    	water_ml = Integer.parseInt(waterStr);
    	
    	//수면시간 double로 변경
    	sleep_hours = Double.parseDouble(sleepStr);
    	
    	//컨디션 int로 변경
    	condition_score = Integer.parseInt(conditionStr);
    	
    	//물 섭취량 음수 입력x
    	if(water_ml < 0){
    		throw new IllegalArgumentException();
    	}
    	
    	//수면시간 0~24시간 사이
    	if(!Double.isFinite(sleep_hours) || sleep_hours <0 || sleep_hours > 24) {
    		throw new IllegalArgumentException();
    	}
    	
    	//컨디션 점수는 1~5 사이
    	if(condition_score < 1 || condition_score > 5){
    		throw new IllegalArgumentException();
    	}
    	
    	//메모는 최대 500자까지 입력 가능
    	if(memo != null && memo.length() > 500){
    		throw new IllegalArgumentException();
    	}
    
    }catch(Exception e){
    	
%>
	<script>
		alert("입력한 건강 기록을 다시 확인해주세요.");
		history.back();
	</script>

<%
		return;
    }
    
    DailyHealthLogDao dao = new DailyHealthLogDao();
    
    DailyHealthLogDto existingDto = dao.getDailyHealthLog(loginUserId, log_date);
    
    if(existingDto != null){
%>

 		<script>
            alert("해당 날짜에 이미 등록된 건강 기록이 있습니다.");
            history.back();
        </script>

<%
		return;
    }
    
    
    DailyHealthLogDto dto = new DailyHealthLogDto();
    
    dto.setUser_id(loginUserId);
    dto.setLog_date(log_date);
    dto.setWeight(weight);
    dto.setWater_ml(water_ml);
    dto.setSleep_hours(sleep_hours);
    dto.setCondition_score(condition_score);
    dto.setMemo(memo);
    
    //insert 성공 : true
    boolean result = dao.insertDailyHealthLog(dto);
    
    if(result){
    	response.sendRedirect("health_list.jsp");
    	return;
    }else{
    	
    

%>

        <script>
            alert("건강 기록 등록에 실패했습니다.");
            history.back();
        </script>


<%
    }
%>