<%@page import="java.net.URLEncoder"%>
<%@page import="java.util.ArrayList"%>
<%@page import="user.usersDto"%>
<%@page import="admin.AdminDAO"%>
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

	// 권한 글자 바꾸기.
	String getRoleName(String role) {
		if("ADMIN".equals(role)) {
			return "관리자";
		} else if("COACH".equals(role)) {
			return "코치";
		}
		return "일반";
	}

	// 상태 글자 바꾸기.
	String getStatusName(String status) {
		if("BANNED".equals(status)) {
			return "정지";
		} else if("WITHDRAWN".equals(status)) {
			return "탈퇴";
		} else if("INACTIVE".equals(status)) {
			return "휴면";
		}
		return "정상";
	}
%>
<%
	request.setCharacterEncoding("UTF-8");

	// 검색값 받기. 정해진 값 아니면 "" (전체).
	String searchStatus = request.getParameter("searchStatus");
	String searchRole = request.getParameter("searchRole");
	String keyword = request.getParameter("keyword");
	if(searchStatus == null || !searchStatus.matches("ACTIVE|INACTIVE|BANNED|WITHDRAWN")) {
		searchStatus = "";
	}
	if(searchRole == null || !searchRole.matches("USER|COACH|ADMIN")) {
		searchRole = "";
	}
	if(keyword == null) {
		keyword = "";
	}
	keyword = keyword.trim();

	int pageSize = 10;
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d+") || pageNum.equals("0")) {
		pageNum = "1";
	}
	int currentPage = Integer.parseInt(pageNum);
	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow = currentPage * pageSize;

	AdminDAO addao = AdminDAO.getInstance();
	int count = addao.getMemberCount(searchStatus, searchRole, keyword);
	ArrayList<usersDto> memberList = new ArrayList<usersDto>();
	if(count > 0) {
		memberList = addao.getMemberList(startRow, endRow, searchStatus, searchRole, keyword);
	}
	int number = count - (currentPage - 1) * pageSize; // 화면 번호. 큰 번호부터 찍기.

	// 페이지 이동할 때 검색값 같이 붙여서 이동.
	String searchParam = "searchStatus=" + searchStatus + "&searchRole=" + searchRole
			+ "&keyword=" + URLEncoder.encode(keyword, "UTF-8");
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">회원 관리</h2>

		<form action="member_list.jsp" method="get" class="admin-search">
			<select name="searchStatus" class="form-control">
				<option value="">전체 상태</option>
				<option value="ACTIVE" <%= searchStatus.equals("ACTIVE") ? "selected" : "" %>>정상</option>
				<option value="BANNED" <%= searchStatus.equals("BANNED") ? "selected" : "" %>>정지</option>
				<option value="INACTIVE" <%= searchStatus.equals("INACTIVE") ? "selected" : "" %>>휴면</option>
				<option value="WITHDRAWN" <%= searchStatus.equals("WITHDRAWN") ? "selected" : "" %>>탈퇴</option>
			</select>
			<select name="searchRole" class="form-control">
				<option value="">전체 권한</option>
				<option value="USER" <%= searchRole.equals("USER") ? "selected" : "" %>>일반</option>
				<option value="COACH" <%= searchRole.equals("COACH") ? "selected" : "" %>>코치</option>
				<option value="ADMIN" <%= searchRole.equals("ADMIN") ? "selected" : "" %>>관리자</option>
			</select>
			<input type="text" name="keyword" value="<%= escapeHtml(keyword) %>" placeholder="이메일 또는 닉네임" class="form-control">
			<button type="submit" class="btn btn-primary">검색</button>
			<a href="member_list.jsp" class="btn btn-outline">초기화</a>
		</form>

		<p class="admin-count">전체 <strong><%= count %></strong>명</p>

		<table class="common-table">
			<tr>
				<th width="70">번호</th>
				<th>이메일</th>
				<th>닉네임</th>
				<th width="80">권한</th>
				<th width="80">상태</th>
				<th width="120">가입일</th>
				<th width="190">관리</th>
			</tr>
<%
	if(count == 0) {
%>
			<tr>
				<td colspan="7">회원이 없습니다.</td>
			</tr>
<%
	} else {
		for(usersDto dto : memberList) {
			String memberStatus = dto.getStatus();
%>
			<tr>
				<td><%= number-- %></td>
				<td><%= escapeHtml(dto.getEmail()) %></td>
				<td><%= escapeHtml(dto.getNickname()) %></td>
				<td><%= getRoleName(dto.getRole()) %></td>
				<td><span class="status-badge status-<%= memberStatus %>"><%= getStatusName(memberStatus) %></span></td>
				<td><%= dto.getReg_date() %></td>
				<td>
<%
			// 관리자, 탈퇴 회원은 버튼 안 보이기.
			if("ADMIN".equals(dto.getRole()) || "WITHDRAWN".equals(memberStatus)) {
%>
					-
<%
			} else {
				boolean isBanned = "BANNED".equals(memberStatus);
%>
					<form action="member_status_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('<%= isBanned ? "정지를 해제할까요?" : "이 회원을 정지할까요? 정지되면 로그인할 수 없어요." %>');">
						<input type="hidden" name="memberId" value="<%= dto.getUser_id() %>">
						<input type="hidden" name="newStatus" value="<%= isBanned ? "ACTIVE" : "BANNED" %>">
						<input type="hidden" name="searchStatus" value="<%= searchStatus %>">
						<input type="hidden" name="searchRole" value="<%= searchRole %>">
						<input type="hidden" name="keyword" value="<%= escapeHtml(keyword) %>">
						<input type="hidden" name="pageNum" value="<%= currentPage %>">
						<button type="submit" class="admin-btn <%= isBanned ? "admin-btn-ok" : "admin-btn-danger" %>"><%= isBanned ? "정지 해제" : "정지" %></button>
					</form>
<%
				// 코치는 일반 회원으로 내리는 버튼 같이 보이기.
				if("COACH".equals(dto.getRole())) {
%>
					<form action="member_role_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('코치 권한을 해제할까요? 일반 회원으로 바뀌어요.');">
						<input type="hidden" name="memberId" value="<%= dto.getUser_id() %>">
						<input type="hidden" name="searchStatus" value="<%= searchStatus %>">
						<input type="hidden" name="searchRole" value="<%= searchRole %>">
						<input type="hidden" name="keyword" value="<%= escapeHtml(keyword) %>">
						<input type="hidden" name="pageNum" value="<%= currentPage %>">
						<button type="submit" class="admin-btn admin-btn-gray">코치 해제</button>
					</form>
<%
				}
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
			<a href="member_list.jsp?<%= searchParam %>&pageNum=<%= startPage - pageBlock %>">이전</a>
<%
		}// if

		for(int i = startPage; i <= endPage; i++) {
%>
			<a href="member_list.jsp?<%= searchParam %>&pageNum=<%= i %>" class="<%= i == currentPage ? "active" : "" %>"><%= i %></a>
<%
		}// for

		if(endPage < pageCount) {
%>
			<a href="member_list.jsp?<%= searchParam %>&pageNum=<%= startPage + pageBlock %>">다음</a>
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
