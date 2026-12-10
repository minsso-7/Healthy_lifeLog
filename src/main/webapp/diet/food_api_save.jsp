
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" import="diet.*, java.util.*" %>

<%
	request.setCharacterEncoding("UTF-8");
	
	String foodName = request.getParameter("foodName");
	
	if(foodName == null || foodName.trim().equals("")) {
	    out.println("검색할 음식 이름을 입력해 주세요.");
	} else {
	
	    // 1. 공공데이터 API 호출
	    FoodApi api = new FoodApi();
	    String json = api.searchFood(foodName);
	
	    // 2. JSON에서 음식 목록 추출
	    ArrayList<FoodDTO> foodList = api.parseFoodList(json);
	
	    // 3. 추출한 음식 정보를 DB에 저장
	    FoodDAO dao = FoodDAO.getInstance();
	    int insertCount = dao.insertApiFood(foodList);
	
	    out.println("<h2>API 음식 정보 저장 결과</h2>");
	    out.println("<p>검색어: " + foodName + "</p>");
	    out.println("<p>API 검색 결과: " + foodList.size() + "개</p>");
	    out.println("<p>새로 저장된 음식: " + insertCount + "개</p>");
	    out.println("<p><a href='diet_list.jsp'>음식 목록으로 이동</a></p>");
	}
%>
