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

            meal.setFood_id(
                Integer.parseInt(request.getParameter("food_id"))
            );

            meal.setMeal_date(mealDate);

            meal.setMeal_type(
                request.getParameter("meal_type")
            );

            meal.setIntake_ratio(
                Double.parseDouble(request.getParameter("intake_ratio"))
            );

            // 업로드한 사진 경로 저장
            meal.setMeal_img(
                (String)session.getAttribute("meal_img")
            );

            MealDAO mealDao = MealDAO.getInstance();

            int cnt = mealDao.insertMeal(meal);

            if(cnt > 0) {
                result = true;
                session.removeAttribute("meal_img");
            }
        }
    }
%>

<style>
    /* 식단 기록 페이지 전용 CSS */

    .diet-insert-card {
        max-width: 750px;
        margin: 30px auto;
        padding: 30px;
        background-color: #ffffff;
        border: 1px solid #e5e7eb;
        border-radius: 12px;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
    }

    .diet-insert-title {
        margin-bottom: 25px;
        text-align: center;
        color: #111827;
        font-size: 25px;
    }

    .diet-section {
        margin-top: 25px;
        padding: 22px;
        border: 1px solid #e5e7eb;
        border-radius: 10px;
        background-color: #ffffff;
    }

    .diet-section h3 {
        margin-top: 0;
        margin-bottom: 18px;
        color: #166534;
        font-size: 18px;
    }

    .food-info {
        padding: 18px;
        background-color: #f0fdf4;
        border-radius: 8px;
        line-height: 1.8;
        color: #374151;
    }

    .food-info strong {
        color: #166534;
    }

    .diet-form-group {
        margin-bottom: 18px;
    }

    .diet-form-group label {
        display: block;
        margin-bottom: 8px;
        color: #374151;
        font-weight: bold;
    }

    .diet-form-group input,
    .diet-form-group select {
        width: 100%;
        padding: 12px;
        border: 1px solid #d1d5db;
        border-radius: 6px;
        font-size: 14px;
    }

    .diet-form-group input:focus,
    .diet-form-group select:focus {
        outline: none;
        border-color: #16a34a;
    }

    .diet-submit-button {
        width: 100%;
        padding: 14px;
        background-color: #16a34a;
        color: white;
        border: none;
        border-radius: 7px;
        font-size: 15px;
        font-weight: bold;
        cursor: pointer;
    }

    .diet-submit-button:hover {
        background-color: #15803d;
    }

    .photo-upload-button {
        padding: 11px 18px;
        background-color: #16a34a;
        color: white;
        border: none;
        border-radius: 6px;
        cursor: pointer;
        font-weight: bold;
    }

    .photo-upload-button:hover {
        background-color: #15803d;
    }

    .photo-preview {
        margin-top: 18px;
        padding: 15px;
        background-color: #f0fdf4;
        border-radius: 8px;
        color: #166534;
    }

    .photo-preview img {
        display: block;
        max-width: 200px;
        max-height: 200px;
        margin-top: 10px;
        border-radius: 8px;
        object-fit: cover;
    }

    .no-food-message {
        padding: 20px;
        background-color: #fef2f2;
        color: #dc2626;
        border-radius: 8px;
        text-align: center;
    }
</style>

<div class="card diet-insert-card">

    <h2 class="page-title diet-insert-title">
        식단 기록하기
    </h2>

    <%
        if(dto != null) {
    %>

    <!-- 선택한 음식 정보 -->
    <div class="diet-section">

        <h3>선택한 음식</h3>

        <div class="food-info">

            <p>
                <strong>음식 이름 :</strong>
                <%= dto.getFood_name() %>
            </p>

            <p>
                <strong>칼로리 :</strong>
                <%= dto.getCalories() %> kcal
            </p>

            <p>
                <strong>탄수화물 :</strong>
                <%= dto.getCarbs() %> g
            </p>

            <p>
                <strong>단백질 :</strong>
                <%= dto.getProtein() %> g
            </p>

            <p>
                <strong>지방 :</strong>
                <%= dto.getFat() %> g
            </p>

        </div>

    </div>

    <!-- 사진 업로드 -->
    <div class="diet-section">

        <h3>식단 사진 업로드</h3>

        <form action="<%= ctx %>/diet/diet_photo.jsp"
            method="post"
            enctype="multipart/form-data">

            <input type="hidden"
                name="food_id"
                value="<%= dto.getFood_id() %>">

            <div class="diet-form-group">

                <label>사진 선택</label>

                <input type="file"
                    name="mealPhoto"
                    accept="image/*"
                    required>

            </div>

            <input type="submit"
                class="photo-upload-button"
                value="사진 업로드">

        </form>

        <%
            String mealImg =
                (String)session.getAttribute("meal_img");

            if(mealImg != null) {
        %>

        <div class="photo-preview">

            <strong>사진 업로드 완료!</strong>

            <img src="<%= ctx %>/<%= mealImg %>"
                alt="업로드한 식단 사진">

        </div>

        <%
            }
        %>

    </div>

    <!-- 식단 정보 입력 -->
    <div class="diet-section">

        <h3>식단 정보 입력</h3>

        <form action="diet_insert.jsp" method="post">

            <input type="hidden"
                name="food_id"
                value="<%= dto.getFood_id() %>">

            <div class="diet-form-group">

                <label>식단 날짜</label>

                <input type="date"
                    name="meal_date"
                    max="<%= java.time.LocalDate.now() %>"
                    required>

            </div>

            <div class="diet-form-group">

                <label>끼니 선택</label>

                <select name="meal_type">

                    <option value="BREAKFAST">아침</option>
                    <option value="LUNCH">점심</option>
                    <option value="DINNER">저녁</option>
                    <option value="SNACK">간식</option>

                </select>

            </div>

            <div class="diet-form-group">

                <label>섭취 배율</label>

                <input type="number"
                    name="intake_ratio"
                    value="1.0"
                    min="0.1"
                    step="0.1"
                    required>

            </div>

            <input type="submit"
                class="diet-submit-button"
                value="식단 기록하기">

        </form>

    </div>

    <%
        } else {
    %>

    <div class="no-food-message">
        선택한 음식 정보가 없습니다.
    </div>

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
