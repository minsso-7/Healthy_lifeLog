<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

    
<%@ page import="exercise.ExerciseLogDto" %>
<%@ page import="exercise.ExerciseLogDao" %>
<%@ page import="exercise.ExerciseMasterDao" %>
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

String exercise_date = request.getParameter("exercise_date");
String exerciseIdStr = request.getParameter("exercise_id");
String durationStr = request.getParameter("duration_min");

int exercise_id = 0;
int duration_min = 0;

try {

    // 운동 날짜를 LocalDate로 변환
    LocalDate selectedDate = LocalDate.parse(exercise_date);


    // 오늘 날짜 가져오기
    LocalDate today = LocalDate.now(ZoneId.of("Asia/Seoul"));


    // 미래 날짜 입력 방지
    if (selectedDate.isAfter(today)) {

        throw new IllegalArgumentException();
    }
    
    exercise_date = selectedDate.toString();
    exercise_id = Integer.parseInt(exerciseIdStr);
    duration_min = Integer.parseInt(durationStr);
    
    // 운동 종목 번호 유효성 검사
    if (exercise_id <= 0) {

        throw new IllegalArgumentException();
    }


    // 운동 시간은 1분 이상
    if (duration_min <= 0) {

        throw new IllegalArgumentException();
    }

} catch (Exception e) {

    
%>

<script>
            alert("입력한 운동 기록을 다시 확인해 주세요.");
            history.back();
        </script>

<%
        return;
    }
    

		ExerciseMasterDao masterDao = new ExerciseMasterDao();
		
		if(masterDao.getExercise(exercise_id) == null){
%>
 <script>
            alert("유효하지 않은 운동 종목입니다.");
            history.back();
        </script>
<%
	return;
		}
		
		ExerciseLogDao dao = new ExerciseLogDao();
		
		double weight = dao.getCurrentWeight(loginUserId);
		
		if(weight <= 0){
    %>
    
      <script>
            alert("마이페이지에서 현재 체중을 먼저 등록해 주세요.");
            history.back();
        </script>

<%
        return;
    }


    ExerciseLogDto dto = new ExerciseLogDto();


    dto.setUser_id(loginUserId);
    dto.setExercise_id(exercise_id);
    dto.setExercise_date(exercise_date);
    dto.setDuration_min(duration_min);


  
    boolean result = dao.insertExerciseLog(dto);


   
    if (result) {

        response.sendRedirect("exercise_list.jsp");

        return;

    } else {

%>

        <script>
            alert("운동 기록 등록에 실패했습니다.");
            history.back();
        </script>

<%
    }
%>