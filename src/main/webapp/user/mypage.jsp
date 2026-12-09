<%@page import="user.usersDto"%>
<%@page import="user.usersDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	Integer userId = (Integer) session.getAttribute("userId");
	if (userId == null) {
%>
	<script type="text/javascript">
		alert("로그인이 필요한 서비스입니다.");
		location.href = "login.jsp";
	</script>
<%
		return;
	}

	usersDao udao = usersDao.getInstance();
	usersDto udto = udao.getUserById(userId);
	if (udto == null) {
		session.invalidate();
		response.sendRedirect("login.jsp");
		return;
	}

	String gender = udto.getGender() != null ? udto.getGender() : "";
	double actLevel = udto.getActivity_level() > 0 ? udto.getActivity_level() : 1.20;
	String reqStatus = udto.getRole_req_status() != null ? udto.getRole_req_status() : "NONE";
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>마이페이지 - Healthy_lifeLog</title>
<link rel="stylesheet" href="<%=request.getContextPath()%>/style.css">
<style>
	.mypage-wrap { max-width: 640px; margin: 40px auto; padding: 32px; background: #fff; border-radius: 12px; box-shadow: 0 2px 12px rgba(0,0,0,0.08); }
	.mypage-wrap h2 { text-align: center; margin-bottom: 24px; }
	.section-title { font-size: 16px; font-weight: 700; color: #19b562; margin: 28px 0 14px; padding-bottom: 6px; border-bottom: 2px solid #e9f7ef; }
	.form-row { margin-bottom: 14px; }
	.form-row label { display: block; font-weight: 600; margin-bottom: 6px; font-size: 14px; color: #333; }
	.form-row input[type="text"], .form-row input[type="password"], .form-row input[type="date"],
	.form-row input[type="number"], .form-row select {
		width: 100%; padding: 10px 12px; border: 1px solid #ddd; border-radius: 6px; box-sizing: border-box; font-size: 14px;
	}
	.form-row input[readonly] { background: #f5f6f8; color: #666; }
	.grid-3 { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; }
	.kcal-badge { background: #f1fbf5; border: 1px solid #b7ebc6; padding: 12px; border-radius: 8px; text-align: center; font-weight: 600; color: #15803d; margin-bottom: 14px; }
	.btn-save { width: 100%; padding: 12px; background: #19b562; color: #fff; border: none; border-radius: 6px; font-size: 16px; font-weight: 600; cursor: pointer; margin-top: 10px; }
	.btn-coach { width: 100%; padding: 11px; background: #2b8a3e; color: #fff; border: none; border-radius: 6px; font-size: 15px; font-weight: 600; cursor: pointer; }
	.btn-withdraw { width: 100%; padding: 10px; background: #fff; color: #e03131; border: 1px solid #e03131; border-radius: 6px; font-weight: 600; cursor: pointer; margin-top: 8px; }
	.status-box { padding: 12px; border-radius: 6px; background: #f8f9fa; font-size: 14px; color: #495057; }
</style>
<script type="text/javascript">
	function checkUpdate() {
		const f = document.updateForm;
		if (f.newPassword.value !== "" && f.newPassword.value !== f.newPasswordCheck.value) {
			alert("새 비밀번호와 비밀번호 확인이 일치하지 않습니다.");
			f.newPasswordCheck.focus();
			return false;
		}
		return true;
	}
	function confirmWithdraw() {
		return confirm("정말 탈퇴하시겠습니까? 탈퇴 후에는 동일 이메일로 재가입이 제한됩니다.");
	}
</script>
</head>
<body>
<jsp:include page="../top.jsp" />

<div class="mypage-wrap">
	<h2>마이페이지</h2>

	<form name="updateForm" action="updateUserProc.jsp" method="post" onsubmit="return checkUpdate();">
		<div class="section-title">기본 회원 정보</div>

		<div class="form-row">
			<label>이메일 (변경 불가) / 가입일: <%=udto.getReg_date()%></label>
			<input type="text" value="<%=udto.getEmail()%> (<%=udto.getRole()%>)" readonly>
		</div>

		<div class="form-row">
			<label>닉네임</label>
			<input type="text" name="nickname" value="<%=udto.getNickname()%>" required>
		</div>

		<div class="form-row">
			<label>생년월일</label>
			<input type="date" name="birth_date" value="<%=udto.getBirth_date()%>" required>
		</div>

		<div class="form-row">
			<label>성별</label>
			<label style="display:inline-block; font-weight:normal; margin-right:16px;">
				<input type="radio" name="gender" value="M" <%= ("M".equals(gender) || "남".equals(gender)) ? "checked" : "" %>> 남
			</label>
			<label style="display:inline-block; font-weight:normal;">
				<input type="radio" name="gender" value="F" <%= ("F".equals(gender) || "여".equals(gender)) ? "checked" : "" %>> 여
			</label>
		</div>

		<div class="form-row">
			<label>프로필 이미지 경로 (선택)</label>
			<input type="file" name="profile_img" value="<%= udto.getProfile_img() != null ? udto.getProfile_img() : "" %>" placeholder="이미지 URL 또는 경로 입력 (비워두면 기본 이미지)">
		</div>

		<div class="form-row">
			<label>건강 리포트 공개 설정</label>
			<label style="display:inline-block; font-weight:normal; margin-right:16px;">
				<input type="radio" name="is_public" value="1" <%= udto.getIs_public() == 1 ? "checked" : "" %>> 공개 (다른 회원이 내 프로필·차트 조회 가능)
			</label>
			<label style="display:inline-block; font-weight:normal;">
				<input type="radio" name="is_public" value="0" <%= udto.getIs_public() == 0 ? "checked" : "" %>> 비공개
			</label>
		</div>

		<div class="section-title">신체 정보 및 목표 칼로리</div>

		<div class="kcal-badge">
			현재 하루 권장 섭취 칼로리:
			<%= udto.getDaily_kcal_goal() > 0 ? udto.getDaily_kcal_goal() + " kcal" : "신체 정보 저장 시 자동 계산됩니다" %>
		</div>

		<div class="grid-3">
			<div class="form-row">
				<label>키 (cm)</label>
				<input type="number" step="0.01" name="height" value="<%= udto.getHeight() > 0 ? udto.getHeight() : "" %>" placeholder="예: 175.50">
			</div>
			<div class="form-row">
				<label>현재 체중 (kg)</label>
				<input type="number" step="0.01" name="current_weight" value="<%= udto.getCurrent_weight() > 0 ? udto.getCurrent_weight() : "" %>" placeholder="예: 70.00">
			</div>
			<div class="form-row">
				<label>목표 체중 (kg)</label>
				<input type="number" step="0.01" name="target_weight" value="<%= udto.getTarget_weight() > 0 ? udto.getTarget_weight() : "" %>" placeholder="예: 65.00">
			</div>
		</div>

		<div class="form-row">
			<label>활동지수 (권장 칼로리 = BMR × 활동지수)</label>
			<select name="activity_level">
				<option value="1.20" <%= actLevel == 1.20 ? "selected" : "" %>>1.20 - 거의 안 움직임</option>
				<option value="1.38" <%= actLevel == 1.38 ? "selected" : "" %>>1.38 - 가벼운 활동 (주 1~3회 가벼운 운동)</option>
				<option value="1.55" <%= actLevel == 1.55 ? "selected" : "" %>>1.55 - 보통 활동 (주 3~5회 운동)</option>
				<option value="1.73" <%= actLevel == 1.73 ? "selected" : "" %>>1.73 - 활동적 (주 6~7회 운동)</option>
				<option value="1.90" <%= actLevel == 1.90 ? "selected" : "" %>>1.90 - 매우 활동적 (육체노동·고강도 훈련)</option>
			</select>
		</div>

		<div class="section-title">비밀번호 확인 및 변경</div>

		<div class="form-row">
			<label>새 비밀번호 (변경할 경우에만 입력)</label>
			<input type="password" name="newPassword" placeholder="변경하지 않으려면 비워두세요">
		</div>

		<div class="form-row">
			<label>새 비밀번호 확인</label>
			<input type="password" name="newPasswordCheck" placeholder="새 비밀번호 다시 입력">
		</div>

		<div class="form-row">
			<label>현재 비밀번호 (정보 수정 확인용 필수)</label>
			<input type="password" name="currentPassword" placeholder="현재 비밀번호를 입력하세요" required>
		</div>

		<button type="submit" class="btn-save">회원정보 및 신체정보 저장</button>
	</form>

	<!-- 코치 승급 신청 영역 -->
	<div class="section-title">코치 승급 신청</div>
	<% if ("COACH".equals(udto.getRole()) || "ADMIN".equals(udto.getRole())) { %>
		<div class="status-box">현재 등급은 <strong><%= udto.getRole() %></strong>입니다. (보유 자격증: <%= udto.getLicense_info() != null ? udto.getLicense_info() : "-" %>)</div>
	<% } else if ("WAIT".equals(reqStatus)) { %>
		<div class="status-box">코치 승급 심사가 <strong>대기 중(WAIT)</strong>입니다. (신청 자격증: <%= udto.getLicense_info() %>)</div>
	<% } else { %>
		<% if ("REJECTED".equals(reqStatus)) { %>
			<div class="status-box" style="color:#e03131; margin-bottom:10px;">이전 코치 승급 신청이 반려되었습니다. 자격증 정보를 확인 후 다시 신청해 주세요.</div>
		<% } %>
		<form action="coachApplyProc.jsp" method="post" enctype="multipart/form-data">
			<div class="form-row">
				<label>자격증 이름 및 번호</label>
				<input type="text" name="license_info" placeholder="예: 생활스포츠지도사 2급 (제2026-12345호)" required>
				<input type="file" name="license_img" placeholder="자격증 사진 업로드">
			</div>
			<button type="submit" class="btn-coach">코치 승급 신청하기</button>
		</form>
	<% } %>

	<!-- 회원 탈퇴 영역 -->
	<div class="section-title" style="color:#e03131; border-color:#ffe3e3;">회원 탈퇴</div>
	<form action="deleteProc.jsp" method="post" onsubmit="return confirmWithdraw();">
		<div class="form-row">
			<label>현재 비밀번호 확인</label>
			<input type="password" name="password" placeholder="탈퇴하려면 현재 비밀번호를 입력하세요" required>
		</div>
		<button type="submit" class="btn-withdraw">회원 탈퇴하기</button>
	</form>
</div>

<jsp:include page="../bottom.jsp" />
</body>
</html>