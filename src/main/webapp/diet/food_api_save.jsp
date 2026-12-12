
<%@page import="diet.*"%>
<%@page import="java.util.*"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    String foodName = request.getParameter("foodName");

    int insertCount = 0;
    int totalCount = 0;

    String message = "";
    boolean success = false;

    try {

        // API 객체 생성
        FoodApi api = new FoodApi();

        // 공공데이터 API 검색
        String json = api.searchFood(foodName);

        // JSON 데이터를 FoodDTO 목록으로 변환
        ArrayList<FoodDTO> foodList = api.parseFoodList(json);

        totalCount = foodList.size();

        // Oracle DB에 음식 정보 저장
        FoodDAO dao = FoodDAO.getInstance();

        insertCount = dao.insertApiFood(foodList);

        message = "API 검색 및 저장이 완료되었습니다.";
        success = true;

    } catch(Exception e) {

        message = "API 검색 중 오류가 발생했습니다.";

        e.printStackTrace();
    }

    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>식단 API 검색 결과</title>

<!-- 공용 CSS -->
<link rel="stylesheet" href="<%= ctx %>/style.css">

<style>
    /* 검색 결과 팝업 전용 CSS */

    .result-card {
        width: 100%;
        max-width: 550px;
        margin: 20px auto;
        padding: 30px;
        background-color: white;
        border: 1px solid #e5e7eb;
        border-radius: 12px;
        box-shadow: 0 4px 15px rgba(0, 0, 0, 0.06);
    }

    .result-title {
        margin: 0 0 25px;
        color: #111827;
        font-size: 23px;
        text-align: center;
    }

    .result-status {
        padding: 15px;
        margin-bottom: 20px;
        border-radius: 8px;
        text-align: center;
        font-size: 15px;
        font-weight: bold;
    }

    .success {
        background-color: #f0fdf4;
        color: #15803d;
    }

    .error {
        background-color: #fef2f2;
        color: #dc2626;
    }

    .result-info {
        margin-bottom: 20px;
        border: 1px solid #e5e7eb;
        border-radius: 8px;
        overflow: hidden;
    }

    .result-row {
        display: flex;
        justify-content: space-between;
        padding: 15px;
        border-bottom: 1px solid #e5e7eb;
        font-size: 14px;
    }

    .result-row:last-child {
        border-bottom: none;
    }

    .result-label {
        color: #6b7280;
    }

    .result-value {
        color: #111827;
        font-weight: bold;
    }

    .result-notice {
        padding: 15px;
        margin-bottom: 20px;
        background-color: #f0fdf4;
        border-radius: 8px;
        color: #166534;
        font-size: 13px;
        line-height: 1.6;
    }

    .close-button {
        width: 100%;
        padding: 13px;
        background-color: #16a34a;
        color: white;
        border: none;
        border-radius: 6px;
        font-size: 15px;
        font-weight: bold;
        cursor: pointer;
    }

    .close-button:hover {
        background-color: #15803d;
    }
</style>

</head>

<body>

<div class="result-card">

    <h2 class="result-title">음식 검색 결과</h2>

    <div class="result-status <%= success ? "success" : "error" %>">
        <%= message %>
    </div>

    <div class="result-info">

        <div class="result-row">
            <span class="result-label">검색어</span>

            <span class="result-value">
                <%= foodName == null ? "" : foodName %>
            </span>
        </div>

        <div class="result-row">
            <span class="result-label">API 검색 결과</span>

            <span class="result-value">
                <%= totalCount %>개
            </span>
        </div>

        <div class="result-row">
            <span class="result-label">새로 저장된 음식</span>

            <span class="result-value">
                <%= insertCount %>개
            </span>
        </div>

    </div>

    <div class="result-notice">
        <strong>안내사항</strong><br>
        검색한 음식 정보는 데이터베이스에 저장됩니다.<br>
        이미 저장된 음식은 중복으로 저장되지 않습니다.
    </div>

    <!-- 팝업 닫기 -->
    <button type="button"
        class="close-button"
        onclick="closeFoodPopup()">

        팝업 닫기

    </button>

</div>

<script>
function closeFoodPopup() {

    // 부모 페이지 새로고침
    if(window.opener && !window.opener.closed) {
        window.opener.location.reload();
    }

    // 현재 팝업 닫기
    window.close();
}
</script>

</body>
</html>
