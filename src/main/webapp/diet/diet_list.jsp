<%@page import="diet.MealDTO"%>
<%@page import="diet.MealDAO"%>
<%@page import="diet.FoodDTO"%>
<%@page import="diet.FoodDAO"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ include file="../top.jsp"%>

<%!
private String dietListEscape(String value) {
    if(value == null) return "";

    return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
}
%>

<%
request.setCharacterEncoding("UTF-8");

String foodName = request.getParameter("foodName");

if(foodName == null) {
    foodName = "";
}

// 페이징 처리
int pageSize = 10;
int currentPage = 1;

try {
    currentPage = Integer.parseInt(request.getParameter("pageNum"));

    if(currentPage < 1) {
        currentPage = 1;
    }
} catch(Exception e) {
    currentPage = 1;
}

FoodDAO foodDao = FoodDAO.getInstance();

int count = foodDao.getFoodCount(foodName);

int pageCount = (int)Math.ceil((double)count / pageSize);

if(pageCount > 0 && currentPage > pageCount) {
    currentPage = pageCount;
}

int startRow = (currentPage - 1) * pageSize + 1;
int endRow = currentPage * pageSize;

ArrayList<FoodDTO> foodList =
    foodDao.getFoodPage(foodName, startRow, endRow);

int pageBlock = 10;

int startPage =
    ((currentPage - 1) / pageBlock) * pageBlock + 1;

int endPage = startPage + pageBlock - 1;

if(endPage > pageCount) {
    endPage = pageCount;
}

// 날짜별 식단 조회
String mealDate = request.getParameter("mealDate");

String today = java.time.LocalDate.now().toString();

try {
    mealDate = java.time.LocalDate.parse(mealDate).toString();

    if(mealDate.compareTo(today) > 0) {
        mealDate = today;
    }
} catch(Exception e) {
    mealDate = today;
}

MealDAO mealDao = MealDAO.getInstance();

ArrayList<MealDTO> mealList =
    new ArrayList<MealDTO>();

MealDTO dailyNutrition = new MealDTO();

if(userId != null) {

    mealList = mealDao.getMeallist(userId, mealDate);

    MealDTO result =
        mealDao.getDailyNutrition(userId, mealDate);

    if(result != null) {
        dailyNutrition = result;
    }
}

String searchParam =
    "&foodName=" +
    java.net.URLEncoder.encode(foodName, "UTF-8") +
    "&mealDate=" + mealDate;
%>

<style>
.diet-list-card {
    margin: 25px auto;
    padding: 25px;
}

.diet-section {
    margin-top: 30px;
}

.diet-section h3 {
    color: #166534;
    margin-bottom: 15px;
}

.diet-search-form {
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
    margin-bottom: 15px;
    align-items: center;
}

.diet-search-form input {
    padding: 10px;
    border: 1px solid #d1d5db;
    border-radius: 6px;
}

.diet-button {
    display: inline-block;
    padding: 10px 16px;
    border: none;
    border-radius: 6px;
    background: #16a34a;
    color: white;
    cursor: pointer;
    text-decoration: none;
    font-weight: bold;
}

.diet-button:hover {
    background: #15803d;
}

.diet-table-wrap {
    width: 100%;
    overflow-x: auto;
}

.diet-table {
    width: 100%;
    border-collapse: collapse;
    min-width: 650px;
}

.diet-table th,
.diet-table td {
    padding: 12px;
    border: 1px solid #e5e7eb;
    text-align: center;
}

.diet-table th {
    background: #f0fdf4;
}

.diet-table tr:hover {
    background: #f9fafb;
}

.food-check {
    width: 18px;
    height: 18px;
    cursor: pointer;
    accent-color: #16a34a;
}

.record-area {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-top: 15px;
    padding: 15px;
    background: #f0fdf4;
    border: 1px solid #bbf7d0;
    border-radius: 8px;
}

.record-button {
    padding: 12px 22px;
    background: #16a34a;
    color: white;
    border: none;
    border-radius: 6px;
    font-weight: bold;
    cursor: pointer;
}

.selected-count {
    color: #166534;
    font-weight: bold;
}

.diet-pagination {
    margin: 20px 0;
    text-align: center;
}

.diet-pagination a {
    margin: 5px;
    text-decoration: none;
}

.current-page {
    color: #2563eb;
    font-weight: bold;
}

.meal-photo {
    width: 90px;
    height: 90px;
    object-fit: cover;
    border-radius: 6px;
}

.delete-button {
    padding: 8px 13px;
    border: none;
    border-radius: 5px;
    background: #dc2626;
    color: white;
    cursor: pointer;
}
</style>

