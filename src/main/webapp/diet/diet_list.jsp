<%@page import="diet.MealDTO"%>
<%@page import="diet.MealDAO"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="diet.FoodDTO"%>
<%@page import="java.util.ArrayList"%>
<%@page import="diet.FoodDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ include file="../top.jsp"%>

<%
    request.setCharacterEncoding("UTF-8");

    String foodName = request.getParameter("foodName");
	
    // 페이징 처리
    int pageSize = 10;

    String pageNum = request.getParameter("pageNum");

    if(pageNum == null || pageNum.equals("")) {
        pageNum = "1";
    }

    int currentPage = Integer.parseInt(pageNum);

    int startRow = (currentPage - 1) * pageSize + 1;
    int endRow = currentPage * pageSize;

    int count = 0;

    FoodDAO dao = FoodDAO.getInstance();

    count = dao.getFoodCount(foodName);

    ArrayList<FoodDTO> list =
        dao.getFoodPage(foodName, startRow, endRow);

    // 선택한 음식 정보
    FoodDTO selectFood = null;

    String foodId = request.getParameter("food_id");

    if(foodId != null) {
        selectFood = dao.getFood(Integer.parseInt(foodId));
    }

    // 날짜별 식단 조회
    String mealDate = request.getParameter("mealDate");

    if(mealDate == null || mealDate.equals("")) {
        mealDate = new SimpleDateFormat("yyyy-MM-dd")
            .format(new java.util.Date());
    }

    MealDAO mealDao = MealDAO.getInstance();

    ArrayList<MealDTO> mealList = new ArrayList<MealDTO>();

    if(userId != null) {
        mealList = mealDao.getMeallist(userId, mealDate);
    }

    MealDTO dailyNutrition = new MealDTO();

    if(userId != null) {
        dailyNutrition =
            mealDao.getDailyNutrition(userId, mealDate);
    }
%>

