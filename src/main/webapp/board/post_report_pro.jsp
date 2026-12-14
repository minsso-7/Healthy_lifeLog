<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.SQLException, board.ReactionDto, board.ReactionDao, admin.NotificationDAO" %>
<%
	request.setCharacterEncoding("UTF-8");

	String postIdStr = request.getParameter("post_id");
	String catParam = request.getParameter("category");
	String reason = request.getParameter("reason");
	String category = (catParam == null || catParam.trim().isEmpty()) ? "FREE" : catParam.trim().toUpperCase();

	int postId = 0;
	try {
		postId = Integer.parseInt(postIdStr);
	} catch (Exception ignored) {}

	ReactionDao dao = ReactionDao.getInstance();
	int userId = dao.resolveUserId(session);

	if (userId <= 0) {
		out.println("<script>alert('로그인 후 신고할 수 있습니다.'); history.back();</script>");
		return;
	}
	if (postId <= 0 || reason == null || reason.trim().isEmpty()) {
		out.println("<script>alert('신고 정보가 올바르지 않습니다.'); history.back();</script>");
		return;
	}

	String targetUrl = request.getContextPath() + "/board/post_list.jsp?category=" + category + "&post_id=" + postId;

	try {
		String postSubject = dao.getPostSubject(postId);

		ReactionDto dto = new ReactionDto();
		dto.setUser_id(userId);
		dto.setPost_id(postId);
		dto.setReaction_type("REPORT");
		dto.setReason(reason.trim());

		int res = dao.insertPostReport(dto);
		if (res == -1) {
			out.println("<script>alert('이미 신고했어요'); location.href='" + targetUrl + "';</script>");
		} else if (res > 0) {
			NotificationDAO.getInstance().insertNotiAdmin("새 신고가 들어왔어요: 게시글 '" + postSubject + "'");
			out.println("<script>alert('신고가 접수되었습니다.'); location.href='" + targetUrl + "';</script>");
		} else {
			out.println("<script>alert('신고 처리에 실패했습니다.'); history.back();</script>");
		}
	} catch (SQLException e) {
		if (e.getErrorCode() == 1) {
			out.println("<script>alert('이미 신고했어요'); location.href='" + targetUrl + "';</script>");
		} else {
			e.printStackTrace();
			out.println("<script>alert('신고 처리 중 오류가 발생했습니다.'); history.back();</script>");
		}
	} catch (Exception e) {
		e.printStackTrace();
		out.println("<script>alert('신고 처리 중 오류가 발생했습니다.'); history.back();</script>");
	}
%>