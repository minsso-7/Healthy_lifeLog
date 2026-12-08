<%@page import="user.usersDto"%>
<%@page import="user.usersDao"%>
<%@page import="admin.AccessLogDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	String nickname = request.getParameter("nickname");
	String password = request.getParameter("password");

	// 주소창 직접 접근 방어
	if (nickname == null || password == null) {
		response.sendRedirect("login.jsp");
		return;
	}

	usersDao udao = usersDao.getInstance();
	usersDto udto = udao.loginUser(nickname, password);

	if (udto != null) {
		if (!"ACTIVE".equals(udto.getStatus())) {
%>
			<script type="text/javascript">
				alert("비활성화되거나 정지된 계정입니다. 관리자에게 문의하세요.");
				history.back();
			</script>
<%
			return;
		}

		session.setAttribute("userId", udto.getUser_id());
		session.setAttribute("userEmail", udto.getEmail());
		session.setAttribute("nickname", udto.getNickname());
		session.setAttribute("role", udto.getRole());

		// TODO: 김효석님 access_logs 기록 DAO 메서드 연동 위치
		 
  		AccessLogDAO.getInstance().insertLog(udto.getUser_id(),request.getRemoteAddr());

%>
		<script type="text/javascript">
			alert("<%= udto.getNickname() %>님 환영합니다!");
			location.href = "../main.jsp";
		</script>
<%
	} else {
%>
		<script type="text/javascript">
			alert("이메일 또는 비밀번호가 일치하지 않습니다.");
			history.back();
		</script>
<%
	}
%>