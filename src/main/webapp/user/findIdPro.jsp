<%@page import="user.usersDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");
	String email = request.getParameter("email");
	String birthYear = request.getParameter("birthYear");
	String birthMonth = request.getParameter("birthMonth");
	String birthDay = request.getParameter("birthDay");
	
	String birth_date = birthYear + "-" + birthMonth + "-" + birthDay;
%>
<jsp:useBean id="udto" class="user.usersDto"></jsp:useBean>
<jsp:setProperty property="*" name="udto"/>
<%
	usersDao udao = usersDao.getInstance();
	udto = udao.getUserByEmailBrith(email,birth_date); 
	String msg = "";
	if(udto != null){
		msg = "아이디는 "+udto.getNickname();
	} else{
		msg = "없는 회원";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>입니다");
	location.href="login.jsp";
</script>
