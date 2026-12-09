<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%--
	공지 삭제 처리 (notice_list.jsp 에서 post)
	그 공지로 보낸 알림도 AdminDAO.deleteNotice 에서 같이 지우기.
--%>
<%
	// get 으로 주소 치고 들어오는 것 방지.
	if(!"POST".equalsIgnoreCase(request.getMethod())) {
		response.sendRedirect("notice_list.jsp");
		return;
	}

	String postIdParam = request.getParameter("post_id");
	String msg;
	if(postIdParam == null || !postIdParam.matches("\\d{1,9}")) {
		msg = "잘못된 요청입니다.";
	} else if(AdminDAO.getInstance().deleteNotice(Integer.parseInt(postIdParam)) == 1) {
		msg = "공지를 삭제했습니다.";
	} else {
		msg = "이미 삭제된 공지입니다.";
	}
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "notice_list.jsp";
</script>
