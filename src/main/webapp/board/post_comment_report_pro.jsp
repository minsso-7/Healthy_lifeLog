<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.SQLException, board.CommentDao, admin.NotificationDAO" %>
<%
	request.setCharacterEncoding("UTF-8");

	String catParam = request.getParameter("category");
	String category = (catParam == null || catParam.trim().isEmpty()) ? "FREE" : catParam.trim().toUpperCase();
	String reason = request.getParameter("reason");

	int commentId = 0;
	try {
		commentId = Integer.parseInt(request.getParameter("comment_id"));
	} catch (Exception ignored) {}

	int postId = 0;
	try {
		postId = Integer.parseInt(request.getParameter("post_id"));
	} catch (Exception ignored) {}

	CommentDao cdao = CommentDao.getInstance();
	int userId = cdao.resolveUserId(session);

	if (userId <= 0) {
		out.println("<script>alert('로그인 후 신고할 수 있습니다.'); history.back();</script>");
		return;
	}

	if (commentId <= 0 || reason == null || reason.trim().isEmpty()) {
		out.println("<script>alert('신고 정보가 올바르지 않습니다.'); history.back();</script>");
		return;
	}

	String redirectUrl = request.getContextPath() + "/board/post_list.jsp?category=" + category
			+ (postId > 0 ? ("&post_id=" + postId) : "");

	try {
		String postSubject = (postId > 0) ? cdao.getPostSubjectForReport(postId) : "";

		if (cdao.reportComment(userId, commentId, reason.trim()) > 0) {
			NotificationDAO.getInstance().insertNotiAdmin("새 신고가 들어왔어요: 게시글 '" + postSubject + "'");
			out.println("<script>alert('댓글 신고가 접수되었습니다.'); location.href='" + redirectUrl + "';</script>");
		} else {
			out.println("<script>alert('신고 처리에 실패했습니다.'); history.back();</script>");
		}
	} catch (SQLException e) {
		if (e.getErrorCode() == 1) {
			out.println("<script>alert('이미 신고했어요'); location.href='" + redirectUrl + "';</script>");
		} else {
			e.printStackTrace();
			out.println("<script>alert('신고 처리 중 오류가 발생했습니다.'); history.back();</script>");
		}
	} catch (Exception e) {
		e.printStackTrace();
		out.println("<script>alert('신고 처리 중 오류가 발생했습니다.'); history.back();</script>");
	}
%>