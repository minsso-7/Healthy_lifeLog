package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.LinkedHashMap;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import board.PostDto;
import user.usersDto;

/*
 * 관리자 전용 쿼리 DAO  - 담당: 김효석
 *
 * 일정표 수칙: users / posts / content_reactions 의 DTO 는 주 담당자가 만들고,
 * 관리자 전용 쿼리는 이 AdminDAO 에 따로 모아서 병합 충돌 방지.
 *
 */
public class AdminDAO {

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static AdminDAO addao;

	public static AdminDAO getInstance() {
		if(addao == null) {
			addao = new AdminDAO();
		}
		return addao;
	}

	private AdminDAO() {
		Context initContext;
		try {
			initContext = new InitialContext();
			Context envContext = (Context)initContext.lookup("java:comp/env");
			DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}// 생성자

	// count(*) 한 개만 돌려주는 select 공통 처리
	private int getCount(String sql) {
		int count = 0;
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				count = rs.getInt(1);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return count;
	}// getCount

	// 전체 회원 수 (탈퇴 회원 제외)
	public int getTotalUserCount() {
		return getCount("select count(*) from users where status != 'WITHDRAWN'");
	}

	// 오늘 가입한 회원 수
	public int getTodayJoinCount() {
		return getCount("select count(*) from users where reg_date >= trunc(sysdate)");
	}

	// 오늘 접속한 회원 수 (같은 회원이 여러 번 로그인해도 1명)
	public int getTodayVisitorCount() {
		return getCount("select count(distinct user_id) from access_logs where login_date >= trunc(sysdate)");
	}

	// 코치 승급 승인 대기 수
	public int getCoachWaitCount() {
		return getCount("select count(*) from users where role_req_status = 'WAIT'");
	}

	// 처리 대기 중인 신고 수
	public int getReportWaitCount() {
		return getCount("select count(*) from content_reactions where reaction_type = 'REPORT' and status = 'WAIT'");
	}

	// ===================== 회원 관리 (member_list.jsp) =====================

	// 회원 검색 where 절 만들기. 값이 비어 있으면 그 조건은 빼기.
	private String getMemberWhere(String status, String role, String keyword) {
		String where = " where 1=1";
		if(status != null && !status.equals("")) {
			where += " and status = ?";
		}
		if(role != null && !role.equals("")) {
			where += " and role = ?";
		}
		if(keyword != null && !keyword.equals("")) {
			where += " and (email like ? or nickname like ?)"; // 이메일, 닉네임 둘 다 찾기.
		}
		return where;
	}// getMemberWhere

	// where 절 ? 에 검색값 넣기. 다음에 쓸 ? 번호 돌려주기.
	private int setMemberParam(String status, String role, String keyword) throws SQLException {
		int idx = 1;
		if(status != null && !status.equals("")) {
			pstmt.setString(idx++, status);
		}
		if(role != null && !role.equals("")) {
			pstmt.setString(idx++, role);
		}
		if(keyword != null && !keyword.equals("")) {
			pstmt.setString(idx++, "%" + keyword + "%");
			pstmt.setString(idx++, "%" + keyword + "%");
		}
		return idx;
	}// setMemberParam

	// 검색 조건에 맞는 회원 수. 페이징 계산에 쓰기.
	public int getMemberCount(String status, String role, String keyword) {
		int cnt = 0;
		String sql = "select count(*) as cnt from users" + getMemberWhere(status, role, keyword);

		try {
			pstmt = conn.prepareStatement(sql);
			setMemberParam(status, role, keyword);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt("cnt");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// getMemberCount

	// 회원 목록 start ~ end 번째만 가져오기. 최근 가입 순.
	public ArrayList<usersDto> getMemberList(int start, int end, String status, String role, String keyword) {
		ArrayList<usersDto> list = new ArrayList<usersDto>();
		String sql = "select user_id, email, nickname, role, status, reg_date "
				+ "from (select rownum as rank, user_id, email, nickname, role, status, reg_date "
				+ "from (select user_id, email, nickname, role, status, to_char(reg_date, 'yyyy-mm-dd') as reg_date "
				+ "from users" + getMemberWhere(status, role, keyword)
				+ " order by user_id desc)) "
				+ "where rank between ? and ?";

		try {
			pstmt = conn.prepareStatement(sql);
			int idx = setMemberParam(status, role, keyword);
			pstmt.setInt(idx++, start);
			pstmt.setInt(idx, end);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				usersDto dto = new usersDto();
				dto.setUser_id(rs.getInt("user_id"));
				dto.setEmail(rs.getString("email"));
				dto.setNickname(rs.getString("nickname"));
				dto.setRole(rs.getString("role"));
				dto.setStatus(rs.getString("status"));
				dto.setReg_date(rs.getString("reg_date"));
				list.add(dto);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	}// getMemberList

	// 회원 정지 / 정지 해제. 성공하면 1, 아니면 0
	// 관리자, 탈퇴 회원은 안 바뀌게 where 에서 막기.
	public int updateMemberStatus(int userId, String status) {
		int cnt = 0;
		String sql = "update users set status = ? "
				+ "where user_id = ? and role != 'ADMIN' and status != 'WITHDRAWN'";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, status);
			pstmt.setInt(2, userId);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// updateMemberStatus

	// ===================== 코치 승인 (coach_list.jsp) =====================
	// 대시보드 대기 수는 위의 getCoachWaitCount 그대로 쓰기.

	// 신청 상태별 회원 수. WAIT=대기, APPROVED=승인됨, REJECTED=반려됨
	public int getCoachCount(String reqStatus) {
		int cnt = 0;
		String sql = "select count(*) as cnt from users where role_req_status = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, reqStatus);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt("cnt");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// getCoachCount

	// 신청 상태별 회원 start ~ end 번째.
	// 대기는 먼저 가입한 회원부터, 승인됨·반려됨은 최근 회원부터.
	public ArrayList<usersDto> getCoachList(int start, int end, String reqStatus) {
		ArrayList<usersDto> list = new ArrayList<usersDto>();
		String order = reqStatus.equals("WAIT") ? "asc" : "desc";
		String sql = "select user_id, email, nickname, role, license_info, reg_date "
				+ "from (select rownum as rank, user_id, email, nickname, role, license_info, reg_date "
				+ "from (select user_id, email, nickname, role, license_info, to_char(reg_date, 'yyyy-mm-dd') as reg_date "
				+ "from users where role_req_status = ? "
				+ "order by user_id " + order + ")) "
				+ "where rank between ? and ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, reqStatus);
			pstmt.setInt(2, start);
			pstmt.setInt(3, end);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				usersDto dto = new usersDto();
				dto.setUser_id(rs.getInt("user_id"));
				dto.setEmail(rs.getString("email"));
				dto.setNickname(rs.getString("nickname"));
				dto.setRole(rs.getString("role"));
				dto.setLicense_info(rs.getString("license_info"));
				dto.setReg_date(rs.getString("reg_date"));
				list.add(dto);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	}// getCoachList

	// 코치 승인 / 반려 / 해제 공통 update. 성공하면 1, 아니면 0
	// 조건에 맞는 회원만 바꾸기. 두 번 눌러도 알림 한 번만 가게 하기.
	private int updateCoachReq(String sql, int userId) {
		int cnt = 0;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// updateCoachReq

	// 코치 승인. role 도 COACH 로 같이 바꾸기.
	public int approveCoach(int userId) {
		return updateCoachReq("update users set role = 'COACH', role_req_status = 'APPROVED' "
				+ "where user_id = ? and role_req_status = 'WAIT'", userId);
	}

	// 코치 반려. role 은 그대로 두기.
	public int rejectCoach(int userId) {
		return updateCoachReq("update users set role_req_status = 'REJECTED' "
				+ "where user_id = ? and role_req_status = 'WAIT'", userId);
	}

	// 코치 권한 해제. 일반 회원으로 내리고 다시 신청할 수 있게 NONE 으로.
	public int revokeCoach(int userId) {
		return updateCoachReq("update users set role = 'USER', role_req_status = 'NONE' "
				+ "where user_id = ? and role = 'COACH'", userId);
	}

	// ===================== 공지사항 (notice_list.jsp) =====================
	// 공지는 posts 테이블에 category = 'NOTICE' 로 저장.

	// 공지 알림 누르면 갈 주소. 뒤에 글 번호 붙이기. (게시판 공지 탭)
	public static final String NOTICE_URL = "/board/post_list.jsp?category=NOTICE&post_id=";

	// 제목 검색 where 절. 검색어 없으면 공지 전체.
	private String getNoticeWhere(String keyword) {
		String where = " where category = 'NOTICE'";
		if(keyword != null && !keyword.equals("")) {
			where += " and subject like ?";
		}
		return where;
	}// getNoticeWhere

	// 검색 조건에 맞는 공지 수. 페이징 계산에 쓰기.
	public int getNoticeCount(String keyword) {
		int cnt = 0;
		String sql = "select count(*) as cnt from posts" + getNoticeWhere(keyword);

		try {
			pstmt = conn.prepareStatement(sql);
			if(keyword != null && !keyword.equals("")) {
				pstmt.setString(1, "%" + keyword + "%");
			}
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt("cnt");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// getNoticeCount

	// 공지 목록 start ~ end 번째만 가져오기. 최근 공지 순.
	public ArrayList<PostDto> getNoticeList(int start, int end, String keyword) {
		ArrayList<PostDto> list = new ArrayList<PostDto>();
		String sql = "select post_id, subject, readcount, reg_date "
				+ "from (select rownum as rank, post_id, subject, readcount, reg_date "
				+ "from (select post_id, subject, readcount, reg_date "
				+ "from posts" + getNoticeWhere(keyword)
				+ " order by post_id desc)) "
				+ "where rank between ? and ?";

		try {
			pstmt = conn.prepareStatement(sql);
			int idx = 1;
			if(keyword != null && !keyword.equals("")) {
				pstmt.setString(idx++, "%" + keyword + "%");
			}
			pstmt.setInt(idx++, start);
			pstmt.setInt(idx, end);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				PostDto dto = new PostDto();
				dto.setPost_id(rs.getInt("post_id"));
				dto.setSubject(rs.getString("subject"));
				dto.setReadcount(rs.getInt("readcount"));
				dto.setReg_date(rs.getTimestamp("reg_date"));
				list.add(dto);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	}// getNoticeList

	// 공지 1개 (수정 화면에 채우기). 없거나 공지가 아니면 null
	public PostDto getNotice(int postId) {
		PostDto dto = null;
		String sql = "select post_id, subject, content from posts where post_id = ? and category = 'NOTICE'";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, postId);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				dto = new PostDto();
				dto.setPost_id(rs.getInt("post_id"));
				dto.setSubject(rs.getString("subject"));
				dto.setContent(rs.getString("content"));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return dto;
	}// getNotice

	// 공지 등록. 알림 주소에 글 번호가 필요해서 번호 먼저 뽑고 insert.
	// 성공하면 새 글 번호, 실패하면 -1
	public int insertNotice(int userId, String subject, String content) {
		int postId = -1;
		try {
			pstmt = conn.prepareStatement("select posts_seq.nextval from dual");
			rs = pstmt.executeQuery();
			if(rs.next()) {
				postId = rs.getInt(1);
			}
			rs.close();
			pstmt.close();

			// ref 는 게시판 insertPost 와 같이 자기 글 번호.
			String sql = "insert into posts(post_id, user_id, category, subject, content, file_path, "
					+ "readcount, likecount, is_blinded, ref, re_step, re_level, reg_date) "
					+ "values(?, ?, 'NOTICE', ?, ?, null, 0, 0, 0, ?, 0, 0, sysdate)";
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, postId);
			pstmt.setInt(2, userId);
			pstmt.setString(3, subject);
			pstmt.setString(4, content);
			pstmt.setInt(5, postId);
			if(pstmt.executeUpdate() != 1) {
				postId = -1;
			}
		} catch (SQLException e) {
			e.printStackTrace();
			postId = -1;
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return postId;
	}// insertNotice

	// 공지 수정. 성공하면 1, 아니면 0
	public int updateNotice(int postId, String subject, String content) {
		int cnt = 0;
		String sql = "update posts set subject = ?, content = ? where post_id = ? and category = 'NOTICE'";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, subject);
			pstmt.setString(2, content);
			pstmt.setInt(3, postId);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// updateNotice

	// 공지 삭제. 성공하면 1, 아니면 0
	// 그 공지로 보낸 알림도 같이 지우기. 없는 글로 가는 알림 방지.
	public int deleteNotice(int postId) {
		int cnt = 0;
		try {
			pstmt = conn.prepareStatement("delete from posts where post_id = ? and category = 'NOTICE'");
			pstmt.setInt(1, postId);
			cnt = pstmt.executeUpdate();
			pstmt.close();

			if(cnt == 1) {
				pstmt = conn.prepareStatement("delete from notifications where noti_type = 'NOTICE' and target_url = ?");
				pstmt.setString(1, NOTICE_URL + postId);
				pstmt.executeUpdate();
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// deleteNotice

	// ===================== 신고 관리 (report_list.jsp) =====================
	// 신고는 content_reactions 의 reaction_type = 'REPORT' 행.
	// 대시보드 대기 수는 위의 getReportWaitCount 그대로 쓰기.

	// 신고 + 대상 글·댓글 + 작성자 join. 목록, 1건 조회 같이 쓰기.
	private static final String REPORT_SELECT = "select r.reaction_id, r.user_id as reporter_id, ru.nickname as reporter_nick, "
			+ "nvl(r.post_id, 0) as post_id, nvl(r.comment_id, 0) as comment_id, r.reason, r.status, r.reg_date, "
			+ "nvl(p.subject, c.content) as target_text, "
			+ "nvl(p.user_id, c.user_id) as writer_id, nvl(pu.nickname, cu.nickname) as writer_nick, "
			+ "nvl(r.post_id, c.post_id) as link_post_id, nvl(p.category, cp.category) as link_category, "
			+ "nvl(pu.email, cu.email) as writer_email, "
			// 같은 대상 + 같은 상태 신고 수. 급한 것부터 보기.
			+ "(select count(*) from content_reactions x where x.reaction_type = 'REPORT' and x.status = r.status "
			+ "and (x.post_id = r.post_id or x.comment_id = r.comment_id)) as same_count, "
			// 작성자 글·댓글 중 지금 블라인드된 개수. 상습 작성자 확인.
			+ "((select count(*) from posts bp where bp.is_blinded = 1 and bp.user_id = nvl(p.user_id, c.user_id)) "
			+ "+ (select count(*) from comments bc where bc.is_blinded = 1 and bc.user_id = nvl(p.user_id, c.user_id))) as writer_blind_count "
			+ "from content_reactions r "
			+ "join users ru on r.user_id = ru.user_id "
			+ "left join posts p on r.post_id = p.post_id "
			+ "left join users pu on p.user_id = pu.user_id "
			+ "left join comments c on r.comment_id = c.comment_id "
			+ "left join users cu on c.user_id = cu.user_id "
			+ "left join posts cp on c.post_id = cp.post_id "
			+ "where r.reaction_type = 'REPORT'";

	// rs 한 줄 -> ReportDTO
	private ReportDTO makeReport(ResultSet rs) throws SQLException {
		ReportDTO dto = new ReportDTO();
		dto.setReportId(rs.getInt("reaction_id"));
		dto.setReporterId(rs.getInt("reporter_id"));
		dto.setReporterNick(rs.getString("reporter_nick"));
		dto.setPostId(rs.getInt("post_id"));
		dto.setCommentId(rs.getInt("comment_id"));
		dto.setReason(rs.getString("reason"));
		dto.setStatus(rs.getString("status"));
		dto.setRegDate(rs.getTimestamp("reg_date"));
		dto.setTargetText(rs.getString("target_text"));
		dto.setWriterId(rs.getInt("writer_id"));
		dto.setWriterNick(rs.getString("writer_nick"));
		dto.setLinkPostId(rs.getInt("link_post_id"));
		dto.setLinkCategory(rs.getString("link_category"));
		dto.setWriterEmail(rs.getString("writer_email"));
		dto.setSameCount(rs.getInt("same_count"));
		dto.setWriterBlindCount(rs.getInt("writer_blind_count"));
		return dto;
	}// makeReport

	// 처리 상태별 신고 수. WAIT=대기, APPROVED=블라인드, REJECTED=반려
	public int getReportCount(String status) {
		int cnt = 0;
		String sql = "select count(*) as cnt from content_reactions where reaction_type = 'REPORT' and status = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, status);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt("cnt");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// getReportCount

	// 처리 상태별 신고 start ~ end 번째.
	// 대기는 먼저 들어온 신고부터, 처리된 건 최근 신고부터.
	public ArrayList<ReportDTO> getReportList(int start, int end, String status) {
		ArrayList<ReportDTO> list = new ArrayList<ReportDTO>();
		String order = status.equals("WAIT") ? "asc" : "desc";
		String sql = "select * from (select rownum as rank, t.* from ("
				+ REPORT_SELECT + " and r.status = ? order by r.reaction_id " + order
				+ ") t) where rank between ? and ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, status);
			pstmt.setInt(2, start);
			pstmt.setInt(3, end);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				list.add(makeReport(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	}// getReportList

	// 신고 1건. 없으면 null
	public ReportDTO getReport(int reportId) {
		ReportDTO dto = null;
		String sql = REPORT_SELECT + " and r.reaction_id = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, reportId);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				dto = makeReport(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return dto;
	}// getReport

	// 신고 승인. 대상 글·댓글 블라인드(is_blinded = 1).
	// 같은 대상에 들어온 대기 신고도 같이 승인. 알림 보낼 신고자 번호들 돌려주기.
	public ArrayList<Integer> approveReport(ReportDTO dto) {
		ArrayList<Integer> reporterList = new ArrayList<Integer>();
		String target = dto.getPostId() > 0 ? "post_id" : "comment_id";
		int targetId = dto.getPostId() > 0 ? dto.getPostId() : dto.getCommentId();

		try {
			// 1. 같은 대상의 대기 신고자 모으기.
			pstmt = conn.prepareStatement("select user_id from content_reactions "
					+ "where reaction_type = 'REPORT' and status = 'WAIT' and " + target + " = ?");
			pstmt.setInt(1, targetId);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				reporterList.add(rs.getInt("user_id"));
			}
			rs.close();
			pstmt.close();

			// 2. 대기 신고 전부 승인. 0건이면 이미 처리된 것.
			pstmt = conn.prepareStatement("update content_reactions set status = 'APPROVED' "
					+ "where reaction_type = 'REPORT' and status = 'WAIT' and " + target + " = ?");
			pstmt.setInt(1, targetId);
			if(pstmt.executeUpdate() == 0) {
				reporterList.clear();
			}
			pstmt.close();

			// 3. 대상 블라인드.
			if(reporterList.size() > 0) {
				pstmt = conn.prepareStatement("update " + (dto.getPostId() > 0 ? "posts" : "comments")
						+ " set is_blinded = 1 where " + target + " = ?");
				pstmt.setInt(1, targetId);
				pstmt.executeUpdate();
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return reporterList;
	}// approveReport

	// 신고 반려. 이 신고 1건만 반려, 대상은 그대로. 성공하면 1, 아니면 0
	public int rejectReport(int reportId) {
		int cnt = 0;
		String sql = "update content_reactions set status = 'REJECTED' "
				+ "where reaction_id = ? and reaction_type = 'REPORT' and status = 'WAIT'";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, reportId);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// rejectReport

	// 블라인드 복구. 대상 다시 보이게(is_blinded = 0) 하고 승인된 신고는 반려로 바꾸기.
	// 반려로 바꿔야 작성자 블라인드 횟수, 탭 숫자가 맞음. 바뀐 신고 수 돌려주기 (0 이면 이미 처리됨)
	public int restoreReport(ReportDTO dto) {
		int cnt = 0;
		String target = dto.getPostId() > 0 ? "post_id" : "comment_id";
		int targetId = dto.getPostId() > 0 ? dto.getPostId() : dto.getCommentId();

		try {
			pstmt = conn.prepareStatement("update content_reactions set status = 'REJECTED' "
					+ "where reaction_type = 'REPORT' and status = 'APPROVED' and " + target + " = ?");
			pstmt.setInt(1, targetId);
			cnt = pstmt.executeUpdate();
			pstmt.close();

			if(cnt > 0) {
				pstmt = conn.prepareStatement("update " + (dto.getPostId() > 0 ? "posts" : "comments")
						+ " set is_blinded = 0 where " + target + " = ?");
				pstmt.setInt(1, targetId);
				pstmt.executeUpdate();
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// restoreReport

	// ===================== 대시보드 차트 (admin_main.jsp) =====================

	// 최근 days 일 날짜별 개수. 기록 없는 날은 0 으로 채우기.
	// sql 은 "날짜(yyyy-mm-dd) d, 개수 cnt" 를 돌려주고 시작 날짜 ? 하나를 받는 쿼리.
	private LinkedHashMap<String, Integer> getDailyCount(String sql, int days) {
		LinkedHashMap<String, Integer> map = new LinkedHashMap<String, Integer>();
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		Calendar cal = Calendar.getInstance();
		cal.add(Calendar.DATE, -(days - 1));
		String startDate = sdf.format(cal.getTime());
		for(int i = 0; i < days; i++) {
			map.put(sdf.format(cal.getTime()), 0); // 오래된 날부터 0 넣어 두기.
			cal.add(Calendar.DATE, 1);
		}

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, startDate);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				if(map.containsKey(rs.getString("d"))) {
					map.put(rs.getString("d"), rs.getInt("cnt"));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return map;
	}// getDailyCount

	// 최근 days 일 날짜별 신규 가입자 수
	public LinkedHashMap<String, Integer> getDailyJoin(int days) {
		return getDailyCount("select to_char(reg_date, 'yyyy-mm-dd') as d, count(*) as cnt from users "
				+ "where reg_date >= to_date(?, 'yyyy-mm-dd') group by to_char(reg_date, 'yyyy-mm-dd')", days);
	}

	// 최근 days 일 날짜별 접속자 수 (같은 날 여러 번 로그인해도 1명)
	public LinkedHashMap<String, Integer> getDailyVisit(int days) {
		return getDailyCount("select to_char(login_date, 'yyyy-mm-dd') as d, count(distinct user_id) as cnt from access_logs "
				+ "where login_date >= to_date(?, 'yyyy-mm-dd') group by to_char(login_date, 'yyyy-mm-dd')", days);
	}

	// 운동 기록이 많은 종목 TOP n. 종목 이름 -> 기록 수
	public LinkedHashMap<String, Integer> getTopExercise(int n) {
		LinkedHashMap<String, Integer> map = new LinkedHashMap<String, Integer>();
		String sql = "select exercise_name, cnt from (select m.exercise_name, count(*) as cnt "
				+ "from exercise_logs e join exercise_master m on e.exercise_id = m.exercise_id "
				+ "group by m.exercise_name order by cnt desc, m.exercise_name) where rownum <= ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, n);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				map.put(rs.getString("exercise_name"), rs.getInt("cnt"));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return map;
	}// getTopExercise

	// 최근 days 일 시간대별 접속 수. 0시 ~ 23시 -> 로그인 횟수
	public LinkedHashMap<String, Integer> getHourlyVisit(int days) {
		LinkedHashMap<String, Integer> map = new LinkedHashMap<String, Integer>();
		for(int i = 0; i < 24; i++) {
			map.put(i + "시", 0); // 기록 없는 시간도 0 으로 보이게.
		}
		Calendar cal = Calendar.getInstance();
		cal.add(Calendar.DATE, -(days - 1));
		String startDate = new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime());
		String sql = "select to_char(login_date, 'HH24') as h, count(*) as cnt from access_logs "
				+ "where login_date >= to_date(?, 'yyyy-mm-dd') group by to_char(login_date, 'HH24')";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, startDate);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				map.put(Integer.parseInt(rs.getString("h")) + "시", rs.getInt("cnt")); // 09 -> 9시
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return map;
	}// getHourlyVisit

	// 회원 구성. 일반 회원 / 코치 / 관리자 / 정지 -> 인원. 탈퇴 회원 제외.
	public LinkedHashMap<String, Integer> getMemberComposition() {
		LinkedHashMap<String, Integer> map = new LinkedHashMap<String, Integer>();
		map.put("일반 회원", 0);
		map.put("코치", 0);
		map.put("관리자", 0);
		map.put("정지", 0);
		String sql = "select case when status = 'BANNED' then 'BANNED' else role end as k, count(*) as cnt "
				+ "from users where status != 'WITHDRAWN' "
				+ "group by case when status = 'BANNED' then 'BANNED' else role end";

		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				String k = rs.getString("k");
				String name = k.equals("BANNED") ? "정지" : k.equals("COACH") ? "코치" : k.equals("ADMIN") ? "관리자" : "일반 회원";
				map.put(name, rs.getInt("cnt"));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return map;
	}// getMemberComposition

}
