<%@page import="diet.FoodDTO"%>
<%@page import="java.util.ArrayList"%>
<%@page import="diet.FoodDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ include file="../top.jsp" %>
<%	
	request.setCharacterEncoding("UTF-8");

	String foodName = request.getParameter("foodName");
	
	FoodDAO dao = FoodDAO.getInstance();
	
	ArrayList<FoodDTO> list;
	
	if(foodName == null || foodName.equals("")) {
		list = dao.getFoodlist();
	}else{
		list = dao.searchFood(foodName);
	}
	FoodDTO selectFood = null;
	
	String foodId = request.getParameter("food_id");

	if(foodId != null) {
	    selectFood = dao.getFood(Integer.parseInt(foodId));
	}
%>
<div class="card">
	<h2 class="page-title">식단 기록</h2>
	<h3>음식 목록</h3>
	<form action="diet_list.jsp" method="get">

    	<input type="text" name="foodName"
      	  	placeholder="음식 이름을 입력하세요"
        	value="<%= foodName == null ? "" : foodName %>">

   		<input type="submit" value="검색">

    	<a href="diet_list.jsp">전체 목록</a>

	</form>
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
			for(int i=0;i<list.size();i++){
				FoodDTO dto = list.get(i);
		%>
		<tr>
			<td>
			 <a href="diet_insert.jsp?food_id=<%= dto.getFood_id() %>">
			  <%= dto.getFood_name() %>
			</a></td>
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
</div>

<%@ include file="../bottom.jsp" %>
