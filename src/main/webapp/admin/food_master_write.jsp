<%@page import="diet.FoodDTO"%>
<%@page import="admin.MasterDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/master_check.jsp" %>
<%--
	음식 추가 / 수정 화면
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

	// 소수점 .0 은 빼고 넣기.
	String num(double d) {
		return d == Math.floor(d) ? String.valueOf((long) d) : String.valueOf(d);
	}
%>
<%
	String idParam = request.getParameter("id");
	FoodDTO food = null;
	if(idParam != null && idParam.matches("\\d{1,9}")) {
		food = MasterDAO.getInstance().getFood(Integer.parseInt(idParam));
		if(food == null) {
%>
<script type="text/javascript">
	alert("없는 음식입니다.");
	location.href = "food_master_list.jsp";
</script>
<%
			return;
		}
	}
	boolean isEdit = (food != null);
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title"><%= isEdit ? "음식 정보 수정" : "음식 추가" %></h2>

		<form action="food_master_proc.jsp" method="post" class="notice-form master-form" onsubmit="return checkFood(this);">
			<input type="hidden" name="action" value="<%= isEdit ? "update" : "insert" %>">
<%
	if(isEdit) {
%>
			<input type="hidden" name="id" value="<%= food.getFood_id() %>">
<%
	}
%>
			<div class="form-group">
				<label>음식 이름</label>
				<input type="text" name="name" maxlength="30" class="form-control"
					value="<%= isEdit ? escapeHtml(food.getFood_name()) : "" %>" placeholder="예) 닭가슴살 샐러드">
			</div>
			<div class="form-row2">
				<div class="form-group">
					<label>1회 제공량 (g)</label>
					<input type="number" name="serving" min="1" max="9999" step="1" class="form-control"
						value="<%= isEdit ? String.valueOf(food.getServing_size()) : "100" %>">
				</div>
				<div class="form-group">
					<label>칼로리 (kcal)</label>
					<input type="number" name="calories" min="0" max="99999" step="0.01" class="form-control"
						value="<%= isEdit ? num(food.getCalories()) : "" %>">
				</div>
			</div>
			<div class="form-row2">
				<div class="form-group">
					<label>탄수화물 (g)</label>
					<input type="number" name="carbs" min="0" max="9999" step="0.01" class="form-control"
						value="<%= isEdit ? num(food.getCarbs()) : "0" %>">
				</div>
				<div class="form-group">
					<label>단백질 (g)</label>
					<input type="number" name="protein" min="0" max="9999" step="0.01" class="form-control"
						value="<%= isEdit ? num(food.getProtein()) : "0" %>">
				</div>
			</div>
			<div class="form-row2">
				<div class="form-group">
					<label>지방 (g)</label>
					<input type="number" name="fat" min="0" max="9999" step="0.01" class="form-control"
						value="<%= isEdit ? num(food.getFat()) : "0" %>">
				</div>
			</div>
			<p class="notice-help">영양 정보는 1회 제공량 기준이에요. 바꾸면 이후 식단 기록부터 새 값으로 계산돼요.</p>
			<div class="notice-buttons">
				<button type="submit" class="btn btn-primary"><%= isEdit ? "수정하기" : "추가하기" %></button>
				<a href="food_master_list.jsp" class="btn btn-outline">목록</a>
			</div>
		</form>
	</section>
</div>

<script type="text/javascript">
	// 이름, 숫자 칸 확인.
	function checkFood(f) {
		if(f.name.value.trim() == "") {
			alert("음식 이름을 입력해 주세요.");
			f.name.focus();
			return false;
		}
		if(f.serving.value == "" || Number(f.serving.value) <= 0) {
			alert("1회 제공량을 입력해 주세요.");
			f.serving.focus();
			return false;
		}
		if(f.calories.value == "") {
			alert("칼로리를 입력해 주세요.");
			f.calories.focus();
			return false;
		}
		return true;
	}
</script>

<%@ include file="/bottom.jsp" %>
