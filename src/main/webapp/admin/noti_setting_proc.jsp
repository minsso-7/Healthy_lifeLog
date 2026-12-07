<%@page import="admin.ReminderDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	리마인더 시간 저장 / 끄기 후 설정 화면으로 이동
	remindTime=21:00 이면 저장, off=1 이면 끄기(null)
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

	String remindTime = request.getParameter("remindTime");
	String msg;
	if("1".equals(request.getParameter("off"))) {
		ReminderDAO.getInstance().updateRemindTime(notiLoginId, null);
		msg = "리마인더를 껐습니다.";
	} else if(remindTime != null && remindTime.matches("([01]\\d|2[0-3]):[0-5]\\d")) {
		ReminderDAO.getInstance().updateRemindTime(notiLoginId, remindTime);
		msg = "매일 " + remindTime + " 리마인더를 저장했습니다.";
	} else {
		msg = "시간을 다시 선택해 주세요.";
	}

	session.removeAttribute("remindChecked"); // 바뀐 시간으로 오늘 다시 확인하게 지우기.
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "noti_setting.jsp";
</script>
