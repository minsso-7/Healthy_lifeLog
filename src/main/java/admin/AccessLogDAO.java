package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

/*
 * access_logs (로그인 기록) DAO
 *
 * [팀원 호출용] 로그인 성공 직후 1번 호출 (박동석 loginPro)
 *
 *   <%@ page import="admin.AccessLogDAO" %>
 *   AccessLogDAO.getInstance().insertLog(user_id, request.getRemoteAddr());
 *
 */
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

}
