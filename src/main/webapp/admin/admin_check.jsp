<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	관리자 권한 체크 - admin 폴더의 모든 페이지 맨 위(/top.jsp 보다 먼저)에서 include
	  <%@ include file="/admin/admin_check.jsp" %>
	top.jsp 의 변수(userId, role, ctx 등)와 이름이 겹치지 않게 adminCheck 접두어를 붙임
--%>
<%
	Integer adminCheckId = (Integer) session.getAttribute("userId");
	String adminCheckRole = (String) session.getAttribute("role");

	if (adminCheckId == null) { // 비로그인
%>
<script type="text/javascript">
	alert("로그인이 필요합니다.");
	location.href = "<%= request.getContextPath() %>/user/login.jsp";
</script>
<%
		return;
	}

	if (!"ADMIN".equals(adminCheckRole)) { // 로그인했지만 관리자가 아님
%>
<script type="text/javascript">
	alert("관리자만 접근할 수 있습니다.");
	location.href = "<%= request.getContextPath() %>/main.jsp";
</script>
<%
		return;
	}
%>
