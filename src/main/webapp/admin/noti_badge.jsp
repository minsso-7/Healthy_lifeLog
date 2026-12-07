<%@page import="admin.ReminderDAO"%><%@page import="admin.NotificationDAO"%><%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%><%--
	상단 "알림" 오른쪽 위 안 읽은 알림 개수 배지 (top.jsp 에서 include 됨)
	모든 페이지에 붙는 파일이라 CSS 는 style 속성으로 넣기 (공통 style.css 수정 안 함)
	태그 사이 줄바꿈이 띄어쓰기로 찍히지 않게 붙여서 쓰기
	개수 세기 전에 리마인더 확인 (ReminderDAO.checkOncePerDay).
--%><%
	int notiBadgeCount = 0;
	Integer notiBadgeId = (Integer) session.getAttribute("userId");
	if(notiBadgeId != null) {
		try {
			ReminderDAO.getInstance().checkOncePerDay(notiBadgeId.intValue(), session);
			notiBadgeCount = NotificationDAO.getInstance().getUnreadCount(notiBadgeId);
		} catch (Exception e) {
			e.printStackTrace(); // DB 문제가 생겨도 상단 메뉴는 뜨게 하기.
		}
	}
	if(notiBadgeCount > 0) {
%><span style="position: relative; top: -8px; margin-left: 1px; display: inline-block; min-width: 14px; height: 14px; padding: 0 4px; border-radius: 999px; background-color: #ef4444; color: #ffffff; font-size: 10px; font-weight: 700; line-height: 14px; text-align: center;"><%= notiBadgeCount > 99 ? "99+" : String.valueOf(notiBadgeCount) %></span><%
	}
%>