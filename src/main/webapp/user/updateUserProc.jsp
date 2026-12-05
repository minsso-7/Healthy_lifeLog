<%@page import="java.time.LocalDate"%>
<%@page import="user.usersDto"%>
<%@page import="user.usersDao"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	Integer userId = (Integer) session.getAttribute("userId");
	if (userId == null) {
		response.sendRedirect("login.jsp");
		return;
	}

	String nickname = request.getParameter("nickname");
	String birth_date = request.getParameter("birth_date");
	String gender = request.getParameter("gender");
	String profile_img = request.getParameter("profile_img");
	String currentPassword = request.getParameter("currentPassword");
	String newPassword = request.getParameter("newPassword");

	usersDao udao = usersDao.getInstance();
	usersDto origin = udao.getUserById(userId);

	if (origin == null || !origin.getPassword().equals(currentPassword)) {
%>
	<script type="text/javascript">
		alert("현재 비밀번호가 일치하지 않습니다.");
		history.back();
	</script>
<%
		return;
	}

	if (!origin.getNickname().equals(nickname) && udao.checkNickname(nickname)) {
%>
	<script type="text/javascript">
		alert("이미 사용 중인 닉네임입니다.");
		history.back();
	</script>
<%
		return;
	}

	String hStr = request.getParameter("height");
	String cwStr = request.getParameter("current_weight");
	String twStr = request.getParameter("target_weight");
	String actStr = request.getParameter("activity_level");
	String pubStr = request.getParameter("is_public");

	double height = (hStr != null && !hStr.trim().isEmpty()) ? Double.parseDouble(hStr) : 0;
	double currentWeight = (cwStr != null && !cwStr.trim().isEmpty()) ? Double.parseDouble(cwStr) : 0;
	double targetWeight = (twStr != null && !twStr.trim().isEmpty()) ? Double.parseDouble(twStr) : 0;
	double activityLevel = (actStr != null && !actStr.trim().isEmpty()) ? Double.parseDouble(actStr) : 1.20;
	int isPublic = (pubStr != null) ? Integer.parseInt(pubStr) : 1;

	// 하루 권장 섭취 칼로리(daily_kcal_goal) 계산 = BMR * 활동지수
	int dailyKcalGoal = 0;
	if (height > 0 && currentWeight > 0 && birth_date != null && birth_date.length() >= 4) {
		int birthYear = Integer.parseInt(birth_date.substring(0, 4));
		int age = Math.max(1, LocalDate.now().getYear() - birthYear);

		double bmr;
		if ("F".equals(gender) || "여".equals(gender)) {
			bmr = (10 * currentWeight) + (6.25 * height) - (5 * age) - 161;
		} else {
			bmr = (10 * currentWeight) + (6.25 * height) - (5 * age) + 5;
		}
		dailyKcalGoal = (int) Math.round(bmr * activityLevel);
	}

	String finalPassword = (newPassword != null && !newPassword.trim().isEmpty())
			? newPassword.trim() : origin.getPassword();
	String finalProfileImg = (profile_img != null && !profile_img.trim().isEmpty())
			? profile_img.trim() : null;
	
	usersDto udto = new usersDto();
	udto.setUser_id(userId);
	udto.setNickname(nickname);
	udto.setBirth_date(birth_date);
	udto.setGender(gender);
	udto.setPassword(finalPassword);
	udto.setHeight(height);
	udto.setCurrent_weight(currentWeight);
	udto.setTarget_weight(targetWeight);
	udto.setActivity_level(activityLevel);
	udto.setDaily_kcal_goal(dailyKcalGoal);
	udto.setIs_public(isPublic);
	udto.setProfile_img(finalProfileImg);

	int cnt = udao.updateUser(udto);
	if (cnt > 0) {
		session.setAttribute("nickname", nickname);
%>
	<script type="text/javascript">
		alert("회원정보가 저장되었습니다.");
		location.href = "mypage.jsp";
	</script>
<%
	} else {
%>
	<script type="text/javascript">
		alert("회원정보 저장에 실패했습니다.");
		history.back();
	</script>
<%
	}
%>