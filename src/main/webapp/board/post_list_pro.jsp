<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="board.PostDao"%>
<%@page import="board.PostDto"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!-- post_list.jsp => post_list_pro.jsp -->

<%
	request.setCharacterEncoding("UTF-8");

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

	String uploadDir = config.getServletContext().getRealPath("/myshop/productImage");
	if (uploadDir != null) {
		Path dirPath = Paths.get(uploadDir);
		if (!Files.exists(dirPath)) {
			Files.createDirectories(dirPath);
		}
	}

	int maxSize = 1024 * 1024 * 10;
	MultipartRequest mr = new MultipartRequest(request, uploadDir, maxSize, "UTF-8", new DefaultFileRenamePolicy());

	String category = mr.getParameter("category");
	String subject  = mr.getParameter("subject");
	String content  = mr.getParameter("content");
	String fileName = mr.getFilesystemName("pimage");

	PostDto dto = new PostDto();
	dto.setUser_id(userId);
	dto.setCategory(category);
	dto.setSubject(subject);
	dto.setContent(content);
	dto.setFile_path(fileName);

	PostDao pdao = PostDao.getInstance();
	int cnt = pdao.insertPost(dto);

	String msg = (cnt > 0) ? "글 등록 성공" : "글 등록 실패";
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "post_list.jsp";
</script>