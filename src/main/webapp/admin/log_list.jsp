<%@page import="java.net.URLEncoder"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="admin.AccessLogDTO"%>
<%@page import="admin.AccessLogDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%!
	// 화면에 찍기 전에 < > " & 바꾸기. 닉네임에 태그 넣는 것 방지.
	String escapeHtml(String str) {
		if(str == null) {
			return "";
		}
		return str.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}
%>
<%
	request.setCharacterEncoding("UTF-8");

	// 검색값 받기. 없으면 "" 넣기.
	String searchNick = request.getParameter("searchNick");
	String startDate = request.getParameter("startDate");
	String endDate = request.getParameter("endDate");
	if(searchNick == null) {
		searchNick = "";
	}
	searchNick = searchNick.trim();
	// 날짜는 yyyy-mm-dd 모양일 때만 쓰기. 이상한 값은 "" 넣기.
	if(startDate == null || !startDate.matches("\\d{4}-\\d{2}-\\d{2}")) {
		startDate = "";
	}
	if(endDate == null || !endDate.matches("\\d{4}-\\d{2}-\\d{2}")) {
		endDate = "";
	}

	int pageSize = 10;
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d+") || pageNum.equals("0")) {
		pageNum = "1";
	}
	int currentPage = Integer.parseInt(pageNum);
	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow = currentPage * pageSize;

	AccessLogDAO aldao = AccessLogDAO.getInstance();
	int count = aldao.getLogCount(searchNick, startDate, endDate);
	ArrayList<AccessLogDTO> logList = new ArrayList<AccessLogDTO>();
	if(count > 0) {
		logList = aldao.getLogList(startRow, endRow, searchNick, startDate, endDate);
	}
	int number = count - (currentPage - 1) * pageSize; // 화면 번호. 큰 번호부터 찍기.

	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

	// 페이지 이동할 때 검색값 같이 붙여서 이동.
	String searchParam = "searchNick=" + URLEncoder.encode(searchNick, "UTF-8")
			+ "&startDate=" + startDate + "&endDate=" + endDate;
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">접속 로그</h2>

		<form action="log_list.jsp" method="get" class="admin-search">
			<input type="text" name="searchNick" value="<%= escapeHtml(searchNick) %>" placeholder="닉네임" class="form-control">
			<input type="date" name="startDate" value="<%= startDate %>" class="form-control">
			<span>~</span>
			<input type="date" name="endDate" value="<%= endDate %>" class="form-control">
			<button type="submit" class="btn btn-primary">검색</button>
			<a href="log_list.jsp" class="btn btn-outline">초기화</a>
		</form>

		<p class="admin-count">전체 <strong><%= count %></strong>건</p>

		<table class="common-table">
			<tr>
				<th width="80">번호</th>
				<th>닉네임</th>
				<th>이메일</th>
				<th width="160">IP</th>
				<th width="190">로그인 시간</th>
			</tr>
<%
	if(count == 0) {
%>
			<tr>
				<td colspan="5">접속 기록이 없습니다.</td>
			</tr>
<%
	} else {
		for(AccessLogDTO dto : logList) {
%>
			<tr>
				<td><%= number-- %></td>
				<td><%= escapeHtml(dto.getNickname()) %></td>
				<td><%= escapeHtml(dto.getEmail()) %></td>
				<td><%= dto.getIpAddress() %></td>
				<td><%= sdf.format(dto.getLoginDate()) %></td>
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
			<a href="log_list.jsp?<%= searchParam %>&pageNum=<%= startPage - pageBlock %>">이전</a>
<%
		}// if

		for(int i = startPage; i <= endPage; i++) {
%>
			<a href="log_list.jsp?<%= searchParam %>&pageNum=<%= i %>" class="<%= i == currentPage ? "active" : "" %>"><%= i %></a>
<%
		}// for

		if(endPage < pageCount) {
%>
			<a href="log_list.jsp?<%= searchParam %>&pageNum=<%= startPage + pageBlock %>">다음</a>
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
