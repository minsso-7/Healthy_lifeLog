<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="../top.jsp" %>
<%@ page import="java.util.*, java.util.regex.Matcher, java.util.regex.Pattern, java.text.SimpleDateFormat" %>
<%@ page import="board.PostDto, board.PostDao, board.CommentDto, board.CommentDao, board.ReactionDao" %>

<style>
	.board_wrap {
		display: flex;
		align-items: flex-start;
		gap: 12px;
		padding: 12px;
		box-sizing: border-box;
		font-family: "Malgun Gothic", "Apple SD Gothic Neo", sans-serif;
	}
	.col_left { width: 240px; flex-shrink: 0; }
	.col_center { flex: 1; min-width: 0; }
	.col_right { width: 320px; flex-shrink: 0; }

	.box {
		background: #fff;
		border: 1px solid #e2e8f0;
		border-radius: 10px;
		box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
		margin-bottom: 10px;
	}
	.empty_box { min-height: 360px; }
	.blind { color: #94a3b8; font-style: italic; }

	.btn {
		border: 1px solid #e2e8f0;
		border-radius: 6px;
		background: #fff;
		color: #334155;
		font-weight: 700;
		cursor: pointer;
		transition: background-color 0.15s, border-color 0.15s, color 0.15s;
	}
	.btn_primary { background: #2e7d32; border-color: #2e7d32; color: #fff; padding: 6px 14px; font-size: 12px; }
	.btn_secondary { background: #f8fafc; border-color: #cbd5e1; color: #334155; padding: 6px 14px; font-size: 12px; }
	.btn_mini { padding: 3px 9px; font-size: 11px; font-weight: 600; color: #475569; }
	.btn_mini:hover { background: #f8fafc; border-color: #cbd5e1; }
	.btn_danger { color: #b91c1c; border-color: #fee2e2; background: #fffafa; }
	.btn_danger:hover { background: #fef2f2; border-color: #fecaca; }

	.tabs { display: flex; border-bottom: 1px solid #e2e8f0; }
	.tabs a { flex: 1; padding: 10px 4px; font-size: 12px; color: #64748b; text-align: center; text-decoration: none; }
	.tabs a.active { color: #16a34a; font-weight: 700; }

	.side_head { padding: 12px 14px 10px; font-size: 13px; font-weight: 700; color: #1e293b; border-bottom: 1px solid #e2e8f0; }
	.side_row { display: flex; align-items: center; justify-content: space-between; gap: 6px; padding: 10px 14px; font-size: 13px; border-bottom: 1px solid #f1f5f9; }
	.side_row:last-child { border-bottom: none; }
	.side_row a { flex: 1; min-width: 0; color: #334155; text-decoration: none; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
	.side_btns { display: flex; gap: 4px; flex-shrink: 0; }
	.side_btns .btn { padding: 4px 8px; font-size: 11px; font-weight: 400; border: none; background: #f1f5f9; border-radius: 4px; }
	.side_btns .del { color: #b91c1c; background: #fef2f2; }

	.panel_title { padding: 12px 16px; font-size: 15px; font-weight: 700; color: #1e293b; display: flex; align-items: center; justify-content: space-between; }
	.section { padding: 12px 16px; font-size: 13px; color: #334155; border-bottom: 1px solid #f1f5f9; }
	.section:last-child { border-bottom: none; }
	.feed_img { max-width: 100%; width: 360px; height: auto; border-radius: 6px; }

	.rich_body { font-size: 14px; line-height: 1.65; color: #1e293b; word-break: break-word; }
	.rich_body blockquote { margin: 8px 0; padding: 8px 12px; border-left: 3px solid #2e7d32; background: #f8faf9; color: #475569; border-radius: 0 6px 6px 0; }
	.rich_body ul { margin: 8px 0; padding-left: 20px; }
	.rich_body li { margin-bottom: 4px; }
	.rich_body a { color: #15803d; font-weight: 600; text-decoration: underline; }

	.action_bar { display: flex; align-items: center; gap: 8px; }
	.btn_like {
		display: inline-flex; align-items: center; gap: 6px; padding: 6px 14px;
		border: 1px solid #fecdd3; border-radius: 999px; background: #fff1f2; color: #e11d48;
		font-size: 13px; font-weight: 700; cursor: pointer;
	}
	.btn_like:hover { background: #ffe4e6; border-color: #fda4af; }
	.btn_like.liked { background: #e11d48; border-color: #e11d48; color: #fff; }
	.btn_report { margin-left: auto; display: inline-flex; align-items: center; gap: 5px; padding: 6px 12px; border-radius: 8px; font-size: 12px; font-weight: 600; color: #64748b; }
	.btn_report:hover { background: #fef2f2; color: #b91c1c; border-color: #fecaca; }

	.cmt_head_row { display: flex; align-items: center; justify-content: space-between; }
	.cmt_list_box { margin-top: 8px; border-top: 1px solid #f1f5f9; }
	.cmt_card { padding: 14px 12px; border-bottom: 1px solid #e2e8f0; font-size: 13px; }
	.cmt_card:last-child { border-bottom: none; }
	.cmt_top { display: flex; align-items: center; gap: 10px; }
	.avatar { width: 34px; height: 34px; border-radius: 50%; background: #e2e8f0; color: #334155; font-weight: 700; font-size: 13px; display: inline-flex; align-items: center; justify-content: center; flex-shrink: 0; }
	.avatar.sm { width: 28px; height: 28px; font-size: 12px; background: #cbd5e1; color: #1e293b; }
	.meta { display: flex; flex-direction: column; line-height: 1.3; }
	.nick { font-weight: 700; color: #1e293b; font-size: 13px; }
	.date { font-size: 11px; color: #94a3b8; }
	.cmt_btns { margin-left: auto; display: flex; gap: 6px; }
	.cmt_txt { margin-top: 10px; color: #1e293b; font-size: 13px; line-height: 1.55; white-space: pre-line; }
	.mention { color: #16a34a; font-weight: 700; margin-right: 4px; }

	.toggle_btn { padding: 0; background: none; border: none; color: #16a34a; font-size: 12px; font-weight: 700; cursor: pointer; }
	.reply_toggle_btn { margin-top: 10px; }
	.replies_box { margin-top: 10px; margin-left: 24px; padding: 14px; background: #f8faf9; border: 1px solid #e5ebe8; border-radius: 8px; }
	.rep_item { padding-bottom: 12px; margin-bottom: 12px; border-bottom: 1px solid #e2e8f0; }
	.rep_item.nested { margin-left: 26px; padding-left: 10px; border-left: 2px solid #cbd5e1; }
	.rep_item:last-of-type { margin-bottom: 10px; }
	.branch { color: #94a3b8; font-weight: 700; margin-right: 2px; }
	.rep_form { margin-top: 6px; padding: 10px; background: #fff; border: 1px solid #cbd5e1; border-radius: 6px; }
	.rep_badge { font-size: 11px; font-weight: 700; color: #15803d; margin-bottom: 6px; }

	.inp { width: 100%; box-sizing: border-box; border: 1px solid #cbd5e1; border-radius: 6px; padding: 8px 10px; font-family: inherit; font-size: 13px; }

	.ed_head { display: flex; align-items: center; justify-content: space-between; padding: 12px 14px 10px; font-size: 14px; font-weight: 700; color: #1e293b; border-bottom: 1px solid #f1f5f9; }
	.ed_pad { padding: 10px 12px 14px; }
	.ed_box { border: 1px solid #e2e8f0; border-radius: 8px; background: #fff; overflow: hidden; }
	.ed_bar { padding: 8px 10px; border-bottom: 1px solid #e2e8f0; background: #f8fafc; display: flex; flex-wrap: wrap; gap: 4px; }
	.ed_tool { min-width: 26px; height: 26px; padding: 0 6px; border: 1px solid transparent; background: transparent; border-radius: 5px; font-size: 12px; cursor: pointer; }
	.ed_tool:hover { background: #e2e8f0; border-color: #cbd5e1; }
	.ed_attach { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 8px 10px; border-bottom: 1px solid #f1f5f9; background: #fcfdfd; }
	.ed_file_btn { display: inline-flex; align-items: center; gap: 5px; padding: 5px 10px; font-size: 12px; font-weight: 600; color: #1e293b; background: #fff; border: 1px solid #cbd5e1; border-radius: 6px; cursor: pointer; flex-shrink: 0; }
	.ed_file_name { font-size: 12px; color: #64748b; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; flex: 1; }
	.ed_file_name.has_file { color: #15803d; font-weight: 600; }
	.ed_file_clr { border: none; background: none; color: #94a3b8; font-weight: 700; cursor: pointer; display: none; }
	.ed_subj { width: calc(100% - 20px); margin: 10px 10px 0; border-color: #e2e8f0; }
	.ed_area { width: 100%; min-height: 150px; padding: 10px; border: none; resize: none; outline: none; font-size: 13px; line-height: 1.5; font-family: inherit; box-sizing: border-box; }
	.ed_foot { padding: 8px 10px 10px; display: flex; align-items: center; gap: 8px; }

	.inline_edit_wrap { padding: 14px 16px; }
	.inline_edit_row { margin-bottom: 10px; }
	.inline_edit_label { display: block; font-size: 12px; font-weight: 700; color: #475569; margin-bottom: 5px; }
	.inline_edit_area { width: 100%; min-height: 220px; padding: 10px 12px; border: none; resize: vertical; outline: none; font-size: 14px; line-height: 1.6; font-family: inherit; box-sizing: border-box; }
	.inline_edit_actions { display: flex; justify-content: flex-end; gap: 8px; margin-top: 12px; }
</style>

<%!
	private String esc(String s) {
		if (s == null) return "";
		return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}

	private String escJs(String s) {
		if (s == null) return "";
		return s.replace("\\", "\\\\")
				.replace("'", "\\'")
				.replace("\"", "\\\"")
				.replace("\r", "\\r")
				.replace("\n", "\\n");
	}

	private String resolveUserRole(HttpSession session) {
		if (session == null) return "";
		String[] keys = {"role", "userRole", "memberRole", "user_role", "grade", "auth"};
		for (String k : keys) {
			Object val = session.getAttribute(k);
			if (val != null && !val.toString().trim().isEmpty()) {
				return val.toString().trim();
			}
		}
		return "";
	}

	private boolean canWriteRestrictedCategory(String role) {
		if (role == null) return false;
		String r = role.trim().toUpperCase();
		return "코치".equals(r) || "관리자".equals(r) || "COACH".equals(r) || "ADMIN".equals(r);
	}

	private boolean isRestrictedCategory(String cat) {
		if (cat == null) return false;
		String c = cat.trim().toUpperCase();
		return "MAGAZINE".equals(c) || "NOTICE".equals(c);
	}

	private String formatInline(String line) {
		Matcher m = Pattern.compile("\\[([^\\]]+)\\]\\((https?://[^\\s)]+)\\)").matcher(line);
		StringBuffer sb = new StringBuffer();
		while (m.find()) {
			m.appendReplacement(sb, "<a href=\"" + m.group(2) + "\" target=\"_blank\" rel=\"noopener noreferrer\">" + m.group(1) + "</a>");
		}
		m.appendTail(sb);
		return sb.toString()
				.replaceAll("(?i)&lt;u&gt;(.*?)&lt;/u&gt;", "<u>$1</u>")
				.replaceAll("\\*\\*(.+?)\\*\\*", "<strong>$1</strong>")
				.replaceAll("(?<!\\*)\\*(?!\\*)([^*\\n]+?)(?<!\\*)\\*(?!\\*)", "<em>$1</em>");
	}

	private String renderContent(String raw) {
		if (raw == null) return "";
		String[] lines = raw.replace("\r\n", "\n").replace("\r", "\n").split("\n", -1);
		StringBuilder sb = new StringBuilder();
		boolean inList = false;
		for (int i = 0; i < lines.length; i++) {
			String line = lines[i];
			String trim = line.trim();
			if (trim.startsWith("• ") || trim.startsWith("- ")) {
				if (!inList) { sb.append("<ul>"); inList = true; }
				sb.append("<li>").append(formatInline(esc(trim.substring(2).trim()))).append("</li>");
				continue;
			}
			if (inList) { sb.append("</ul>"); inList = false; }
			if (trim.startsWith("&gt; ") || line.startsWith("> ")) {
				String q = line.startsWith("> ") ? line.substring(2) : trim.substring(5);
				sb.append("<blockquote>").append(formatInline(esc(q.trim()))).append("</blockquote>");
			} else {
				sb.append(formatInline(esc(line)));
				if (i < lines.length - 1) sb.append("<br>");
			}
		}
		if (inList) sb.append("</ul>");
		return sb.toString();
	}
%>

<%
	final String BLIND_POST_MSG = "신고된 글입니다";
	final String BLIND_COMMENT_MSG = "신고된 댓글입니다";
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

	String catParam = request.getParameter("category");
	final String category = (catParam == null || catParam.trim().isEmpty()) ? "FREE" : catParam.trim().toUpperCase();
	final boolean isEditMode = "1".equals(request.getParameter("edit"));

	final String userRole = resolveUserRole(session);
	final boolean canManageRestrictedCat = canWriteRestrictedCategory(userRole);

	ReactionDao rdao = ReactionDao.getInstance();
	final int currentUserId = rdao.resolveUserId(session);

	PostDao pdao = PostDao.getInstance();
	List<PostDto> clists = pdao.categoryAll(category);

	PostDto detail = null;
	String postIdParam = request.getParameter("post_id");
	if (postIdParam != null && !postIdParam.trim().isEmpty()) {
		try { detail = pdao.getPost(Integer.parseInt(postIdParam.trim())); } catch (NumberFormatException ignored) {}
	}

	boolean isBlinded = false;
	if (detail != null) {
		boolean dbBlinded = false;
		try { dbBlinded = rdao.isPostBlinded(detail.getPost_id()); } catch (Exception ignored) {}
		isBlinded = (detail.getIs_blinded() == 1) || dbBlinded;
		if (isBlinded) {
			detail = null;
		}
	}

	final boolean canEditDetail = (detail != null && currentUserId > 0 && currentUserId == detail.getUser_id());
	final boolean unauthorizedEditAttempt = (detail != null && isEditMode && !canEditDetail);
	final boolean showInlineEditForm = (detail != null && isEditMode && canEditDetail);

	String writerNick = "";
	String subject = "", content = "", imgName = "";
	int likeCount = 0;
	boolean isLiked = false;

	List<CommentDto> commentList = new ArrayList<CommentDto>();
	List<CommentDto> rootComments = new ArrayList<CommentDto>();
	Map<Integer, List<CommentDto>> repliesByRoot = new LinkedHashMap<Integer, List<CommentDto>>();
	Map<Integer, String> mentionMap = new HashMap<Integer, String>();
	Map<Integer, String> bodyMap = new HashMap<Integer, String>();
	Map<Integer, Boolean> nestedMap = new HashMap<Integer, Boolean>();

	if (detail != null) {
		subject = detail.getSubject() != null ? detail.getSubject() : "";
		content = detail.getContent() != null ? detail.getContent() : "";
		imgName = detail.getFile_path() != null ? detail.getFile_path().trim() : "";

		likeCount = rdao.getLikeCount(detail.getPost_id());
		if (currentUserId > 0) {
			isLiked = rdao.isPostLiked(currentUserId, detail.getPost_id());
		}
		if (detail.getUser_id() > 0) {
			writerNick = rdao.getNicknameByUserId(detail.getUser_id());
		}

		if (!showInlineEditForm) {
			commentList = CommentDao.getInstance().getCommentsByPost(detail.getPost_id());
			Map<Integer, String> rootNickMap = new HashMap<Integer, String>();
			Map<Integer, List<CommentDto>> rawReplies = new LinkedHashMap<Integer, List<CommentDto>>();

			for (CommentDto cmt : commentList) {
				String raw = (cmt.getContent() != null) ? cmt.getContent().trim() : "";
				if (!raw.startsWith("[#R:")) {
					rootComments.add(cmt);
					rootNickMap.put(cmt.getComment_id(), cmt.getNickname() != null ? cmt.getNickname().trim() : "");
					repliesByRoot.putIfAbsent(cmt.getComment_id(), new ArrayList<CommentDto>());
				}
			}

			for (CommentDto cmt : commentList) {
				int cid = cmt.getComment_id();
				String raw = (cmt.getContent() != null) ? cmt.getContent().trim() : "";
				if (!raw.startsWith("[#R:")) continue;
				int end = raw.indexOf("]");
				if (end <= 4) continue;

				String[] parts = raw.substring(4, end).split(":", 2);
				int rootId = 0;
				try { rootId = Integer.parseInt(parts[0].trim()); } catch (NumberFormatException ignored) {}
				String targetNick = (parts.length > 1) ? parts[1].trim() : "";
				String cleanBody = raw.substring(end + 1).trim();

				if (repliesByRoot.containsKey(rootId)) {
					rawReplies.computeIfAbsent(rootId, k -> new ArrayList<CommentDto>()).add(cmt);
					mentionMap.put(cid, targetNick.isEmpty() ? "" : ("@" + targetNick));
					bodyMap.put(cid, cleanBody);
				} else {
					cmt.setContent(cleanBody);
					rootComments.add(cmt);
					repliesByRoot.putIfAbsent(cid, new ArrayList<CommentDto>());
				}
			}

			for (Map.Entry<Integer, List<CommentDto>> entry : rawReplies.entrySet()) {
				int rootId = entry.getKey();
				String rootNick = rootNickMap.getOrDefault(rootId, "");
				List<CommentDto> direct = new ArrayList<CommentDto>();
				Map<String, List<CommentDto>> nestedByNick = new HashMap<String, List<CommentDto>>();
				Set<String> seenRootMention = new HashSet<String>();

				for (CommentDto rep : entry.getValue()) {
					int repId = rep.getComment_id();
					String mStr = mentionMap.getOrDefault(repId, "");
					String mNick = mStr.startsWith("@") ? mStr.substring(1).trim() : "";
					boolean firstDirect = !mNick.isEmpty() && mNick.equals(rootNick) && !seenRootMention.contains(mNick);
					if (firstDirect) {
						seenRootMention.add(mNick);
						direct.add(rep);
						nestedMap.put(repId, false);
					} else {
						nestedByNick.computeIfAbsent(mNick.isEmpty() ? rootNick : mNick, k -> new ArrayList<CommentDto>()).add(rep);
						nestedMap.put(repId, true);
					}
				}

				List<CommentDto> ordered = new ArrayList<CommentDto>();
				for (CommentDto dRep : direct) {
					ordered.add(dRep);
					String dNick = (dRep.getNickname() != null) ? dRep.getNickname().trim() : "";
					if (!dNick.isEmpty() && nestedByNick.containsKey(dNick)) {
						ordered.addAll(nestedByNick.remove(dNick));
					}
				}
				for (List<CommentDto> rest : nestedByNick.values()) ordered.addAll(rest);
				repliesByRoot.put(rootId, ordered);
			}
		}
	}
%>

<% if (unauthorizedEditAttempt) { %>
<script>
	alert("작성자만 게시글을 수정할 수 있습니다.");
	location.href = "<%= ctx %>/board/post_list.jsp?category=<%= escJs(category) %>&post_id=<%= detail.getPost_id() %>";
</script>
<% } %>

<script>
	var CAN_RESTRICTED_CAT = <%= canManageRestrictedCat ? "true" : "false" %>;

	function isRestrictedCat(cat) {
		var c = (cat || "").toUpperCase();
		return c === "MAGAZINE" || c === "NOTICE";
	}

	function onCategoryChange(selectEl) {
		if (!selectEl) return;
		if (isRestrictedCat(selectEl.value) && !CAN_RESTRICTED_CAT) {
			alert("매거진과 공지는 코치 또는 관리자만 선택할 수 있습니다.");
			selectEl.value = "FREE";
		}
	}

	function validateCategoryBeforeSubmit(formEl, selectName) {
		if (!formEl) return true;
		var sel = formEl.querySelector("select[name='" + selectName + "']");
		var cat = sel ? sel.value : "";
		if (isRestrictedCat(cat) && !CAN_RESTRICTED_CAT) {
			alert("매거진과 공지는 코치 또는 관리자만 작성·수정할 수 있습니다.");
			if (sel) sel.value = "FREE";
			return false;
		}
		return true;
	}

	function onBlindedPostClick(e) {
		e.preventDefault();
		alert("<%= escJs(BLIND_POST_MSG) %>");
		return false;
	}

	function toggleCommentsPanel(btn) {
		var box = document.getElementById("comments_list_box");
		if (!box) return;
		var open = window.getComputedStyle(box).display !== "none";
		box.style.display = open ? "none" : "block";
		var cnt = btn.getAttribute("data-count") || "0";
		btn.innerText = open ? ("+ 댓글 보기 (" + cnt + ")") : ("- 댓글 숨기기 (" + cnt + ")");
	}

	function openReplyTo(rootId, targetNick) {
		var cmtBox = document.getElementById("comments_list_box");
		var cmtBtn = document.getElementById("cmt_toggle_btn");
		if (cmtBox) cmtBox.style.display = "block";
		if (cmtBtn) cmtBtn.innerText = "- 댓글 숨기기 (" + (cmtBtn.getAttribute("data-count") || "0") + ")";

		var panel = document.getElementById("replies_panel_" + rootId);
		var btn = document.getElementById("toggle_btn_" + rootId);
		var box = document.getElementById("reply_box_" + rootId);
		if (!box) return;
		if (panel) panel.style.display = "block";
		if (btn) btn.innerText = "- 숨기기 (" + (btn.getAttribute("data-count") || "0") + ")";
		box.querySelector("input[name='parent_comment_id']").value = rootId;
		box.querySelector("input[name='target_nick']").value = targetNick;
		document.getElementById("reply_target_" + rootId).innerText = targetNick + "님에게 답글 작성 중";
		var ta = box.querySelector("textarea[name='commentContent']");
		ta.placeholder = targetNick + "님에게 답글을 입력하세요";
		ta.focus();
	}

	function toggleRepliesPanel(rootId, btn) {
		var panel = document.getElementById("replies_panel_" + rootId);
		if (!panel) return;
		var open = window.getComputedStyle(panel).display !== "none";
		panel.style.display = open ? "none" : "block";
		var cnt = btn.getAttribute("data-count") || "0";
		btn.innerText = open ? ("+ 답글 보기 (" + cnt + ")") : ("- 숨기기 (" + cnt + ")");
	}

	function submitLike(postId, category) {
		var f = document.getElementById("likeForm");
		f.post_id.value = postId;
		f.category.value = category;
		f.submit();
	}

	function submitReport(formId, fields) {
		var reason = prompt("신고 사유를 입력하세요.");
		if (reason === null) return;
		reason = reason.trim();
		if (!reason) { alert("신고 사유를 입력해 주세요."); return; }
		var f = document.getElementById(formId);
		Object.keys(fields).forEach(function(k) { f[k].value = fields[k]; });
		f.reason.value = reason;
		f.submit();
	}

	function wrapSelIn(areaId, pre, suf, fb) {
		var ta = document.getElementById(areaId);
		if (!ta) return;
		var s = ta.selectionStart, e = ta.selectionEnd, v = ta.value;
		var sel = v.substring(s, e);
		var ins = sel ? (pre + sel + suf) : (pre + fb + suf);
		ta.value = v.substring(0, s) + ins + v.substring(e);
		ta.focus();
		var pos = sel ? (s + ins.length) : (s + pre.length + fb.length);
		ta.setSelectionRange(pos, pos);
	}

	function insertLinkIn(areaId) {
		var ta = document.getElementById(areaId);
		if (!ta) return;
		var url = prompt("삽입할 링크 URL을 입력하세요.", "https://");
		if (!url || !url.trim()) return;
		url = url.trim();
		var s = ta.selectionStart, e = ta.selectionEnd, v = ta.value;
		var md = "[" + (v.substring(s, e) || "링크") + "](" + url + ")";
		ta.value = v.substring(0, s) + md + v.substring(e);
		ta.focus();
		ta.setSelectionRange(s + md.length, s + md.length);
	}

	function prefixLinesIn(areaId, pre, fb) {
		var ta = document.getElementById(areaId);
		if (!ta) return;
		var s = ta.selectionStart, e = ta.selectionEnd, v = ta.value;
		if (s === e) {
			var add = ((s > 0 && v.charAt(s - 1) !== "\n") ? "\n" : "") + pre + fb;
			ta.value = v.substring(0, s) + add + v.substring(e);
			ta.focus();
			ta.setSelectionRange(s + add.length, s + add.length);
			return;
		}
		var ls = v.lastIndexOf("\n", s - 1) + 1;
		var le = v.indexOf("\n", e);
		if (le === -1) le = v.length;
		var upd = v.substring(ls, le).split("\n").map(function(l) { return pre + l; }).join("\n");
		ta.value = v.substring(0, ls) + upd + v.substring(le);
		ta.focus();
		ta.setSelectionRange(ls, ls + upd.length);
	}

	function onFileChangeIn(inp, nameId, clrId, emptyText) {
		var nameEl = document.getElementById(nameId);
		var clr = document.getElementById(clrId);
		if (inp.files && inp.files.length > 0) {
			nameEl.textContent = inp.files[0].name;
			nameEl.classList.add("has_file");
			clr.style.display = "inline-block";
		} else {
			clearFileIn(inp.id, nameId, clrId, emptyText);
		}
	}

	function clearFileIn(fileId, nameId, clrId, emptyText) {
		var f = document.getElementById(fileId);
		if (f) f.value = "";
		var nameEl = document.getElementById(nameId);
		if (nameEl) {
			nameEl.textContent = emptyText || "선택된 파일 없음";
			nameEl.classList.remove("has_file");
		}
		var clr = document.getElementById(clrId);
		if (clr) clr.style.display = "none";
	}
</script>

<form id="likeForm" method="post" action="content_reactions.jsp" style="display:none;">
	<input type="hidden" name="post_id"><input type="hidden" name="category">
</form>
<form id="postReportForm" method="post" action="post_report_pro.jsp" style="display:none;">
	<input type="hidden" name="post_id"><input type="hidden" name="category"><input type="hidden" name="reason">
</form>
<form id="commentReportForm" method="post" action="post_comment_report_pro.jsp" style="display:none;">
	<input type="hidden" name="comment_id"><input type="hidden" name="post_id"><input type="hidden" name="category"><input type="hidden" name="reason">
</form>

<div class="board_wrap">
	<aside class="col_left">
		<div class="box">
			<nav class="tabs">
				<% for (String[] t : new String[][]{{"FREE","FREE"},{"CERT","CERT"},{"MAGAZINE","MAGAZINE"},{"NOTICE","공지"}}) { %>
					<a href="<%= ctx %>/board/post_list.jsp?category=<%= t[0] %>" class="<%= t[0].equals(category) ? "active" : "" %>"><%= t[1] %></a>
				<% } %>
			</nav>
			<div class="side_head">글 목록</div>
			<% if (clists == null || clists.isEmpty()) { %>
				<div class="side_row">등록된 글이 없습니다</div>
			<% } else {
				for (PostDto b : clists) {
					boolean rowBlind = (b.getIs_blinded() == 1);
					if (!rowBlind) {
						try { rowBlind = rdao.isPostBlinded(b.getPost_id()); } catch (Exception ignored) {}
					}
					int pid = b.getPost_id();
					boolean isAuthor = (currentUserId > 0 && currentUserId == b.getUser_id());
			%>
				<div class="side_row">
					<a href="<%= ctx %>/board/post_list.jsp?category=<%= esc(category) %>&post_id=<%= pid %>"
					   class="<%= rowBlind ? "blind" : "" %>"
					   <% if (rowBlind) { %>onclick="return onBlindedPostClick(event);"<% } %>><%= esc(b.getSubject()) %></a>
					<div class="side_btns">
						<% if (isAuthor) { %>
							<button type="button" class="btn" onclick="location.href='<%= ctx %>/board/post_list.jsp?category=<%= esc(category) %>&post_id=<%= pid %>&edit=1'">수정</button>
						<% } %>
						<button type="button" class="btn del" onclick="location.href='<%= ctx %>/board/post_delete.jsp?post_id=<%= pid %>&category=<%= esc(category) %>'">삭제</button>
					</div>
				</div>
			<% } } %>
		</div>
	</aside>

	<main class="col_center">
		<div class="box panel_title">
			<span><%= showInlineEditForm ? "글 수정" : "글 목록" %></span>
		</div>

		<% if (showInlineEditForm) { %>
		<div class="box">
			<form method="post" action="post_update_pro.jsp" enctype="multipart/form-data" class="inline_edit_wrap"
			      onsubmit="return validateCategoryBeforeSubmit(this, 'new_category');">
				<input type="hidden" name="post_id" value="<%= detail.getPost_id() %>">
				<input type="hidden" name="category" value="<%= esc(category) %>">
				<input type="hidden" name="existing_file_path" value="<%= esc(imgName) %>">

				<div class="inline_edit_row">
					<label class="inline_edit_label">카테고리</label>
					<select name="new_category" class="inp" style="max-width:200px;" onchange="onCategoryChange(this);">
						<%
							String defaultEditCat = (!canManageRestrictedCat && isRestrictedCategory(category)) ? "FREE" : category;
							for (String[] t : new String[][]{{"FREE","FREE"},{"CERT","CERT"},{"MAGAZINE","MAGAZINE"},{"NOTICE","공지"}}) {
								boolean restricted = isRestrictedCategory(t[0]);
								boolean disabledOpt = restricted && !canManageRestrictedCat;
						%>
							<option value="<%= t[0] %>"
								<%= t[0].equals(defaultEditCat) ? "selected" : "" %>
								<%= disabledOpt ? "disabled" : "" %>>
								<%= t[1] %>
							</option>
						<% } %>
					</select>
				</div>

				<div class="inline_edit_row">
					<label class="inline_edit_label">제목</label>
					<input type="text" name="subject" value="<%= esc(subject) %>" class="inp" required>
				</div>

				<div class="inline_edit_row">
					<label class="inline_edit_label">내용</label>
					<div class="ed_box">
						<div class="ed_bar">
							<button type="button" class="ed_tool" onclick="wrapSelIn('editArea','**','**','굵은 글씨')"><b>B</b></button>
							<button type="button" class="ed_tool" onclick="wrapSelIn('editArea','*','*','기울인 글씨')"><i>I</i></button>
							<button type="button" class="ed_tool" onclick="wrapSelIn('editArea','<u>','</u>','밑줄 글씨')"><u>U</u></button>
							<button type="button" class="ed_tool" onclick="insertLinkIn('editArea')">🔗</button>
							<button type="button" class="ed_tool" onclick="prefixLinesIn('editArea','> ','인용 문장')">≡</button>
							<button type="button" class="ed_tool" onclick="prefixLinesIn('editArea','• ','항목 내용')">▤</button>
						</div>
						<div class="ed_attach">
							<input type="file" name="pimage" id="editFile" accept="image/*" style="display:none;"
							       onchange="onFileChangeIn(this,'editFileName','editFileClr','<%= escJs(imgName.isEmpty() ? "선택된 파일 없음" : "기존 이미지 유지 중: " + imgName) %>')">
							<label for="editFile" class="ed_file_btn">📎 이미지 변경</label>
							<span id="editFileName" class="ed_file_name <%= !imgName.isEmpty() ? "has_file" : "" %>">
								<%= !imgName.isEmpty() ? ("기존 이미지 유지 중: " + esc(imgName)) : "선택된 파일 없음" %>
							</span>
							<button type="button" id="editFileClr" class="ed_file_clr"
							        style="display:none;"
							        onclick="clearFileIn('editFile','editFileName','editFileClr','<%= escJs(imgName.isEmpty() ? "선택된 파일 없음" : "기존 이미지 유지 중: " + imgName) %>')">×</button>
						</div>
						<textarea id="editArea" name="content" class="inline_edit_area" required><%= esc(content) %></textarea>
					</div>
				</div>

				<% if (!imgName.isEmpty()) { %>
					<div class="inline_edit_row">
						<label class="inline_edit_label">현재 첨부 이미지 (새 파일 미선택 시 유지)</label>
						<img src="<%= ctx %>/myshop/productImage/<%= esc(imgName) %>" alt="기존 첨부 이미지" class="feed_img">
					</div>
				<% } %>

				<div class="inline_edit_actions">
					<button type="button" class="btn btn_secondary" onclick="location.href='<%= ctx %>/board/post_list.jsp?category=<%= esc(category) %>&post_id=<%= detail.getPost_id() %>'">취소</button>
					<button type="submit" class="btn btn_primary">수정 완료</button>
				</div>
			</form>
		</div>
		<% } else if (detail != null) { %>
		<div class="box">
			<div class="section"><b><%= esc(writerNick) %></b></div>
			<% if (!imgName.isEmpty()) { %>
				<div class="section"><img src="<%= ctx %>/myshop/productImage/<%= esc(imgName) %>" alt="업로드 이미지" class="feed_img"></div>
			<% } %>
			<div class="section"><h2 style="margin:0;"><%= esc(subject) %></h2></div>
			<div class="section rich_body"><%= renderContent(content) %></div>

			<div class="section action_bar">
				<button type="button" class="btn_like <%= isLiked ? "liked" : "" %>" onclick="submitLike('<%= detail.getPost_id() %>', '<%= escJs(category) %>')">
					<span><%= isLiked ? "❤️" : "🤍" %></span><span>좋아요</span><span><%= likeCount %></span>
				</button>
				<button type="button" class="btn btn_report" onclick="submitReport('postReportForm', {post_id:'<%= detail.getPost_id() %>', category:'<%= escJs(category) %>'})">
					<span>🚨</span><span>신고</span>
				</button>
			</div>

			<div class="section">
				<form method="post" action="post_comment_pro.jsp">
					<input type="hidden" name="post_id" value="<%= detail.getPost_id() %>">
					<input type="hidden" name="category" value="<%= esc(category) %>">
					<textarea name="commentContent" rows="3" placeholder="댓글을 입력하세요" class="inp" style="resize:vertical;"></textarea>
					<div style="text-align:right; margin-top:6px;"><button type="submit" class="btn btn_primary">댓글 등록</button></div>
				</form>
			</div>

			<div class="section">
				<div class="cmt_head_row">
					<span style="font-weight:700;">댓글 (<%= commentList.size() %>)</span>
					<button type="button" id="cmt_toggle_btn" class="toggle_btn" data-count="<%= commentList.size() %>" onclick="toggleCommentsPanel(this)">+ 댓글 보기 (<%= commentList.size() %>)</button>
				</div>

				<div id="comments_list_box" class="cmt_list_box" style="display:none;">
					<% if (rootComments.isEmpty()) { %>
						<div class="cmt_card" style="color:#94a3b8;">등록된 댓글이 없습니다.</div>
					<% } else {
						for (CommentDto rc : rootComments) {
							int cid = rc.getComment_id();
							List<CommentDto> children = repliesByRoot.getOrDefault(cid, new ArrayList<CommentDto>());
							String cNick = (rc.getNickname() != null && !rc.getNickname().trim().isEmpty()) ? rc.getNickname().trim() : "익명";
							String cDate = (rc.getReg_date() != null) ? sdf.format(rc.getReg_date()) : "";
							boolean cBlind = (rc.getIs_blinded() == 1);
					%>
						<div class="cmt_card">
							<div class="cmt_top">
								<span class="avatar"><%= esc(cNick.substring(0, 1).toUpperCase()) %></span>
								<div class="meta"><span class="nick"><%= esc(cNick) %></span><span class="date"><%= esc(cDate) %></span></div>
								<div class="cmt_btns">
									<% if (!cBlind) { %><button type="button" class="btn btn_mini" onclick="openReplyTo('<%= cid %>', '<%= escJs(cNick) %>')">답글</button><% } %>
									<button type="button" class="btn btn_mini btn_danger" onclick="submitReport('commentReportForm', {comment_id:'<%= cid %>', post_id:'<%= detail.getPost_id() %>', category:'<%= escJs(category) %>'})">신고</button>
								</div>
							</div>
							<div class="cmt_txt <%= cBlind ? "blind" : "" %>"><%= cBlind ? esc(BLIND_COMMENT_MSG) : renderContent(rc.getContent()) %></div>
							<button type="button" id="toggle_btn_<%= cid %>" class="toggle_btn reply_toggle_btn" data-count="<%= children.size() %>" onclick="toggleRepliesPanel('<%= cid %>', this)">+ 답글 보기 (<%= children.size() %>)</button>

							<div id="replies_panel_<%= cid %>" class="replies_box" style="display:none;">
								<% for (CommentDto rep : children) {
									int repId = rep.getComment_id();
									String rNick = (rep.getNickname() != null && !rep.getNickname().trim().isEmpty()) ? rep.getNickname().trim() : "익명";
									String rDate = (rep.getReg_date() != null) ? sdf.format(rep.getReg_date()) : "";
									boolean rBlind = (rep.getIs_blinded() == 1);
									String mTag = rBlind ? "" : mentionMap.getOrDefault(repId, "");
									String rBody = rBlind ? BLIND_COMMENT_MSG : bodyMap.getOrDefault(repId, rep.getContent());
									boolean isNested = Boolean.TRUE.equals(nestedMap.get(repId));
								%>
									<div class="rep_item <%= isNested ? "nested" : "" %>">
										<div class="cmt_top">
											<span class="branch">└</span>
											<span class="avatar sm"><%= esc(rNick.substring(0, 1).toUpperCase()) %></span>
											<div class="meta"><span class="nick"><%= esc(rNick) %></span><span class="date"><%= esc(rDate) %></span></div>
											<div class="cmt_btns">
												<% if (!rBlind) { %><button type="button" class="btn btn_mini" onclick="openReplyTo('<%= cid %>', '<%= escJs(rNick) %>')">답글</button><% } %>
												<button type="button" class="btn btn_mini btn_danger" onclick="submitReport('commentReportForm', {comment_id:'<%= repId %>', post_id:'<%= detail.getPost_id() %>', category:'<%= escJs(category) %>'})">신고</button>
											</div>
										</div>
										<div class="cmt_txt <%= rBlind ? "blind" : "" %>"><% if (!rBlind && !mTag.isEmpty()) { %><span class="mention"><%= esc(mTag) %></span><% } %><%= rBlind ? esc(BLIND_COMMENT_MSG) : renderContent(rBody) %></div>
									</div>
								<% } %>

								<div id="reply_box_<%= cid %>" class="rep_form">
									<form method="post" action="post_comment_pro.jsp">
										<div id="reply_target_<%= cid %>" class="rep_badge"><%= esc(cNick) %>님에게 답글 작성 중</div>
										<input type="hidden" name="post_id" value="<%= detail.getPost_id() %>">
										<input type="hidden" name="category" value="<%= esc(category) %>">
										<input type="hidden" name="parent_comment_id" value="<%= cid %>">
										<input type="hidden" name="target_nick" value="<%= esc(cNick) %>">
										<textarea name="commentContent" rows="2" placeholder="<%= esc(cNick) %>님에게 답글을 입력하세요" class="inp"></textarea>
										<div style="text-align:right; margin-top:6px;"><button type="submit" class="btn btn_primary">답글 등록</button></div>
									</form>
								</div>
							</div>
						</div>
					<% } } %>
				</div>
			</div>
		</div>
		<% } else { %>
			<div class="box empty_box"></div>
		<% } %>
	</main>

	<aside class="col_right">
		<form method="post" action="post_list_pro.jsp" enctype="multipart/form-data"
		      onsubmit="return validateCategoryBeforeSubmit(this, 'category');">
			<div class="box">
				<div class="ed_head">
					<span>글쓰기 에디터</span>
					<select name="category" onchange="onCategoryChange(this);">
						<%
							String defaultWriteCat = (!canManageRestrictedCat && isRestrictedCategory(category)) ? "FREE" : category;
							for (String[] t : new String[][]{{"FREE","FREE"},{"CERT","CERT"},{"MAGAZINE","MAGAZINE"},{"NOTICE","공지"}}) {
								boolean restricted = isRestrictedCategory(t[0]);
								boolean disabledOpt = restricted && !canManageRestrictedCat;
						%>
							<option value="<%= t[0] %>"
								<%= t[0].equals(defaultWriteCat) ? "selected" : "" %>
								<%= disabledOpt ? "disabled" : "" %>>
								<%= t[1] %>
							</option>
						<% } %>
					</select>
				</div>
				<div class="ed_pad">
					<div class="ed_box">
						<div class="ed_bar">
							<button type="button" class="ed_tool" onclick="wrapSelIn('edArea','**','**','굵은 글씨')"><b>B</b></button>
							<button type="button" class="ed_tool" onclick="wrapSelIn('edArea','*','*','기울인 글씨')"><i>I</i></button>
							<button type="button" class="ed_tool" onclick="wrapSelIn('edArea','<u>','</u>','밑줄 글씨')"><u>U</u></button>
							<button type="button" class="ed_tool" onclick="insertLinkIn('edArea')">🔗</button>
							<button type="button" class="ed_tool" onclick="prefixLinesIn('edArea','> ','인용 문장')">≡</button>
							<button type="button" class="ed_tool" onclick="prefixLinesIn('edArea','• ','항목 내용')">▤</button>
						</div>
						<div class="ed_attach">
							<input type="file" name="pimage" id="edFile" accept="image/*" style="display:none;" onchange="onFileChangeIn(this,'edFileName','edFileClr','선택된 파일 없음')">
							<label for="edFile" class="ed_file_btn">📎 이미지 첨부</label>
							<span id="edFileName" class="ed_file_name">선택된 파일 없음</span>
							<button type="button" id="edFileClr" class="ed_file_clr" onclick="clearFileIn('edFile','edFileName','edFileClr','선택된 파일 없음')">×</button>
						</div>
						<input type="text" name="subject" placeholder="제목을 입력하세요" class="inp ed_subj">
						<textarea id="edArea" name="content" placeholder="내용을 입력하세요" class="ed_area"></textarea>
						<div class="ed_foot"><input type="submit" value="글쓰기" class="btn btn_primary"></div>
					</div>
				</div>
			</div>
		</form>
	</aside>
</div>

<%@ include file="../bottom.jsp" %>