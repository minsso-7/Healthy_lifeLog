
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>음식 영양정보 검색</title>

<!-- 프로젝트 공용 CSS -->
<link rel="stylesheet" href="<%= ctx %>/style.css">

<style>
    /* 팝업 전용 CSS */

    .popup-card {
        width: 100%;
        max-width: 550px;
        margin: 20px auto;
        padding: 30px;
        background-color: white;
        border: 1px solid #e5e7eb;
        border-radius: 12px;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
    }

    .popup-title {
        margin: 0 0 10px;
        color: #111827;
        font-size: 22px;
        text-align: center;
    }

    .popup-description {
        margin-bottom: 25px;
        color: #6b7280;
        font-size: 14px;
        text-align: center;
    }

    .popup-input {
        width: 100%;
        padding: 13px;
        margin-bottom: 15px;
        border: 1px solid #d1d5db;
        border-radius: 6px;
        font-size: 15px;
    }

    .popup-input:focus {
        outline: none;
        border-color: #16a34a;
    }

    .popup-button {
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

    .popup-button:hover {
        background-color: #15803d;
    }

    .popup-info {
        margin-top: 20px;
        padding: 15px;
        background-color: #f0fdf4;
        border-radius: 8px;
        color: #166534;
        font-size: 13px;
        line-height: 1.6;
    }

    .close-button {
        width: 100%;
        padding: 11px;
        margin-top: 12px;
        background-color: #6b7280;
        color: white;
        border: none;
        border-radius: 6px;
        font-size: 14px;
        cursor: pointer;
    }

    .close-button:hover {
        background-color: #4b5563;
    }
</style>

</head>

<body>

<div class="popup-card">

    <h2 class="popup-title">
        음식 영양정보 검색
    </h2>

    <p class="popup-description">
        공공데이터에서 음식의 영양정보를 검색합니다.
    </p>

    <!-- 음식 검색 및 DB 저장 -->
    <form action="<%= ctx %>/diet/food_api_save.jsp"
          method="get">
 
        <input type="text"
            name="foodName"
            class="popup-input"
            placeholder="음식 이름 입력 (예: 고구마, 사과, 바나나)"
            required>

        <button type="submit" class="popup-button">
            검색 및 저장
        </button>

    </form>

    <!-- 안내사항 -->
    <div class="popup-info">

        <strong>안내사항</strong><br>

        1. 음식 이름을 입력하고 검색 버튼을 누르세요.<br>
        2. 공공데이터에서 음식 영양정보를 가져옵니다.<br>
        3. 검색 결과는 데이터베이스에 저장됩니다.<br>
        4. 이미 저장된 음식은 중복 저장되지 않습니다.

    </div>

    <!-- 팝업 닫기 -->
    <button type="button"
        class="close-button"
        onclick="window.close()">

        팝업 닫기

    </button>

</div>

</body>
</html>
