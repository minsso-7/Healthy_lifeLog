<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>아이디 찾기 - Healthy_lifeLog</title>
<style>
* {
	box-sizing: border-box;
	margin: 0;
	padding: 0;
}

body {
	font-family: 'Malgun Gothic', '맑은 고딕', sans-serif;
	background-color: #f8fafc;
	color: #1f2937;
	display: flex;
	justify-content: center;
	align-items: center;
	min-height: 100vh;
	padding: 20px;
}

.find-card {
	width: 100%;
	max-width: 440px;
	background: #ffffff;
	border: 1px solid #e5e7eb;
	border-radius: 16px;
	padding: 40px 32px;
	box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
}

.find-header {
	text-align: center;
	margin-bottom: 28px;
}

.brand-badge {
	display: inline-block;
	background-color: #dcfce7;
	color: #16a34a;
	font-size: 12px;
	font-weight: 700;
	padding: 5px 14px;
	border-radius: 999px;
	margin-bottom: 12px;
}

.find-header h1 {
	font-size: 24px;
	font-weight: 700;
	color: #111827;
	margin-bottom: 8px;
}

.find-header p {
	font-size: 13px;
	color: #6b7280;
}

.form-group {
	margin-bottom: 20px;
}

.form-label {
	display: block;
	font-size: 13px;
	font-weight: 600;
	color: #374151;
	margin-bottom: 8px;
}

.form-input {
	width: 100%;
	height: 44px;
	padding: 0 14px;
	border: 1px solid #d1d5db;
	border-radius: 8px;
	font-size: 14px;
	color: #111827;
	outline: none;
	transition: border-color 0.2s, box-shadow 0.2s;
}

.form-input:focus {
	border-color: #16a34a;
	box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.12);
}

.birth-row {
	display: flex;
	align-items: center;
	gap: 6px;
}

.signup-select {
	flex: 1;
	min-width: 0;
	height: 44px;
	padding: 0 10px;
	border: 1px solid #d1d5db;
	border-radius: 8px;
	background-color: #ffffff;
	font-size: 14px;
	color: #111827;
	outline: none;
	cursor: pointer;
	transition: border-color 0.2s, box-shadow 0.2s;
}

.signup-select:focus {
	border-color: #16a34a;
	box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.12);
}

.birth-unit {
	font-size: 13px;
	color: #4b5563;
	margin-right: 4px;
}

.birth-unit:last-child {
	margin-right: 0;
}

.btn-submit {
	width: 100%;
	height: 46px;
	margin-top: 8px;
	background-color: #16a34a;
	color: #ffffff;
	border: none;
	border-radius: 8px;
	font-size: 15px;
	font-weight: 700;
	cursor: pointer;
	transition: background-color 0.2s;
}

.btn-submit:hover {
	background-color: #15803d;
}

.find-footer {
	margin-top: 20px;
	text-align: center;
	font-size: 13px;
	color: #6b7280;
}

.find-footer a {
	color: #16a34a;
	font-weight: 600;
	text-decoration: none;
}

.find-footer a:hover {
	text-decoration: underline;
}
</style>
</head>
<body>

	<div class="find-card">
		<div class="find-header">
			<span class="brand-badge">Healthy_lifeLog</span>
			<h1>비밀번호 찾기</h1>
			<p>가입 시 등록한 닉네임과 생년월일을 입력해 주세요.</p>
		</div>

		<form method="post" action="findPwPro.jsp">
			<div class="form-group">
				<label class="form-label">닉네임</label>
				<input type="text" name="nickname" class="form-input" placeholder="닉네임(아이디)을 입력해주세요.">
			</div>

			<div class="form-group">
				<label class="form-label">생년월일</label>
				<div class="birth-row">
					<select name="birthYear" class="signup-select">
						<% for(int i = 1950; i <= 2026; i++) { %>
						<option value="<%=i%>" <%= (i == 2000) ? "selected" : "" %>><%=i%></option>
						<% } %>
					</select>
					<span class="birth-unit">년</span>

					<select name="birthMonth" class="signup-select">
						<% for(int i = 1; i <= 12; i++) { %>
						<option value="<%=i%>"><%=i%></option>
						<% } %>
					</select>
					<span class="birth-unit">월</span>

					<select name="birthDay" class="signup-select">
						<% for(int i = 1; i <= 31; i++) { %>
						<option value="<%=i%>"><%=i%></option>
						<% } %>
					</select>
					<span class="birth-unit">일</span>
				</div>
			</div>

			<input type="submit" value="비밀번호 찾기" class="btn-submit">
		</form>

		<div class="find-footer">
			기억나셨나요? <a href="login.jsp">로그인</a>
		</div>
	</div>

</body>
</html>