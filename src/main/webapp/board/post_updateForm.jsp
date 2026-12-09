<%@page import="board.PostDto"%>
<%@page import="board.PostDao"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	Object userIdObj = session.getAttribute("userId");
	int loginUserId = 0;

	if (userIdObj instanceof Integer) {
		loginUserId = (Integer) userIdObj;
	} else if (userIdObj != null) {
		try {
			loginUserId = Integer.parseInt(userIdObj.toString().trim());
		} catch (NumberFormatException e) {
			loginUserId = 0;
		}
	}

	if (loginUserId <= 0) {
%>
<script type="text/javascript">
	alert("로그인이 필요합니다.");
	location.href = "post_list.jsp";
</script>
<%
		return;
	}

	int post_id = 0;
	try {
		String postIdParam = request.getParameter("post_id");
		if (postIdParam != null && !postIdParam.trim().isEmpty()) {
			post_id = Integer.parseInt(postIdParam.trim());
		}
	} catch (NumberFormatException e) {
		post_id = 0;
	}

	PostDao pdao = PostDao.getInstance();
	PostDto pb = pdao.getPost(post_id);

	String category = (pb.getCategory() != null) ? pb.getCategory() : "FREE";
	String subject = (pb.getSubject() != null) ? pb.getSubject() : "";
	String content = (pb.getContent() != null) ? pb.getContent() : "";
	String filePath = (pb.getFile_path() != null) ? pb.getFile_path() : "";
%>
<style>
	.post_editor_outer {
		width: 100%;
		min-height: 70vh;
		border-collapse: collapse;
	}

	.board_right {
		text-align: center;
		vertical-align: middle;
		padding: 32px 16px;
	}

	.editor_form {
		max-width: 720px;
		width: 100%;
		margin: 0 auto;
		text-align: left;
	}

	.whiteBox.editor_box {
		width: 100%;
		background: #ffffff;
		border: 1px solid #e2e8f0;
		border-radius: 12px;
		box-shadow: 0 4px 16px rgba(15, 23, 42, 0.06);
		border-collapse: separate;
		border-spacing: 0;
		overflow: hidden;
	}

	.editor_title_cell {
		background: #f8fafc;
		padding: 16px 20px;
		border-bottom: 1px solid #e2e8f0;
		font-weight: 600;
	}

	.editor_header_bar {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 12px;
	}

	.editor_title_text {
		font-size: 17px;
		font-weight: 700;
		color: #0f172a;
	}

	.editor_category_select {
		padding: 6px 12px;
		border: 1px solid #cbd5e1;
		border-radius: 6px;
		background-color: #ffffff;
		color: #1e293b;
		font-size: 13px;
		cursor: pointer;
	}

	.editor_body_wrap_cell {
		padding: 20px;
	}

	.editor_inner_table {
		width: 100%;
		border-collapse: collapse;
	}

	.editor_toolbar_cell {
		padding-bottom: 12px;
		border-bottom: 1px solid #f1f5f9;
	}

	.editor_toolbar_top {
		display: flex;
		align-items: center;
		justify-content: space-between;
		flex-wrap: wrap;
		gap: 10px;
	}

	.editor_tools_group {
		display: flex;
		align-items: center;
		gap: 6px;
	}

	.editor_tool {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		width: 30px;
		height: 30px;
		border: 1px solid #e2e8f0;
		border-radius: 6px;
		background: #ffffff;
		color: #334155;
		font-size: 13px;
		cursor: pointer;
		user-select: none;
	}

	.editor_tool:hover {
		background: #f1f5f9;
	}

	.editor_tool_italic {
		font-style: italic;
	}

	.editor_tool_underline {
		text-decoration: underline;
	}

	.editor_file_wrap {
		font-size: 12px;
		color: #475569;
	}

	.current_file_info {
		margin-top: 8px;
		font-size: 12px;
		color: #64748b;
	}

	.editor_subject_cell {
		padding-top: 12px;
		padding-bottom: 10px;
	}

	.editor_subject_input {
		width: 100%;
		padding: 10px 12px;
		border: 1px solid #cbd5e1;
		border-radius: 8px;
		font-size: 15px;
		color: #0f172a;
		box-sizing: border-box;
	}

	.editor_subject_input:focus,
	.editor_textarea:focus,
	.editor_category_select:focus {
		outline: none;
		border-color: #3b82f6;
		box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.12);
	}

	.editor_area_cell {
		padding-bottom: 16px;
	}

	.editor_textarea {
		width: 100%;
		min-height: 240px;
		padding: 12px 14px;
		border: 1px solid #cbd5e1;
		border-radius: 8px;
		font-size: 14px;
		line-height: 1.6;
		color: #1e293b;
		resize: vertical;
		box-sizing: border-box;
	}

	.editor_footer_cell {
		text-align: right;
		padding-top: 4px;
	}

	.editor_submit_btn {
		padding: 10px 24px;
		border: none;
		border-radius: 8px;
		background-color: #2563eb;
		color: #ffffff;
		font-size: 14px;
		font-weight: 600;
		cursor: pointer;
	}

	.editor_submit_btn:hover {
		background-color: #1d4ed8;
	}
