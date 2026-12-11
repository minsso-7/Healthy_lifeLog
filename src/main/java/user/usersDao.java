package user;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class usersDao {

	private static usersDao udao;

	public static usersDao getInstance() {
		if (udao == null) {
			udao = new usersDao();
		}
		return udao;
	}

	private usersDao() {
	}

	private Connection getConnection() throws Exception {
		Context initContext = new InitialContext();
		Context envContext = (Context) initContext.lookup("java:comp/env");
		DataSource ds = (DataSource) envContext.lookup("jdbc/OracleDB");
		return ds.getConnection();
	}

	// 1. 회원가입
	public int insertUsers(usersDto udto) {
		String sql = "insert into users(user_id,nickname,email,gender,birth_date,password) "
				+ "values(users_seq.nextval,?,?,?,TO_DATE(?, 'YYYY-MM-DD'),?)";
		int cnt = -1;
		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, udto.getNickname());
			pstmt.setString(2, udto.getEmail());
			pstmt.setString(3, udto.getGender());
			pstmt.setString(4, udto.getBirth_date());
			pstmt.setString(5, udto.getPassword());

			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			if (e.getErrorCode() == 1) {
				cnt = -2;
			}
			e.printStackTrace();
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
			try { if (conn != null) conn.close(); } catch (Exception e) {}
		}
		return cnt;
	}

	// 2. 로그인
	public usersDto loginUser(String nickname, String password) {
		String sql = "select user_id, email, nickname, role, status from users where nickname = ? and password = ?";
		usersDto udto = null;
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, nickname);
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
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try { if (rs != null) rs.close(); } catch (Exception e) {}
			try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
			try { if (conn != null) conn.close(); } catch (Exception e) {}
		}
		return udto;
	}

	// 3. 이메일 중복 체크
	public boolean checkEmail(String email) {
		String sql = "select count(*) from users where email = ?";
		boolean isDuplicate = false;
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, email);
			rs = pstmt.executeQuery();

			if (rs.next() && rs.getInt(1) > 0) {
				isDuplicate = true;
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try { if (rs != null) rs.close(); } catch (Exception e) {}
			try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
			try { if (conn != null) conn.close(); } catch (Exception e) {}
		}
		return isDuplicate;
	}

	// 4. 닉네임 중복 체크
	public boolean checkNickname(String nickname) {
		String sql = "select count(*) from users where nickname = ?";
		boolean isDuplicate = false;
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, nickname);
			rs = pstmt.executeQuery();

			if (rs.next() && rs.getInt(1) > 0) {
				isDuplicate = true;
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try { if (rs != null) rs.close(); } catch (Exception e) {}
			try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
			try { if (conn != null) conn.close(); } catch (Exception e) {}
		}
		return isDuplicate;
	}

	// 5. 아이디/비밀번호 찾기 (닉네임 + 생년월일 조회 - 기존 JSP 호출명 Brith 유지)
	public usersDto getUserByNicknameBrith(String nickname, String birth_date) {
		String sql = "select user_id, email, nickname, to_char(birth_date, 'YYYY-MM-DD') as birth_date, password, role, status "
				   + "from users where nickname = ? and birth_date = to_date(?, 'YYYY-MM-DD')";
		usersDto udto = null;
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, nickname);
			pstmt.setString(2, birth_date);
			rs = pstmt.executeQuery();

			if (rs.next()) {
				udto = new usersDto();
				udto.setUser_id(rs.getInt("user_id"));
				udto.setEmail(rs.getString("email"));
				udto.setNickname(rs.getString("nickname"));
				udto.setBirth_date(rs.getString("birth_date"));
				udto.setPassword(rs.getString("password"));
				udto.setRole(rs.getString("role"));
				udto.setStatus(rs.getString("status"));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try { if (rs != null) rs.close(); } catch (Exception e) {}
			try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
			try { if (conn != null) conn.close(); } catch (Exception e) {}
		}
		return udto;
	}

	// 6. 마이페이지 전체 정보 조회
	public usersDto getUserById(int userId) {
		String sql = "select user_id, nickname, email, gender, to_char(birth_date, 'YYYY-MM-DD') as birth_date, "
				   + "password, role, status, height, current_weight, target_weight, activity_level, "
				   + "daily_kcal_goal, is_public, profile_img, role_req_status, license_info, "
				   + "to_char(reg_date, 'YYYY-MM-DD') as reg_date "
				   + "from users where user_id = ?";
		usersDto udto = null;
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			rs = pstmt.executeQuery();

			if (rs.next()) {
				udto = new usersDto();
				udto.setUser_id(rs.getInt("user_id"));
				udto.setNickname(rs.getString("nickname"));
				udto.setEmail(rs.getString("email"));
				udto.setGender(rs.getString("gender"));
				udto.setBirth_date(rs.getString("birth_date"));
				udto.setPassword(rs.getString("password"));
				udto.setRole(rs.getString("role"));
				udto.setStatus(rs.getString("status"));
				udto.setHeight(rs.getDouble("height"));
				udto.setCurrent_weight(rs.getDouble("current_weight"));
				udto.setTarget_weight(rs.getDouble("target_weight"));
				udto.setActivity_level(rs.getDouble("activity_level"));
				udto.setDaily_kcal_goal(rs.getInt("daily_kcal_goal"));
				udto.setIs_public(rs.getInt("is_public"));
				udto.setProfile_img(rs.getString("profile_img"));
				udto.setRole_req_status(rs.getString("role_req_status"));
				udto.setLicense_info(rs.getString("license_info"));
				udto.setReg_date(rs.getString("reg_date"));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try { if (rs != null) rs.close(); } catch (Exception e) {}
			try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
			try { if (conn != null) conn.close(); } catch (Exception e) {}
		}
		return udto;
	}

	// 7. 회원 기본정보 + 신체정보 + 공개여부 + 프로필이미지 수정
	public int updateUser(usersDto udto) {
		int cnt = -1;
		Connection conn = null;
		PreparedStatement pstmt = null;

		String sql = "update users set nickname = ?, gender = ?, birth_date = to_date(?, 'YYYY-MM-DD'), "
				   + "password = ?, height = ?, current_weight = ?, target_weight = ?, "
				   + "activity_level = ?, daily_kcal_goal = ?, is_public = ?, profile_img = ? "
				   + "where user_id = ?";

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, udto.getNickname());
			pstmt.setString(2, udto.getGender());
			pstmt.setString(3, udto.getBirth_date());
			pstmt.setString(4, udto.getPassword());

			if (udto.getHeight() > 0) pstmt.setDouble(5, udto.getHeight());
			else pstmt.setNull(5, java.sql.Types.NUMERIC);

			if (udto.getCurrent_weight() > 0) pstmt.setDouble(6, udto.getCurrent_weight());
			else pstmt.setNull(6, java.sql.Types.NUMERIC);

			if (udto.getTarget_weight() > 0) pstmt.setDouble(7, udto.getTarget_weight());
			else pstmt.setNull(7, java.sql.Types.NUMERIC);

			pstmt.setDouble(8, udto.getActivity_level());

			if (udto.getDaily_kcal_goal() > 0) pstmt.setInt(9, udto.getDaily_kcal_goal());
			else pstmt.setNull(9, java.sql.Types.INTEGER);

			pstmt.setInt(10, udto.getIs_public());
			pstmt.setString(11, udto.getProfile_img());
			pstmt.setInt(12, udto.getUser_id());

			cnt = pstmt.executeUpdate();
			pstmt.close(); // 다음 쿼리 실행 전 기존 pstmt 정리
			pstmt = null;

			// 일일 체중 동기화: 회원 정보 수정 성공 + 현재 체중이 0보다 클 때 오늘 날짜 기록 반영
			// 일일 체중 동기화 (PK 컬럼명: health_log_id 반영)
						if (cnt > 0 && udto.getCurrent_weight() > 0) {
							String syncSql = "MERGE INTO daily_health_logs d "
										   + "USING (SELECT ? AS user_id, TRUNC(SYSDATE) AS log_date, ? AS weight FROM DUAL) src "
										   + "ON (d.user_id = src.user_id AND TRUNC(d.log_date) = src.log_date) "
										   + "WHEN MATCHED THEN "
										   + "  UPDATE SET d.weight = src.weight "
										   + "WHEN NOT MATCHED THEN "
										   + "  INSERT (health_log_id, user_id, log_date, weight) "
										   + "  VALUES (daily_health_logs_seq.NEXTVAL, src.user_id, src.log_date, src.weight)";

							pstmt = conn.prepareStatement(syncSql);
							pstmt.setInt(1, udto.getUser_id());
							pstmt.setDouble(2, udto.getCurrent_weight());
							pstmt.executeUpdate();
						}
		} catch (SQLException e) {
			if (e.getErrorCode() == 1) {
				cnt = -2;
			}
			e.printStackTrace();
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
			try { if (conn != null) conn.close(); } catch (Exception e) {}
		}
		return cnt;
	}

	// 8. 회원 탈퇴 (deleteProc.jsp에서 호출하는 메서드명 deleteUser 유지)
	public int deleteUser(int userId, String password) {
		int cnt = -1;
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = "update users set status = 'WITHDRAWN' where user_id = ? and password = ?";

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setString(2, password);

			cnt = pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
			try { if (conn != null) conn.close(); } catch (Exception e) {}
		}
		return cnt;
	}
	// 아이디(닉네임) 찾기 (이메일 + 생년월일 조회 - findIdPro.jsp 호출명 Brith 유지)
		public usersDto getUserByEmailBrith(String email, String birth_date) {
			String sql = "select user_id, email, nickname, to_char(birth_date, 'YYYY-MM-DD') as birth_date, password, role, status "
					   + "from users where email = ? and birth_date = to_date(?, 'YYYY-MM-DD')";
			usersDto udto = null;
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;

			try {
				conn = getConnection();
				pstmt = conn.prepareStatement(sql);
				pstmt.setString(1, email);
				pstmt.setString(2, birth_date);
				rs = pstmt.executeQuery();

				if (rs.next()) {
					udto = new usersDto();
					udto.setUser_id(rs.getInt("user_id"));
					udto.setEmail(rs.getString("email"));
					udto.setNickname(rs.getString("nickname"));
					udto.setBirth_date(rs.getString("birth_date"));
					udto.setPassword(rs.getString("password"));
					udto.setRole(rs.getString("role"));
					udto.setStatus(rs.getString("status"));
				}
			} catch (Exception e) {
				e.printStackTrace();
			} finally {
				try { if (rs != null) rs.close(); } catch (Exception e) {}
				try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
				try { if (conn != null) conn.close(); } catch (Exception e) {}
			}
			return udto;
		}
		// 10. 코치 승급 신청 (자격증/경력 정보 등록 및 승인 대기 상태 변경)
		public int applyCoach(String nickname, String license_info) {
			int cnt = -1;
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = "update users set role_req_status = 'WAIT', license_info = ? "
					   + "where nickname = ? and role_req_status in ('NONE', 'REJECTED')";

			try {
				conn = getConnection();
				pstmt = conn.prepareStatement(sql);
				pstmt.setString(1, license_info);
				pstmt.setString(2, nickname);

				cnt = pstmt.executeUpdate();
			} catch (Exception e) {
				e.printStackTrace();
			} finally {
				try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
				try { if (conn != null) conn.close(); } catch (Exception e) {}
			}
			return cnt;
		}
}