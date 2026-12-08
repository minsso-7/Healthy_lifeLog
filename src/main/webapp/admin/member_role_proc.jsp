<%@page import="java.net.URLEncoder"%>
<%@page import="admin.NotificationDAO"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%--
	코치 권한 해제 처리 (member_list.jsp 에서 post)
	일반 회원으로 내리고 COACH 알림 보내기. 처리 후 보던 검색 조건, 페이지로 돌아가기.
--%>
<%
	request.setCharacterEncoding("UTF-8");

	String memberId = request.getParameter("memberId");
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
	if(memberId == null || !memberId.matches("\\d+")) {
		msg = "잘못된 요청입니다.";
	} else {
		int coachUserId = Integer.parseInt(memberId);
		if(AdminDAO.getInstance().revokeCoach(coachUserId) == 1) {
			NotificationDAO.getInstance().insertNoti(coachUserId, NotificationDAO.TYPE_COACH,
					"코치 권한이 해제되어 일반 회원으로 바뀌었어요.", "/user/mypage.jsp");
			msg = "코치 권한을 해제했습니다.";
		} else {
			msg = "이미 코치가 아닌 회원입니다."; // 두 번 누른 경우. 알림 중복 방지.
		}
	}
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "<%= backUrl %>";
</script>
