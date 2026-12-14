<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.*, java.util.*, java.net.URLEncoder" %>
<%@ page import="com.oreilly.servlet.MultipartRequest, com.oreilly.servlet.multipart.DefaultFileRenamePolicy" %>
<%@ page import="board.PostDto, board.PostDao, board.ReactionDao" %>

<%!
	private String resolveUserRole(HttpSession session) {
		if (session == null) return "";
		String[] keys = {"role", "userRole", "memberRole", "user_role", "grade", "auth"};
		for (String k : keys) {
			Object val = session.getAttribute(k);
			if (val != null && !val.toString().trim().isEmpty()) {
				return val.toString().trim();
			}
		}
		return "";
	}

	private boolean canWriteRestrictedCategory(String role) {
		if (role == null) return false;
		String r = role.trim().toUpperCase();
		return "코치".equals(r) || "관리자".equals(r) || "COACH".equals(r) || "ADMIN".equals(r);
	}

	private boolean isRestrictedCategory(String cat) {
		if (cat == null) return false;
		String c = cat.trim().toUpperCase();
		return "MAGAZINE".equals(c) || "NOTICE".equals(c);
	}
%>

<%
	request.setCharacterEncoding("UTF-8");

	String ctx = request.getContextPath();
	String uploadDirPath = application.getRealPath("/myshop/productImage");
	if (uploadDirPath != null) {
		File uploadDir = new File(uploadDirPath);
		if (!uploadDir.exists()) {
			uploadDir.mkdirs();
		}
	}

	int maxPostSize = 20 * 1024 * 1024; // 20MB
	MultipartRequest multi = null;

	try {
		multi = new MultipartRequest(
			request,
			uploadDirPath,
			maxPostSize,
			"UTF-8",
			new DefaultFileRenamePolicy()
		);
	} catch (Exception e) {
		e.printStackTrace();
		String errMsg = e.getMessage() != null ? e.getMessage().replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ") : e.toString();
%>
<script>
	alert("업로드 처리 중 오류가 발생했습니다: <%= errMsg %>");
	history.back();
</script>
<%
		return;
	}

	int postId = 0;
	try {
		String pidStr = multi.getParameter("post_id");
		if (pidStr != null && !pidStr.trim().isEmpty()) {
			postId = Integer.parseInt(pidStr.trim());
		}
	} catch (NumberFormatException ignored) {}

	String category = multi.getParameter("category");
	category = (category == null || category.trim().isEmpty()) ? "FREE" : category.trim().toUpperCase();

	String newCategory = multi.getParameter("new_category");
	newCategory = (newCategory == null) ? "" : newCategory.trim().toUpperCase();

	String subject = multi.getParameter("subject");
	subject = (subject == null) ? "" : subject.trim();

	String content = multi.getParameter("content");
	content = (content == null) ? "" : content;

	String existingFilePath = multi.getParameter("existing_file_path");
	existingFilePath = (existingFilePath == null) ? "" : existingFilePath.trim();

	String uploadedFileName = multi.getFilesystemName("pimage");
	String finalFilePath = (uploadedFileName != null && !uploadedFileName.trim().isEmpty())
			? uploadedFileName.trim()
			: existingFilePath;

	String targetCategory = !newCategory.isEmpty() ? newCategory : category;

	if (postId <= 0 || subject.isEmpty()) {
%>
<script>
	alert("잘못된 요청이거나 제목이 비어 있습니다.");
	history.back();
</script>
<%
		return;
	}

	ReactionDao rdao = ReactionDao.getInstance();
	int currentUserId = rdao.resolveUserId(session);

	PostDao pdao = PostDao.getInstance();
	PostDto origin = pdao.getPost(postId);
	if (origin == null) {
%>
<script>
	alert("존재하지 않는 게시글입니다.");
	history.back();
</script>
<%
		return;
	}

	if (currentUserId <= 0 || currentUserId != origin.getUser_id()) {
%>
<script>
	alert("작성자만 게시글을 수정할 수 있습니다.");
	history.back();
</script>
<%
		return;
	}

	String userRole = resolveUserRole(session);
	boolean canManageRestrictedCat = canWriteRestrictedCategory(userRole);
	if (isRestrictedCategory(targetCategory) && !canManageRestrictedCat) {
%>
<script>
	alert("매거진과 공지는 코치 또는 관리자만 작성·수정할 수 있습니다.");
	history.back();
</script>
<%
		return;
	}

	PostDto dto = new PostDto();
	dto.setPost_id(postId);
	dto.setSubject(subject);
	dto.setContent(content);
	dto.setFile_path(finalFilePath);
	dto.setCategory(targetCategory);

	int updated = 0;
	try {
		updated = pdao.updatePost(
			dto.getPost_id(),
			dto.getCategory(),
			dto.getSubject(),
			dto.getContent(),
			dto.getFile_path()
		);
	} catch (Exception e) {
		e.printStackTrace();
	}

	if (updated > 0) {
		String redirectUrl = ctx + "/board/post_list.jsp?category="
				+ URLEncoder.encode(targetCategory, "UTF-8")
				+ "&post_id=" + postId;
		response.sendRedirect(redirectUrl);
	} else {
%>
<script>
	alert("게시글 수정에 실패했습니다.");
	history.back();
</script>
<%
	}
%>