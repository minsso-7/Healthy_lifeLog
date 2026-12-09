<%@page import="admin.NotificationDAO"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%--
	공지 등록 / 수정 처리 (notice_write.jsp 에서 post)
	새 공지면 회원 전체에게 NOTICE 알림 보내기.
--%>
<%
	request.setCharacterEncoding("UTF-8");

	// get 으로 주소 치고 들어오는 것 방지.
	if(!"POST".equalsIgnoreCase(request.getMethod())) {
		response.sendRedirect("notice_list.jsp");
		return;
	}

	String postIdParam = request.getParameter("post_id");
	String subject = request.getParameter("subject");
	String content = request.getParameter("content");
	subject = (subject == null) ? "" : subject.trim();
	content = (content == null) ? "" : content.trim();

	String msg;
	String backUrl = "notice_list.jsp";
	if(subject.equals("") || content.equals("")) {
		msg = "제목과 내용을 입력해 주세요.";
		backUrl = "javascript:history.back()";
	} else if(subject.getBytes("UTF-8").length > 200 || content.getBytes("UTF-8").length > 4000) {
		msg = "제목 또는 내용이 너무 깁니다."; // DB 칸 크기(byte) 넘침 방지.
		backUrl = "javascript:history.back()";
	} else if(postIdParam != null && postIdParam.matches("\\d{1,9}")) {
		// 수정. 알림은 안 보내기.
		int cnt = AdminDAO.getInstance().updateNotice(Integer.parseInt(postIdParam), subject, content);
		msg = (cnt == 1) ? "공지를 수정했습니다." : "없는 공지입니다.";
	} else {
		// 새로 등록.
		int postId = AdminDAO.getInstance().insertNotice(adminCheckId.intValue(), subject, content);
		if(postId > 0) {
			int sendCount = NotificationDAO.getInstance().insertNotiAll(NotificationDAO.TYPE_NOTICE,
					"새 공지사항: " + subject, AdminDAO.NOTICE_URL + postId, adminCheckId.intValue());
			msg = "공지를 등록했습니다. (알림 " + sendCount + "명)";
		} else {
			msg = "공지 등록에 실패했습니다.";
		}
	}
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "<%= backUrl %>";
</script>
