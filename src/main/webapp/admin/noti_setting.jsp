<%@page import="admin.ReminderDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	리마인더 시간 설정 - 로그인한 회원 누구나
	정한 시간이 지나도 오늘 기록이 없으면 REMIND 알림. 다음 날엔 어제 기록 안 함 알림.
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

	String remindTime = ReminderDAO.getInstance().getRemindTime(notiLoginId); // 안 정했으면 null.
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/noti.css" rel="stylesheet" type="text/css">

<div class="remind-box card">
	<h2 class="page-title">리마인더 설정</h2>
	<p>
		정한 시간이 지났는데 오늘 건강·식단·운동 기록이 하나도 없으면 알림을 보내 드려요.<br>
		하루 동안 기록을 안 하면 다음 날 "어제 기록을 남기지 않았어요" 알림도 보내 드려요.
	</p>

	<div class="remind-now">
		지금 설정: <strong><%= remindTime == null ? "꺼짐" : "매일 " + remindTime %></strong>
	</div>

	<form action="noti_setting_proc.jsp" method="post" class="remind-form">
		<input type="time" name="remindTime" value="<%= remindTime == null ? "21:00" : remindTime %>" class="form-control" required>
		<button type="submit" class="btn btn-primary">저장</button>
	</form>
<%
	if(remindTime != null) {
%>
	<form action="noti_setting_proc.jsp" method="post" class="remind-form" style="margin-top: 8px;">
		<input type="hidden" name="off" value="1">
		<button type="submit" class="btn btn-outline">리마인더 끄기</button>
	</form>
<%
	}
%>
	<a href="noti_list.jsp" class="remind-back">← 알림 목록으로</a>
</div>

<%@ include file="/bottom.jsp" %>
