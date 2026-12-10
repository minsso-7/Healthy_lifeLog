<%@page import="exercise.ExerciseMasterDto"%>
<%@page import="admin.MasterDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/master_check.jsp" %>
<%--
	운동 종목 추가 / 수정 화면
	id 가 넘어오면 수정, 없으면 추가.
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
	String idParam = request.getParameter("id");
	ExerciseMasterDto exercise = null;
	if(idParam != null && idParam.matches("\\d{1,9}")) {
		exercise = MasterDAO.getInstance().getExercise(Integer.parseInt(idParam));
		if(exercise == null) {
%>
<script type="text/javascript">
	alert("없는 종목입니다.");
	location.href = "exercise_master_list.jsp";
</script>
<%
			return;
		}
	}
	boolean isEdit = (exercise != null);
	String[] categories = {"유산소", "근력", "유연성", "기타"};
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title"><%= isEdit ? "운동 종목 수정" : "운동 종목 추가" %></h2>

		<form action="exercise_master_proc.jsp" method="post" class="notice-form master-form" onsubmit="return checkExercise(this);">
			<input type="hidden" name="action" value="<%= isEdit ? "update" : "insert" %>">
<%
	if(isEdit) {
%>
			<input type="hidden" name="id" value="<%= exercise.getExercise_id() %>">
<%
	}
%>
			<div class="form-group">
				<label>종목 이름</label>
				<input type="text" name="name" maxlength="30" class="form-control"
					value="<%= isEdit ? escapeHtml(exercise.getExercise_name()) : "" %>" placeholder="예) 줄넘기">
			</div>
			<div class="form-row2">
				<div class="form-group">
					<label>분류</label>
					<select name="category" class="form-control">
<%
	for(String c : categories) {
%>
						<option value="<%= c %>" <%= isEdit && c.equals(exercise.getCategory()) ? "selected" : "" %>><%= c %></option>
<%
	}
%>
					</select>
				</div>
				<div class="form-group">
					<label>MET (운동 강도)</label>
					<input type="number" name="met" step="0.1" min="0.1" max="99" class="form-control"
						value="<%= isEdit ? String.valueOf(exercise.getMet_value()) : "" %>" placeholder="예) 걷기 3.5, 달리기 8.3">
				</div>
			</div>
			<p class="notice-help">MET 을 바꾸면 이후에 입력하는 운동 기록부터 새 값으로 칼로리가 계산돼요.</p>
			<div class="notice-buttons">
				<button type="submit" class="btn btn-primary"><%= isEdit ? "수정하기" : "추가하기" %></button>
				<a href="exercise_master_list.jsp" class="btn btn-outline">목록</a>
			</div>
		</form>
	</section>
</div>

<script type="text/javascript">
	// 이름, MET 확인.
	function checkExercise(f) {
		if(f.name.value.trim() == "") {
			alert("종목 이름을 입력해 주세요.");
			f.name.focus();
			return false;
		}
		if(f.met.value == "" || Number(f.met.value) <= 0 || Number(f.met.value) >= 100) {
			alert("MET 은 0 보다 크고 100 보다 작은 숫자로 입력해 주세요.");
			f.met.focus();
			return false;
		}
		return true;
	}
</script>

<%@ include file="/bottom.jsp" %>
