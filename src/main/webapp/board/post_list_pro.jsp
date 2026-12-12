<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.File" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.oreilly.servlet.MultipartRequest" %>
<%@ page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy" %>
<%@ page import="board.PostDto" %>
<%@ page import="board.PostDao" %>
<%
	request.setCharacterEncoding("UTF-8");

	String saveFolder = application.getRealPath("/myshop/productImage");
	File uploadDir = new File(saveFolder);
	if (!uploadDir.exists()) {
		uploadDir.mkdirs();
	}
	int maxSize = 10 * 1024 * 1024;
	String encType = "UTF-8";

	MultipartRequest multi = new MultipartRequest(
			request,
			saveFolder,
			maxSize,
			encType,
			new DefaultFileRenamePolicy()
	);

	String category = multi.getParameter("category");
	if (category == null || category.trim().isEmpty()) {
		category = "FREE";
	} else {
		category = category.trim().toUpperCase();
	}

	String subject = multi.getParameter("subject");
	String content = multi.getParameter("content");
	String fileName = multi.getFilesystemName("pimage");

	// 세션에서 role 확인
	String userRole = null;
	String[] roleKeys = {"role", "userRole", "user_role"};
	for (String key : roleKeys) {
		Object val = session.getAttribute(key);
		if (val != null && !val.toString().trim().isEmpty()) {
			userRole = val.toString().trim().toUpperCase();
			break;
		}
	}

	if (userRole == null) {
		String[] objKeys = {"loginUser", "user", "usersDto", "member", "loginMember"};
		for (String key : objKeys) {
			Object dto = session.getAttribute(key);
			if (dto != null) {
				try {
					java.lang.reflect.Method m = dto.getClass().getMethod("getRole");
					Object r = m.invoke(dto);
					if (r != null && !r.toString().trim().isEmpty()) {
						userRole = r.toString().trim().toUpperCase();
						break;
					}
				} catch (Exception ignored) {
				}
			}
		}
	}

	// 세션에서 user_id 확인
	int userId = 0;
	String[] idKeys = {"user_id", "userId", "loginUserId", "uid"};
	for (String key : idKeys) {
		Object val = session.getAttribute(key);
		if (val instanceof Integer) {
			userId = (Integer) val;
		} else if (val != null) {
			try {
				userId = Integer.parseInt(val.toString().trim());
			} catch (NumberFormatException ignored) {
			}
		}
		if (userId > 0) break;
	}

	if (userId <= 0) {
		String[] objKeys = {"loginUser", "user", "usersDto", "member", "loginMember"};
		for (String key : objKeys) {
			Object dto = session.getAttribute(key);
			if (dto != null) {
				try {
					java.lang.reflect.Method m = dto.getClass().getMethod("getUser_id");
					Object r = m.invoke(dto);
					if (r instanceof Integer) {
						userId = (Integer) r;
					} else if (r != null) {
						userId = Integer.parseInt(r.toString().trim());
					}
				} catch (Exception ignored) {
				}
			}
			if (userId > 0) break;
		}
	}

	if (userId <= 0) {
		out.println("<script>alert('로그인 후 글을 작성할 수 있습니다.'); history.back();</script>");
		return;
	}

	if (userRole == null || userRole.isEmpty()) {
		Connection rConn = null;
		PreparedStatement rPstmt = null;
		ResultSet rRs = null;
		try {
			Class.forName("oracle.jdbc.driver.OracleDriver");
			rConn = DriverManager.getConnection(
					"jdbc:oracle:thin:@localhost:1521/XEPDB1", "sqlid", "sqlpw");
			rPstmt = rConn.prepareStatement("select role from users where user_id = ?");
			rPstmt.setInt(1, userId);
			rRs = rPstmt.executeQuery();
			if (rRs.next() && rRs.getString("role") != null) {
				userRole = rRs.getString("role").trim().toUpperCase();
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try {
				if (rRs != null) rRs.close();
				if (rPstmt != null) rPstmt.close();
				if (rConn != null) rConn.close();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}

	// MAGAZINE, NOTICE 글쓰기 권한 체크 (COACH, ADMIN만 허용)
	boolean isRestrictedCategory = "MAGAZINE".equals(category) || "NOTICE".equals(category);
	boolean isStaff = "COACH".equals(userRole) || "ADMIN".equals(userRole);
	if (isRestrictedCategory && !isStaff) {
		String boardLabel = "NOTICE".equals(category) ? "공지 게시판" : "매거진 게시판";
		out.println("<script>alert('" + boardLabel + "은 코치 및 관리자만 글을 작성할 수 있습니다.'); history.back();</script>");
		return;
	}

	if (subject == null || subject.trim().isEmpty() || content == null || content.trim().isEmpty()) {
		out.println("<script>alert('제목과 내용을 입력해 주세요.'); history.back();</script>");
		return;
	}

	PostDto pdto = new PostDto();
	pdto.setUser_id(userId);
	pdto.setCategory(category);
	pdto.setSubject(subject.trim());
	pdto.setContent(content.trim());
	pdto.setFile_path((fileName != null) ? fileName.trim() : "");

	PostDao pdao = PostDao.getInstance();
	int cnt = pdao.insertPost(pdto);

	if (cnt > 0) {
		response.sendRedirect(request.getContextPath() + "/board/post_list.jsp?category=" + category);
	} else {
		out.println("<script>alert('글 등록에 실패했습니다.'); history.back();</script>");
	}
%>