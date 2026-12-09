<%@page import="java.net.URLEncoder"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="admin.ReportDTO"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%!
	// 화면에 찍기 전에 < > " & 바꾸기. 신고 사유, 댓글 내용에 태그 넣는 것 방지.
	String escapeHtml(String str) {
		if(str == null) {
			return "";
		}
		return str.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}

	// 긴 글은 앞부분만 자르기.
	String cutText(String str, int len) {
		if(str == null) {
			return "(삭제된 내용)";
		}
		return str.length() > len ? str.substring(0, len) + "..." : str;
	}
%>
<%
	// 탭 받기. WAIT=대기, APPROVED=블라인드, REJECTED=반려. 없으면 대기.
	String tab = request.getParameter("tab");
	if(tab == null || !tab.matches("WAIT|APPROVED|REJECTED")) {
		tab = "WAIT";
	}
	boolean isWaitTab = tab.equals("WAIT");
	boolean showAction = !tab.equals("REJECTED"); // 처리 칸은 대기(블라인드/반려), 블라인드(복구) 탭에서만.

	int pageSize = 10;
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d{1,5}") || pageNum.equals("0")) {
		pageNum = "1";
	}
	int currentPage = Integer.parseInt(pageNum);
	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow = currentPage * pageSize;

	AdminDAO addao = AdminDAO.getInstance();
	int waitCount = addao.getReportCount("WAIT");
	int approvedCount = addao.getReportCount("APPROVED");
	int rejectedCount = addao.getReportCount("REJECTED");
	int count = isWaitTab ? waitCount : (tab.equals("APPROVED") ? approvedCount : rejectedCount);

	ArrayList<ReportDTO> reportList = new ArrayList<ReportDTO>();
	if(count > 0) {
		reportList = addao.getReportList(startRow, endRow, tab);
	}
	// 화면 번호. 대기는 먼저 들어온 순서라 1번부터, 나머지는 큰 번호부터.
	int number = isWaitTab ? (currentPage - 1) * pageSize + 1 : count - (currentPage - 1) * pageSize;

	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">신고 관리</h2>

		<div class="admin-tabs">
			<a href="report_list.jsp?tab=WAIT" class="<%= isWaitTab ? "active" : "" %>">대기 <%= waitCount %></a>
			<a href="report_list.jsp?tab=APPROVED" class="<%= tab.equals("APPROVED") ? "active" : "" %>">블라인드 <%= approvedCount %></a>
			<a href="report_list.jsp?tab=REJECTED" class="<%= tab.equals("REJECTED") ? "active" : "" %>">반려 <%= rejectedCount %></a>
		</div>

		<table class="common-table">
			<tr>
				<th width="60">번호</th>
				<th width="70">대상</th>
				<th>내용</th>
				<th width="110">작성자</th>
				<th width="110">신고자</th>
				<th>사유</th>
				<th width="140">신고일</th>
<%
	if(showAction) {
%>
				<th width="140">처리</th>
<%
	}
%>
			</tr>
<%
	if(count == 0) {
%>
			<tr>
				<td colspan="<%= showAction ? 8 : 7 %>">해당하는 신고가 없습니다.</td>
			</tr>
<%
	} else {
		for(ReportDTO dto : reportList) {
%>
			<tr>
				<td><%= isWaitTab ? number++ : number-- %></td>
				<td>
					<%= dto.getTargetName() %>
					
<%
			// 같은 대상에 신고가 여러 건이면 건수 표시.
			if(isWaitTab && dto.getSameCount() > 1) {
%>
					<span class="report-same">신고 <%= dto.getSameCount() %>건</span>
<%
			}
%>
				</td>
				<td class="admin-td-left">
<%
			// 글로 가서 직접 확인할 수 있게 새 창 링크. 글 정보가 없으면 글자만.
			if(dto.getLinkPostId() > 0 && dto.getLinkCategory() != null) {
%>
					<a href="<%= ctx %>/board/post_list.jsp?category=<%= dto.getLinkCategory() %>&post_id=<%= dto.getLinkPostId() %>" target="_blank"><%= escapeHtml(cutText(dto.getTargetText(), 30)) %></a>
<%
			} else {
%>
					<%= escapeHtml(cutText(dto.getTargetText(), 30)) %>
<%
			}
%>
				</td>
				<td>
<%
			// 누르면 회원 관리에서 그 회원 검색. 바로 정지할 수 있게.
			if(dto.getWriterEmail() != null) {
%>
					<a href="member_list.jsp?keyword=<%= URLEncoder.encode(dto.getWriterEmail(), "UTF-8") %>" title="회원 관리에서 보기"><%= escapeHtml(dto.getWriterNick()) %></a>
<%
			} else {
%>
					<%= escapeHtml(dto.getWriterNick()) %>
<%
			}
			// 지금 블라인드된 글·댓글이 있으면 횟수 표시.
			if(dto.getWriterBlindCount() > 0) {
%>
					<span class="report-blind-count">블라인드 <%= dto.getWriterBlindCount() %>회</span>
<%
			}
%>
				</td>
				<td><%= escapeHtml(dto.getReporterNick()) %></td>
				<td class="admin-td-left"><%= escapeHtml(dto.getReason()) %></td>
				<td><%= sdf.format(dto.getRegDate()) %></td>
<%
			// 대기 탭: 블라인드 / 반려 버튼.
			if(isWaitTab) {
%>
				<td>
					<form action="report_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('이 <%= dto.getTargetName() %>을 블라인드 처리할까요? 같은 대상의 대기 신고도 같이 처리돼요.');">
						<input type="hidden" name="reportId" value="<%= dto.getReportId() %>">
						<input type="hidden" name="action" value="approve">
						<input type="hidden" name="pageNum" value="<%= currentPage %>">
						<button type="submit" class="admin-btn admin-btn-danger">블라인드</button>
					</form>
					<form action="report_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('문제없음으로 반려할까요?');">
						<input type="hidden" name="reportId" value="<%= dto.getReportId() %>">
						<input type="hidden" name="action" value="reject">
						<input type="hidden" name="pageNum" value="<%= currentPage %>">
						<button type="submit" class="admin-btn admin-btn-gray">반려</button>
					</form>
				</td>
<%
			} else if(tab.equals("APPROVED")) {
				// 블라인드 탭: 잘못 숨긴 것 되돌리기.
%>
				<td>
					<form action="report_proc.jsp" method="post" class="admin-inline-form"
						onsubmit="return confirm('블라인드를 해제할까요? 다시 보이게 되고 이 대상의 신고는 반려로 바뀌어요.');">
						<input type="hidden" name="reportId" value="<%= dto.getReportId() %>">
						<input type="hidden" name="action" value="restore">
						<input type="hidden" name="pageNum" value="<%= currentPage %>">
						<button type="submit" class="admin-btn admin-btn-ok">복구</button>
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
			<a href="report_list.jsp?tab=<%= tab %>&pageNum=<%= startPage - pageBlock %>">이전</a>
<%
		}// if

		for(int i = startPage; i <= endPage; i++) {
%>
			<a href="report_list.jsp?tab=<%= tab %>&pageNum=<%= i %>" class="<%= i == currentPage ? "active" : "" %>"><%= i %></a>
<%
		}// for

		if(endPage < pageCount) {
%>
			<a href="report_list.jsp?tab=<%= tab %>&pageNum=<%= startPage + pageBlock %>">다음</a>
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
