<%@page import="javax.security.auth.Subject"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@include file="../top.jsp"%>

<style>
	.whiteBox {
		width: 100%;
		background-color: #ffffff;
		border: 1px solid #e2e8f0;
		border-radius: 10px;
		border-collapse: separate;
		border-spacing: 0;
		box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
	}

	.board_layout {
		width: 100%;
		table-layout: fixed;
		border-collapse: separate;
		border-spacing: 12px;
		font-family: "Malgun Gothic", "Apple SD Gothic Neo", sans-serif;
	}

	.board_layout > tbody > tr > td,
	.board_layout > tr > td {
		vertical-align: top;
	}

	.board_left {
		width: 240px;
	}

	.board_center {
		width: auto;
	}

	.board_right {
		width: 320px;
	}

	.board_tab {
		width: 100%;
		border-collapse: collapse;
		table-layout: fixed;
		border-bottom: 1px solid #e2e8f0;
	}

	.board_tab th {
		padding: 10px 4px;
		font-size: 12px;
		color: #64748b;
		text-align: center;
	}

	.left_txtlist {
		width: 100%;
		border-collapse: collapse;
	}

	.left_txtlist th {
		padding: 12px 14px 10px 14px;
		font-size: 13px;
		font-weight: 700;
		color: #1e293b;
		border-bottom: 1px solid #e2e8f0;
	}

	.left_txtlist td {
		padding: 11px 14px;
		font-size: 13px;
		border-bottom: 1px solid #f1f5f9;
	}

	.left_txtlist tr:last-child td {
		border-bottom: none;
	}

	.left_txtlist a {
		display: block;
		text-decoration: none;
		color: #334155;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.txt_panel {
		width: 100%;
		margin-bottom: 10px;
		background-color: #ffffff;
		border: 1px solid #e2e8f0;
		border-radius: 10px;
		border-collapse: separate;
		border-spacing: 0;
		box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
	}

	.feed_header_cell {
		padding: 12px 16px;
		text-align: left;
		font-size: 15px;
		font-weight: 700;
		color: #1e293b;
	}

	.feed_cell {
		padding: 10px 14px;
		font-size: 13px;
		color: #334155;
		border-bottom: 1px solid #f1f5f9;
	}

	.feed_cell:last-child {
		border-bottom: none;
	}

	.editor_title_cell {
		padding: 12px 14px 10px 14px;
		text-align: left;
		font-size: 14px;
		font-weight: 700;
		color: #1e293b;
		border-bottom: 1px solid #f1f5f9;
	}

	.editor_body_wrap_cell {
		padding: 10px 12px 14px 12px;
	}

	.editor_inner_table {
		width: 100%;
		border-collapse: separate;
		border-spacing: 0;
		border: 1px solid #e2e8f0;
		border-radius: 8px;
		background-color: #ffffff;
	}

	.editor_toolbar_cell {
		padding: 8px 10px;
		border-bottom: 1px solid #e2e8f0;
		background-color: #f8fafc;
		border-top-left-radius: 8px;
		border-top-right-radius: 8px;
		font-size: 12px;
		color: #334155;
	}

	.editor_tool {
		display: inline-block;
		margin-right: 12px;
		color: #334155;
		text-decoration: none;
	}

	.editor_tool_italic {
		font-style: italic;
	}

	.editor_tool_underline {
		text-decoration: underline;
	}

	.editor_area_cell {
		padding: 10px;
		vertical-align: top;
	}

	.editor_textarea {
		width: 100%;
		min-height: 150px;
		border: none;
		resize: none;
		outline: none;
		font-size: 12px;
		color: #334155;
		background-color: transparent;
		font-family: inherit;
		box-sizing: border-box;
	}

	.editor_footer_cell {
		padding: 8px 10px 10px 10px;
		text-align: left;
	}

	.editor_submit_btn {
		display: inline-block;
		padding: 6px 14px;
		background-color: #2e7d32;
		color: #ffffff;
		font-size: 12px;
		font-weight: 700;
		border: none;
		border-radius: 6px;
		cursor: pointer;
	}
