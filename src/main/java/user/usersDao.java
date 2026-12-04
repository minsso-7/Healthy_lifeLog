package user;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class usersDao {
	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;
	Context initContext;
	
	private static usersDao udao;
	
	public static usersDao getInstance() {
		if(udao == null) {
			udao = new usersDao();
		}
		return udao;
	}
	
	public usersDao(){
		try {
			initContext = new InitialContext(); //다형성 개념
			Context envContext =(Context)initContext.lookup("java:comp/env");
			DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
		} catch (Exception e) {
			
		}
	}
	public int  insertUsers(usersDto udto) {
		String sql = "insert into users(user_id,nickname,email,gender,birth_date,password) "
				+ "values(users_seq.nextval,?,?,?,TO_DATE(?, 'YYYY-MM-DD'),?)";
		int cnt = -1;
		
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, udto.getNickname());
			pstmt.setString(2, udto.getEmail());
			pstmt.setString(3, udto.getGender());
			pstmt.setString(4, udto.getBirth_date());
			pstmt.setString(5, udto.getPassword());
			
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			if (e.getErrorCode() == 1) { // ORA-00001 (이메일 또는 닉네임 중복)
				cnt = -2;
			}
			e.printStackTrace();
		} finally {
			try {
				if (pstmt != null)
			pstmt.close();	
			} catch (Exception e) {
				e.printStackTrace();
			} 
		}
		return cnt;
	}
	public usersDto loginUser(String email, String password) {
		String sql = "select user_id, email, nickname, role, status from users where email = ? and password = ?";
		usersDto udto = null;
		ResultSet rs = null;

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, email);
			pstmt.setString(2, password);

			rs = pstmt.executeQuery();

			if (rs.next()) {
				udto = new usersDto();
				udto.setUser_id(rs.getInt("user_id"));
				udto.setEmail(rs.getString("email"));
				udto.setNickname(rs.getString("nickname"));
				udto.setRole(rs.getString("role"));
				udto.setStatus(rs.getString("status"));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null) rs.close();
				if (pstmt != null) pstmt.close();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		return udto;
	}
	public boolean checkEmail(String email) {
		String sql = "select count(*) from users where email = ?";
		boolean isDuplicate = false;
		ResultSet rs = null;

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, email);
			rs = pstmt.executeQuery();

			if (rs.next() && rs.getInt(1) > 0) {
				isDuplicate = true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null) rs.close();
				if (pstmt != null) pstmt.close();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		return isDuplicate;
	}

	// 닉네임 중복 확인 (이미 존재하면 true, 사용 가능하면 false)
	public boolean checkNickname(String nickname) {
		String sql = "select count(*) from users where nickname = ?";
		boolean isDuplicate = false;
		ResultSet rs = null;

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, nickname);
			rs = pstmt.executeQuery();

			if (rs.next() && rs.getInt(1) > 0) {
				isDuplicate = true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null) rs.close();
				if (pstmt != null) pstmt.close();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		return isDuplicate;
	}
}
