<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="java.io.File"%>
<%@page import="board.PostDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	String uploadDir = config.getServletContext().getRealPath("/myshop/productImage");
	System.out.println("uploadDir : " + uploadDir);
	int maxSize = 1024 * 1024 * 10;

	MultipartRequest mr = new MultipartRequest(request, uploadDir, maxSize, "UTF-8", new DefaultFileRenamePolicy());

	int post_id = Integer.parseInt(mr.getParameter("post_id"));
	String category = mr.getParameter("category");
	String subject = mr.getParameter("subject");
	String content = mr.getParameter("content");
	String oldImage = mr.getParameter("old_file_path"); // 기존
	String newImage = mr.getFilesystemName("pimage"); // 새

	System.out.println("post_update_pro.jsp subject : " + subject);
	System.out.println("post_update_pro.jsp category : " + category);
	/*
	기존이미지O, 새이미지O : 기존삭제, 새올리기
	기존이미지X, 새이미지O : 새올리기
	기존이미지O, 새이미지X : 기존그대로
	기존이미지X, 새이미지X : X
	*/
	String img = null;
	if (oldImage == null) { // 기존X
		if (newImage != null) { // 기존X, 새O
			img = newImage;
		}
	} else { // 기존O
		if (newImage == null) { // 기존O, 새X
			img = oldImage;
		} else { // 기존O, 새O
			img = newImage;

			File delFile = new File(uploadDir, oldImage);
			delFile.delete();
		}
	}

	PostDao pdao = PostDao.getInstance();
	int cnt = pdao.updatePost(post_id, category, subject, content, img);
	String msg, url;
	if (cnt > 0) {
		msg = "게시글 수정 성공";
		url = "post_list.jsp";
	} else {
		msg = "게시글 수정 실패";
		url = "post_updateForm.jsp?post_id=" + mr.getParameter("post_id");
	}
%>

<script type="text/javascript">
	alert("<%=msg%>" + "했습니다.");
	location.href = "<%=url%>";
</script>