</style>


<%@ page import="java.util.ArrayList" %>
<%@ page import="board.PostDto" %>
<%@ page import="board.PostDao" %>
<%
	// PostDao 메서드명에 맞춰 목록 조회 (임시로 빈 리스트라도 선언해 두어야 컴파일 에러가 안 납니다)
	ArrayList<PostDto> lists = new ArrayList<PostDto>();
%>

<table class="board_layout">
	<tr>
		<!-- 왼쪽 영역 -->
		<td class="board_left">
			<table class="whiteBox">
				<tr>
					<td>
						<table class="board_tab">
							<tr>
								<%
									String category = request.getParameter("category");
									if (category == null || category.trim().isEmpty()) {
										category = "FREE";
									} else {
										category = category.trim().toUpperCase();
									}
								%>
							
								<th class="<%= "FREE".equals(category) ? "active" : "" %>">
									<a href="<%= ctx %>/board/post_list.jsp?category=FREE">FREE</a>
								</th>
								<th class="<%= "FREE".equals(category) ? "active" : "" %>">
									<a href="<%= ctx %>/board/post_list.jsp?category=CERT">CERT</a>
								</th>
								<th class="<%= "FREE".equals(category) ? "active" : "" %>">
									<a href="<%= ctx %>/board/post_list.jsp?category=MAGAZINE">MAGAZINE</a>
								</th>
								</th>
							</tr>
						</table>
					</td>
				</tr>
				<tr>
					<td>
						<table class="left_txtlist">
							<tr>
								<th width="200" align="left">글 목록</th>
							</tr>
							<tr>
								<td>
									<table>
										<%
											PostDao pdao = PostDao.getInstance();
											ArrayList<PostDto> clists = (ArrayList<PostDto>) pdao.categoryAll(category);
									
											if (clists == null || clists.isEmpty()) {
												out.println("<tr><td>등록된 글이 없습니다</td></tr>");
											} else {
												for (PostDto bean : clists) {
													String subject = bean.getSubject();
													int postId = bean.getPost_id(); // 타입(int 또는 String)에 맞춰 조정하세요.
										%>
										<tr>
											<td>
												<a href="<%= request.getContextPath() %>/board/post_list.jsp?category=<%= category %>&post_id=<%= postId %>">
													<%=subject %>
												</a>
											</td>
											
											<!-- 수정 삭제 부분 -->
											<td style="text-align: right; white-space: nowrap;">
												<input type="button" value="수정" onclick="location.href='<%= request.getContextPath() %>/board/post_updateForm.jsp?post_id=<%= postId %>&category=<%= category %>'" 
												style="border: none; padding: 4px 8px; border-radius: 4px; cursor: pointer;">
												
												<input type="button" value="삭제" onclick="location.href='<%= request.getContextPath() %>/board/post_delete.jsp?post_id=<%= postId %>&category=<%= category %>'" 
												style="border: none; color: #b91c1c; padding: 4px 8px; border-radius: 4px; cursor: pointer;">
											</td>
											
										</tr>
										<%
												} // for 종료
											} // else 종료
										%>
									</table>
								</td>
							</tr>
						</table>
					</td>
				</tr>
			</table>
		</td>

		<!-- 중간 영역 -->
		<td class="board_center">
			<table class="txt_panel">
				<tr>
					<th class="feed_header_cell">글 목록</th>
				</tr>
			</table>

			<%
				PostDto detail = null;
				String postIdParam = request.getParameter("post_id");
			
				if (postIdParam != null && !postIdParam.trim().isEmpty()) {
					try {
						int selectedId = Integer.parseInt(postIdParam.trim());
						detail = pdao.getPost(selectedId);
					} catch (NumberFormatException e) {
						detail = null;
					}
				}
			
				// post_id가 없을 때 목록 첫 번째 글을 기본 표시하고 싶다면:
				if (detail == null && clists != null && !clists.isEmpty()) {
					detail = pdao.getPost(clists.get(0).getPost_id());
				}
			
				//String nickname = (detail != null && detail.getNickname() != null) ? detail.getNickname() : "";
				String subject  = (detail != null && detail.getSubject() != null)  ? detail.getSubject()  : "";
				String content  = (detail != null && detail.getContent() != null)  ? detail.getContent()  : "";
				String filePath = (detail != null && detail.getFile_path() != null)? detail.getFile_path(): "";
				String imgName  = (detail != null && detail.getFile_path() != null)? detail.getFile_path().trim(): "";
			
			%>
			
			
			<table class="whiteBox">
				<tr>
					<td class="feed_cell">
						<img src="" alt="">
						<b><%= nickname %></b>
					</td>
				</tr>
			
			
				<% if (!imgName.isEmpty()) { %>
				<tr>
					<td class="feed_cell">
						<img src="<%= request.getContextPath() %>/myshop/productImage/<%= imgName %>"
						     alt="업로드 이미지"
						     style="max-width: 100%; width: 360px; height: auto; border-radius: 6px;">
					</td>
				</tr>
				<% } %>
			
			
				<tr>
					<td class="feed_cell"><h2><%= subject %></h3></td>
				</tr>
			
				<tr>
					<td class="feed_cell">
						<%= content.replace("\n", "<br>") %>
					</td>
				</tr>
			
				<tr>
					<td class="feed_cell">
						<input type="button" value="♥️">
						<input type="button" value="신고">
					</td>
				</tr>
				<tr>
					<td class="feed_cell">
						<textarea rows="3" style="width: 100%; box-sizing: border-box;"></textarea>
					</td>
				</tr>
			</table>
		</td>

		<!-- 오른쪽 영역 -->
		<td class="board_right">
			<form method="post" action="post_list_pro.jsp" enctype="multipart/form-data" class="editor_form">
				<table class="whiteBox editor_box">
					<tr>
						<th class="editor_title_cell">
							<div class="editor_header_bar" style="display: flex; align-items: center; justify-content: space-between;">
								<span class="editor_title_text">글쓰기 에디터</span>
								<select name="category" id="writeCategory" class="editor_category_select">
									<option value="FREE">FREE</option>
									<option value="CERT">CERT</option>
									<option value="MAGAZINE">MAGAZINE</option>
									<option value="Q&A">Q&A</option>
								</select>
							</div>
						</th>
					</tr>
		
					<tr>
						<td class="editor_body_wrap_cell">
							<table class="editor_inner_table">
								<tr>
									<td class="editor_toolbar_cell">
										<b class="editor_tool">B</b>
										<span class="editor_tool editor_tool_italic">I</span>
										<span class="editor_tool editor_tool_underline">U</span>
										<span class="editor_tool">🔗</span>
										<span class="editor_tool">≡</span>
										<span class="editor_tool">▤</span>
										<div class="editor_file_wrap" style="text-align: right; margin-top: 6px;">
											<input type="file" name="pimage" accept="image/*">
										</div>
									</td>
								</tr>
		
								<tr>
									<td class="editor_subject_cell">
										<input type="text"
										       name="subject"
										       class="editor_subject_input"
										       placeholder="제목을 입력하세요"
										       style="width: 100%; padding: 8px 10px; margin-bottom: 8px; border: 1px solid #e2e8f0; border-radius: 6px; box-sizing: border-box;">
									</td>
								</tr>
		
								<tr>
									<td class="editor_area_cell">
										<textarea class="editor_textarea" name="content"></textarea>
									</td>
								</tr>
		
								<tr>
									<td class="editor_footer_cell">
										<input type="submit" value="글쓰기" class="editor_submit_btn">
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

<%@include file="../bottom.jsp"%>