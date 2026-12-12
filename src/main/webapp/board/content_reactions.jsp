<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="board.ReactionDto, board.ReactionDao" %>
<%
	request.setCharacterEncoding("UTF-8");

	String postIdStr = request.getParameter("post_id");
	String catParam = request.getParameter("category");
	String category = (catParam == null || catParam.trim().isEmpty()) ? "FREE" : catParam.trim().toUpperCase();

	int postId = 0;
	try {
		if (postIdStr != null && !postIdStr.trim().isEmpty()) {
			postId = Integer.parseInt(postIdStr.trim());
		}
	} catch (NumberFormatException ignored) {}

	ReactionDao dao = ReactionDao.getInstance();
	int userId = dao.resolveUserId(session);

	if (userId <= 0) {
		out.println("<script>alert('로그인 세션(user_id)을 찾을 수 없습니다. 로그인 후 다시 시도해 주세요.'); history.back();</script>");
		return;
	}
	if (postId <= 0) {
		response.sendRedirect(request.getContextPath() + "/board/post_list.jsp?category=" + category);
		return;
	}

	try {
		ReactionDto dto = new ReactionDto();
		dto.setUser_id(userId);
		dto.setPost_id(postId);
		dto.setReaction_type("LIKE");
		dao.togglePostLike(dto);
		
	} catch (Exception e) {
		e.printStackTrace();
		String rawMsg = (e.getMessage() != null && !e.getMessage().trim().isEmpty()) ? e.getMessage() : e.toString();
		String safeMsg = rawMsg.replace("\\", "\\\\")
				.replace("'", "\\'")
				.replace("\"", "&quot;")
				.replaceAll("[\\r\\n]+", " ");
		out.println("<script>alert('좋아요 처리 중 오류: " + safeMsg + "'); history.back();</script>");
		return;
	}

	response.sendRedirect(request.getContextPath() + "/board/post_list.jsp?category=" + category + "&post_id=" + postId);
%>