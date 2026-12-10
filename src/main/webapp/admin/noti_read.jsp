<%@page import="admin.NotificationDTO"%>
<%@page import="admin.NotificationDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	알림 1개 클릭 - 읽음 처리 후 target_url 로 이동
	noti_read.jsp?notiId=알림번호&pageNum=목록페이지
	stay=1 이면 이동 안 하고 목록으로 (공지 팝업 닫기 버튼)
--%>
<%
	Integer notiLoginId = (Integer) session.getAttribute("userId");
	if(notiLoginId == null) {
%>
<script type="text/javascript">
	alert("로그인이 필요합니다.");
	location.href = "<%= request.getContextPath() %>/user/login.jsp";
</script>
<%
		return;
	}

	// 돌아갈 목록 페이지. 숫자 아니면 1 넣기.
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d+")) {
		pageNum = "1";
	}

	// 돌아갈 목록 종류 필터. 정해진 값 아니면 "" 넣기.
	String type = request.getParameter("type");
	if(type == null || !type.matches("COMMENT|COACH|REPORT|REMIND|NOTICE")) {
		type = "";
	}

	// 알림 번호 숫자 아니면 목록으로 이동.
	String notiIdStr = request.getParameter("notiId");
	if(notiIdStr == null || !notiIdStr.matches("\\d+")) {
		response.sendRedirect("noti_list.jsp?type=" + type + "&pageNum=" + pageNum);
		return;
	}
	int notiId = Integer.parseInt(notiIdStr);

	NotificationDAO ndao = NotificationDAO.getInstance();
	NotificationDTO dto = ndao.getNoti(notiId, notiLoginId); // 남의 알림이면 null.
	if(dto == null) {
%>
<script type="text/javascript">
	alert("없는 알림입니다.");
	location.href = "noti_list.jsp?type=<%= type %>&pageNum=<%= pageNum %>";
</script>
<%
		return;
	}

	ndao.readNoti(notiId, notiLoginId);

	// 공지 팝업에서 닫기 누른 경우. 읽음만 하고 목록으로.
	if("1".equals(request.getParameter("stay"))) {
		response.sendRedirect("noti_list.jsp?type=" + type + "&pageNum=" + pageNum);
		return;
	}

	// target_url 이 "/" 로 시작하면 ctx 붙여서 이동. 없으면 목록으로 이동.
	// "//" 로 시작하는 주소는 다른 사이트로 나가는 것 방지.
	String targetUrl = dto.getTargetUrl();
	if(targetUrl != null && targetUrl.startsWith("/") && !targetUrl.startsWith("//")) {
		response.sendRedirect(request.getContextPath() + targetUrl);
	} else {
		response.sendRedirect("noti_list.jsp?type=" + type + "&pageNum=" + pageNum);
	}
%>
