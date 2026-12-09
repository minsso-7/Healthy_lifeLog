<%@page import="board.PostDto"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%--
	공지 쓰기 / 수정 화면
	post_id 가 넘어오면 수정, 없으면 새로 쓰기.
--%>
<%!
	// 입력칸에 넣기 전에 < > " & 바꾸기.
	String escapeHtml(String str) {
		if(str == null) {
			return "";
		}
		return str.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}
%>
<%
	String postIdParam = request.getParameter("post_id");
	PostDto notice = null;
	if(postIdParam != null && postIdParam.matches("\\d{1,9}")) {
		notice = AdminDAO.getInstance().getNotice(Integer.parseInt(postIdParam));
		if(notice == null) {
%>
<script type="text/javascript">
	alert("없는 공지입니다.");
	location.href = "notice_list.jsp";
</script>
<%
			return;
		}
	}
	boolean isEdit = (notice != null);
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title"><%= isEdit ? "공지 수정" : "공지 쓰기" %></h2>

		<form action="notice_write_proc.jsp" method="post" class="notice-form" onsubmit="return checkNotice(this);">
<%
	if(isEdit) {
%>
			<input type="hidden" name="post_id" value="<%= notice.getPost_id() %>">
<%
	}
%>
			<div class="form-group">
				<label>제목</label>
				<input type="text" name="subject" maxlength="60" class="form-control"
					value="<%= isEdit ? escapeHtml(notice.getSubject()) : "" %>" placeholder="제목 (60자 이내)">
			</div>
			<div class="form-group">
				<label>내용</label>
				<textarea name="content" rows="14" maxlength="1300" class="form-control"
					placeholder="내용 (1300자 이내)"><%= isEdit ? escapeHtml(notice.getContent()) : "" %></textarea>
			</div>
<%
	if(!isEdit) {
%>
			<p class="notice-help">등록하면 회원 전체에게 새 공지 알림이 가요.</p>
<%
	}
%>
			<div class="notice-buttons">
				<button type="submit" class="btn btn-primary"><%= isEdit ? "수정하기" : "등록하기" %></button>
				<a href="notice_list.jsp" class="btn btn-outline">목록</a>
			</div>
		</form>
	</section>
</div>

<script type="text/javascript">
	// 제목, 내용 비었는지 확인.
	function checkNotice(f) {
		if(f.subject.value.trim() == "") {
			alert("제목을 입력해 주세요.");
			f.subject.focus();
			return false;
		}
		if(f.content.value.trim() == "") {
			alert("내용을 입력해 주세요.");
			f.content.focus();
			return false;
		}
		return true;
	}
</script>

<%@ include file="/bottom.jsp" %>
