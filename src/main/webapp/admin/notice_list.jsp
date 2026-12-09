<%@page import="java.net.URLEncoder"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="board.PostDto"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%!
	// 화면에 찍기 전에 < > " & 바꾸기. 제목에 태그 넣는 것 방지.
	String escapeHtml(String str) {
		if(str == null) {
			return "";
		}
		return str.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}
%>
<%
	request.setCharacterEncoding("UTF-8");

	// 제목 검색어 받기. 없으면 "" 넣기.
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

	AdminDAO addao = AdminDAO.getInstance();
	int count = addao.getNoticeCount(keyword);
	ArrayList<PostDto> noticeList = new ArrayList<PostDto>();
	if(count > 0) {
		noticeList = addao.getNoticeList(startRow, endRow, keyword);
	}
	int number = count - (currentPage - 1) * pageSize; // 화면 번호. 큰 번호부터 찍기.

	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

	// 페이지 이동할 때 검색어 같이 붙여서 이동.
	String searchParam = "keyword=" + URLEncoder.encode(keyword, "UTF-8");
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">공지사항</h2>

		<form action="notice_list.jsp" method="get" class="admin-search">
			<input type="text" name="keyword" value="<%= escapeHtml(keyword) %>" placeholder="제목" class="form-control">
			<button type="submit" class="btn btn-primary">검색</button>
			<a href="notice_list.jsp" class="btn btn-outline">초기화</a>
			<a href="notice_write.jsp" class="btn btn-primary admin-search-right">공지 쓰기</a>
		</form>

		<p class="admin-count">전체 <strong><%= count %></strong>건</p>

		<table class="common-table">
			<tr>
				<th width="70">번호</th>
				<th>제목</th>
				<th width="80">조회수</th>
				<th width="160">작성일</th>
				<th width="150">관리</th>
			</tr>
<%
	if(count == 0) {
%>
			<tr>
				<td colspan="5">공지사항이 없습니다.</td>
			</tr>
<%
	} else {
		for(PostDto dto : noticeList) {
%>
			<tr>
				<td><%= number-- %></td>
				<td class="admin-td-left">
					<a href="<%= ctx %><%= AdminDAO.NOTICE_URL %><%= dto.getPost_id() %>" target="_blank"><%= escapeHtml(dto.getSubject()) %></a>
				</td>
				<td><%= dto.getReadcount() %></td>
				<td><%= sdf.format(dto.getReg_date()) %></td>
				<td>
					<a href="notice_write.jsp?post_id=<%= dto.getPost_id() %>" class="admin-btn admin-btn-gray">수정</a>
					<form action="notice_delete_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('이 공지를 삭제할까요? 회원들에게 간 알림도 같이 지워져요.');">
						<input type="hidden" name="post_id" value="<%= dto.getPost_id() %>">
						<button type="submit" class="admin-btn admin-btn-danger">삭제</button>
					</form>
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
			<a href="notice_list.jsp?<%= searchParam %>&pageNum=<%= startPage - pageBlock %>">이전</a>
<%
		}// if

		for(int i = startPage; i <= endPage; i++) {
%>
			<a href="notice_list.jsp?<%= searchParam %>&pageNum=<%= i %>" class="<%= i == currentPage ? "active" : "" %>"><%= i %></a>
<%
		}// for

		if(endPage < pageCount) {
%>
			<a href="notice_list.jsp?<%= searchParam %>&pageNum=<%= startPage + pageBlock %>">다음</a>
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
