<%@page import="java.net.URLEncoder"%>
<%@page import="diet.FoodDTO"%>
<%@page import="admin.MasterDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/master_check.jsp" %>
<%--
	음식 추가 / 수정 / 삭제 처리
	action = insert / update / delete
--%>
<%!
	// 숫자 칸 읽기. 비었거나 범위 밖이면 -1. max 는 DB 칸 크기에 맞추기.
	double readNum(String str, double max) {
		if(str == null || !str.trim().matches("\\d{1,5}(\\.\\d{1,2})?")) {
			return -1;
		}
		double d = Double.parseDouble(str.trim());
		return d > max ? -1 : d;
	}
%>
<%
	request.setCharacterEncoding("UTF-8");

	// get 으로 주소 치고 들어오는 것 방지.
	if(!"POST".equalsIgnoreCase(request.getMethod())) {
		response.sendRedirect("food_master_list.jsp");
		return;
	}

	String action = request.getParameter("action");
	String idParam = request.getParameter("id");
	String name = request.getParameter("name");
	name = (name == null) ? "" : name.trim();

	// 삭제 후 보던 검색어, 페이지로 돌아가기.
	String keyword = request.getParameter("keyword");
	String pageNum = request.getParameter("pageNum");
	if(keyword == null) {
		keyword = "";
	}
	if(pageNum == null || !pageNum.matches("\\d{1,5}")) {
		pageNum = "1";
	}
	String backUrl = "food_master_list.jsp?keyword=" + URLEncoder.encode(keyword.trim(), "UTF-8") + "&pageNum=" + pageNum;

	MasterDAO mdao = MasterDAO.getInstance();
	String msg;
	boolean goBack = false; // 입력값 잘못이면 입력 화면으로 되돌리기.

	if("delete".equals(action)) {
		if(idParam == null || !idParam.matches("\\d{1,9}")) {
			msg = "잘못된 요청입니다.";
		} else {
			int result = mdao.deleteFood(Integer.parseInt(idParam));
			msg = (result == 1) ? "음식을 삭제했습니다."
				: (result == -1) ? "식단 기록에서 쓰는 음식이라 삭제할 수 없어요."
				: "이미 삭제된 음식입니다.";
		}
	} else if("insert".equals(action) || "update".equals(action)) {
		backUrl = "food_master_list.jsp";
		// DB 칸 크기: serving_size int, calories number(7,2), 탄단지 number(6,2)
		double serving = readNum(request.getParameter("serving"), 99999);
		double calories = readNum(request.getParameter("calories"), 99999.99);
		double carbs = readNum(request.getParameter("carbs"), 9999.99);
		double protein = readNum(request.getParameter("protein"), 9999.99);
		double fat = readNum(request.getParameter("fat"), 9999.99);

		if(name.equals("") || name.getBytes("UTF-8").length > 100) {
			msg = "음식 이름을 확인해 주세요.";
			goBack = true;
		} else if(serving < 1 || serving != Math.floor(serving)) {
			msg = "1회 제공량은 1 이상 정수로 입력해 주세요.";
			goBack = true;
		} else if(calories < 0 || carbs < 0 || protein < 0 || fat < 0) {
			msg = "칼로리, 탄단지는 0 이상 숫자로 입력해 주세요. (소수점 둘째 자리까지)";
			goBack = true;
		} else {
			FoodDTO dto = new FoodDTO();
			dto.setFood_name(name);
			dto.setServing_size((int) serving);
			dto.setCalories(calories);
			dto.setCarbs(carbs);
			dto.setProtein(protein);
			dto.setFat(fat);

			if("insert".equals(action)) {
				msg = (mdao.insertFood(dto) == 1) ? "음식을 추가했습니다." : "추가에 실패했습니다.";
			} else if(idParam == null || !idParam.matches("\\d{1,9}")) {
				msg = "잘못된 요청입니다.";
			} else {
				dto.setFood_id(Integer.parseInt(idParam));
				msg = (mdao.updateFood(dto) == 1) ? "음식 정보를 수정했습니다." : "없는 음식입니다.";
			}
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
	location.href = "<%= backUrl %>";
<%
	}
%>
</script>
