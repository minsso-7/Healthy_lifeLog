<%@page import="java.io.File"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@ page import="user.usersDao" %>
<%@ page import="admin.NotificationDAO" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");
	String savePath = application.getRealPath("/user/license_img");
	
	// 폴더가 없으면 자동으로 생성
	File mkDir = new File(savePath);
	if (!mkDir.exists()) {
		mkDir.mkdirs();
	}
	System.out.println(savePath);
	int maxSize = 1024*1024*10;
	MultipartRequest mr = new MultipartRequest(request,savePath,maxSize,"UTF-8",new DefaultFileRenamePolicy());
	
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
	String license_info = mr.getParameter("license_info");
	String license_img = mr.getFilesystemName("license_img");
		
	if (license_info == null || license_img.trim().isEmpty()) {
%>
		<script type="text/javascript">
			alert("자격증 및 경력 정보를 입력해주세요.");
			history.back();
		</script>
<%
		return;
	}
	String fullLicenseInfo = license_info.trim();
	if(license_img != null && !license_img.trim().isEmpty()){
	    fullLicenseInfo += " | 파일: " + license_img;		
	}
	
	usersDao udao = usersDao.getInstance();
	int cnt = udao.applyCoach(nickname, fullLicenseInfo);

	// 3. DB 업데이트 성공 시 반환값은 1이므로 cnt > 0 으로 체크
	if (cnt > 0) {
		NotificationDAO.getInstance().insertNotiAdmin(
		        NotificationDAO.TYPE_COACH,
		        nickname + "님이 코치 승급을 신청했어요.",
		        "/admin/coach_list.jsp"
		 );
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