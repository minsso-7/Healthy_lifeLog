<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="health.DailyHealthLogDto" %>
<%@ page import="health.DailyHealthLogDao" %>
<%@ page import="java.util.ArrayList" %>

<%!
    // 사용자 입력값을 HTML에 안전하게 출력하기 위한 메서드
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

   
    DailyHealthLogDao dao = new DailyHealthLogDao();

 
    ArrayList<DailyHealthLogDto> list =
        dao.getAllDailyHealthLogs(loginUserId);
%>

<%@ include file="../top.jsp" %>

<div class="card">

    <h2 class="page-title">나의 건강 기록</h2>

    <p>매일의 건강 상태를 기록하고 관리해 보세요.</p>

    
    <div style="text-align:right; margin-bottom:20px;">
        <a href="health_input.jsp"
           class="btn btn-primary">
            + 건강 기록 등록
        </a>
    </div>

    
    <table class="common-table">

        <thead>
            <tr>
                <th>날짜</th>
                <th>체중</th>
                <th>물 섭취량</th>
                <th>수면 시간</th>
                <th>컨디션</th>
                <th>메모</th>
                <th>관리</th>
            </tr>
        </thead>

        <tbody>

        <%
            
            if (list.size() == 0) {
        %>

            <tr>
                <td colspan="7" style="text-align:center;">
                    등록된 건강 기록이 없습니다.
                </td>
            </tr>

        <%
            } else {

               
                for (DailyHealthLogDto dto : list) {

                    
                    String date = dto.getLog_date();

                    if (date != null && date.length() >= 10) {
                        date = date.substring(0, 10);
                    }
        %>

            <tr>

              
                <td>
                    <%= escapeHtml(date) %>
                </td>

               
                <td>
                    <% if (dto.getWeight() == null) { %>

                        -

                    <% } else { %>

                        <%= dto.getWeight() %> kg

                    <% } %>
                </td>


                <td>
                    <%= dto.getWater_ml() %> ml
                </td>

                
                <td>
                    <%= dto.getSleep_hours() %> 시간
                </td>

               
                <td>
                    <%= dto.getCondition_score() %> / 5
                </td>

                
                <td>
                    <%= dto.getMemo() == null
                        ? "-"
                        : escapeHtml(dto.getMemo()) %>
                </td>

              
                <td>

                    <a href="health_update.jsp?log_date=<%= escapeHtml(date) %>"
                       class="btn btn-outline">
                        수정
                    </a>

                    <form action="health_delete.jsp"
                          method="post"
                          style="display:inline;"
                          onsubmit="return confirm('건강 기록을 삭제하시겠습니까?');">

                        <input type="hidden"
                               name="health_log_id"
                               value="<%= dto.getHealth_log_id() %>">

                        <button type="submit"
                                class="btn btn-danger">
                            삭제
                        </button>

                    </form>

                </td>

            </tr>

        <%
                } // for문 종료

            } // if문 종료
        %>

        </tbody>

    </table>

 
    <p style="text-align:right; margin-top:15px;">
        총 <%= list.size() %>개의 건강 기록
    </p>

</div>

<%@ include file="../bottom.jsp" %>