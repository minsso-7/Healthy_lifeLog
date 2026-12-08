<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="exercise.ExerciseLogDto" %>
<%@ page import="exercise.ExerciseLogDao" %>
<%@ page import="exercise.ExerciseMasterDto" %>
<%@ page import="exercise.ExerciseMasterDao" %>
<%@ page import="java.util.ArrayList" %>

<%!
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
   
    Integer loginUserId =
        (Integer) session.getAttribute("userId");


  
    if (loginUserId == null) {

        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );

        return;
    }


  
    ExerciseLogDao dao = new ExerciseLogDao();


   
    ExerciseMasterDao masterDao = new ExerciseMasterDao();


   
    ArrayList<ExerciseLogDto> lists =
        dao.getExerciseLogs(loginUserId);

%>

<%@ include file="../top.jsp" %>

<div class="card">

    <h2 class="page-title">나의 운동 기록</h2>

    <p>매일의 운동 시간과 소모 칼로리를 기록해 보세요.</p>


  
    <div style="text-align:right; margin-bottom:20px;">

        <a href="exercise_input.jsp"
           class="btn btn-primary">
            + 운동 기록 등록
        </a>

    </div>


    

    <table class="common-table">

        <thead>

            <tr>
                <th>날짜</th>
                <th>운동 종목</th>
                <th>분류</th>
                <th>운동 시간</th>
                <th>소모 칼로리</th>
                <th>관리</th>
            </tr>

        </thead>

        <tbody>

<%

    if (lists.size() == 0) {

%>

            <tr>

                <td colspan="6"
                    style="text-align:center;">

                    등록된 운동 기록이 없습니다.

                </td>

            </tr>

<%
    } else {

     

        for (ExerciseLogDto dto : lists) {


            String date = dto.getExercise_date();


        
            if (date != null && date.length() >= 10) {

                date = date.substring(0, 10);

            }


            
            ExerciseMasterDto masterDto =
                masterDao.getExercise(dto.getExercise_id());


         

            String exerciseName = "-";
            String category = "-";


            // 운동 종목 정보가 존재하는 경우
            if (masterDto != null) {

                exerciseName =
                    masterDto.getExercise_name();

                category =
                    masterDto.getCategory();

            }

%>

            <tr>

          

                <td>
                    <%= escapeHtml(date) %>
                </td>


                

                <td>
                    <%= escapeHtml(exerciseName) %>
                </td>


              

                <td>
                    <%= escapeHtml(category) %>
                </td>


              
                <td>
                    <%= dto.getDuration_min() %>분
                </td>


            

                <td>
                    <%= String.format("%.2f",
                        dto.getBurned_calories()) %> kcal
                </td>



                <td>

                    <a href="exercise_update.jsp?exercise_log_id=<%= dto.getExercise_log_id() %>"
                       class="btn btn-outline">

                        수정

                    </a>


                    <form action="exercise_delete.jsp"
                          method="post"
                          style="display:inline;"
                          onsubmit="return confirm('운동 기록을 삭제하시겠습니까?');">

                        <input type="hidden"
                               name="exercise_log_id"
                               value="<%= dto.getExercise_log_id() %>">

                        <button type="submit"
                                class="btn btn-danger">

                            삭제

                        </button>

                    </form>

                </td>

            </tr>

<%
        }
    }
%>

        </tbody>

    </table>


  

    <p style="text-align:right; margin-top:15px;">

        총 <%= lists.size() %>개의 운동 기록

    </p>

</div>

<%@ include file="../bottom.jsp" %>