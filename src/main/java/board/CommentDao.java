package board;

import java.lang.reflect.Method;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import javax.servlet.http.HttpSession;

public class CommentDao {
	String driver="oracle.jdbc.driver.OracleDriver";
	String url="jdbc:oracle:thin:@localhost:1521:xe";
	String dbid="sqlid";
	String dbpw="sqlpw";

	private static CommentDao instance = null;

	public static CommentDao getInstance() {
		if (instance == null) {
			instance = new CommentDao();
			
		}
		return instance;
	}

	private CommentDao() {
		
	}

	private Connection getConnection() throws ClassNotFoundException, SQLException {
		Class.forName(driver);
		return DriverManager.getConnection(url, dbid, dbpw);
	}

	private void closeQuietly(ResultSet rs, PreparedStatement pstmt, Connection conn) {
		try {
			if (rs != null) rs.close();
			
		} catch (SQLException e) {
			e.printStackTrace();
			
		}
		
		try {
			if (pstmt != null) pstmt.close();
			
		} catch (SQLException e) {
			e.printStackTrace();
			
		}
		try {
			if (conn != null) conn.close();
			
		} catch (SQLException e) {
			e.printStackTrace();
			
		}
	} // closeQuietly

	// 댓글 / 답글 등록
	public int insertComment(CommentDto dto) {
		int cnt = -1;
		String sql = "insert into comments "
				+ "(comment_id, post_id, user_id, content, is_blinded, reg_date) "
				+ "values (comments_seq.nextval, ?, ?, ?, 0, ?)";

		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, dto.getPost_id());
			pstmt.setInt(2, dto.getUser_id());
			pstmt.setString(3, dto.getContent());
			pstmt.setTimestamp(4, dto.getReg_date() != null ? dto.getReg_date() : new Timestamp(System.currentTimeMillis()));
			cnt = pstmt.executeUpdate();
			
		} catch (Exception e) {
			e.printStackTrace();
			
		} finally {
			closeQuietly(null, pstmt, conn);
			
		}

		return cnt;
	} // insertComment

	// 게시글별 댓글 목록 조회
	public ArrayList<CommentDto> getCommentsByPost(int postId) {
		ArrayList<CommentDto> list = new ArrayList<CommentDto>();
		String sql = "select c.comment_id, c.post_id, c.user_id, c.content, c.is_blinded, c.reg_date, u.nickname "
				+ "from comments c "
				+ "left outer join users u on c.user_id = u.user_id "
				+ "where c.post_id = ? "
				+ "order by c.comment_id asc";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, postId);
			rs = pstmt.executeQuery();

			while (rs.next()) {
				CommentDto dto = new CommentDto();
				dto.setComment_id(rs.getInt("comment_id"));
				dto.setPost_id(rs.getInt("post_id"));
				dto.setUser_id(rs.getInt("user_id"));
				dto.setContent(rs.getString("content") != null ? rs.getString("content") : "");
				dto.setIs_blinded(rs.getInt("is_blinded"));
				dto.setReg_date(rs.getTimestamp("reg_date"));

				String nick = rs.getString("nickname");
				dto.setNickname((nick != null && !nick.trim().isEmpty()) ? nick : "익명");
				list.add(dto);
			}
			
		} catch (Exception e) {
			e.printStackTrace();
			
		} finally {
			closeQuietly(rs, pstmt, conn);
			
		}

		return list;
	} // getCommentsByPost

	// 세션에서 로그인 사용자 ID 조회
	public int resolveUserId(HttpSession session) {
		if (session == null) return 0;

		for (String key : new String[]{"user_id", "userId", "loginUserId", "uid"}) {
			Object val = session.getAttribute(key);
			if (val instanceof Integer && (Integer) val > 0) return (Integer) val;
			if (val != null) {
				try {
					int n = Integer.parseInt(val.toString().trim());
					if (n > 0) return n;
				} catch (NumberFormatException ignored) {
				}
			}
		} // for

		for (String key : new String[]{"loginUser", "user", "usersDto", "member", "loginMember"}) {
			Object dto = session.getAttribute(key);
			if (dto != null) {
				try {
					Method m = dto.getClass().getMethod("getUser_id");
					Object r = m.invoke(dto);
					if (r instanceof Integer && (Integer) r > 0) return (Integer) r;
					if (r != null) {
						int n = Integer.parseInt(r.toString().trim());
						if (n > 0) return n;
					}
				} catch (Exception ignored) {
				}
			}
		} // for

		String loginStrId = null;
		for (String key : new String[]{"id", "loginId", "user_email", "email"}) {
			Object val = session.getAttribute(key);
			if (val != null && !val.toString().trim().isEmpty()) {
				loginStrId = val.toString().trim();
				break;
			}
		}

		if (loginStrId != null) {
			String sql = "select user_id from users where email = ? or nickname = ?";
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;

			try {
				conn = getConnection();
				pstmt = conn.prepareStatement(sql);
				pstmt.setString(1, loginStrId);
				pstmt.setString(2, loginStrId);
				rs = pstmt.executeQuery();
				
				if (rs.next()) {
					return rs.getInt("user_id");
					
				}
				
			} catch (Exception e) {
				e.printStackTrace();
				
			} finally {
				closeQuietly(rs, pstmt, conn);
				
			}
		} // if

		return 0;
	} // resolveUserId

	// 세션 또는 DB에서 댓글 작성자 닉네임 조회
	public String resolveNickname(HttpSession session, int userId) {
		if (session != null) {
			for (String key : new String[]{"nickname", "userNickname", "nick", "name", "userName"}) {
				Object val = session.getAttribute(key);
				if (val != null && !val.toString().trim().isEmpty()) {
					return val.toString().trim();
				}
			} // for
		} 

		if (userId > 0) {
			String sql = "select nickname from users where user_id = ?";
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;

			try {
				conn = getConnection();
				pstmt = conn.prepareStatement(sql);
				pstmt.setInt(1, userId);
				rs = pstmt.executeQuery();
				if (rs.next()) {
					String nick = rs.getString("nickname");
					if (nick != null && !nick.trim().isEmpty()) {
						return nick.trim();
					}
				}
				
			} catch (Exception e) {
				e.printStackTrace();
				
			} finally {
				closeQuietly(rs, pstmt, conn);
				
			}
		}

		return "회원";
	} // resolveNickname

	// 알림 대상 user_id 조회
	public int[] getNotificationTargets(int postId, int parentCommentId, String targetNick, boolean isReply) {
		int[] targets = new int[3];
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = getConnection();

			pstmt = conn.prepareStatement("select user_id from posts where post_id = ?");
			pstmt.setInt(1, postId);
			rs = pstmt.executeQuery();
			
			if (rs.next()) {
				targets[0] = rs.getInt("user_id");
			}
			
			rs.close();
			pstmt.close();

			if (isReply) {
				if (targetNick != null && !targetNick.trim().isEmpty()) {
					pstmt = conn.prepareStatement("select user_id from users where nickname = ?");
					pstmt.setString(1, targetNick.trim());
					rs = pstmt.executeQuery();
					
					if (rs.next()) {
						targets[1] = rs.getInt("user_id");
					}
					
					rs.close();
					pstmt.close();
				}

				if (parentCommentId > 0) {
					pstmt = conn.prepareStatement("select user_id from comments where comment_id = ?");
					pstmt.setInt(1, parentCommentId);
					rs = pstmt.executeQuery();
					if (rs.next()) {
						targets[2] = rs.getInt("user_id");
					}
				}
			}
			
		} catch (Exception e) {
			e.printStackTrace();
			
		} finally {
			closeQuietly(rs, pstmt, conn);
			
		}

		return targets;
	} // getNotificationTargets
	
	// 댓글 신고용 게시글 제목 조회
		public String getPostSubjectForReport(int postId) {
			if (postId <= 0) return "";
			String sql = "select subject from posts where post_id = ?";
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;

			try {
				conn = getConnection();
				pstmt = conn.prepareStatement(sql);
				pstmt.setInt(1, postId);
				rs = pstmt.executeQuery();
				
				if (rs.next()) {
					String sub = rs.getString("subject");
					return (sub != null) ? sub : "";
				}
				
			} catch (Exception e) {
				e.printStackTrace();
				
			} finally {
				closeQuietly(rs, pstmt, conn);
				
			}
			
			return "";
		} // getPostSubjectForReport

		// 댓글 신고 등록 (content_reactions)
		public int reportComment(int userId, int commentId, String reason) throws Exception {
			if (userId <= 0 || commentId <= 0) return 0;

			String sql = "INSERT INTO content_reactions "
					   + "(reaction_id, user_id, reaction_type, post_id, comment_id, reason, status, reg_date) "
					   + "VALUES (content_reactions_seq.nextval, ?, 'REPORT', NULL, ?, ?, 'WAIT', SYSDATE)";

			try (Connection conn = getConnection();
				 PreparedStatement pstmt = conn.prepareStatement(sql)) {
				pstmt.setInt(1, userId);
				pstmt.setInt(2, commentId);
				pstmt.setString(3, reason);
				return pstmt.executeUpdate();
			}
		} // reportComment
}