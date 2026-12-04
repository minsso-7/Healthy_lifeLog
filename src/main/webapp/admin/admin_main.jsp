<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%
	AdminDAO addao = AdminDAO.getInstance();
	int totalUser   = addao.getTotalUserCount();
	int todayJoin   = addao.getTodayJoinCount();
	int todayVisit  = addao.getTodayVisitorCount();
	int coachWait   = addao.getCoachWaitCount();
	int reportWait  = addao.getReportWaitCount();
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">관리자 대시보드</h2>

		<div class="admin-stats">
			<a href="<%= ctx %>/admin/member_list.jsp" class="admin-stat">
				<span class="label">전체 회원</span>
				<span class="value"><%= totalUser %></span>
			</a>
			<a href="<%= ctx %>/admin/member_list.jsp" class="admin-stat">
				<span class="label">오늘 가입</span>
				<span class="value"><%= todayJoin %></span>
			</a>
			<a href="<%= ctx %>/admin/log_list.jsp" class="admin-stat">
				<span class="label">오늘 접속자</span>
				<span class="value"><%= todayVisit %></span>
			</a>	
			<a href="<%= ctx %>/admin/coach_list.jsp" class="admin-stat <%= coachWait > 0 ? "warn" : "" %>">
				<span class="label">코치 승인 대기</span>
				<span class="value"><%= coachWait %></span>
			</a>
			<a href="<%= ctx %>/admin/report_list.jsp" class="admin-stat <%= reportWait > 0 ? "warn" : "" %>">
				<span class="label">신고 처리 대기</span>
				<span class="value"><%= reportWait %></span>
			</a>
		</div>

		<!-- Chart.js 통계(신규 가입자, DAU, 인기 운동 TOP5, 신고 통계)는 12/10 작업분에서 이 아래에 추가 -->
	</section>
</div>

<%@ include file="/bottom.jsp" %>