<div class="card diet-list-card">

    <h2 class="page-title">식단 기록</h2>

    <!-- 음식 검색 -->
    <div class="diet-section">

        <h3>음식 검색</h3>

        <form action="diet_list.jsp"
              method="get"
              class="diet-search-form">

            <input type="text"
                   name="foodName"
                   value="<%= dietListEscape(foodName) %>"
                   placeholder="음식 이름을 입력하세요">

            <input type="hidden"
                   name="mealDate"
                   value="<%= mealDate %>">

            <button type="submit" class="diet-button">
                검색
            </button>

            <a href="diet_list.jsp" class="diet-button">
                전체 목록
            </a>

            <button type="button"
                    class="diet-button"
                    onclick="openFoodApiPopup()">

                공공데이터 음식 검색

            </button>

        </form>

        <p>
            기록할 음식을 체크한 후
            선택한 음식 기록하기 버튼을 눌러주세요.
        </p>

        <!-- 여러 음식 선택 폼 -->
        <form action="diet_insert.jsp"
              method="get"
              onsubmit="return checkSelectedFood();">

            <input type="hidden"
                   name="mealDate"
                   value="<%= mealDate %>">

            <div class="diet-table-wrap">

                <table class="common-table diet-table">

                    <tr>

                        <th>
                            <input type="checkbox"
                                   id="checkAll"
                                   class="food-check"
                                   onchange="selectAll(this)">
                        </th>

                        <th>음식 이름</th>
                        <th>기준 제공량</th>
                        <th>칼로리</th>
                        <th>탄수화물</th>
                        <th>단백질</th>
                        <th>지방</th>

                    </tr>

                    <%
                    if(foodList != null && foodList.size() > 0) {

                        for(FoodDTO food : foodList) {
                    %>

                    <tr>

                        <td>
                            <input type="checkbox"
                                   name="food_id"
                                   class="food-check food-item"
                                   value="<%= food.getFood_id() %>"
                                   onchange="updateSelectedCount()">
                        </td>

                        <td>
                            <%= dietListEscape(food.getFood_name()) %>
                        </td>

                        <td>
                            <%= food.getServing_size() %> g
                        </td>

                        <td>
                            <%= food.getCalories() %> kcal
                        </td>

                        <td>
                            <%= food.getCarbs() %> g
                        </td>

                        <td>
                            <%= food.getProtein() %> g
                        </td>

                        <td>
                            <%= food.getFat() %> g
                        </td>

                    </tr>

                    <%
                        }
                    } else {
                    %>

                    <tr>
                        <td colspan="7">
                            검색 결과가 없습니다.
                        </td>
                    </tr>

                    <%
                    }
                    %>

                </table>

            </div>

            <!-- 선택한 음식 기록하기 버튼 -->
            <div class="record-area">

                <span class="selected-count">

                    선택한 음식 :
                    <span id="selectedCount">0</span>개

                </span>

                <button type="submit"
                        class="record-button">

                    선택한 음식 기록하기

                </button>

            </div>

        </form>

        <!-- 페이지 이동 -->
        <div class="diet-pagination">

            <%
            if(startPage > 1) {
            %>

                <a href="diet_list.jsp?pageNum=<%= startPage - 1 %><%= searchParam %>">
                    이전
                </a>

            <%
            }

            for(int i = startPage; i <= endPage; i++) {
            %>

                <a href="diet_list.jsp?pageNum=<%= i %><%= searchParam %>"
                   class="<%= i == currentPage ? "current-page" : "" %>">

                    [<%= i %>]

                </a>

            <%
            }

            if(endPage < pageCount) {
            %>

                <a href="diet_list.jsp?pageNum=<%= endPage + 1 %><%= searchParam %>">
                    다음
                </a>

            <%
            }
            %>

        </div>

    </div>

    <!-- 하루 영양소 총합 -->
    <div class="diet-section">

        <h3>하루 영양소 총합</h3>

        <div class="diet-table-wrap">

            <table class="common-table diet-table">

                <tr>
                    <th>총칼로리</th>
                    <th>탄수화물</th>
                    <th>단백질</th>
                    <th>지방</th>
                </tr>

                <tr>

                    <td>
                        <%= String.format("%.1f",
                            dailyNutrition.getCalories()) %> kcal
                    </td>

                    <td>
                        <%= String.format("%.1f",
                            dailyNutrition.getCarbs()) %> g
                    </td>

                    <td>
                        <%= String.format("%.1f",
                            dailyNutrition.getProtein()) %> g
                    </td>

                    <td>
                        <%= String.format("%.1f",
                            dailyNutrition.getFat()) %> g
                    </td>

                </tr>

            </table>

        </div>

    </div>

    <!-- 날짜별 식단 기록 -->
    <div class="diet-section">

        <h3>날짜별 식단 기록</h3>

        <form action="diet_list.jsp"
              method="get"
              class="diet-search-form">

            <input type="date"
                   name="mealDate"
                   value="<%= mealDate %>"
                   max="<%= today %>"
                   required>

            <input type="hidden"
                   name="foodName"
                   value="<%= dietListEscape(foodName) %>">

            <button type="submit" class="diet-button">
                조회
            </button>

        </form>

        <div class="diet-table-wrap">

            <table class="common-table diet-table">

                <tr>
                    <th>사진</th>
                    <th>식사 종류</th>
                    <th>음식 이름</th>
                    <th>칼로리</th>
                    <th>섭취 비율</th>
                    <th>관리</th>
                </tr>

                <%
                if(mealList != null && mealList.size() > 0) {

                    for(MealDTO meal : mealList) {

                        String mealTypeName = "";

                        if("BREAKFAST".equals(meal.getMeal_type())) {

                            mealTypeName = "아침";

                        } else if("LUNCH".equals(meal.getMeal_type())) {

                            mealTypeName = "점심";

                        } else if("DINNER".equals(meal.getMeal_type())) {

                            mealTypeName = "저녁";

                        } else if("SNACK".equals(meal.getMeal_type())) {

                            mealTypeName = "간식";

                        }

                        double actualCalories =
                            meal.getCalories() *
                            meal.getIntake_ratio();
                %>

                <tr>

                    <!-- 음식별 사진 -->
                    <td>

                        <%
                        if(meal.getMeal_img() != null &&
                           !meal.getMeal_img().equals("")) {
                        %>

                            <img class="meal-photo"
                                 src="<%= ctx %>/<%= dietListEscape(meal.getMeal_img()) %>"
                                 alt="식단 사진">

                        <%
                        } else {
                        %>

                            사진 없음

                        <%
                        }
                        %>

                    </td>

                    <td>
                        <%= mealTypeName %>
                    </td>

                    <td>
                        <%= dietListEscape(meal.getFood_name()) %>
                    </td>

                    <td>
                        <%= String.format("%.1f",
                            actualCalories) %> kcal
                    </td>

                    <td>
                        <%= meal.getIntake_ratio() %>
                    </td>

                    <td>

                        <form action="<%= ctx %>/diet/diet_delete.jsp"
                              method="post"
                              onsubmit="return confirm('삭제하시겠습니까?');">

                            <input type="hidden"
                                   name="meal_log_id"
                                   value="<%= meal.getMeal_log_id() %>">

                            <input type="hidden"
                                   name="mealDate"
                                   value="<%= mealDate %>">

                            <button type="submit"
                                    class="delete-button">

                                삭제

                            </button>

                        </form>

                    </td>

                </tr>

                <%
                    }
                } else {
                %>

                <tr>
                    <td colspan="6">
                        해당 날짜에 등록된 식단이 없습니다.
                    </td>
                </tr>

                <%
                }
                %>

            </table>

        </div>

    </div>

</div>

<script>

// 전체 선택
function selectAll(checkAll) {

    var checks =
        document.querySelectorAll(".food-item");

    for(var i = 0; i < checks.length; i++) {

        checks[i].checked = checkAll.checked;

    }

    updateSelectedCount();
}

// 선택한 음식 개수 표시
function updateSelectedCount() {

    var checks =
        document.querySelectorAll(".food-item");

    var checked =
        document.querySelectorAll(".food-item:checked");

    document.getElementById("selectedCount").innerText =
        checked.length;

    document.getElementById("checkAll").checked =
        checks.length > 0 &&
        checks.length == checked.length;

    document.getElementById("checkAll").indeterminate =
        checked.length > 0 &&
        checked.length < checks.length;
}

// 기록하기 버튼 검사
function checkSelectedFood() {

    var checked =
        document.querySelectorAll(".food-item:checked");

    if(checked.length == 0) {

        alert("기록할 음식을 하나 이상 선택해주세요.");

        return false;
    }

    return true;
}

// 공공데이터 음식 검색
function openFoodApiPopup() {

    window.open(
        '<%= ctx %>/diet/food_api_popup.jsp',
        'foodApiPopup',
        'width=600,height=500'
    );
}

</script>

<%@ include file="../bottom.jsp"%>