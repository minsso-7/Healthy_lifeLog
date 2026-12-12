package board;

import java.lang.reflect.Method;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.http.HttpSession;

public class ReactionDao {
	String url = "jdbc:oracle:thin:@localhost:1521:xe";
	String dbid = "sqlid";
	String dbpw = "sqlpw";

	private static final ReactionDao instance = new ReactionDao();

	private ReactionDao() {}

	public static ReactionDao getInstance() {
		return instance;
	}

	private Connection getConnection() throws Exception {
		Class.forName("oracle.jdbc.driver.OracleDriver");
		return DriverManager.getConnection(url, dbid, dbpw);
	}

	public int resolveUserId(HttpSession sess) {
		if (sess == null) return 0;

		for (String k : new String[]{"user_id", "userId", "loginUserId", "uid", "id"}) {
			Object v = sess.getAttribute(k);
			if (v instanceof Integer && (Integer) v > 0) return (Integer) v;
			if (v != null) {
				try {
					int n = Integer.parseInt(v.toString().trim());
					if (n > 0) return n;
				} catch (NumberFormatException ignored) {}
			}
		}

		for (String k : new String[]{"loginUser", "user", "usersDto", "member", "loginMember"}) {
			Object dto = sess.getAttribute(k);
			if (dto != null) {
				for (String mName : new String[]{"getUser_id", "getUserId", "getId"}) {
					try {
						Method m = dto.getClass().getMethod(mName);
						Object r = m.invoke(dto);
						if (r instanceof Integer && (Integer) r > 0) return (Integer) r;
						if (r != null) {
							int n = Integer.parseInt(r.toString().trim());
							if (n > 0) return n;
						}
					} catch (Exception ignored) {}
				}
			}
		}
		return 0;
	}

