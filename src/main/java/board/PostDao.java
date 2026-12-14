package board;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

public class PostDao {
	private static final String DRIVER = "oracle.jdbc.driver.OracleDriver";
	private static final String URL = "jdbc:oracle:thin:@localhost:1521:xe";
	private static final String DB_ID = "sqlid";
	private static final String DB_PW = "sqlpw";

	private static PostDao pd = null;

	public static PostDao getInstance() {
		if (pd == null) {
			pd = new PostDao();
		}
		return pd;
	}

	private PostDao() {
		System.out.println("PostDao 객체 생성");
		try {
			Class.forName(DRIVER);
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
	}

	private Connection getConnection() throws SQLException {
		return DriverManager.getConnection(URL, DB_ID, DB_PW);
	}

	public int insertPost(PostDto pb) {
		int cnt = -1;
		String sql = "insert into posts "
				+ "(post_id, user_id, category, subject, content, file_path, "
				+ "readcount, likecount, is_blinded, ref, re_step, re_level, reg_date) "
				+ "values (posts_seq.nextval, ?, ?, ?, ?, ?, 0, 0, 0, posts_seq.currval, 0, 0, sysdate)";

		try (Connection conn = getConnection();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {

			pstmt.setInt(1, pb.getUser_id());
			pstmt.setString(2, pb.getCategory());
			pstmt.setString(3, pb.getSubject());
			pstmt.setString(4, pb.getContent());
			pstmt.setString(5, pb.getFile_path());

			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}

		return cnt;
	}

	public ArrayList<PostDto> categoryAll(String category) {
		ArrayList<PostDto> lists = new ArrayList<PostDto>();
		String sql = "select * from posts where category = ? order by post_id";

		try (Connection conn = getConnection();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {

			pstmt.setString(1, category);

			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					PostDto pb = new PostDto();
					pb.setPost_id(rs.getInt("post_id"));
					pb.setUser_id(rs.getInt("user_id"));
					pb.setCategory(rs.getString("category"));
					pb.setSubject(rs.getString("subject"));
					pb.setIs_blinded(rs.getInt("is_blinded"));
					lists.add(pb);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}

		return lists;
	}

	public PostDto getPost(int post_id) {
		PostDto pb = null;
		String sql = "select * from posts where post_id = ?";

		try (Connection conn = getConnection();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {

			pstmt.setInt(1, post_id);

			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					pb = new PostDto();
					pb.setPost_id(rs.getInt("post_id"));
					pb.setUser_id(rs.getInt("user_id"));
					pb.setCategory(rs.getString("category"));
					pb.setSubject(rs.getString("subject"));
					pb.setContent(rs.getString("content"));
					pb.setFile_path(rs.getString("file_path"));
					pb.setIs_blinded(rs.getInt("is_blinded"));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}

		return pb;
	}

	public int updatePost(int post_id, String category, String subject, String content, String file_path) {
		int cnt = 0;
		String sql = "update posts set category = ?, subject = ?, content = ?, file_path = ? where post_id = ?";

		try (Connection conn = getConnection();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {

			pstmt.setString(1, category);
			pstmt.setString(2, subject);
			pstmt.setString(3, content);
			pstmt.setString(4, file_path);
			pstmt.setInt(5, post_id);

			cnt = pstmt.executeUpdate();
			System.out.println("UPDATE 실행 결과 cnt = " + cnt);
		} catch (Exception e) {
			e.printStackTrace();
			cnt = -1;
		}

		return cnt;
	}

	public int deletePost(int post_id, int user_id) {
		int cnt = 0;
		String selectSql = "select user_id from posts where post_id = ?";
		String deleteSql = "delete from posts where post_id = ?";

		try (Connection conn = getConnection();
			 PreparedStatement pstmt1 = conn.prepareStatement(selectSql)) {

			pstmt1.setInt(1, post_id);

			try (ResultSet rs = pstmt1.executeQuery()) {
				if (rs.next()) {
					int writerId = rs.getInt("user_id");
					System.out.println("DAO 넘어온 post_id = " + post_id);
					System.out.println("DAO 넘어온 user_id = " + user_id);
					System.out.println("DB에 저장된 writer user_id = " + writerId);

					if (user_id > 0 && user_id == writerId) {
						try (PreparedStatement pstmt2 = conn.prepareStatement(deleteSql)) {
							pstmt2.setInt(1, post_id);
							cnt = pstmt2.executeUpdate();
							System.out.println("DELETE 실행 결과 cnt = " + cnt);
						}
					} else {
						System.out.println("작성자 불일치로 삭제 미실행");
					}
				} else {
					System.out.println("해당 post_id가 없음: " + post_id);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
			cnt = -1;
		}

		return cnt;
	}
}