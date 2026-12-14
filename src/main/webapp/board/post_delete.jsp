<%@page import="java.io.File"%>
<%@page import="board.PostDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	// 1. 세션에서 로그인한 userId 꺼내기 (로그 확인 결과 키 이름: "userId")
	Object userIdObj = session.getAttribute("userId");
	int user_id = 0;

	if (userIdObj instanceof Integer) {
		user_id = (Integer) userIdObj;
	} else if (userIdObj != null) {
		try {
			user_id = Integer.parseInt(userIdObj.toString().trim());
		} catch (NumberFormatException e) {
			user_id = 0;
		}
	}

	if (user_id <= 0) {
%>

<script type="text/javascript">
	alert("로그인이 필요합니다.");
	location.href = "post_list.jsp";
</script>

<%
		return;
	}

	// 2. 삭제할 post_id와 첨부파일 경로 받기
	int post_id = 0;
	try {
		String postIdParam = request.getParameter("post_id");
		if (postIdParam != null && !postIdParam.trim().isEmpty()) {
			post_id = Integer.parseInt(postIdParam.trim());
		}
	} catch (NumberFormatException e) {
		post_id = 0;
	}

	String file_path = request.getParameter("file_path");

	// 3. DAO에서 작성자 일치 시 삭제 실행 (일치: cnt > 0, 불일치/실패: cnt <= 0)
	PostDao pdao = PostDao.getInstance();
	int cnt = pdao.deletePost(post_id, user_id);

	if (cnt > 0) {
		// DB 삭제 성공 시에만 서버의 이미지 파일 삭제
		if (file_path != null && !file_path.trim().isEmpty()) {
			String deleteDir = config.getServletContext().getRealPath("/myshop/productImage");
			if (deleteDir != null) {
				File delFile = new File(deleteDir, file_path.trim());
				if (delFile.exists()) {
					delFile.delete();
				}
			}
		}
%>

<script type="text/javascript">
	alert("삭제되었습니다.");
	location.href = "post_list.jsp";
</script>

<%
	} else {
%>
<script type="text/javascript">
	alert("작성자만 삭제할 수 있습니다.");
	location.href = "post_list.jsp";
</script>
<%
	}
%>