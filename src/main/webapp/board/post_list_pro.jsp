<%@page import="board.PostDao"%>
<%@page import="java.sql.Timestamp"%>
<%@page import="board.PostDto"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!-- post_list.jsp => post_list_pro.jsp -->

<%
	PostDao dao = PostDao.getInstance();
	request.setCharacterEncoding("UTF-8");
%>

<jsp:useBean id="pb" class="board.PostDto"/>
<jsp:setProperty property="*" name="pb"/>

<%
	Object userIdObj = session.getAttribute("userId"); // 실제 로그인 세션 키명으로 확인
	int userId = 0;

	if (userIdObj instanceof Integer) {
		userId = (Integer) userIdObj;
	} else if (userIdObj != null) {
		try {
			userId = Integer.parseInt(userIdObj.toString().trim());
			
		} catch (NumberFormatException e) {
			userId = 0;
			
		}
	}

	if (userId <= 0) {
%>
<script type="text/javascript">
	alert("로그인이 필요합니다.");
	location.href = "post_list.jsp";
</script>
<%
		return;
	}

	pb.setUser_id(userId);
	pb.setReg_date(new Timestamp(System.currentTimeMillis()));

	int cnt = dao.insertPost(pb);
	String msg = (cnt > 0) ? "성공" : "실패";
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "post_list.jsp";
</script>