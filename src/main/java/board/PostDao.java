package board;

import java.sql.Connection;
import java.sql.Date;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import com.oreilly.servlet.MultipartRequest;

public class PostDao {
	String driver="oracle.jdbc.driver.OracleDriver";
	String url="jdbc:oracle:thin:@localhost:1521:xe";
	String dbid="sqlid";
	String dbpw="sqlpw";

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static PostDao pd = null;

	public static PostDao getInstance() {
		if(pd == null) {
			pd = new PostDao();
		}
		return pd;
	} // getInstance
	
	private PostDao() {
		System.out.println("객체 생성");
		try {
			//1
			Class.forName(driver);
			//2
			conn = DriverManager.getConnection(url, dbid, dbpw);

		}catch(Exception e) {

		}
	}//public PostDao
	
	public int insertPost(PostDto pb) {
		int cnt=-1;
		String sql="insert into posts "
				+ "(post_id, user_id, category, subject, content, file_path, "
				+ "readcount, likecount, is_blinded, ref, re_step, re_level, reg_date) "
				+ "values (posts_seq.nextval, ?, ?, ?, ?, ?, 0, 0, 0, posts_seq.currval, 0, 0, sysdate)";

		try {
			pstmt = conn.prepareStatement(sql);

			pstmt.setInt(1, pb.getUser_id());      // 작성자 (FK -> users.user_id)
			pstmt.setString(2, pb.getCategory());  // 'NOTICE', 'FREE', 'CERT', 'MAGAZINE', 'QNA'
			pstmt.setString(3, pb.getSubject());   // 제목 (NOT NULL)
			pstmt.setString(4, pb.getContent());   // 본문 (NOT NULL)
			pstmt.setString(5, pb.getFile_path()); // 첨부파일 경로 (없으면 null 가능)

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return cnt;
		
	} // insertPost
	
	
	
	public ArrayList<PostDto> categoryAll(String category) {
		ArrayList<PostDto> lists = new ArrayList<PostDto>();

		String sql="select * from posts where category = ? order by post_id";
		
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, category);
			rs = pstmt.executeQuery();
			
			
			while(rs.next()) {
				PostDto pb = new PostDto();
				pb.setPost_id(rs.getInt("post_id"));
				pb.setCategory(rs.getString("category"));
				pb.setSubject(rs.getString("subject"));
				
				lists.add(pb);
			}
			
		} catch (SQLException e) {
			e.printStackTrace();
			
		}finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}//finally

		return lists;
	} // categoryAll
	
	 public PostDto getPost(int post_id) {
		 PostDto pb = null;
		 String sql = "select * from posts where post_id = ?";
		 
		 try {
			 	pstmt = conn.prepareStatement(sql);
				pstmt.setInt(1, post_id);
				rs = pstmt.executeQuery();
			 
				if(rs.next()) {
					pb = new PostDto();
					pb.setPost_id(rs.getInt("post_id"));
					pb.setSubject(rs.getString("subject"));
					pb.setContent(rs.getString("content"));
					pb.setFile_path(rs.getString("file_path"));
				}
				
		 } catch(SQLException e) {
			 e.printStackTrace();
			 
		 } finally {
				try {
					if (rs != null) rs.close();
					if (pstmt != null) pstmt.close();
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}

			return pb;
		 
	} // getPost
	 
	 
	 public int updatePost(int post_id, String category, String subject, String content, String file_path) {
			int cnt = 0;
			String sql = "update posts set category = ?, subject = ?, content = ?, file_path = ? where post_id = ?";
			PreparedStatement pstmt = null;

			try {
				pstmt = conn.prepareStatement(sql);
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
			} finally {
				try {
					if (pstmt != null) pstmt.close();
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}

			return cnt;
		} // updatePost
	 
	 public int deletePost(int post_id, int user_id) {
			int cnt = 0;

			String selectSql = "select user_id from posts where post_id = ?";
			String deleteSql = "delete from posts where post_id = ?";

			PreparedStatement pstmt1 = null;
			PreparedStatement pstmt2 = null;
			ResultSet rs = null;

			try {
				pstmt1 = conn.prepareStatement(selectSql);
				pstmt1.setInt(1, post_id);
				rs = pstmt1.executeQuery();

				if (rs.next()) {
					int writerId = rs.getInt("user_id");
					System.out.println("DAO 넘어온 post_id = " + post_id);
					System.out.println("DAO 넘어온 user_id = " + user_id);
					System.out.println("DB에 저장된 writer user_id = " + writerId);

					if (user_id > 0 && user_id == writerId) {
						pstmt2 = conn.prepareStatement(deleteSql);
						pstmt2.setInt(1, post_id);
						cnt = pstmt2.executeUpdate();
						System.out.println("DELETE 실행 결과 cnt = " + cnt);
					} else {
						System.out.println("작성자 불일치로 삭제 미실행");
					}
				} else {
					System.out.println("해당 post_id가 없음: " + post_id);
				}

			} catch (Exception e) {
				e.printStackTrace();
				cnt = -1;

			} finally {
				try {
					if (rs != null) rs.close();
					if (pstmt1 != null) pstmt1.close();
					if (pstmt2 != null) pstmt2.close();

				} catch (SQLException e) {
					e.printStackTrace();
				}
			}

			return cnt;
		} // deletePost
	 
	
}
