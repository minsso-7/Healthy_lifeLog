<%@page import="java.io.File"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
		request.setCharacterEncoding("UTF-8");

		//사진 저장 폴더 경로
		String configFd = config.getServletContext().getRealPath("upload/meal");
		
		int maxSize = 1024 * 1024 * 5;
		String encoding = "UTF-8";
	
		MultipartRequest multi = new MultipartRequest(
	        request,
	        configFd,
	        maxSize,
	        encoding,
	        new DefaultFileRenamePolicy()
		    );
	
	    // 음식 번호 가져오기
	    String foodId = multi.getParameter("food_id");
		
	    // 업로드된 파일명 가져오기
	    String fileName = multi.getFilesystemName("mealPhoto");
	    // DB에 저장할 사진 경로
	    String photoPath = "upload/meal/" + fileName;
		
	    // 세션에 사진 경로 저장
	    session.setAttribute("meal_img", photoPath);
	    // 식단 기록 페이지로 이동
	    response.sendRedirect(
	        "diet_insert.jsp?food_id=" + foodId
	    );
%>