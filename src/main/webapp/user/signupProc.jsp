<%@page import="user.usersDto"%>
<%@page import="user.usersDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	String password = request.getParameter("password");
	String pwCheck = request.getParameter("pwCheck");

	if(!password.equals(pwCheck)){
%>
	<script type="text/javascript">
		alert("비밀번호가 다릅니다.");
		history.back();
	</script>
<%
		return;
	}

	String nickname = request.getParameter("nickname");
	String email = request.getParameter("email");
	String gender = request.getParameter("gender");
	String birthYear = request.getParameter("birthYear");
	String birthMonth = request.getParameter("birthMonth");
	String birthDay = request.getParameter("birthDay");

	usersDao udao = usersDao.getInstance();

	// 1. 이메일 중복 검사
	if(udao.checkEmail(email)){
%>
	<script type="text/javascript">
		alert("중복된 이메일입니다.");
		history.back();
	</script>
<%
		return;
	}

	// 2. 닉네임 중복 검사
	if(udao.checkNickname(nickname)){
%>
	<script type="text/javascript">
		alert("중복된 닉네임입니다.");
		history.back();
	</script>
<%
		return;
	}

	String birth_date = birthYear + "-" + birthMonth + "-" + birthDay;

	usersDto udto = new usersDto();
	udto.setNickname(nickname);
	udto.setEmail(email);
	udto.setGender(gender);
	udto.setBirth_date(birth_date);
	udto.setPassword(password);

	int cnt = udao.insertUsers(udto);
	String url, msg;
	if(cnt > 0){
		msg = "회원가입에 성공했습니다.";
		url = "login.jsp";
	}else if(cnt == -2){
		msg = "이미 사용 중인 이메일 또는 닉네임입니다.";
		url = "signup.jsp";
	}else{
		msg = "회원가입에 실패했습니다.";
		url = "signup.jsp";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
</script>