	public int getLikeCount(int postId) {
		if (postId <= 0) return 0;
		String sql = "select count(*) from content_reactions where post_id = ? and reaction_type = 'LIKE'";
		try (Connection conn = getConnection();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, postId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return 0;
	}

	public boolean isPostLiked(int userId, int postId) {
		if (userId <= 0 || postId <= 0) return false;
		String sql = "select 1 from content_reactions where user_id = ? and post_id = ? and reaction_type = 'LIKE'";
		try (Connection conn = getConnection();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, userId);
			ps.setInt(2, postId);
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next();
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}

	public String getNicknameByUserId(int userId) {
		if (userId <= 0) return "";
		String sql = "select nickname from users where user_id = ?";
		try (Connection conn = getConnection();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, userId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next() && rs.getString("nickname") != null) {
					return rs.getString("nickname");
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return "";
	}

	public boolean togglePostLike(ReactionDto dto) throws Exception {
		if (dto == null || dto.getUser_id() <= 0 || dto.getPost_id() == null || dto.getPost_id() <= 0) {
			return false;
		}

		String type = (dto.getReaction_type() == null || dto.getReaction_type().trim().isEmpty())
				? "LIKE" : dto.getReaction_type().trim().toUpperCase();

		try (Connection conn = getConnection()) {
			conn.setAutoCommit(false);
			try {
				boolean exists = false;
				try (PreparedStatement ps = conn.prepareStatement(
						"select 1 from content_reactions where user_id = ? and post_id = ? and reaction_type = ?")) {
					ps.setInt(1, dto.getUser_id());
					ps.setInt(2, dto.getPost_id());
					ps.setString(3, type);
					try (ResultSet rs = ps.executeQuery()) {
						exists = rs.next();
					}
				}

				String sql = exists
						? "delete from content_reactions where user_id = ? and post_id = ? and reaction_type = ?"
						: "insert into content_reactions(reaction_id, user_id, reaction_type, post_id, comment_id, reason) values(content_reactions_seq.nextval, ?, ?, ?, null, ?)";

				try (PreparedStatement ps = conn.prepareStatement(sql)) {
					ps.setInt(1, dto.getUser_id());
					if (exists) {
						ps.setInt(2, dto.getPost_id());
						ps.setString(3, type);
					} else {
						ps.setString(2, type);
						ps.setInt(3, dto.getPost_id());
						ps.setString(4, dto.getReason());
					}
					ps.executeUpdate();
				}

				conn.commit();
				return !exists;
			} catch (Exception ex) {
				conn.rollback();
				throw ex;
			}
		}
	}

	public String getPostSubject(int postId) throws Exception {
		if (postId <= 0) return "";
		try (Connection conn = getConnection();
			 PreparedStatement ps = conn.prepareStatement("select subject from posts where post_id = ?")) {
			ps.setInt(1, postId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next() && rs.getString("subject") != null) {
					return rs.getString("subject");
				}
			}
		}
		return "";
	}

	private boolean isDuplicateReport(Connection conn, int userId, String column, int targetId) throws Exception {
		String sql = "select 1 from content_reactions where user_id = ? and " + column + " = ? and reaction_type = 'REPORT'";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, userId);
			ps.setInt(2, targetId);
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next();
			}
		}
	}

	public int insertPostReport(ReactionDto dto) throws Exception {
		if (dto == null || dto.getUser_id() <= 0 || dto.getPost_id() == null || dto.getPost_id() <= 0) {
			return 0;
		}
		String sql = "insert into content_reactions "
				   + "(reaction_id, user_id, reaction_type, post_id, comment_id, reason, status, reg_date) "
				   + "values(content_reactions_seq.nextval, ?, 'REPORT', ?, null, ?, 'WAIT', sysdate)";
		try (Connection conn = getConnection()) {
			if (isDuplicateReport(conn, dto.getUser_id(), "post_id", dto.getPost_id())) {
				return -1;
			}
			try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
				pstmt.setInt(1, dto.getUser_id());
				pstmt.setInt(2, dto.getPost_id());
				pstmt.setString(3, dto.getReason());
				return pstmt.executeUpdate();
			}
		}
	}

	public int reportComment(int userId, int commentId, String reason) throws Exception {
		if (userId <= 0 || commentId <= 0) return 0;
		String sql = "insert into content_reactions "
				   + "(reaction_id, user_id, reaction_type, post_id, comment_id, reason, status, reg_date) "
				   + "values(content_reactions_seq.nextval, ?, 'REPORT', null, ?, ?, 'WAIT', sysdate)";
		try (Connection conn = getConnection()) {
			if (isDuplicateReport(conn, userId, "comment_id", commentId)) {
				return -1;
			}
			try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
				pstmt.setInt(1, userId);
				pstmt.setInt(2, commentId);
				pstmt.setString(3, reason);
				return pstmt.executeUpdate();
			}
		}
	}

	public boolean isPostBlinded(int postId) throws Exception {
		if (postId <= 0) return false;
		String sql = "select is_blinded from posts where post_id = ?";
		try (Connection conn = getConnection();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setInt(1, postId);
			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					return rs.getInt("is_blinded") == 1;
				}
			}
		}
		return false;
	}
	
	// 관리자가 신고 승인 시 글 블라인드 처리 (is_blinded = 1)
		public int blindPost(int postId) throws Exception {
			if (postId <= 0) return 0;
			String sql = "update posts set is_blinded = 1 where post_id = ?";
			try (Connection conn = getConnection();
				 PreparedStatement ps = conn.prepareStatement(sql)) {
				ps.setInt(1, postId);
				return ps.executeUpdate();
			}
		}

		// 필요 시 블라인드 해제 (is_blinded = 0)
		public int unblindPost(int postId) throws Exception {
			if (postId <= 0) return 0;
			String sql = "update posts set is_blinded = 0 where post_id = ?";
			try (Connection conn = getConnection();
				 PreparedStatement ps = conn.prepareStatement(sql)) {
				ps.setInt(1, postId);
				return ps.executeUpdate();
			}
		}
		
}