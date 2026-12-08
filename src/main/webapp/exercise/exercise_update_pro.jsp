<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="exercise.ExerciseLogDto" %>
<%@ page import="exercise.ExerciseLogDao" %>
<%@ page import="exercise.ExerciseMasterDao" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.ZoneId" %>

<%
    // 1. 한글 인코딩 설정
    request.setCharacterEncoding("UTF-8");


    // 2. POST 요청인지 확인
    if (!"POST".equalsIgnoreCase(request.getMethod())) {

        response.sendError(405);

        return;
    }


    // 3. 로그인 회원 번호 가져오기
    Integer loginUserId =
        (Integer) session.getAttribute("userId");


    // 4. 로그인 여부 확인
    if (loginUserId == null) {

        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );

        return;
    }


    // 5. 수정 화면에서 전달된 데이터 가져오기
    String exerciseLogIdStr =
        request.getParameter("exercise_log_id");

    String exercise_date =
        request.getParameter("exercise_date");

    String exerciseIdStr =
        request.getParameter("exercise_id");

    String durationStr =
        request.getParameter("duration_min");


    // 6. 자료형 변환을 위한 변수 선언
    int exercise_log_id = 0;
    int exercise_id = 0;
    int duration_min = 0;


    // 7. 자료형 변환 및 유효성 검사
    try {

        exercise_log_id =
            Integer.parseInt(exerciseLogIdStr);

        exercise_id =
            Integer.parseInt(exerciseIdStr);

        duration_min =
            Integer.parseInt(durationStr);


        // 운동 기록 번호, 종목 번호, 운동 시간 검사
        if (exercise_log_id <= 0 ||
            exercise_id <= 0 ||
            duration_min <= 0) {

            throw new IllegalArgumentException();
        }


        // 운동 날짜 변환
        LocalDate selectedDate =
            LocalDate.parse(exercise_date);

        LocalDate today =
            LocalDate.now(ZoneId.of("Asia/Seoul"));


        // 미래 날짜 입력 방지
        if (selectedDate.isAfter(today)) {

            throw new IllegalArgumentException();
        }

        exercise_date = selectedDate.toString();

    } catch (Exception e) {

%>

        <script>
            alert("입력한 운동 기록을 다시 확인해 주세요.");
            history.back();
        </script>

<%
        return;
    }


    // 8. 운동 기록 DAO 객체 생성
    ExerciseLogDao dao = new ExerciseLogDao();


    // 9. 본인의 운동 기록인지 확인
    ExerciseLogDto existingDto =
        dao.getExerciseLog(exercise_log_id, loginUserId);

    if (existingDto == null) {

%>

        <script>
            alert("수정할 운동 기록을 찾을 수 없습니다.");
            location.href = "exercise_list.jsp";
        </script>

<%
        return;
    }


    // 10. 유효한 운동 종목인지 확인
    ExerciseMasterDao masterDao =
        new ExerciseMasterDao();

    if (masterDao.getExercise(exercise_id) == null) {

%>

        <script>
            alert("유효하지 않은 운동 종목입니다.");
            history.back();
        </script>

<%
        return;
    }


    // 11. 회원의 현재 체중 확인
    double weight = dao.getCurrentWeight(loginUserId);

    if (weight <= 0) {

%>

        <script>
            alert("마이페이지에서 현재 체중을 먼저 등록해 주세요.");
            history.back();
        </script>

<%
        return;
    }


    // 12. 수정할 데이터를 DTO에 저장
    ExerciseLogDto dto = new ExerciseLogDto();

    dto.setExercise_log_id(exercise_log_id);
    dto.setUser_id(loginUserId);
    dto.setExercise_id(exercise_id);
    dto.setExercise_date(exercise_date);
    dto.setDuration_min(duration_min);


    // 13. 운동 기록 수정
    // DAO 내부에서 소모 칼로리 자동 재계산
    boolean result = dao.updateExerciseLog(dto);


    // 14. 수정 성공 및 실패 처리
    if (result) {

        response.sendRedirect("exercise_list.jsp");

        return;

    } else {

%>

        <script>
            alert("운동 기록 수정에 실패했습니다.");
            history.back();
        </script>

<%
    }
%>