package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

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

}
