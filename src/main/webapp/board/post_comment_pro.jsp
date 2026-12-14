<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Timestamp, board.CommentDto, board.CommentDao, admin.NotificationDAO" %>
<%
	request.setCharacterEncoding("UTF-8");

	String catParam = request.getParameter("category");
	String category = (catParam == null || catParam.trim().isEmpty()) ? "FREE" : catParam.trim().toUpperCase();
	String commentContent = request.getParameter("commentContent");
	String targetNick = request.getParameter("target_nick");

	int postId = 0;
	try { postId = Integer.parseInt(request.getParameter("post_id")); } catch (Exception ignored) {}

	int parentCommentId = 0;
	try {
		String pStr = request.getParameter("parent_comment_id");
		if (pStr != null && !pStr.trim().isEmpty()) parentCommentId = Integer.parseInt(pStr.trim());
	} catch (NumberFormatException ignored) {}

	CommentDao cdao = CommentDao.getInstance();
	int userId = cdao.resolveUserId(session);
	if (userId <= 0) {
		out.println("<script>alert('로그인 후 댓글을 작성할 수 있습니다.'); history.back();</script>");
		return;
	}

	
	if (postId > 0 && commentContent != null && !commentContent.trim().isEmpty()) {
		boolean isReply = (parentCommentId > 0);
		String cleanTargetNick = (targetNick != null) ? targetNick.trim() : "";
		String finalContent = isReply
				? ("[#R:" + parentCommentId + ":" + cleanTargetNick + "] " + commentContent.trim())
				: commentContent.trim();

		CommentDto cdto = new CommentDto();
		cdto.setPost_id(postId);
		cdto.setUser_id(userId);
		cdto.setContent(finalContent);
		cdto.setReg_date(new Timestamp(System.currentTimeMillis()));

		if (cdao.insertComment(cdto) > 0) {
			String commenterNick = cdao.resolveNickname(session, userId);
			int[] targets = cdao.getNotificationTargets(postId, parentCommentId, cleanTargetNick, isReply);
			int postWriterId = targets[0];
			int targetUserId = targets[1];
			int rootCommentWriterId = targets[2];
			String targetUrl = "/board/post_list.jsp?category=" + category + "&post_id=" + postId;
			NotificationDAO notiDao = NotificationDAO.getInstance();

			if (postWriterId > 0 && postWriterId != userId) {
				notiDao.insertNoti(postWriterId, NotificationDAO.TYPE_COMMENT,
						commenterNick + "님이 회원님의 글에 댓글을 남겼어요.", targetUrl);
			}
			if (isReply) {
				if (targetUserId > 0 && targetUserId != userId && targetUserId != postWriterId) {
					notiDao.insertNoti(targetUserId, NotificationDAO.TYPE_COMMENT,
							commenterNick + "님이 회원님의 댓글에 답글을 남겼어요.", targetUrl);
				}
				if (rootCommentWriterId > 0 && rootCommentWriterId != userId
						&& rootCommentWriterId != targetUserId && rootCommentWriterId != postWriterId) {
					notiDao.insertNoti(rootCommentWriterId, NotificationDAO.TYPE_COMMENT,
							commenterNick + "님이 회원님 댓글의 스레드에 답글을 남겼어요.", targetUrl);
				}
			}
		}
	} // 첫번째 if

	response.sendRedirect(request.getContextPath() + "/board/post_list.jsp?category=" + category + "&post_id=" + postId);
%>