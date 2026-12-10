<%@page import="java.sql.Timestamp"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="admin.NotificationDTO"%>
<%@page import="admin.ReminderDAO"%>
<%@page import="admin.NotificationDAO"%>
<%@page import="admin.AdminDAO"%>
<%@page import="board.PostDto"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	내 알림 목록 - 로그인한 회원 누구나 (관리자 전용 아님)
	top.jsp 알림 링크, main.jsp 알림 확인 버튼에서 들어옴
--%>
<%!
	// 화면에 찍기 전에 < > " & 바꾸기. 문구에 태그 넣는 것 방지.
	String escapeHtml(String str) {
		if(str == null) {
			return "";
		}
		return str.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}

	// 공지 알림이면 그 공지 가져오기. 공지 주소가 아니거나 지워진 공지면 null.
	PostDto getNoticeOf(NotificationDTO dto) {
		if(!"NOTICE".equals(dto.getNotiType()) || dto.getTargetUrl() == null
				|| !dto.getTargetUrl().startsWith(AdminDAO.NOTICE_URL)) {
			return null;
		}
		String postId = dto.getTargetUrl().substring(AdminDAO.NOTICE_URL.length());
		if(!postId.matches("\\d{1,9}")) {
			return null;
		}
		return AdminDAO.getInstance().getNotice(Integer.parseInt(postId));
	}

	// noti_type 을 화면용 이름으로 바꾸기.
	String getTypeName(String notiType) {
		if("COMMENT".equals(notiType)) return "댓글";
		if("COACH".equals(notiType))   return "코치";
		if("REPORT".equals(notiType))  return "신고";
		if("REMIND".equals(notiType))  return "리마인더";
		if("NOTICE".equals(notiType))  return "공지";
		return "알림";
	}

	// 받은 시간 표시. 하루 안이면 대략적으로, 하루 지나면 날짜로.
	// 1분 안: 방금 / 1시간 안: N분 전 / 하루 안: N시간 전 / 그 뒤: 12.04 (올해가 아니면 2025.12.04)
	String getTimeAgo(Timestamp regDate) {
		if(regDate == null) {
			return "";
		}
		long diff = (System.currentTimeMillis() - regDate.getTime()) / 1000; // 초 단위.
		if(diff < 60) return "방금";
		if(diff < 60 * 60) return (diff / 60) + "분 전";
		if(diff < 60 * 60 * 24) return (diff / (60 * 60)) + "시간 전";
		String thisYear = new SimpleDateFormat("yyyy").format(new java.util.Date());
		String regYear = new SimpleDateFormat("yyyy").format(regDate);
		if(thisYear.equals(regYear)) {
			return new SimpleDateFormat("MM.dd").format(regDate);
		}
		return new SimpleDateFormat("yyyy.MM.dd").format(regDate);
	}
%>
<%
	// 비로그인이면 로그인 화면으로 이동. top.jsp 변수와 안 겹치게 notiLoginId 사용.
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

	int pageSize = 10;
	String pageNum = request.getParameter("pageNum");
	if(pageNum == null || !pageNum.matches("\\d+") || pageNum.equals("0")) {
		pageNum = "1";
	}
	int currentPage = Integer.parseInt(pageNum);

	// 종류 필터. 정해진 값 아니면 "" 넣어서 전체 보기.
	String[] typeCodes = {"", "COMMENT", "COACH", "REPORT", "REMIND", "NOTICE"};
	String type = request.getParameter("type");
	if(type == null || !type.matches("COMMENT|COACH|REPORT|REMIND|NOTICE")) {
		type = "";
	}

	// 목록 세기 전에 리마인더 먼저 확인. 방금 생긴 리마인더도 목록에 바로 보이게.
	ReminderDAO.getInstance().checkOncePerDay(notiLoginId.intValue(), session);

	NotificationDAO ndao = NotificationDAO.getInstance();
	int totalCount = ndao.getNotiCount(notiLoginId);     // 전체 알림 개수.
	int count = ndao.getNotiCount(notiLoginId, type);    // 지금 고른 종류의 알림 개수. 페이징 기준.
	int unread = ndao.getUnreadCount(notiLoginId);

	// 마지막 페이지 알림을 다 지워서 페이지가 없어지면 마지막 페이지 보여주기.
	int lastPage = count / pageSize + (count % pageSize == 0 ? 0 : 1);
	if(count > 0 && currentPage > lastPage) {
		currentPage = lastPage;
	}
	int startRow = (currentPage - 1) * pageSize + 1;
	int endRow = currentPage * pageSize;
	ArrayList<NotificationDTO> notiList = new ArrayList<NotificationDTO>();
	if(count > 0) {
		notiList = ndao.getNotiList(notiLoginId, type, startRow, endRow);
	}
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/noti.css" rel="stylesheet" type="text/css">

