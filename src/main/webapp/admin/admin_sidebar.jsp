<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	/*
	 * 관리자 공통 사이드바 - /top.jsp 다음에 include
	 * 현재 페이지 파일명 앞부분(member_, coach_ ...)을 보고 해당 메뉴를 자동으로 강조
	 * (이 파일만 따로 열어도 이클립스 빨간 줄이 안 생기게 top.jsp 변수는 쓰지 않음)
	 * 코치는 운동 종목, 음식 정보 메뉴만 보이기.
	 */
	String adminCtx = request.getContextPath();
	String adminPage = request.getRequestURI();
	adminPage = adminPage.substring(adminPage.lastIndexOf("/") + 1); // 예) member_list.jsp
	boolean adminSideIsAdmin = "ADMIN".equals(session.getAttribute("role"));
%>
<aside class="admin-sidebar">
	<h3><%= adminSideIsAdmin ? "관리자 메뉴" : "코치 메뉴" %></h3>
<%
	if(adminSideIsAdmin) {
%>
	<a href="<%= adminCtx %>/admin/admin_main.jsp"  class="<%= adminPage.startsWith("admin_main") ? "active" : "" %>">대시보드</a>
	<a href="<%= adminCtx %>/admin/member_list.jsp" class="<%= adminPage.startsWith("member_")    ? "active" : "" %>">회원 관리</a>
	<a href="<%= adminCtx %>/admin/coach_list.jsp"  class="<%= adminPage.startsWith("coach_")     ? "active" : "" %>">코치 승인</a>
	<a href="<%= adminCtx %>/admin/notice_list.jsp" class="<%= adminPage.startsWith("notice_")    ? "active" : "" %>">공지사항</a>
	<a href="<%= adminCtx %>/admin/report_list.jsp" class="<%= adminPage.startsWith("report_")    ? "active" : "" %>">신고 관리</a>
	<a href="<%= adminCtx %>/admin/log_list.jsp"    class="<%= adminPage.startsWith("log_")       ? "active" : "" %>">접속 로그</a>
<%
	}
%>
	<a href="<%= adminCtx %>/admin/exercise_master_list.jsp" class="<%= adminPage.startsWith("exercise_master_") ? "active" : "" %>">운동 종목</a>
	<a href="<%= adminCtx %>/admin/food_master_list.jsp"     class="<%= adminPage.startsWith("food_master_")     ? "active" : "" %>">음식 정보</a>
	<a href="<%= adminCtx %>/main.jsp" class="admin-sidebar-home">사용자 화면으로</a>
</aside>
