<%@page import="admin.NotificationDAO"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%--
	코치 승인 / 반려 처리 (coach_list.jsp 에서 post)
	처리되면 신청한 회원에게 COACH 알림 보내기.
--%>
<%
	request.setCharacterEncoding("UTF-8");

	String coachId = request.getParameter("coachId");
	String action = request.getParameter("action");
	String pageNum = request.getParameter("pageNum");
	String reason = request.getParameter("reason");
	if(pageNum == null || !pageNum.matches("\\d{1,5}")) {
		pageNum = "1";
	}
	String backUrl = "coach_list.jsp?pageNum=" + pageNum;

	// 반려 사유는 앞뒤 공백 빼고 50자까지만. 알림 문구 칸(300byte) 넘침 방지.
	if(reason == null) {
		reason = "";
	}
	reason = reason.trim();
	if(reason.length() > 50) {
		reason = reason.substring(0, 50);
	}

	// get 으로 주소 치고 들어오는 것 방지.
	if(!"POST".equalsIgnoreCase(request.getMethod())) {
		response.sendRedirect(backUrl);
		return;
	}

	String msg;
	if(coachId == null || !coachId.matches("\\d+") || action == null || !action.matches("approve|reject")) {
		msg = "잘못된 요청입니다.";
	} else {
		int coachUserId = Integer.parseInt(coachId);
		AdminDAO addao = AdminDAO.getInstance();
		NotificationDAO ndao = NotificationDAO.getInstance();

		if(action.equals("approve")) {
			if(addao.approveCoach(coachUserId) == 1) {
				// 로그인 중이면 세션 role 이 그대로라 다시 로그인 안내.
				ndao.insertNoti(coachUserId, NotificationDAO.TYPE_COACH,
						"코치 승급 신청이 승인되었어요. 다시 로그인하면 코치 기능을 쓸 수 있어요.", "/user/mypage.jsp");
				msg = "코치로 승인했습니다.";
			} else {
				msg = "이미 처리된 신청입니다."; // 두 번 누른 경우. 알림 중복 방지.
			}
		} else {
			if(addao.rejectCoach(coachUserId) == 1) {
				// 사유 있으면 알림에 같이 넣기.
				String rejectMsg = reason.equals("")
						? "코치 승급 신청이 반려되었어요. 마이페이지에서 자격증 정보를 확인해 주세요."
						: "코치 승급 신청이 반려되었어요. 사유: " + reason;
				ndao.insertNoti(coachUserId, NotificationDAO.TYPE_COACH, rejectMsg, "/user/mypage.jsp");
				msg = "신청을 반려했습니다.";
			} else {
				msg = "이미 처리된 신청입니다.";
			}
		}
	}

	// 마지막 페이지의 마지막 신청을 처리하면 빈 페이지가 되니까 1페이지로.
	if(AdminDAO.getInstance().getCoachWaitCount() <= (Integer.parseInt(pageNum) - 1) * 10) {
		backUrl = "coach_list.jsp";
	}
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "<%= backUrl %>";
</script>