<div class="noti-wrap">
	<div class="noti-head">
		<h2 class="page-title">알림</h2>
		<span class="noti-unread">안 읽은 알림 <strong><%= unread %></strong>개</span>
		<a href="noti_setting.jsp" class="noti-setting-link">⚙ 리마인더 설정</a>
	</div>

	<%-- 왼쪽 종류 탭, 오른쪽 모두 읽음 버튼 한 줄 --%>
	<div class="noti-bar">
		<div class="noti-tabs">
<%
	for(String code : typeCodes) {
%>
			<a href="noti_list.jsp?type=<%= code %>" class="<%= code.equals(type) ? "active" : "" %>"><%= code.equals("") ? "전체" : getTypeName(code) %></a>
<%
	}// for
%>
		</div>
<%
	if(unread > 0) {
%>
		<a href="noti_read_all.jsp?type=<%= type %>" class="btn btn-outline">모두 읽음</a>
<%
	}
%>
	</div>

<%
	if(count == 0) {
%>
	<div class="card noti-empty"><%= type.equals("") ? "받은 알림이 없습니다." : "이 종류의 알림이 없습니다." %></div>
<%
	} else {
%>
	<ul class="noti-list">
<%
	
		for(NotificationDTO dto : notiList) {
			String readUrl = "noti_read.jsp?notiId=" + dto.getNotiId() + "&pageNum=" + currentPage + "&type=" + type;
			PostDto notice = getNoticeOf(dto); // 공지 알림이면 팝업으로 보여줄 공지.
%>
		<li class="noti-item <%= dto.getIsRead() == 0 ? "unread" : "" %>">
<%
			if(notice != null) {
				// 공지는 바로 이동하지 않고 팝업 띄우기. 팝업 내용은 숨겨 둔 div 에서 꺼내 쓰기.
%>
			<div id="notice-<%= dto.getNotiId() %>" class="notice-data" style="display: none;">
				<span class="notice-data-subject"><%= escapeHtml(notice.getSubject()) %></span>
				<span class="notice-data-content"><%= escapeHtml(notice.getContent()) %></span>
			</div>
			<a href="<%= readUrl %>" onclick="return openNotice(<%= dto.getNotiId() %>, <%= dto.getIsRead() %>, '<%= readUrl %>');">
<%
			} else {
%>
			<a href="<%= readUrl %>">
<%
			}
%>
				<span class="noti-type type-<%= dto.getNotiType() %>"><%= getTypeName(dto.getNotiType()) %></span>
				<span class="noti-msg"><%= escapeHtml(dto.getMessage()) %></span>
				<span class="noti-date"><%= getTimeAgo(dto.getRegDate()) %></span>
			</a>
			<form action="noti_delete.jsp" method="post" class="noti-del" onsubmit="return confirm('이 알림을 삭제할까요?');">
				<input type="hidden" name="notiId" value="<%= dto.getNotiId() %>">
				<input type="hidden" name="pageNum" value="<%= currentPage %>">
				<input type="hidden" name="type" value="<%= type %>">
				<button type="submit" title="삭제">✕</button>
			</form>
		</li>
<%
		}// for
%>
	</ul>
<%
		if(totalCount > unread) { // 읽은 알림이 1개라도 있을 때만 보이기. 모두 읽음과 떨어지게 목록 아래에 두기.
%>
	<form action="noti_delete_read.jsp" method="post" class="noti-foot" onsubmit="return confirm('읽은 알림을 모두 삭제할까요?');">
		<input type="hidden" name="type" value="<%= type %>">
		<button type="submit" class="noti-del-read">읽은 알림 삭제</button>
	</form>
<%
		}// if
	}// else

	if(count > 0) {
		int pageCount = count / pageSize + (count % pageSize == 0 ? 0 : 1);
		int pageBlock = 10;
		int startPage = ((currentPage - 1) / pageBlock * pageBlock) + 1;
		int endPage = startPage + pageBlock - 1;
		if(endPage > pageCount) {
			endPage = pageCount;
		}
%>
	<div class="noti-paging">
<%
		if(startPage > pageBlock) {
%>
		<a href="noti_list.jsp?type=<%= type %>&pageNum=<%= startPage - pageBlock %>">이전</a>
<%
		}// if

		for(int i = startPage; i <= endPage; i++) {
%>
		<a href="noti_list.jsp?type=<%= type %>&pageNum=<%= i %>" class="<%= i == currentPage ? "active" : "" %>"><%= i %></a>
<%
		}// for

		if(endPage < pageCount) {
%>
		<a href="noti_list.jsp?type=<%= type %>&pageNum=<%= startPage + pageBlock %>">다음</a>
<%
		}// if
%>
	</div>
<%
	}// if
