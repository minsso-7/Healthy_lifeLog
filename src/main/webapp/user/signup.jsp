<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ include file="../top.jsp" %>

<style>
	.signup-wrapper {
		max-width: 480px;
		margin: 50px auto;
		padding: 36px 32px;
		background-color: #ffffff;
		border-radius: 14px;
		box-shadow: 0 4px 20px rgba(0, 0, 0, 0.06);
	}
	.signup-title {
		text-align: center;
		font-size: 24px;
		font-weight: 700;
		color: #1f2937;
		margin-bottom: 28px;
	}
	.signup-table {
		width: 100%;
		border-collapse: collapse;
	}
	.signup-table td {
		padding: 10px 4px;
		vertical-align: middle;
	}
	.signup-table td:first-child {
		width: 115px;
		font-size: 14px;
		font-weight: 600;
		color: #374151;
		text-align: left;
	}
	.signup-input {
		width: 100%;
		padding: 10px 12px;
		border: 1px solid #d1d5db;
		border-radius: 8px;
		font-size: 14px;
		box-sizing: border-box;
		transition: border-color 0.2s;
	}
	.signup-input:focus {
		outline: none;
		border-color: #16a34a;
	}
	.birth-group {
		display: flex;
		align-items: center;
		gap: 6px;
		font-size: 14px;
		color: #374151;
	}
	.signup-select {
		padding: 9px 8px;
		border: 1px solid #d1d5db;
		border-radius: 8px;
		font-size: 14px;
		background-color: #ffffff;
	}
	.signup-select:focus {
		outline: none;
		border-color: #16a34a;
	}
	.gender-group {
		display: flex;
		gap: 20px;
		font-size: 14px;
		color: #374151;
	}
	.gender-group label {
		display: flex;
		align-items: center;
		gap: 6px;
		cursor: pointer;
	}
	.gender-group input[type="radio"] {
		accent-color: #16a34a;
		width: 16px;
		height: 16px;
	}
	.signup-btn {
		width: 100%;
		margin-top: 24px;
		padding: 13px;
		background-color: #16a34a;
		color: #ffffff;
		font-size: 16px;
		font-weight: 600;
		border: none;
		border-radius: 8px;
		cursor: pointer;
		transition: background-color 0.2s;
	}
	.signup-btn:hover {
		background-color: #15803d;
	}
</style>

<div class="signup-wrapper">
	<h3 class="signup-title">회원가입</h3>
	<form action="signupProc.jsp" method="post">
		<table class="signup-table">
			<tr>
				<td>이메일</td>
				<td><input type="email" name="email" class="signup-input" placeholder="example@email.com" required></td>
			</tr>
			<tr>
				<td>비밀번호</td>
				<td><input type="password" name="password" class="signup-input" placeholder="비밀번호 입력" required></td>
			</tr>
			<tr>
				<td>비밀번호 확인</td>
				<td><input type="password" name="pwCheck" class="signup-input" placeholder="비밀번호 재입력" required></td>
			</tr>
			
			<tr>
				<td>이름(닉네임)</td>
				<td><input type="text" name="nickname" class="signup-input" placeholder="사용할 닉네임 입력" required></td>
			</tr>
			<tr>
				<td>생년월일</td>
				<td>
					<div class="birth-group">
						<select name="birthYear" class="signup-select">
							<% for(int i = 1950; i <= 2026; i++) { %>
								<option value="<%=i%>" <%= (i == 2000) ? "selected" : "" %>><%=i%></option>
							<% } %>
						</select>년
						<select name="birthMonth" class="signup-select">
							<% for(int i = 1; i <= 12; i++) { %>
								<option value="<%=i%>"><%=i%></option>
							<% } %>
						</select>월
						<select name="birthDay" class="signup-select">
							<% for(int i = 1; i <= 31; i++) { %>
								<option value="<%=i%>"><%=i%></option>
							<% } %>
						</select>일
					</div>
				</td>
			</tr>
			<tr>
				<td>성별</td>
				<td>
					<div class="gender-group">
						<label><input type="radio" name="gender" value="M" checked> 남</label>
						<label><input type="radio" name="gender" value="F"> 여</label>
					</div>
				</td>
			</tr>
		</table>
		
		<input type="submit" class="signup-btn" value="가입하기">
	</form>
</div>

<%@ include file="../bottom.jsp" %>