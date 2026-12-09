<%@page import="java.util.ArrayList"%>
<%@page import="admin.ReportDTO"%>
<%@page import="admin.NotificationDAO"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%--
	신고 블라인드 / 반려 / 복구 처리 (report_list.jsp 에서 post)
	블라인드: 신고자 전원 + 작성자에게 REPORT 알림
	반려: 그 신고자에게만 REPORT 알림
	복구: 블라인드 탭에서 되돌리기. 작성자에게만 REPORT 알림
--%>
<%
	String reportIdParam = request.getParameter("reportId");
	String action = request.getParameter("action");
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d{1,5}")) {
		pageNum = "1";
	}
	String tab = "restore".equals(action) ? "APPROVED" : "WAIT"; // 처리 후 돌아갈 탭.
	String backUrl = "report_list.jsp?tab=" + tab + "&pageNum=" + pageNum;

	// get 으로 주소 치고 들어오는 것 방지.
	if(!"POST".equalsIgnoreCase(request.getMethod())) {
		response.sendRedirect(backUrl);
		return;
	}

	String msg;
	AdminDAO addao = AdminDAO.getInstance();
	ReportDTO report = null;
	if(reportIdParam != null && reportIdParam.matches("\\d{1,9}")) {
		report = addao.getReport(Integer.parseInt(reportIdParam));
	}

	if(report == null || action == null || !action.matches("approve|reject|restore")) {
		msg = "잘못된 요청입니다.";
	} else if(action.equals("restore")) {
		// 복구는 블라인드(APPROVED) 된 신고만.
		if("APPROVED".equals(report.getStatus()) && addao.restoreReport(report) > 0) {
			NotificationDAO.getInstance().insertNoti(report.getWriterId(), NotificationDAO.TYPE_REPORT,
					"회원님의 " + report.getTargetName() + "이 재검토 후 다시 보이게 되었어요.", null);
			msg = "블라인드를 해제했습니다.";
		} else {
			msg = "이미 처리된 신고입니다.";
		}
	} else if(!"WAIT".equals(report.getStatus())) {
		msg = "이미 처리된 신고입니다."; // 두 번 누른 경우. 알림 중복 방지.
	} else {
		NotificationDAO ndao = NotificationDAO.getInstance();
		String targetName = report.getTargetName(); // 게시글 / 댓글

		if(action.equals("approve")) {
			ArrayList<Integer> reporterList = addao.approveReport(report);
			if(reporterList.size() > 0) {
				for(int reporterId : reporterList) {
					ndao.insertNoti(reporterId, NotificationDAO.TYPE_REPORT,
							"신고하신 " + targetName + "이 블라인드 처리되었어요.", null);
				}
				ndao.insertNoti(report.getWriterId(), NotificationDAO.TYPE_REPORT,
						"회원님의 " + targetName + "이 신고 검토 후 블라인드 처리되었어요.", null);
				msg = "블라인드 처리했습니다. (신고 " + reporterList.size() + "건 같이 처리)";
			} else {
				msg = "이미 처리된 신고입니다.";
			}
		} else {
			if(addao.rejectReport(report.getReportId()) == 1) {
				ndao.insertNoti(report.getReporterId(), NotificationDAO.TYPE_REPORT,
						"신고하신 " + targetName + "은 검토 결과 문제가 없어 그대로 유지돼요.", null);
				msg = "신고를 반려했습니다.";
			} else {
				msg = "이미 처리된 신고입니다.";
			}
		}
	}

	// 마지막 페이지의 마지막 신고를 처리하면 빈 페이지가 되니까 1페이지로.
	if(addao.getReportCount(tab) <= (Integer.parseInt(pageNum) - 1) * 10) {
		backUrl = "report_list.jsp?tab=" + tab;
	}
%>
<script type="text/javascript">
	alert("<%= msg %>");
	location.href = "<%= backUrl %>";
</script>
