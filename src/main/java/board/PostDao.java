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
	
	
}
