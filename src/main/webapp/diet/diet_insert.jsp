
<%@page import="diet.MealDTO"%>
<%@page import="diet.MealDAO"%>
<%@page import="diet.FoodDTO"%>
<%@page import="diet.FoodDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ include file="../top.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    String foodId = request.getParameter("food_id");

    FoodDAO dao = FoodDAO.getInstance();
    FoodDTO dto = null;

    if(foodId != null && !foodId.equals("")) {
        dto = dao.getFood(Integer.parseInt(foodId));
    }

    boolean result = false;
    boolean invalidDate = false;

    // 식단 기록 저장 처리
    if(request.getMethod().equals("POST")) {

        String mealDate = request.getParameter("meal_date");

        java.time.LocalDate today = java.time.LocalDate.now();
        java.time.LocalDate selectedDate = null;

        try {
            selectedDate = java.time.LocalDate.parse(mealDate);
        } catch(Exception e) {
            selectedDate = null;
        }

        // 날짜가 잘못되었거나 오늘 이후라면 저장하지 않음
        if(selectedDate == null || selectedDate.isAfter(today)) {

            invalidDate = true;

        } else {

            MealDTO meal = new MealDTO();

            meal.setUser_id(userId);
            meal.setFood_id(Integer.parseInt(request.getParameter("food_id")));
            meal.setMeal_date(mealDate);
            meal.setMeal_type(request.getParameter("meal_type"));

            meal.setIntake_ratio(
                Double.parseDouble(request.getParameter("intake_ratio"))
            );

            // 업로드한 사진 경로 저장
            meal.setMeal_img((String)session.getAttribute("meal_img"));

            MealDAO mealDao = MealDAO.getInstance();
            int cnt = mealDao.insertMeal(meal);

            if(cnt > 0) {
                result = true;
                session.removeAttribute("meal_img");
            }
        }
    }
%>

<div class="card">

    <h2 class="page-title">식단 기록하기</h2>

    <%
        if(dto != null) {
    %>

    <h3>선택한 음식</h3>

    <p>음식 이름 : <%= dto.getFood_name() %></p>
    <p>칼로리 : <%= dto.getCalories() %>kcal</p>

    <hr>

    <!-- 1. 사진 업로드 폼 -->
    <h3>식단 사진 업로드</h3>

    <form action="<%= ctx %>/diet/diet_photo.jsp"
          method="post"
          enctype="multipart/form-data">

        <input type="hidden" name="food_id"
               value="<%= dto.getFood_id() %>">

        <p>
            사진 선택 :
            <input type="file" name="mealPhoto"
                   accept="image/*" required>
        </p>

        <input type="submit" value="사진 업로드">

    </form>

    <br>
    <hr>
    <br>

    <!-- 업로드된 사진 경로 확인 -->
    <%
        String mealImg = (String)session.getAttribute("meal_img");

        if(mealImg != null) {
    %>

        <p>사진 업로드 완료!</p>

        <img src="<%= ctx %>/<%= mealImg %>"
             width="200">

    <%
        }
    %>

    <!-- 2. 식단 정보 입력 폼 -->
    <h3>식단 정보 입력</h3>

    <form action="diet_insert.jsp" method="POST">

        <input type="hidden" name="food_id"
               value="<%= dto.getFood_id() %>">

        <p>
            식단 날짜 :
            <input type="date" name="meal_date"
                   max="<%= java.time.LocalDate.now() %>" required>
        </p>

        <p>
            끼니 선택 :
            <select name="meal_type">
                <option value="BREAKFAST">아침</option>
                <option value="LUNCH">점심</option>
                <option value="DINNER">저녁</option>
                <option value="SNACK">간식</option>
            </select>
        </p>

        <p>
            섭취 배율 :
            <input type="number" name="intake_ratio"
                   value="1.0" min="0.1" step="0.1" required>
        </p>

        <input type="submit" value="식단 기록하기">

    </form>

    <%
        } else {
    %>

        <p>선택한 음식 정보가 없습니다.</p>

    <%
        }
    %>

</div>

<%
    if(request.getMethod().equals("POST")) {
%>

    <% if(result) { %>

        <script>
            alert("식단 기록 성공!");
            location.href = "diet_list.jsp";
        </script>

    <% } else if(invalidDate) { %>

        <script>
            alert("오늘 이후의 날짜는 식단 기록할 수 없습니다.");
            history.back();
        </script>

    <% } else { %>

        <script>
            alert("식단 기록 실패!");
            history.back();
        </script>

    <% } %>

<%
    }
%>

<%@ include file="../bottom.jsp" %>
