<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import ="exercise.ExerciseLogDao"%>

<%
request.setCharacterEncoding("UTF-8");

if(!"POST".equalsIgnoreCase(request.getMethod())){
	response.sendError(405);
	
	return;
	
}

Integer loginUserId = (Integer) session.getAttribute("userId");

if(loginUserId == null){
	response.sendRedirect(request.getContextPath() + "/user/login.jsp");
	return;
}

int exercise_log_id = 0;

try {

    exercise_log_id = Integer.parseInt(
        request.getParameter("exercise_log_id")
    );

    if (exercise_log_id <= 0) {

        throw new IllegalArgumentException();
    }

} catch (Exception e) {

%>

    <script>
        alert("잘못된 접근입니다.");
        location.href = "exercise_list.jsp";
    </script>

<%
    return;
}


// 7. 운동 기록 DAO 객체 생성
ExerciseLogDao dao = new ExerciseLogDao();


// 8. 운동 기록 삭제
// 운동 기록 번호와 로그인 회원 번호를 함께 전달
boolean result = dao.deleteExerciseLog(
    exercise_log_id,
    loginUserId
);


// 9. 삭제 성공 및 실패 처리
if (result) {

    response.sendRedirect("exercise_list.jsp");

    return;

} else {

%>

    <script>
        alert("운동 기록 삭제에 실패했습니다.");
        location.href = "exercise_list.jsp";
    </script>

<%
}
%>
