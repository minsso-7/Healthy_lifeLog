<%@page import="admin.NotificationDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	알림 1개 삭제 후 보던 목록 페이지로 이동
	noti_list.jsp 삭제 버튼(post)에서 notiId, pageNum, type 받음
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

	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d+")) {
		pageNum = "1";
	}

	// 돌아갈 목록 종류 필터. 정해진 값 아니면 "" 넣기.
	String type = request.getParameter("type");
	if(type == null || !type.matches("COMMENT|COACH|REPORT|REMIND|NOTICE")) {
		type = "";
	}

	// 알림 번호 숫자일 때만 삭제. 남의 알림은 DAO 에서 안 지워짐.
	String notiIdStr = request.getParameter("notiId");
	if(notiIdStr != null && notiIdStr.matches("\\d+")) {
		NotificationDAO.getInstance().deleteNoti(Integer.parseInt(notiIdStr), notiLoginId);
	}
	response.sendRedirect("noti_list.jsp?type=" + type + "&pageNum=" + pageNum);
%>
