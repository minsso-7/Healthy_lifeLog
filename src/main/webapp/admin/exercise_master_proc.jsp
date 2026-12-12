<%@page import="admin.MasterDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/master_check.jsp" %>
<%--
	운동 종목 추가 / 수정 / 삭제 처리
	action = insert / update / delete
--%>
<%
	request.setCharacterEncoding("UTF-8");

	// get 으로 주소 치고 들어오는 것 방지.
	if(!"POST".equalsIgnoreCase(request.getMethod())) {
		response.sendRedirect("exercise_master_list.jsp");
		return;
	}

	String action = request.getParameter("action");
	String idParam = request.getParameter("id");
	String name = request.getParameter("name");
	String category = request.getParameter("category");
	String metParam = request.getParameter("met");
	name = (name == null) ? "" : name.trim();

	MasterDAO mdao = MasterDAO.getInstance();
	String msg;
	boolean goBack = false; // 입력값 잘못이면 입력 화면으로 되돌리기.
	int result = 0;

	if("delete".equals(action)) {
		if(idParam == null || !idParam.matches("\\d{1,9}")) {
			msg = "잘못된 요청입니다.";
		} else {
			result = mdao.deleteExercise(Integer.parseInt(idParam));
			msg = (result == 1) ? "종목을 삭제했습니다."
				: (result == -1) ? "운동 기록에서 쓰는 종목이라 삭제할 수 없어요."
				: "이미 삭제된 종목입니다.";
		}
	} else if("insert".equals(action) || "update".equals(action)) {
		// 입력값 확인. 분류는 DB check 값만, MET 은 number(4,2) 범위.
		double met = 0;
		if(metParam != null && metParam.matches("\\d{1,2}(\\.\\d{1,2})?")) {
			met = Double.parseDouble(metParam);
		}
		if(name.equals("") || name.getBytes("UTF-8").length > 100) {
			msg = "종목 이름을 확인해 주세요.";
			goBack = true;
		} else if(category == null || !category.matches("유산소|근력|유연성|기타")) {
			msg = "분류를 선택해 주세요.";
			goBack = true;
		} else if(met <= 0) {
			msg = "MET 은 0 보다 크고 100 보다 작은 숫자로 입력해 주세요. (소수점 둘째 자리까지)";
			goBack = true;
		} else if("insert".equals(action)) {
			result = mdao.insertExercise(name, category, met);
			msg = (result == 1) ? "종목을 추가했습니다." : (result == -2) ? "같은 이름의 종목이 이미 있어요." : "추가에 실패했습니다.";
			goBack = (result == -2);
		} else if(idParam == null || !idParam.matches("\\d{1,9}")) {
			msg = "잘못된 요청입니다.";
		} else {
			result = mdao.updateExercise(Integer.parseInt(idParam), name, category, met);
			msg = (result == 1) ? "종목을 수정했습니다." : (result == -2) ? "같은 이름의 종목이 이미 있어요." : "없는 종목입니다.";
			goBack = (result == -2);
		}
	} else {
		msg = "잘못된 요청입니다.";
	}
%>
<script type="text/javascript">
	alert("<%= msg %>");
<%
	if(goBack) {
%>
	history.back();
<%
	} else {
%>
	location.href = "exercise_master_list.jsp";
<%
	}
%>
</script>
