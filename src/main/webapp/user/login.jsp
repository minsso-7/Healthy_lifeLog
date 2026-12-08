<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	// 이미 로그인된 상태면 메인으로 이동
	if (session.getAttribute("userId") != null) {
		response.sendRedirect(request.getContextPath() + "/main.jsp");
		return;
	}
%>

<%-- 기존에 작성해 두신 상단 header include 유지 --%>
<%-- 예: <%@ include file="../header.jsp" %> --%>

<div style="max-width: 420px; margin: 60px auto; padding: 36px 32px; background: #ffffff; border: 1px solid #e5e7eb; border-radius: 16px; box-shadow: 0 4px 12px rgba(0, 0, 0, 0.04);">
	<div style="text-align: center; margin-bottom: 28px;">
		<span style="display: inline-block; padding: 4px 12px; background: #dcfce7; color: #16a34a; font-size: 12px; font-weight: 700; border-radius: 999px; margin-bottom: 10px;">
			Healthy_lifeLog
		</span>
		<h2 style="margin: 0; font-size: 24px; color: #111827;">로그인</h2>
		<p style="margin: 8px 0 0; font-size: 14px; color: #6b7280;">아이디와 비밀번호를 입력해 주세요.</p>
	</div>

	<form action="loginProc.jsp" method="post">
		<div style="margin-bottom: 16px;">
			<label for="text" style="display: block; margin-bottom: 6px; font-size: 14px; font-weight: 600; color: #374151;">아이디<label>
			<input type="text" id="nickname" name="nickname" placeholder="아이디 입력" required
				style="width: 100%; padding: 11px 14px; border: 1px solid #d1d5db; border-radius: 8px; font-size: 14px; box-sizing: border-box;">
		</div>

		<div style="margin-bottom: 24px;">
			<label for="password" style="display: block; margin-bottom: 6px; font-size: 14px; font-weight: 600; color: #374151;">비밀번호</label>
			<input type="password" id="password" name="password" placeholder="비밀번호 입력" required
				style="width: 100%; padding: 11px 14px; border: 1px solid #d1d5db; border-radius: 8px; font-size: 14px; box-sizing: border-box;">
		</div>

		<button type="submit" class="btn btn-primary" style="width: 100%; padding: 12px; font-size: 15px; font-weight: 600; border-radius: 8px; cursor: pointer;">
			로그인
		</button>
	</form>

	<div style="margin-top: 20px; text-align: center; font-size: 14px; color: #6b7280;">
		아직 회원이 아니신가요?
		<a href="signup.jsp" style="color: #16a34a; font-weight: 600; text-decoration: none; margin-left: 4px;">회원가입</a>
	</div>
	<div align="center">
		<a href="findId.jsp" style="color: black; font-weight: 600; text-decoration: none; margin-left: 4px;">아이디 찾기</a>
		<a href="findPw.jsp" style="color: black; font-weight: 600; text-decoration: none; margin-left: 4px;">비밀번호 찾기</a>
		
	</div>
</div>

<%-- 기존에 작성해 두신 하단 footer include 유지 --%>
<%-- 예: <%@ include file="../footer.jsp" %> --%>