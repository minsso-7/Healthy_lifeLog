<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="board.PostDto, board.PostDao" %>
<%
	request.setCharacterEncoding("UTF-8");

	Object userIdObj = session.getAttribute("userId");
	int loginUserId = 0;
	if (userIdObj instanceof Integer) {
		loginUserId = (Integer) userIdObj;
	} else if (userIdObj != null) {
		try {
			loginUserId = Integer.parseInt(userIdObj.toString().trim());
		} catch (NumberFormatException ignored) {}
	}

	if (loginUserId <= 0) {
%>
<script>
	alert("로그인이 필요합니다.");
	location.href = "post_list.jsp";
</script>
<%
		return;
	}

	int postId = 0;
	try {
		String postIdParam = request.getParameter("post_id");
		if (postIdParam != null && !postIdParam.trim().isEmpty()) {
			postId = Integer.parseInt(postIdParam.trim());
		}
	} catch (NumberFormatException ignored) {}

	PostDto pb = PostDao.getInstance().getPost(postId);
	String category = (pb != null && pb.getCategory() != null) ? pb.getCategory() : "FREE";
	String subject = (pb != null && pb.getSubject() != null) ? pb.getSubject() : "";
	String content = (pb != null && pb.getContent() != null) ? pb.getContent() : "";
	String filePath = (pb != null && pb.getFile_path() != null) ? pb.getFile_path() : "";
	String safeSubject = subject.replace("&", "&amp;").replace("\"", "&quot;").replace("<", "&lt;").replace(">", "&gt;");
%>

<style>
	.ed_outer {
		min-height: 70vh;
		padding: 32px 16px;
		display: flex;
		justify-content: center;
		align-items: center;
		box-sizing: border-box;
	}
	.ed_form {
		max-width: 720px;
		width: 100%;
	}
	.ed_card {
		background: #fff;
		border: 1px solid #e2e8f0;
		border-radius: 12px;
		box-shadow: 0 4px 16px rgba(15, 23, 42, 0.06);
		overflow: hidden;
	}
	.ed_head {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 12px;
		padding: 16px 20px;
		background: #f8fafc;
		border-bottom: 1px solid #e2e8f0;
	}
	.ed_title {
		font-size: 17px;
		font-weight: 700;
		color: #0f172a;
	}
	.ed_body {
		padding: 20px;
	}
	.ed_bar {
		display: flex;
		align-items: center;
		justify-content: space-between;
		flex-wrap: wrap;
		gap: 10px;
		padding-bottom: 12px;
		border-bottom: 1px solid #f1f5f9;
	}
	.ed_tools {
		display: flex;
		align-items: center;
		gap: 6px;
	}
	.ed_tool {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		width: 30px;
		height: 30px;
		border: 1px solid #e2e8f0;
		border-radius: 6px;
		background: #fff;
		color: #334155;
		font-size: 13px;
		cursor: pointer;
		user-select: none;
	}
	.ed_tool:hover { background: #f1f5f9; }
	.ed_file_info {
		margin-top: 8px;
		font-size: 12px;
		color: #64748b;
	}
	.inp {
		width: 100%;
		border: 1px solid #cbd5e1;
		border-radius: 8px;
		color: #1e293b;
		background: #fff;
		box-sizing: border-box;
		font-family: inherit;
	}
	.inp:focus {
		outline: none;
		border-color: #3b82f6;
		box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.12);
	}
	.ed_cat { width: auto; padding: 6px 12px; border-radius: 6px; font-size: 13px; cursor: pointer; }
	.ed_subj { margin: 12px 0 10px; padding: 10px 12px; font-size: 15px; font-weight: 600; color: #0f172a; }
	.ed_area { min-height: 240px; padding: 12px 14px; font-size: 14px; line-height: 1.6; resize: vertical; }
	.ed_foot { text-align: right; margin-top: 14px; }
	.ed_submit {
		padding: 10px 24px;
		border: none;
		border-radius: 8px;
		background: #2563eb;
		color: #fff;
		font-size: 14px;
		font-weight: 600;
		cursor: pointer;
	}
	.ed_submit:hover { background: #1d4ed8; }
</style>

<div class="ed_outer">
	<form method="post" action="post_update_pro.jsp" enctype="multipart/form-data" class="ed_form">
		<input type="hidden" name="post_id" value="<%= postId %>">
		<input type="hidden" name="old_file_path" value="<%= filePath %>">

		<div class="ed_card">
			<div class="ed_head">
				<span class="ed_title">글 수정 에디터</span>
				<select name="category" id="writeCategory" class="inp ed_cat">
					<% for (String[] t : new String[][]{{"FREE","FREE"},{"CERT","CERT"},{"MAGAZINE","MAGAZINE"},{"Q&A","Q&A"}}) { %>
						<option value="<%= t[0] %>" <%= t[0].equals(category) ? "selected" : "" %>><%= t[1] %></option>
					<% } %>
				</select>
			</div>

			<div class="ed_body">
				<div class="ed_bar">
					<div class="ed_tools">
						<span class="ed_tool"><b>B</b></span>
						<span class="ed_tool"><i>I</i></span>
						<span class="ed_tool"><u>U</u></span>
						<span class="ed_tool">🔗</span>
						<span class="ed_tool">≡</span>
						<span class="ed_tool">▤</span>
					</div>
					<input type="file" name="pimage" accept="image/*">
				</div>

				<% if (!filePath.isEmpty()) { %>
					<div class="ed_file_info">현재 첨부 이미지: <%= filePath %> (새 파일을 선택하면 교체됩니다)</div>
				<% } %>

				<input type="text" name="subject" class="inp ed_subj" placeholder="제목을 입력하세요" value="<%= safeSubject %>">
				<textarea name="content" class="inp ed_area" placeholder="내용을 입력하세요"><%= content %></textarea>

				<div class="ed_foot">
					<input type="submit" value="수정완료" class="ed_submit">
				</div>
			</div>
		</div>
	</form>
</div>