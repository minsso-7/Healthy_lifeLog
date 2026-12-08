package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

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

}
