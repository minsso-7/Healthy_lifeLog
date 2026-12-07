<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="health.DailyHealthLogDto" %>
<%@ page import="health.DailyHealthLogDao" %>
<%@ page import="java.time.LocalDate" %>
    
    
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
    request.setCharacterEncoding("UTF-8");
    
    Integer loginUserId = (Integer) session.getAttribute("userId");
    
    if(loginUserId == null){
    	response.sendRedirect(
    			request.getContextPath() + "/user/login.jsp"
    			);
    	
    	return;
    }
    
    
    //목록 페이지에서 전달 받은 날짜 가져오기
    String log_date = request.getParameter("log_date");
    
    try{
    	log_date = LocalDate.parse(log_date).toString();
    }catch(Exception e){
    	response.sendRedirect("health_list.jsp");
        return;
    	
    }
    
    DailyHealthLogDao dao= new DailyHealthLogDao();
    
    //로그인 회원의 해당 날짜 건강 기록 조회
    //다른 회원의 건강 기록은 조회할 수 없음
    DailyHealthLogDto dto = dao.getDailyHealthLog(loginUserId, log_date);
    
    if(dto == null){
    	%>
    	
    	 <script>
            alert("존재하지 않는 건강 기록입니다.");
            location.href = "health_list.jsp";
        </script>
    	
    	<%
    	return;
    }
    
    %>
    
    <%@ include file="../top.jsp" %>

<div class="card">

    <h2 class="page-title">건강 기록 수정</h2>

    <p>등록한 건강 기록을 수정할 수 있습니다.</p>
    
        <form action="health_update_pro.jsp" method="post">
        
        <input type="hidden"
               name="health_log_id"
               value="<%= dto.getHealth_log_id() %>">
        <div class="form-group">

            <label for="log_date">기록 날짜</label>

            <input type="date"
                   id="log_date"
                   name="log_date"
                   class="form-control"
                   value="<%= escapeHtml(log_date) %>"
                   readonly>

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
                   value="<%= dto.getWeight() == null
                       ? "" : dto.getWeight() %>">

        </div>


       

        <div class="form-group">

            <label for="water_ml">물 섭취량 (ml)</label>

            <input type="number"
                   id="water_ml"
                   name="water_ml"
                   class="form-control"
                   min="0"
                   value="<%= dto.getWater_ml() %>"
                   required>

        </div>


  

        <div class="form-group">

            <label for="sleep_hours">수면 시간</label>

            <input type="number"
                   id="sleep_hours"
                   name="sleep_hours"
                   class="form-control"
                   min="0"
                   max="24"
                   step="0.1"
                   value="<%= dto.getSleep_hours() %>"
                   required>

        </div>


      

        <div class="form-group">

            <label for="condition_score">컨디션</label>

            <select id="condition_score"
                    name="condition_score"
                    class="form-control"
                    required>

                <option value="1"
                    <%= dto.getCondition_score() == 1
                        ? "selected" : "" %>>
                    1 - 매우 나쁨
                </option>

                <option value="2"
                    <%= dto.getCondition_score() == 2
                        ? "selected" : "" %>>
                    2 - 나쁨
                </option>

                <option value="3"
                    <%= dto.getCondition_score() == 3
                        ? "selected" : "" %>>
                    3 - 보통
                </option>

                <option value="4"
                    <%= dto.getCondition_score() == 4
                        ? "selected" : "" %>>
                    4 - 좋음
                </option>

                <option value="5"
                    <%= dto.getCondition_score() == 5
                        ? "selected" : "" %>>
                    5 - 매우 좋음
                </option>

            </select>

        </div>



        <div class="form-group">

            <label for="memo">메모</label>

            <textarea id="memo"
                      name="memo"
                      class="form-control"
                      rows="5"
                      maxlength="500"><%= escapeHtml(dto.getMemo()) %></textarea>

        </div>


      

        <div style="text-align:right; margin-top:20px;">

            <a href="health_list.jsp"
               class="btn btn-outline">
                취소
            </a>

            <button type="submit"
                    class="btn btn-primary">
                수정하기
            </button>

        </div>

    </form>

</div>

<%@ include file="../bottom.jsp" %>
