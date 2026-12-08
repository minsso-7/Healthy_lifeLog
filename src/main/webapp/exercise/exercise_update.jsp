<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="exercise.ExerciseLogDao" %>
<%@ page import="exercise.ExerciseLogDto" %>
<%@ page import="exercise.ExerciseMasterDao" %>
<%@ page import="exercise.ExerciseMasterDto" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.ZoneId" %>

<%!
    // HTML 특수문자 처리
    private String escapeHtml(String value) {

        if (value == null) {
            return "";
        }

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    // 1. 로그인 회원 번호 가져오기
    Integer loginUserId =
        (Integer) session.getAttribute("userId");


    // 2. 로그인 여부 확인
    if (loginUserId == null) {

        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );

        return;
    }


    // 3. 수정할 운동 기록 번호 가져오기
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


    // 4. 운동 기록 DAO 객체 생성
    ExerciseLogDao dao = new ExerciseLogDao();


    // 5. 수정할 기존 운동 기록 조회
    ExerciseLogDto dto =
        dao.getExerciseLog(exercise_log_id, loginUserId);


    // 6. 운동 기록이 없거나 다른 회원의 기록인 경우
    if (dto == null) {

%>

        <script>
            alert("운동 기록을 찾을 수 없습니다.");
            location.href = "exercise_list.jsp";
        </script>

<%
        return;
    }


    // 7. 전체 운동 종목 조회
    ExerciseMasterDao masterDao =
        new ExerciseMasterDao();

    ArrayList<ExerciseMasterDto> exerciseList =
        masterDao.getAllExercises();


    // 8. 기존 운동 날짜 형식 변환
    String exerciseDate = dto.getExercise_date();

    if (exerciseDate != null &&
        exerciseDate.length() >= 10) {

        exerciseDate = exerciseDate.substring(0, 10);
    }


    // 9. 오늘 날짜 가져오기
    String today =
        LocalDate.now(ZoneId.of("Asia/Seoul")).toString();

%>

<%@ include file="../top.jsp" %>

<div class="card">

    <h2 class="page-title">운동 기록 수정</h2>

    <p>기존 운동 기록을 수정할 수 있습니다.</p>


    <form action="exercise_update_pro.jsp" method="post">


        <!-- 10. 수정할 운동 기록 번호 전달 -->

        <input type="hidden"
               name="exercise_log_id"
               value="<%= dto.getExercise_log_id() %>">


        <!-- 11. 기존 운동 날짜 출력 -->

        <div class="form-group">

            <label for="exercise_date">운동 날짜</label>

            <input type="date"
                   id="exercise_date"
                   name="exercise_date"
                   class="form-control"
                   value="<%= escapeHtml(exerciseDate) %>"
                   max="<%= today %>"
                   required>

        </div>


        <!-- 12. 운동 종목 선택 -->

        <div class="form-group">

            <label for="exercise_id">운동 종목</label>

            <select id="exercise_id"
                    name="exercise_id"
                    class="form-control"
                    required>

                <option value="">
                    운동 종목을 선택하세요
                </option>

<%
    for (ExerciseMasterDto masterDto : exerciseList) {

%>

                <option value="<%= masterDto.getExercise_id() %>"

                    <%= masterDto.getExercise_id()
                        == dto.getExercise_id()
                        ? "selected" : "" %>>

                    <%= escapeHtml(masterDto.getExercise_name()) %>
                    (<%= escapeHtml(masterDto.getCategory()) %>)

                </option>

<%
    }
%>

            </select>

        </div>


        <!-- 13. 기존 운동 시간 출력 -->

        <div class="form-group">

            <label for="duration_min">운동 시간 (분)</label>

            <input type="number"
                   id="duration_min"
                   name="duration_min"
                   class="form-control"
                   value="<%= dto.getDuration_min() %>"
                   min="1"
                   step="1"
                   required>

        </div>


        <!-- 14. 기존 소모 칼로리 및 재계산 안내 -->

        <div style="background:#f0fdf4;
                    padding:15px;
                    border-radius:8px;
                    margin-bottom:20px;">

            <p>
                기존 소모 칼로리 :
                <strong>
                    <%= String.format("%.2f",
                        dto.getBurned_calories()) %> kcal
                </strong>
            </p>

            수정 시 현재 체중을 기준으로
            소모 칼로리가 다시 계산됩니다.

        </div>


        <!-- 15. 수정 및 취소 버튼 -->

        <div style="text-align:right;">

            <a href="exercise_list.jsp"
               class="btn btn-outline">
                취소
            </a>

            <button type="submit"
                    class="btn btn-primary"
                    <%= exerciseList.isEmpty()
                        ? "disabled" : "" %>>
                수정하기
            </button>

        </div>

    </form>

</div>

<%@ include file="../bottom.jsp" %>