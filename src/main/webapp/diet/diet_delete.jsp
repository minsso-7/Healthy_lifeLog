<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ include file="../top.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    String mealLogId = request.getParameter("meal_log_id");

    if(userId == null || mealLogId == null || mealLogId.equals("")) {
%>
        <script>
            alert("잘못된 접근입니다.");
            location.href = "<%= ctx %>/diet/diet_list.jsp";
        </script>
<%
        return;
    }

    diet.MealDAO dao = diet.MealDAO.getInstance();

    int cnt = dao.deleteMeal(
        Integer.parseInt(mealLogId), userId
    );

    if(cnt > 0) {
%>
        <script>
            alert("식단 기록이 삭제되었습니다.");
            location.href = "<%= ctx %>/diet/diet_list.jsp";
        </script>
<%
    } else {
%>
        <script>
            alert("삭제에 실패했습니다.");
            location.href = "<%= ctx %>/diet/diet_list.jsp";
        </script>
<%
    }
%>

<%@ include file="../bottom.jsp" %>
