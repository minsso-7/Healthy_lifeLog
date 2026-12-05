<%@page import="admin.NotificationDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	내 읽은 알림 모두 삭제 후 목록으로 이동 (안 읽은 알림은 남김)
--%>
<%
	Integer notiLoginId = (Integer) session.getAttribute("userId");
	if(notiLoginId == null) {
%>
<script type="text/javascript">
	alert("로그인이 필요합니다.");
	location.href = "<%= request.getContextPath() %>/user/login.jsp";
</script>
<%
		return;
	}

	// 돌아갈 목록 종류 필터. 정해진 값 아니면 "" 넣기.
	String type = request.getParameter("type");
	if(type == null || !type.matches("COMMENT|COACH|REPORT|REMIND|NOTICE")) {
		type = "";
	}

	NotificationDAO.getInstance().deleteReadNoti(notiLoginId);
	response.sendRedirect("noti_list.jsp?type=" + type);
%>