%>
</div>

<%-- 공지 팝업. 공지 알림 누르면 열기. --%>
<div id="noticeModal" class="notice-modal" onclick="if(event.target == this) closeNotice();">
	<div class="notice-modal-box">
		<span class="notice-modal-label">공지사항</span>
		<h3 id="noticeModalSubject" class="notice-modal-subject"></h3>
		<div id="noticeModalContent" class="notice-modal-content"></div>
		<div class="notice-modal-buttons">
			<button type="button" class="btn btn-outline" onclick="closeNotice();">닫기</button>
			<a id="noticeModalGo" href="#" class="btn btn-primary">공지로 이동</a>
		</div>
	</div>
</div>

<script type="text/javascript">
	var noticeReadUrl = ""; // 지금 열린 공지 알림의 읽음 처리 주소.
	var noticeUnread = false;

	// 공지 팝업 열기. 링크 이동은 막기(false).
	function openNotice(notiId, isRead, readUrl) {
		var data = document.getElementById("notice-" + notiId);
		document.getElementById("noticeModalSubject").innerHTML = data.querySelector(".notice-data-subject").innerHTML;
		document.getElementById("noticeModalContent").innerHTML = data.querySelector(".notice-data-content").innerHTML;
		document.getElementById("noticeModalGo").href = readUrl; // 공지로 이동 = 읽음 처리 후 공지 글로.
		noticeReadUrl = readUrl;
		noticeUnread = (isRead == 0);
		document.getElementById("noticeModal").classList.add("show");
		return false;
	}

	// 닫기. 안 읽은 알림이면 읽음 처리하고 목록으로 돌아오기.
	function closeNotice() {
		document.getElementById("noticeModal").classList.remove("show");
		if(noticeUnread) {
			location.href = noticeReadUrl + "&stay=1";
		}
	}

	// ESC 눌러도 닫기.
	document.addEventListener("keydown", function(e) {
		if(e.key == "Escape" && document.getElementById("noticeModal").classList.contains("show")) {
			closeNotice();
		}
	});
</script>

<%@ include file="/bottom.jsp" %>
