<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	운동·음식 정보 관리 권한 체크 - 관리자, 코치만 (admin_check.jsp 의 코치 허용 버전)
	exercise_master_*, food_master_* 페이지 맨 위(/top.jsp 보다 먼저)에서 include
	top.jsp, admin_check 변수와 안 겹치게 masterCheck 접두어
--%>
<%
	Integer masterCheckId = (Integer) session.getAttribute("userId");
	String masterCheckRole = (String) session.getAttribute("role");

	if (masterCheckId == null) { // 비로그인
%>
<script type="text/javascript">
	alert("로그인이 필요합니다.");
	location.href = "<%= request.getContextPath() %>/user/login.jsp";
</script>
<%
		return;
	}

	if (!"ADMIN".equals(masterCheckRole) && !"COACH".equals(masterCheckRole)) { // 일반 회원
%>
<script type="text/javascript">
	alert("관리자와 코치만 접근할 수 있습니다.");
	location.href = "<%= request.getContextPath() %>/main.jsp";
</script>
<%
		return;
	}
%>
