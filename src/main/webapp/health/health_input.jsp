<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.ZoneId" %>

<%
   
    Integer loginUserId =
        (Integer) session.getAttribute("userId");

   
    if (loginUserId == null) {
        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );
        return;
    }

   
    String today = LocalDate.now(
        ZoneId.of("Asia/Seoul")
    ).toString();
%>


<%@ include file="../top.jsp" %>

<div class="card">

    <h2 class="page-title">건강 기록 등록</h2>

    <p>오늘의 건강 상태를 기록해 보세요.</p>

  
    <form action="health_input_pro.jsp" method="post">

        
        <div class="form-group">

            <label for="log_date">기록 날짜</label>

            <input type="date"
                   id="log_date"
                   name="log_date"
                   class="form-control"
                   value="<%= today %>"
                   max="<%= today %>"
                   required>

        </div>


      
        <div class="form-group">

            <label for="weight">체중 (kg)</label>

            <input type="number"
                   id="weight"
                   name="weight"
                   class="form-control"
                   min="0.01"
                   max="999.99"
                   step="0.01"
                   placeholder="예: 60.5">

            <small style="color:#777;">
                체중은 입력하지 않아도 됩니다.
            </small>

        </div>


        
        <div class="form-group">

            <label for="water_ml">물 섭취량 (ml)</label>

            <input type="number"
                   id="water_ml"
                   name="water_ml"
                   class="form-control"
                   min="0"
                   step="1"
                   value="0"
                   required>

        </div>


       
        <div class="form-group">

            <label for="sleep_hours">수면 시간 (시간)</label>

            <input type="number"
                   id="sleep_hours"
                   name="sleep_hours"
                   class="form-control"
                   min="0"
                   max="24"
                   step="0.1"
                   value="0"
                   required>

        </div>


        
        <div class="form-group">

            <label for="condition_score">컨디션</label>

            <select id="condition_score"
                    name="condition_score"
                    class="form-control"
                    required>

                <option value="1">1 - 매우 나쁨</option>
                <option value="2">2 - 나쁨</option>
                <option value="3" selected>3 - 보통</option>
                <option value="4">4 - 좋음</option>
                <option value="5">5 - 매우 좋음</option>

            </select>

        </div>


     
        <div class="form-group">

            <label for="memo">메모</label>

            <textarea id="memo"
                      name="memo"
                      class="form-control"
                      rows="5"
                      maxlength="500"
                      placeholder="오늘의 건강 상태를 기록하세요."></textarea>

        </div>


       
        <div style="text-align:center; margin-top:20px;">

           
            <button type="submit"
                    class="btn btn-primary">
                등록하기
            </button>

          
            <a href="health_list.jsp"
               class="btn btn-outline">
                목록으로
            </a>

        </div>

    </form>

</div>

<%@ include file="../bottom.jsp" %>