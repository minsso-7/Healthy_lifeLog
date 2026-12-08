<%@page import="java.net.URLEncoder"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%--
	회원 정지 / 정지 해제 처리 (member_list.jsp 에서 post)
	처리 후 보던 검색 조건, 페이지로 돌아가기.
--%>
<%
	request.setCharacterEncoding("UTF-8");

	String memberId = request.getParameter("memberId");
	String newStatus = request.getParameter("newStatus");
	String searchStatus = request.getParameter("searchStatus");
	String searchRole = request.getParameter("searchRole");
	String keyword = request.getParameter("keyword");
	String pageNum = request.getParameter("pageNum");

	// 돌아갈 주소 만들기. 이상한 값은 빼기.
	if(searchStatus == null || !searchStatus.matches("ACTIVE|INACTIVE|BANNED|WITHDRAWN")) {
		searchStatus = "";
	}
	if(searchRole == null || !searchRole.matches("USER|COACH|ADMIN")) {
		searchRole = "";
	}
	if(keyword == null) {
		keyword = "";
	}
	if(pageNum == null || !pageNum.matches("\\d{1,5}")) {
		pageNum = "1";
	}
	String backUrl = "member_list.jsp?searchStatus=" + searchStatus + "&searchRole=" + searchRole
			+ "&keyword=" + URLEncoder.encode(keyword.trim(), "UTF-8") + "&pageNum=" + pageNum;

	// get 으로 주소 치고 들어오는 것 방지.
	if(!"POST".equalsIgnoreCase(request.getMethod())) {
		response.sendRedirect(backUrl);
		return;
	}

	String msg;
	if(memberId == null || !memberId.matches("\\d+") || newStatus == null || !newStatus.matches("ACTIVE|BANNED")) {
		msg = "잘못된 요청입니다.";
	} else if(Integer.parseInt(memberId) == adminCheckId.intValue()) {
		msg = "본인 계정은 바꿀 수 없습니다."; // 관리자 본인 정지 방지.
	} else {
		int cnt = AdminDAO.getInstance().updateMemberStatus(Integer.parseInt(memberId), newStatus);
		if(cnt == 1) {
			msg = newStatus.equals("BANNED") ? "회원을 정지했습니다." : "정지를 해제했습니다.";
		} else {
			msg = "바꿀 수 없는 회원입니다. (관리자 또는 탈퇴 회원)";
		}
	}
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "<%= backUrl %>";
</script>
