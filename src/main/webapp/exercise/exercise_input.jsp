<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="exercise.ExerciseMasterDao" %>
<%@ page import="exercise.ExerciseMasterDto" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.ZoneId" %>
    
    
<%!

private String escapeHtml(String value){
	if(value == null){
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
   
    Integer loginUserId =
        (Integer) session.getAttribute("userId");


    if (loginUserId == null) {

        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );

        return;
    }


    
    ExerciseMasterDao masterDao =
        new ExerciseMasterDao();


   
    ArrayList<ExerciseMasterDto> exerciseList =
        masterDao.getAllExercises();


  
    String today =
        LocalDate.now(ZoneId.of("Asia/Seoul")).toString();

%>

<%@ include file="../top.jsp" %>

<div class="card">

    <h2 class="page-title">운동 기록 등록</h2>

    <p>오늘 수행한 운동과 운동 시간을 기록해 보세요.</p>


    
    <form action="exercise_input_pro.jsp" method="post">


        <!-- 운동 날짜 -->

        <div class="form-group">

            <label for="exercise_date">운동 날짜</label>

            <input type="date"
                   id="exercise_date"
                   name="exercise_date"
                   class="form-control"
                   value="<%= today %>"
                   max="<%= today %>"
                   required>

        </div>


        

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

    for (ExerciseMasterDto dto : exerciseList) {

%>

                <option value="<%= dto.getExercise_id() %>">

                    <%= escapeHtml(dto.getExercise_name()) %>
                    (<%= escapeHtml(dto.getCategory()) %>)

                </option>

<%
    }
%>
				  </select>

        </div>
        
        <div class="form-group">
        	<label for="duration_min">운동시간(분)</label>
        	
        	<input type="number"
                   id="duration_min"
                   name="duration_min"
                   class="form-control"
                   min="1"
                   step="1"
                   placeholder="운동 시간을 입력하세요."
                   required>
        </div>
        
        <div style="background:#f0fdf4;
                    padding:15px;
                    border-radius:8px;
                    margin-bottom:20px;">

            소모 칼로리는 회원님의 현재 체중과
            운동 강도를 기준으로 자동 계산됩니다.

        </div>
        
        <div style="text-align:right;">
        	<a href="exercise_list.jsp"
               class="btn btn-outline">
                취소
            </a>
            
              <button type="submit"
                    class="btn btn-primary"
                    <%= exerciseList.isEmpty() ? "disabled" : "" %>>
                등록하기
            </button>
        	
        </div>
        
          </form>

</div>

<%@ include file="../bottom.jsp" %>