<%@ page import="user.usersDao" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	// 1. 로그인 세션 확인 (Object -> String 형변환)
	String nickname = (String) session.getAttribute("nickname");
	if (nickname == null || nickname.trim().isEmpty()) {
%>
		<script type="text/javascript">
			alert("로그인이 필요합니다.");
			location.href = "login.jsp";
		</script>
<%
		return;
	}

	// 2. 자격증 및 경력 입력값 확인
	String license_info = request.getParameter("license_info");
	if (license_info == null || license_info.trim().isEmpty()) {
%>
		<script type="text/javascript">
			alert("자격증 및 경력 정보를 입력해주세요.");
			history.back();
		</script>
<%
		return;
	}

	usersDao udao = usersDao.getInstance();
	int cnt = udao.applyCoach(nickname, license_info.trim());

	// 3. DB 업데이트 성공 시 반환값은 1이므로 cnt > 0 으로 체크
	if (cnt > 0) {
%>
		<script type="text/javascript">
			alert("코치 승급 신청이 완료되었습니다. 관리자 승인 후 반영됩니다.");
			location.href = "mypage.jsp";
		</script>
<%
	} else {
%>
		<script type="text/javascript">
			alert("이미 승인 대기 중이거나 신청에 실패했습니다.");
			history.back();
		</script>
<%
	}
%>