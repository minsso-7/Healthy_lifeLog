<%@page import="java.net.URLEncoder"%>
<%@page import="java.util.ArrayList"%>
<%@page import="exercise.ExerciseMasterDto"%>
<%@page import="admin.MasterDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/master_check.jsp" %>
<%!
	// 화면에 찍기 전에 < > " & 바꾸기. 종목 이름에 태그 넣는 것 방지.
	String escapeHtml(String str) {
		if(str == null) {
			return "";
		}
		return str.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}
%>
<%
	request.setCharacterEncoding("UTF-8");

	// 분류 필터, 이름 검색어 받기. 정해진 분류 아니면 "" (전체).
	String[] categories = {"유산소", "근력", "유연성", "기타"};
	String category = request.getParameter("category");
	if(category == null || !category.matches("유산소|근력|유연성|기타")) {
		category = "";
	}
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
	int count = mdao.getExerciseCount(category, keyword);
	ArrayList<ExerciseMasterDto> exerciseList = new ArrayList<ExerciseMasterDto>();
	if(count > 0) {
		exerciseList = mdao.getExerciseList(startRow, endRow, category, keyword);
	}
	int number = (currentPage - 1) * pageSize + 1;

	// 페이지 이동할 때 검색값 같이 붙여서 이동.
	String searchParam = "category=" + URLEncoder.encode(category, "UTF-8") + "&keyword=" + URLEncoder.encode(keyword, "UTF-8");
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">운동 종목 관리</h2>

		<form action="exercise_master_list.jsp" method="get" class="admin-search">
			<select name="category" class="form-control">
				<option value="">전체 분류</option>
<%
	for(String c : categories) {
%>
				<option value="<%= c %>" <%= c.equals(category) ? "selected" : "" %>><%= c %></option>
<%
	}
%>
			</select>
			<input type="text" name="keyword" value="<%= escapeHtml(keyword) %>" placeholder="종목 이름" class="form-control">
			<button type="submit" class="btn btn-primary">검색</button>
			<a href="exercise_master_list.jsp" class="btn btn-outline">초기화</a>
			<a href="exercise_master_write.jsp" class="btn btn-primary admin-search-right">종목 추가</a>
		</form>

		<p class="admin-count">전체 <strong><%= count %></strong>개 · MET 은 운동 소모 칼로리 계산(MET x 체중 x 시간)에 쓰여요</p>

		<table class="common-table">
			<tr>
				<th width="70">번호</th>
				<th>종목</th>
				<th width="100">분류</th>
				<th width="90">MET</th>
				<th width="110">사용 기록</th>
				<th width="140">관리</th>
			</tr>
<%
	if(count == 0) {
%>
			<tr>
				<td colspan="6">운동 종목이 없습니다.</td>
			</tr>
<%
	} else {
		for(ExerciseMasterDto dto : exerciseList) {
			int useCount = mdao.getExerciseUseCount(dto.getExercise_id());
%>
			<tr>
				<td><%= number++ %></td>
				<td class="admin-td-left"><%= escapeHtml(dto.getExercise_name()) %></td>
				<td><%= dto.getCategory() %></td>
				<td><%= dto.getMet_value() %></td>
				<td class="master-used"><%= useCount > 0 ? useCount + "건" : "-" %></td>
				<td>
					<a href="exercise_master_write.jsp?id=<%= dto.getExercise_id() %>" class="admin-btn admin-btn-gray">수정</a>
<%
			// 기록에서 쓰는 종목은 삭제 버튼 숨기기.
			if(useCount == 0) {
%>
					<form action="exercise_master_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('이 종목을 삭제할까요?');">
						<input type="hidden" name="action" value="delete">
						<input type="hidden" name="id" value="<%= dto.getExercise_id() %>">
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
			<a href="exercise_master_list.jsp?<%= searchParam %>&pageNum=<%= startPage - pageBlock %>">이전</a>
<%
		}// if

		for(int i = startPage; i <= endPage; i++) {
%>
			<a href="exercise_master_list.jsp?<%= searchParam %>&pageNum=<%= i %>" class="<%= i == currentPage ? "active" : "" %>"><%= i %></a>
<%
		}// for

		if(endPage < pageCount) {
%>
			<a href="exercise_master_list.jsp?<%= searchParam %>&pageNum=<%= startPage + pageBlock %>">다음</a>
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
