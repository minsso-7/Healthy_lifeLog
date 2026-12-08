<%@page import="java.util.ArrayList"%>
<%@page import="user.usersDto"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%!
	// 화면에 찍기 전에 < > " & 바꾸기. 자격증 칸에 태그 넣는 것 방지.
	String escapeHtml(String str) {
		if(str == null) {
			return "";
		}
		return str.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}
%>
<%
	// 탭 받기. WAIT=대기, APPROVED=승인됨, REJECTED=반려됨. 없으면 대기.
	String tab = request.getParameter("tab");
	if(tab == null || !tab.matches("WAIT|APPROVED|REJECTED")) {
		tab = "WAIT";
	}
	boolean isWaitTab = tab.equals("WAIT");

	int pageSize = 10;
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d+") || pageNum.equals("0")) {
		pageNum = "1";
	}
	int currentPage = Integer.parseInt(pageNum);
	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow = currentPage * pageSize;

	AdminDAO addao = AdminDAO.getInstance();
	int waitCount = addao.getCoachCount("WAIT");
	int approvedCount = addao.getCoachCount("APPROVED");
	int rejectedCount = addao.getCoachCount("REJECTED");
	int count = isWaitTab ? waitCount : (tab.equals("APPROVED") ? approvedCount : rejectedCount);

	ArrayList<usersDto> coachList = new ArrayList<usersDto>();
	if(count > 0) {
		coachList = addao.getCoachList(startRow, endRow, tab);
	}
	// 화면 번호. 대기는 먼저 신청한 순서라 1번부터, 나머지는 큰 번호부터.
	int number = isWaitTab ? (currentPage - 1) * pageSize + 1 : count - (currentPage - 1) * pageSize;
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">코치 승인</h2>

		<div class="admin-tabs">
			<a href="coach_list.jsp?tab=WAIT" class="<%= isWaitTab ? "active" : "" %>">대기 <%= waitCount %></a>
			<a href="coach_list.jsp?tab=APPROVED" class="<%= tab.equals("APPROVED") ? "active" : "" %>">승인됨 <%= approvedCount %></a>
			<a href="coach_list.jsp?tab=REJECTED" class="<%= tab.equals("REJECTED") ? "active" : "" %>">반려됨 <%= rejectedCount %></a>
		</div>

		<table class="common-table">
			<tr>
				<th width="70">번호</th>
				<th>이메일</th>
				<th width="140">닉네임</th>
				<th>신청 자격증</th>
				<th width="120">가입일</th>
<%
	if(isWaitTab) {
%>
				<th width="150">처리</th>
<%
	}
%>
			</tr>
<%
	if(count == 0) {
%>
			<tr>
				<td colspan="<%= isWaitTab ? 6 : 5 %>">해당하는 신청이 없습니다.</td>
			</tr>
<%
	} else {
		for(usersDto dto : coachList) {
%>
			<tr>
				<td><%= isWaitTab ? number++ : number-- %></td>
				<td><%= escapeHtml(dto.getEmail()) %></td>
				<td><%= escapeHtml(dto.getNickname()) %></td>
				<td class="admin-td-left"><%= escapeHtml(dto.getLicense_info()) %></td>
				<td><%= dto.getReg_date() %></td>
<%
			// 처리 버튼은 대기 탭에서만 보이기.
			if(isWaitTab) {
%>
				<td>
					<form action="coach_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('코치로 승인할까요?');">
						<input type="hidden" name="coachId" value="<%= dto.getUser_id() %>">
						<input type="hidden" name="action" value="approve">
						<input type="hidden" name="pageNum" value="<%= currentPage %>">
						<button type="submit" class="admin-btn admin-btn-ok">승인</button>
					</form>
					<form action="coach_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return askReason(this);">
						<input type="hidden" name="coachId" value="<%= dto.getUser_id() %>">
						<input type="hidden" name="action" value="reject">
						<input type="hidden" name="reason" value="">
						<input type="hidden" name="pageNum" value="<%= currentPage %>">
						<button type="submit" class="admin-btn admin-btn-danger">반려</button>
					</form>
				</td>
<%
			}
%>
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
			<a href="coach_list.jsp?tab=<%= tab %>&pageNum=<%= startPage - pageBlock %>">이전</a>
<%
		}// if

		for(int i = startPage; i <= endPage; i++) {
%>
			<a href="coach_list.jsp?tab=<%= tab %>&pageNum=<%= i %>" class="<%= i == currentPage ? "active" : "" %>"><%= i %></a>
<%
		}// for

		if(endPage < pageCount) {
%>
			<a href="coach_list.jsp?tab=<%= tab %>&pageNum=<%= startPage + pageBlock %>">다음</a>
<%
		}// if
%>
		</div>
<%
	}// if
%>
	</section>
</div>

<script type="text/javascript">
	// 반려 사유 받기. 취소 누르면 반려 안 하기.
	function askReason(f) {
		var reason = prompt("반려 사유를 적어 주세요. (50자 이내, 비워도 됨)", "");
		if(reason == null) {
			return false;
		}
		f.reason.value = reason;
		return true;
	}
</script>

<%@ include file="/bottom.jsp" %>