</style>

<table class="post_editor_outer">
	<tr>
		<td class="board_right">
			<form method="post" action="post_update_pro.jsp" enctype="multipart/form-data" class="editor_form">
				<input type="hidden" name="post_id" value="<%= post_id %>">
				<input type="hidden" name="old_file_path" value="<%= filePath %>">

				<table class="whiteBox editor_box">
					<tr>
						<th class="editor_title_cell">
							<div class="editor_header_bar">
								<span class="editor_title_text">글 수정 에디터</span>
								<select name="category" id="writeCategory" class="editor_category_select">
									<option value="FREE" <%= "FREE".equals(category) ? "selected" : "" %>>FREE</option>
									<option value="CERT" <%= "CERT".equals(category) ? "selected" : "" %>>CERT</option>
									<option value="MAGAZINE" <%= "MAGAZINE".equals(category) ? "selected" : "" %>>MAGAZINE</option>
									<option value="Q&A" <%= "Q&A".equals(category) ? "selected" : "" %>>Q&amp;A</option>
								</select>
							</div>
						</th>
					</tr>

					<tr>
						<td class="editor_body_wrap_cell">
							<table class="editor_inner_table">
								<tr>
									<td class="editor_toolbar_cell">
										<div class="editor_toolbar_top">
											<div class="editor_tools_group">
												<b class="editor_tool">B</b>
												<span class="editor_tool editor_tool_italic">I</span>
												<span class="editor_tool editor_tool_underline">U</span>
												<span class="editor_tool">🔗</span>
												<span class="editor_tool">≡</span>
												<span class="editor_tool">▤</span>
											</div>
											<div class="editor_file_wrap">
												<input type="file" name="pimage" accept="image/*">
											</div>
										</div>
										<% if (!filePath.isEmpty()) { %>
											<div class="current_file_info">현재 첨부 이미지: <%= filePath %> (새 파일을 선택하면 교체됩니다)</div>
										<% } %>
									</td>
								</tr>

								<tr>
									<td class="editor_subject_cell">
										<input type="text"
										       name="subject"
										       class="editor_subject_input"
										       placeholder="제목을 입력하세요"
										       value="<%= subject.replace("\"", "&quot;") %>">
									</td>
								</tr>

								<tr>
									<td class="editor_area_cell">
										<textarea class="editor_textarea" name="content" placeholder="내용을 입력하세요"><%= content %></textarea>
									</td>
								</tr>

								<tr>
									<td class="editor_footer_cell">
										<input type="submit" value="수정완료" class="editor_submit_btn">
									</td>
								</tr>
							</table>
						</td>
					</tr>
				</table>
			</form>
		</td>
	</tr>
</table>