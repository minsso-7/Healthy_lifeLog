<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 로그인 성공 시 session에 저장할 공통 변수 (users 테이블 컬럼 기준)
    Integer userId = (Integer) session.getAttribute("userId");       // users.user_id (NUMBER PK, FK 저장용)
    String userEmail = (String) session.getAttribute("userEmail");   // users.email (로그인 아이디)
    String nickname = (String) session.getAttribute("nickname");     // users.nickname (화면 표시 이름)
    String role = (String) session.getAttribute("role");             // users.role ('USER', 'COACH', 'ADMIN')
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Healthy_lifeLog - 건강 및 라이프로그</title>
    <!-- 팀 공통 CSS -->
    <link href="<%= ctx %>/style.css" rel="stylesheet" type="text/css">
</head>
<body>
    <header class="site-header">
        <div class="nav-wrap">
            <a href="<%= ctx %>/main.jsp" class="logo">Healthy_lifeLog</a>

            <!-- 기능별 메인 메뉴 -->
            <nav class="main-nav">
                <a href="<%= ctx %>/health/health_list.jsp">일일 건강</a>
                <a href="<%= ctx %>/diet/diet_list.jsp">식단 기록</a>
                <a href="<%= ctx %>/exercise/exercise_list.jsp">운동 기록</a>
                <a href="<%= ctx %>/health/health_calendar.jsp">사용자 통계</a>
                <a href="<%= ctx %>/board/post_list.jsp">커뮤니티</a>
            </nav>

            <!-- 우측 회원/권한별 메뉴 -->
            <div class="user-nav">
                <% if (userId == null) { %>
                    <!-- 비로그인 상태 -->
                    <a href="<%= ctx %>/user/login.jsp" class="btn btn-outline">로그인</a>
                    <a href="<%= ctx %>/user/signup.jsp" class="btn btn-primary">회원가입</a>
                <% } else { %>
                    <!-- 로그인 상태 -->
                    <a href="<%= ctx %>/admin/noti_list.jsp">알림<%@ include file="/admin/noti_badge.jsp" %></a>
                    <span class="welcome-msg">
                        <strong><%= nickname %></strong>님
                        <% if ("COACH".equals(role)) { %>
                            <a href="<%= ctx %>/admin/exercise_master_list.jsp" title="운동·음식 정보 관리"><small style="color: #16a34a; font-weight: bold;">[코치]</small></a>
                        <% } %>
                    </span>
                    <a href="<%= ctx %>/user/mypage.jsp">마이페이지</a>
                    <% if ("ADMIN".equals(role)) { %>
                        <a href="<%= ctx %>/admin/admin_main.jsp" class="admin-link">관리자</a>
                    <% } %>
                    <a href="<%= ctx %>/user/logout.jsp" class="btn btn-outline">로그아웃</a>
                <% } %>
            </div>
        </div>
    </header>

    <!-- 각 페이지 본문 영역 시작 -->
    <main class="main-container">