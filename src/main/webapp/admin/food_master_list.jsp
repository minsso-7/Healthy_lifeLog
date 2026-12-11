<%@page import="java.net.URLEncoder"%>
<%@page import="java.util.ArrayList"%>
<%@page import="diet.FoodDTO"%>
<%@page import="admin.MasterDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/master_check.jsp" %>
<%!
	// 화면에 찍기 전에 < > " & 바꾸기. 음식 이름에 태그 넣는 것 방지.
	String escapeHtml(String str) {
		if(str == null) {
			return "";
		}
		return str.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}

	// 소수점 .0 은 빼고 보이기. 예) 12.0 -> 12, 12.5 -> 12.5
	String num(double d) {
		return d == Math.floor(d) ? String.valueOf((long) d) : String.valueOf(d);
	}
%>
<%
	request.setCharacterEncoding("UTF-8");

	// 이름 검색어 받기.
	String keyword = request.getParameter("keyword");
	if(keyword == null) {
		keyword = "";
	}
	keyword = keyword.trim();

	int pageSize = 10;
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d{1,5}") || pageNum.equals("0")) {
		pageNum = "1";
	}
	int currentPage = Integer.parseInt(pageNum);
	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow = currentPage * pageSize;

	MasterDAO mdao = MasterDAO.getInstance();
	int count = mdao.getFoodCount(keyword);
	ArrayList<FoodDTO> foodList = new ArrayList<FoodDTO>();
	if(count > 0) {
		foodList = mdao.getFoodList(startRow, endRow, keyword);
	}
	int number = count - (currentPage - 1) * pageSize; // 최근 추가한 음식이 위라 큰 번호부터.

	// 페이지 이동할 때 검색어 같이 붙여서 이동.
	String searchParam = "keyword=" + URLEncoder.encode(keyword, "UTF-8");
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">음식 정보 관리</h2>

		<form action="food_master_list.jsp" method="get" class="admin-search">
			<input type="text" name="keyword" value="<%= escapeHtml(keyword) %>" placeholder="음식 이름" class="form-control">
			<button type="submit" class="btn btn-primary">검색</button>
			<a href="food_master_list.jsp" class="btn btn-outline">초기화</a>
			<a href="food_master_write.jsp" class="btn btn-primary admin-search-right">음식 추가</a>
		</form>

		<p class="admin-count">전체 <strong><%= count %></strong>개 · <span class="master-badge">API</span> 표시는 식약처 공공데이터에서 가져온 음식이에요</p>

		<table class="common-table">
			<tr>
				<th width="70">번호</th>
				<th>음식</th>
				<th width="90">1회 제공량</th>
				<th width="90">칼로리</th>
				<th width="170">탄 / 단 / 지 (g)</th>
				<th width="90">사용 기록</th>
				<th width="140">관리</th>
			</tr>
<%
	if(count == 0) {
%>
			<tr>
				<td colspan="7">음식이 없습니다.</td>
			</tr>
<%
	} else {
		for(FoodDTO dto : foodList) {
			int useCount = mdao.getFoodUseCount(dto.getFood_id());
%>
			<tr>
				<td><%= number-- %></td>
				<td class="admin-td-left">
					<%= escapeHtml(dto.getFood_name()) %>
					<% if(dto.getApi_food_code() != null) { %><span class="master-badge">API</span><% } %>
				</td>
				<td><%= dto.getServing_size() %>g</td>
				<td><%= num(dto.getCalories()) %>kcal</td>
				<td><%= num(dto.getCarbs()) %> / <%= num(dto.getProtein()) %> / <%= num(dto.getFat()) %></td>
				<td class="master-used"><%= useCount > 0 ? useCount + "건" : "-" %></td>
				<td>
					<a href="food_master_write.jsp?id=<%= dto.getFood_id() %>" class="admin-btn admin-btn-gray">수정</a>
<%
			// 식단 기록에서 쓰는 음식은 삭제 버튼 숨기기.
			if(useCount == 0) {
%>
					<form action="food_master_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('이 음식을 삭제할까요?');">
						<input type="hidden" name="action" value="delete">
						<input type="hidden" name="id" value="<%= dto.getFood_id() %>">
						<input type="hidden" name="keyword" value="<%= escapeHtml(keyword) %>">
						<input type="hidden" name="pageNum" value="<%= currentPage %>">
						<button type="submit" class="admin-btn admin-btn-danger">삭제</button>
					</form>
<%
			}
%>
				</td>
			</tr>
<%
		}// for
	}// else
%>
		</table>

<%
	if(count > 0) {
		int pageCount = count / pageSize + (count % pageSize == 0 ? 0 : 1);
		int pageBlock = 10;
		int startPage = ((currentPage - 1) / pageBlock * pageBlock) + 1;
		int endPage = startPage + pageBlock - 1;
		if(endPage > pageCount) {
			endPage = pageCount;
		}
%>
		<div class="admin-paging">
<%
		if(startPage > pageBlock) {
%>
			<a href="food_master_list.jsp?<%= searchParam %>&pageNum=<%= startPage - pageBlock %>">이전</a>
<%
		}// if

		for(int i = startPage; i <= endPage; i++) {
%>
			<a href="food_master_list.jsp?<%= searchParam %>&pageNum=<%= i %>" class="<%= i == currentPage ? "active" : "" %>"><%= i %></a>
<%
		}// for

		if(endPage < pageCount) {
%>
			<a href="food_master_list.jsp?<%= searchParam %>&pageNum=<%= startPage + pageBlock %>">다음</a>
<%
		}// if
%>
		</div>
<%
	}// if
%>
	</section>
</div>

<%@ include file="/bottom.jsp" %>
