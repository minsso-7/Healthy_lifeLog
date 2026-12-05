package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class AccessLogDAO {

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static AccessLogDAO adao;

	public static AccessLogDAO getInstance() {
		if(adao == null) {
			adao = new AccessLogDAO();
		}
		return adao;
	}

	private AccessLogDAO() {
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

	// 로그인 기록 1행 추가. 성공하면 1, 실패하면 -1
	public int insertLog(int userId, String ipAddress) {
		int cnt = -1;
		String sql = "insert into access_logs(log_id, user_id, ip_address, login_date) "
				+ "values(access_logs_seq.nextval, ?, ?, sysdate)";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setString(2, ipAddress);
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
	}// insertLog

	// 검색 조건 where 절 만들기. 값이 비어 있으면 그 조건은 빼기.
	private String getSearchWhere(String nickname, String startDate, String endDate) {
		String where = " where 1=1";
		if(nickname != null && !nickname.equals("")) {
			where += " and u.nickname like ?";
		}
		if(startDate != null && !startDate.equals("")) {
			where += " and l.login_date >= to_date(?, 'yyyy-mm-dd')";
		}
		if(endDate != null && !endDate.equals("")) {
			where += " and l.login_date < to_date(?, 'yyyy-mm-dd') + 1"; // 종료일 23:59:59 까지 포함.
		}
		return where;
	}// getSearchWhere

	// where 절 ? 에 검색값 넣기. 다음에 쓸 ? 번호 돌려주기.
	private int setSearchParam(String nickname, String startDate, String endDate) throws SQLException {
		int idx = 1;
		if(nickname != null && !nickname.equals("")) {
			pstmt.setString(idx++, "%" + nickname + "%");
		}
		if(startDate != null && !startDate.equals("")) {
			pstmt.setString(idx++, startDate);
		}
		if(endDate != null && !endDate.equals("")) {
			pstmt.setString(idx++, endDate);
		}
		return idx;
	}// setSearchParam

	// 검색 조건에 맞는 로그 개수. 페이징 계산에 쓰기.
	public int getLogCount(String nickname, String startDate, String endDate) {
		int cnt = 0;
		String sql = "select count(*) as cnt "
				+ "from access_logs l join users u on l.user_id = u.user_id"
				+ getSearchWhere(nickname, startDate, endDate);

		try {
			pstmt = conn.prepareStatement(sql);
			setSearchParam(nickname, startDate, endDate);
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
	}// getLogCount

	// 로그 목록 start ~ end 번째만 가져오기. 최근 로그인 순.
	public ArrayList<AccessLogDTO> getLogList(int start, int end, String nickname, String startDate, String endDate) {
		ArrayList<AccessLogDTO> list = new ArrayList<AccessLogDTO>();
		String sql = "select log_id, user_id, ip_address, login_date, email, nickname "
				+ "from (select rownum as rank, log_id, user_id, ip_address, login_date, email, nickname "
				+ "from (select l.log_id, l.user_id, l.ip_address, l.login_date, u.email, u.nickname "
				+ "from access_logs l join users u on l.user_id = u.user_id"
				+ getSearchWhere(nickname, startDate, endDate)
				+ " order by l.login_date desc, l.log_id desc)) "
				+ "where rank between ? and ?";

		try {
			pstmt = conn.prepareStatement(sql);
			int idx = setSearchParam(nickname, startDate, endDate);
			pstmt.setInt(idx++, start);
			pstmt.setInt(idx, end);
			rs = pstmt.executeQuery();

			while(rs.next()) {
				AccessLogDTO dto = new AccessLogDTO();
				dto.setLogId(rs.getInt("log_id"));
				dto.setUserId(rs.getInt("user_id"));
				dto.setIpAddress(rs.getString("ip_address"));
				dto.setLoginDate(rs.getTimestamp("login_date"));
				dto.setEmail(rs.getString("email"));
				dto.setNickname(rs.getString("nickname"));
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
	}// getLogList

}
