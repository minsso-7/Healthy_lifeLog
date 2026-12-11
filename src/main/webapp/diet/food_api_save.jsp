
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

    } catch(Exception e) {

        message = "API 검색 중 오류가 발생했습니다.";

        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>식단 API 검색 결과</title>
</head>

<body>

    <h2>식단 API 검색 결과</h2>

    <p><%= message %></p>

    <p>검색어 : <%= foodName == null ? "" : foodName %></p>

    <p>API 검색 결과 : <%= totalCount %>개</p>

    <p>새로 저장된 음식 : <%= insertCount %>개</p>

    <p>이미 저장된 음식은 중복 저장하지 않습니다.</p>

    <!-- 팝업 닫기 버튼 -->
    <button type="button" onclick="closeFoodPopup()">
        팝업 닫기
    </button>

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
