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
		border-collapse: separate;
		border-spacing: 12px;
		font-family: "Malgun Gothic", "Apple SD Gothic Neo", sans-serif;
	}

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
		width: 300px;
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

<table class="board_layout">
	<tr>
		<!-- 왼쪽 영역 -->
		<td class="board_left">
			<table class="whiteBox">
				<tr>
					<td>
						<table class="board_tab">
							<tr>
								<th>FREE</th>
								<th>CERT</th>
								<th>MAGAZINE</th>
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
								<td><a href="">첫 번째 글 제목</a></td>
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

			<table class="whiteBox">
				<tr>
					<td class="feed_cell">
						<img src="" alt="작성자 프로필">
						<b>오운완/식단</b>
					</td>
				</tr>
				<tr>
					<td class="feed_cell">이미지</td>
				</tr>
				<tr>
					<td class="feed_cell"><b>오운완/식단</b></td>
				</tr>
				<tr>
					<td class="feed_cell">테스트용</td>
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
		<form method="post" action="post_pro.jsp">
		<td class="board_right">
			<table class="whiteBox">
				<tr>
					<th class="editor_title_cell">글쓰기 에디터</th>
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
								</td>
							</tr>
							<tr>
								<td class="editor_area_cell">
									<textarea class="editor_textarea" name="write"></textarea>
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
		</td>
		</form>
	</tr>
</table>

<%@include file="../bottom.jsp"%>