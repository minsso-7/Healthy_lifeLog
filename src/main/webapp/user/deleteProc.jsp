<%@page import="user.usersDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	// mypage.jsp와 동일하게 "userId"로 세션 꺼내기
	Integer userIdObj = (Integer) session.getAttribute("userId");
	if (userIdObj == null) {
%>
	<script type="text/javascript">
		alert("로그인이 필요한 서비스입니다.");
		location.href = "login.jsp";
	</script>
<%
		return;
	}

	int user_id = userIdObj;
	String password = request.getParameter("password");

	usersDao udao = usersDao.getInstance();
	int cnt = udao.deleteUser(user_id, password);

	if (cnt > 0) {
		session.invalidate(); // 탈퇴 성공 시 세션 비우기(로그아웃)
%>
	<script type="text/javascript">
		alert("회원 탈퇴가 완료되었습니다.");
		location.href = "login.jsp";
	</script>
<%
	} else {
%>
	<script type="text/javascript">
		alert("비밀번호가 일치하지 않습니다.");
		history.back();
	</script>
<%
	}
%>