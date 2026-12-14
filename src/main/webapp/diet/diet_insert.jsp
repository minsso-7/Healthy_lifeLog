<%@page import="java.util.ArrayList"%>
<%@page import="diet.FoodDTO"%>
<%@page import="diet.FoodDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ include file="../top.jsp"%>

<%!
private String dietInsertEscape(String value) {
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

if(userId == null) {

    response.sendRedirect(ctx + "/login.jsp");

    return;
}

FoodDAO dao = FoodDAO.getInstance();

// 검색어
String foodName = request.getParameter("foodName");

if(foodName == null) {
    foodName = "";
}

// 식단 날짜
String today = java.time.LocalDate.now().toString();

String selectedDate = request.getParameter("mealDate");

try {

    selectedDate =
        java.time.LocalDate.parse(selectedDate).toString();

    if(selectedDate.compareTo(today) > 0) {
        selectedDate = today;
    }

} catch(Exception e) {

    selectedDate = today;
}

// 페이지 번호
int pageNum = 1;

try {

    pageNum =
        Integer.parseInt(request.getParameter("pageNum"));

    if(pageNum < 1) {
        pageNum = 1;
    }

} catch(Exception e) {

    pageNum = 1;
}

int pageSize = 10;

int totalCount = dao.getFoodCount(foodName);

int totalPage =
    (int)Math.ceil((double)totalCount / pageSize);

if(totalPage > 0 && pageNum > totalPage) {
    pageNum = totalPage;
}

int startRow = (pageNum - 1) * pageSize + 1;

int endRow = pageNum * pageSize;

ArrayList<FoodDTO> foodList =
    dao.getFoodPage(foodName, startRow, endRow);

// 목록에서 선택한 여러 음식 받기
String[] foodIds =
    request.getParameterValues("food_id");

ArrayList<FoodDTO> selectedFoods =
    new ArrayList<FoodDTO>();

if(foodIds != null) {

    for(String foodId : foodIds) {

        try {

            FoodDTO selectedFood =
                dao.getFood(Integer.parseInt(foodId));

            if(selectedFood != null) {

                selectedFoods.add(selectedFood);

            }

        } catch(Exception e) {

            e.printStackTrace();

        }

    }

}

// 페이지 번호 범위
int startPage = ((pageNum - 1) / 10) * 10 + 1;
int endPage = Math.min(startPage + 9, totalPage);
%>

<style>
.diet-insert-card {
    max-width: 850px;
    margin: 30px auto;
    padding: 30px;
    background: white;
    border: 1px solid #e5e7eb;
    border-radius: 12px;
}

.diet-section {
    margin-top: 25px;
    padding: 22px;
    border: 1px solid #e5e7eb;
    border-radius: 10px;
}

.diet-section h3 {
    margin-top: 0;
    color: #166534;
}

.search-form {
    display: flex;
    gap: 10px;
    margin-bottom: 15px;
}

.search-form input {
    flex: 1;
    min-width: 0;
    padding: 12px;
    border: 1px solid #d1d5db;
    border-radius: 6px;
}

.search-button,
.add-button,
.remove-button,
.submit-button {
    padding: 10px 16px;
    border: none;
    border-radius: 6px;
    cursor: pointer;
    font-weight: bold;
}

.search-button,
.add-button,
.submit-button {
    background: #16a34a;
    color: white;
}

.remove-button {
    background: #dc2626;
    color: white;
}

.food-result {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 13px;
    border-bottom: 1px solid #e5e7eb;
}

.food-result-info {
    line-height: 1.7;
}

.food-card {
    margin-top: 15px;
    padding: 18px;
    background: #f0fdf4;
    border: 1px solid #bbf7d0;
    border-radius: 8px;
}

.food-card h4 {
    margin-top: 0;
    font-size: 18px;
    color: #166534;
}

.food-card p {
    margin: 7px 0;
}

.food-card label {
    display: block;
    margin-top: 12px;
    font-weight: bold;
}

.food-card input,
.food-card select {
    width: 100%;
    padding: 10px;
    margin-top: 5px;
    border: 1px solid #d1d5db;
    border-radius: 5px;
    box-sizing: border-box;
}

.submit-button {
    width: 100%;
    margin-top: 25px;
    padding: 14px;
}

.no-result {
    padding: 20px;
    text-align: center;
    color: #777;
}

.selected-info {
    background: #f0fdf4;
    padding: 12px;
    border-radius: 6px;
    color: #166534;
    font-weight: bold;
}

.back-button {
    display: inline-block;
    padding: 10px 15px;
    background: #6b7280;
    color: white;
    border-radius: 6px;
    text-decoration: none;
}

.pagination {
    text-align: center;
    margin-top: 20px;
}

.pagination a {
    margin: 5px;
    text-decoration: none;
}

.active-page {
    font-weight: bold;
    color: #2563eb;
}
</style>

<div class="card diet-insert-card">

    <h2 class="page-title">식단 기록하기</h2>

    <a href="diet_list.jsp?mealDate=<%= selectedDate %>"
       class="back-button">

        목록으로 돌아가기

    </a>

    <!-- 선택한 음식 목록 -->
    <div class="diet-section">

        <h3>선택한 음식 목록</h3>

        <div class="selected-info">

            선택한 음식 :
            <span id="selectedCount">0</span>개

        </div>

        <p>
            각 음식의 끼니와 섭취 배율을 설정한 후
            한 번에 기록할 수 있습니다.
        </p>

        <form action="diet_save.jsp"
              method="post"
              enctype="multipart/form-data"
              onsubmit="return checkForm();">

            <div class="diet-form-group">

                <label>식단 날짜</label>

                <input type="date"
                       name="meal_date"
                       id="meal_date"
                       value="<%= selectedDate %>"
                       max="<%= today %>"
                       required
                       style="width:100%; padding:10px;">

            </div>

            <!-- 선택한 음식 카드가 추가되는 위치 -->
            <div id="foodList"></div>

            <input type="hidden"
                   name="food_count"
                   id="food_count"
                   value="0">

            <button type="submit"
                    class="submit-button">

                선택한 음식 모두 기록하기

            </button>

        </form>

    </div>

    <!-- 추가 음식 검색 -->
    <div class="diet-section">

        <h3>음식 추가 검색</h3>

        <form action="diet_insert.jsp"
              method="get"
              class="search-form"
              onsubmit="return preserveSelection(this);">

            <input type="text"
                   name="foodName"
                   value="<%= dietInsertEscape(foodName) %>"
                   placeholder="음식 이름을 입력하세요">

            <button type="submit"
                    class="search-button">

                검색

            </button>

        </form>

        <div>

            <%
            if(foodList != null && foodList.size() > 0) {

                for(FoodDTO food : foodList) {
            %>

            <div class="food-result">

                <div class="food-result-info">

                    <strong>
                        <%= dietInsertEscape(food.getFood_name()) %>
                    </strong>

                    <br>

                    칼로리 :
                    <%= food.getCalories() %> kcal

                    <br>

                    탄수화물 :
                    <%= food.getCarbs() %> g /

                    단백질 :
                    <%= food.getProtein() %> g /

                    지방 :
                    <%= food.getFat() %> g

                </div>

                <button type="button"
                        class="add-button"
                        data-id="<%= food.getFood_id() %>"
                        data-name="<%= dietInsertEscape(food.getFood_name()) %>"
                        data-calories="<%= food.getCalories() %>"
                        data-carbs="<%= food.getCarbs() %>"
                        data-protein="<%= food.getProtein() %>"
                        data-fat="<%= food.getFat() %>"
                        onclick="addFood(this)">

                    추가

                </button>

            </div>

            <%
                }
            } else {
            %>

                <div class="no-result">

                    검색 결과가 없습니다.

                </div>

            <%
            }
            %>

        </div>

        <!-- 페이지 이동 -->
        <div class="pagination">

            <%
            if(startPage > 1) {
            %>

                <a href="#"
                   onclick="return movePage(<%= startPage - 1 %>);">

                    이전

                </a>

            <%
            }

            for(int i = startPage; i <= endPage; i++) {
            %>

                <a href="#"
                   class="<%= i == pageNum ? "active-page" : "" %>"
                   onclick="return movePage(<%= i %>);">

                    [<%= i %>]

                </a>

            <%
            }

            if(endPage < totalPage) {
            %>

                <a href="#"
                   onclick="return movePage(<%= endPage + 1 %>);">

                    다음

                </a>

            <%
            }
            %>

        </div>

    </div>

</div>

<!-- 목록에서 선택한 음식 데이터 -->
<div id="initialFoods" style="display:none;">

    <%
    for(FoodDTO food : selectedFoods) {
    %>

        <div data-id="<%= food.getFood_id() %>"
             data-name="<%= dietInsertEscape(food.getFood_name()) %>"
             data-calories="<%= food.getCalories() %>"
             data-carbs="<%= food.getCarbs() %>"
             data-protein="<%= food.getProtein() %>"
             data-fat="<%= food.getFat() %>">
        </div>

    <%
    }
    %>

</div>

<script>

var foodCount = 0;

// 음식 추가 버튼
function addFood(button) {

    var id = button.getAttribute("data-id");

    var name = button.getAttribute("data-name");

    var calories = button.getAttribute("data-calories");

    var carbs = button.getAttribute("data-carbs");

    var protein = button.getAttribute("data-protein");

    var fat = button.getAttribute("data-fat");

    addFoodData(id, name, calories, carbs, protein, fat);
}

// 음식 카드 추가
function addFoodData(id, name, calories, carbs, protein, fat) {

    var foodList = document.getElementById("foodList");

    var card = document.createElement("div");

    card.className = "food-card";

    card.innerHTML =

        '<input type="hidden" name="food_id' +
        foodCount + '">' +

        '<h4 class="food-name"></h4>' +

        '<p class="food-calories"></p>' +

        '<p class="food-carbs"></p>' +

        '<p class="food-protein"></p>' +

        '<p class="food-fat"></p>' +

        '<label>끼니 선택</label>' +

        '<select name="meal_type' + foodCount + '">' +

            '<option value="BREAKFAST">아침</option>' +

            '<option value="LUNCH">점심</option>' +

            '<option value="DINNER">저녁</option>' +

            '<option value="SNACK">간식</option>' +

        '</select>' +

        '<label>섭취 배율</label>' +

        '<input type="number" ' +

        'name="intake_ratio' + foodCount + '" ' +

        'value="1.0" min="0.1" step="0.1" required>' +

        '<label>식단 사진 (선택)</label>' +

        '<input type="file" ' +

        'name="mealPhoto' + foodCount + '" ' +

        'accept="image/*">' +

        '<button type="button" ' +

        'class="remove-button" ' +

        'onclick="removeFood(this)" ' +

        'style="margin-top:12px;">' +

        '삭제</button>';

    card.querySelector('input[type="hidden"]').value = id;

    card.querySelector(".food-name").textContent = name;

    card.querySelector(".food-calories").textContent =
        "칼로리 : " + calories + " kcal";

    card.querySelector(".food-carbs").textContent =
        "탄수화물 : " + carbs + " g";

    card.querySelector(".food-protein").textContent =
        "단백질 : " + protein + " g";

    card.querySelector(".food-fat").textContent =
        "지방 : " + fat + " g";

    foodList.appendChild(card);

    foodCount++;

    updateSelectedCount();
}

// 음식 삭제
function removeFood(button) {

    button.parentElement.remove();

    updateSelectedCount();
}

// 선택한 음식 개수 표시
function updateSelectedCount() {

    var cards =
        document.querySelectorAll("#foodList .food-card");

    document.getElementById("selectedCount").innerText =
        cards.length;

    document.getElementById("food_count").value =
        cards.length;
}

// 검색 또는 페이지 이동 전 사진 확인
function checkPhotoBeforeMove() {

    var photos =
        document.querySelectorAll(
            '#foodList input[type="file"]'
        );

    for(var i = 0; i < photos.length; i++) {

        if(photos[i].files.length > 0) {

            return confirm(
                "검색하거나 페이지를 이동하면 선택한 사진이 초기화됩니다. 계속하시겠습니까?"
            );

        }

    }

    return true;
}

// 검색 및 페이지 이동 시 음식 설정 보관
function saveFoodSettings() {

    var cards =
        document.querySelectorAll("#foodList .food-card");

    var settings = [];

    for(var i = 0; i < cards.length; i++) {

        settings.push({

            id: cards[i].querySelector(
                'input[type="hidden"]'
            ).value,

            mealType: cards[i].querySelector(
                "select"
            ).value,

            ratio: cards[i].querySelector(
                'input[type="number"]'
            ).value

        });

    }

    try {

        sessionStorage.setItem(
            "dietFoodSettings",
            JSON.stringify(settings)
        );

    } catch(e) {

        console.log(e);

    }
}

// 음식 검색 시 기존 선택 음식 유지
function preserveSelection(form) {

    if(!checkPhotoBeforeMove()) {

        return false;

    }

    saveFoodSettings();

    var oldInputs =
        form.querySelectorAll(".preserved-input");

    for(var i = 0; i < oldInputs.length; i++) {

        oldInputs[i].remove();

    }

    var cards =
        document.querySelectorAll("#foodList .food-card");

    for(var i = 0; i < cards.length; i++) {

        var id = cards[i].querySelector(
            'input[type="hidden"]'
        ).value;

        var input = document.createElement("input");

        input.type = "hidden";

        input.name = "food_id";

        input.value = id;

        input.className = "preserved-input";

        form.appendChild(input);

    }

    var dateInput = document.createElement("input");

    dateInput.type = "hidden";

    dateInput.name = "mealDate";

    dateInput.value =
        document.getElementById("meal_date").value;

    dateInput.className = "preserved-input";

    form.appendChild(dateInput);

    var restoreInput = document.createElement("input");

    restoreInput.type = "hidden";

    restoreInput.name = "restore";

    restoreInput.value = "1";

    restoreInput.className = "preserved-input";

    form.appendChild(restoreInput);

    return true;
}

// 페이지 이동 시 기존 선택 음식 유지
function movePage(page) {

    if(!checkPhotoBeforeMove()) {

        return false;

    }

    saveFoodSettings();

    var params = new URLSearchParams();

    params.set("pageNum", page);

    params.set(
        "foodName",
        document.querySelector(
            '.search-form input[name="foodName"]'
        ).defaultValue
    );

    params.set(
        "mealDate",
        document.getElementById("meal_date").value
    );

    params.set("restore", "1");

    var cards =
        document.querySelectorAll("#foodList .food-card");

    for(var i = 0; i < cards.length; i++) {

        var id = cards[i].querySelector(
            'input[type="hidden"]'
        ).value;

        params.append("food_id", id);

    }

    location.href =
        "diet_insert.jsp?" + params.toString();

    return false;
}

// 기존 음식 설정 복구
function restoreFoodSettings() {

    try {

        var params =
            new URLSearchParams(location.search);

        if(params.get("restore") != "1") {

            sessionStorage.removeItem("dietFoodSettings");

            return;
        }

        var settings = JSON.parse(
            sessionStorage.getItem("dietFoodSettings") || "[]"
        );

        var cards =
            document.querySelectorAll("#foodList .food-card");

        for(var i = 0; i < cards.length; i++) {

            if(i >= settings.length) {
                break;
            }

            var id = cards[i].querySelector(
                'input[type="hidden"]'
            ).value;

            if(id == settings[i].id) {

                cards[i].querySelector("select").value =
                    settings[i].mealType;

                cards[i].querySelector(
                    'input[type="number"]'
                ).value = settings[i].ratio;

            }

        }

        sessionStorage.removeItem("dietFoodSettings");

    } catch(e) {

        console.log(e);

    }
}

// 저장 전 검사
function checkForm() {

    var cards =
        document.querySelectorAll("#foodList .food-card");

    if(cards.length == 0) {

        alert("음식을 하나 이상 추가해주세요.");

        return false;
    }

    // 삭제로 인해 번호가 비어 있을 수 있으므로
    // 저장 전에 0번부터 다시 정렬
    for(var i = 0; i < cards.length; i++) {

        var inputs =
            cards[i].querySelectorAll("[name]");

        for(var j = 0; j < inputs.length; j++) {

            var oldName = inputs[j].name;

            inputs[j].name =
                oldName.replace(/[0-9]+$/, i);

        }

    }

    document.getElementById("food_count").value =
        cards.length;

    return true;
}

// 페이지가 열리면 선택한 음식들을 모두 추가
window.addEventListener("load", function() {

    var foods =
        document.querySelectorAll("#initialFoods > div");

    for(var i = 0; i < foods.length; i++) {

        addFood(foods[i]);

    }

    restoreFoodSettings();

    updateSelectedCount();

});

</script>

<%@ include file="../bottom.jsp"%>