<div class="card">

    <h2 class="page-title">식단 기록</h2>

    <h3>음식 목록</h3>

    <!-- 기존 DB 음식 검색 -->
    <form action="diet_list.jsp" method="get">

        <input type="text"
            name="foodName"
            placeholder="음식 이름을 입력하세요"
            value="<%= foodName == null ? "" : foodName %>">

        <input type="submit" value="검색">

        <a href="diet_list.jsp">전체 목록</a>

    </form>

    <!-- 공공데이터 API 검색 및 DB 저장 -->
    <h3>공공데이터 음식 검색</h3>

    <button type="button" class="btn btn-primary"
        onclick="openFoodApiPopup()">

        공공데이터 음식 검색

    </button>

    <p>
        공공데이터에서 음식을 검색하면 검색 결과가 DB에 저장됩니다.
    </p>

    <script>
    function openFoodApiPopup() {

        window.open(
            '<%= ctx %>/diet/food_api_popup.jsp',
            'foodApiPopup',
            'width=600,height=500'
        );

    }
    </script>

    <!-- 음식 목록 -->
    <table class="common-table">

        <tr>
            <th>음식 이름</th>
            <th>기준 제공량</th>
            <th>칼로리</th>
            <th>탄수화물</th>
            <th>단백질</th>
            <th>지방</th>
        </tr>

        <%
            for(int i = 0; i < list.size(); i++) {

                FoodDTO dto = list.get(i);
        %>

        <tr>

            <td>
                <a href="diet_insert.jsp?food_id=<%= dto.getFood_id() %>">
                    <%= dto.getFood_name() %>
                </a>
            </td>

            <td><%= dto.getServing_size() %>g</td>
            <td><%= dto.getCalories() %>kcal</td>
            <td><%= dto.getCarbs() %>g</td>
            <td><%= dto.getProtein() %>g</td>
            <td><%= dto.getFat() %>g</td>

        </tr>

        <%
            }
        %>

    </table>

    <%
        if(list.size() == 0) {
    %>

        <p>등록된 음식이 없습니다.</p>

    <%
        }
    %>

    <!-- 음식 목록 페이징 -->
    <div style="text-align:center; margin:20px 0;">

        <%
            if(count > 0) {

                int pageCount = count / pageSize
                    + (count % pageSize == 0 ? 0 : 1);

                int pageBlock = 10;

                int startPage =
                    ((currentPage - 1) / pageBlock * pageBlock) + 1;

                int endPage = startPage + pageBlock - 1;

                if(endPage > pageCount) {
                    endPage = pageCount;
                }

                String searchParam = "";

                if(foodName != null) {
                    searchParam = "&foodName="
                        + java.net.URLEncoder.encode(foodName, "UTF-8");
                }

                if(startPage > 1) {
        %>

                    <a href="diet_list.jsp?pageNum=<%= startPage - 10 %><%= searchParam %>">
                        이전
                    </a>

        <%
                }

                for(int i = startPage; i <= endPage; i++) {
        %>

                    <a href="diet_list.jsp?pageNum=<%= i %><%= searchParam %>"
                       style="margin:5px; <%= i == currentPage ? "font-weight:bold; color:blue;" : "" %>">

                        [<%= i %>]

                    </a>

        <%
                }

                if(endPage < pageCount) {
        %>

                    <a href="diet_list.jsp?pageNum=<%= startPage + 10 %><%= searchParam %>">
                        다음
                    </a>

        <%
                }
            }
        %>

    </div>

    <!-- 선택한 음식 정보 -->
    <%
        if(selectFood != null) {
    %>

    <h3>선택한 음식 정보</h3>

    <table class="common-table">

        <tr>
            <th>음식 이름</th>
            <td><%= selectFood.getFood_name() %></td>
        </tr>

        <tr>
            <th>기준 제공량</th>
            <td><%= selectFood.getServing_size() %>g</td>
        </tr>

        <tr>
            <th>칼로리</th>
            <td><%= selectFood.getCalories() %>kcal</td>
        </tr>

        <tr>
            <th>탄수화물</th>
            <td><%= selectFood.getCarbs() %>g</td>
        </tr>

        <tr>
            <th>단백질</th>
            <td><%= selectFood.getProtein() %>g</td>
        </tr>

        <tr>
            <th>지방</th>
            <td><%= selectFood.getFat() %>g</td>
        </tr>

    </table>

    <%
        }
    %>

    <!-- 영양소 총합 -->
    <h3>하루 영양소 총합</h3>

    <table class="common-table">

        <tr>
            <th>총칼로리</th>
            <th>탄수화물</th>
            <th>단백질</th>
            <th>지방</th>
        </tr>

        <tr>
            <td><%= String.format("%.1f", dailyNutrition.getCalories()) %> kcal</td>
            <td><%= String.format("%.1f", dailyNutrition.getCarbs()) %> g</td>
            <td><%= String.format("%.1f", dailyNutrition.getProtein()) %> g</td>
            <td><%= String.format("%.1f", dailyNutrition.getFat()) %> g</td>
        </tr>

    </table>

    <!-- 날짜별 식단 기록 화면 -->
    <h3>날짜별 식단 기록</h3>

    <form action="diet_list.jsp" method="get">

        <input type="date"
            name="mealDate"
            value="<%= mealDate %>">

        <input type="submit" value="조회">

    </form>

    <table class="common-table">

        <tr>
            <th>사진</th>
            <th>식사 종류</th>
            <th>음식 이름</th>
            <th>칼로리</th>
            <th>섭취 비율</th>
            <th>관리</th>
        </tr>

        <%
            for(int i = 0; i < mealList.size(); i++) {

                MealDTO meal = mealList.get(i);
        %>

        <tr>

            <!-- 식단 사진 -->
            <td>

                <%
                    if(meal.getMeal_img() != null
                        && !meal.getMeal_img().equals("")) {
                %>

                    <img src="<%= ctx %>/<%= meal.getMeal_img() %>"
                        width="100"
                        height="100"
                        style="object-fit:cover;">

                <%
                    } else {
                %>

                    사진 없음

                <%
                    }
                %>

            </td>

            <!-- 식사 종류 -->
            <td>

                <%
                    if(meal.getMeal_type().equals("BREAKFAST")) {
                        out.print("아침");

                    } else if(meal.getMeal_type().equals("LUNCH")) {
                        out.print("점심");

                    } else if(meal.getMeal_type().equals("DINNER")) {
                        out.print("저녁");

                    } else if(meal.getMeal_type().equals("SNACK")) {
                        out.print("간식");
                    }
                %>

            </td>

            <td><%= meal.getFood_name() %></td>

            <td><%= meal.getCalories() %>kcal</td>

            <td><%= meal.getIntake_ratio() %></td>

            <td>

                <form action="<%= ctx %>/diet/diet_delete.jsp"
                    method="post">

                    <input type="hidden"
                        name="meal_log_id"
                        value="<%= meal.getMeal_log_id() %>">

                    <input type="submit" value="삭제">

                </form>

            </td>

        </tr>

        <%
            }
        %>

    </table>

    <%
        if(mealList.size() == 0) {
    %>

        <p>해당 날짜에 등록된 식단이 없습니다.</p>

    <%
        }
    %>

</div>

<%@ include file="../bottom.jsp"%>
