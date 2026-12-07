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
	
	
	public ArrayList<PostDto> getArticles(int start, int end){

		String sql = "select num, writer, email, subject, passwd, reg_date, readcount, ref, re_step, re_level, content, ip " ;		        
		sql += "from (select rownum as rank, num, writer, email, subject, passwd, reg_date, readcount, ref, re_step, re_level, content, ip ";
		sql += "from (select num, writer, email, subject, passwd, reg_date, readcount, ref, re_step, re_level, content, ip ";
		sql += "from board  ";
		sql += "order by ref desc, re_step asc )) ";
		sql += "where rank between ? and ? ";		

		ArrayList<PostDto> list = new ArrayList<PostDto>();

		try {
			pstmt = conn.prepareStatement(sql);

			pstmt.setInt(1, start);
			pstmt.setInt(2, end);			

			rs = pstmt.executeQuery();

			while (rs.next()) {
				int post_id = rs.getInt("post_id");
				int user_id = rs.getInt("user_id");
				String category = rs.getString("category");
				String subject = rs.getString("subject");
				String content = rs.getString("content");
				String file_path = rs.getString("file_path");
				int readcount = rs.getInt("readcount");
				int likecount = rs.getInt("likecount");
				int is_blinded = rs.getInt("is_blinded");
				int ref = rs.getInt("ref");
				int re_step = rs.getInt("re_step");
				int re_level = rs.getInt("re_level");
				Timestamp reg_date = rs.getTimestamp("reg_date");

				PostDto pb = new PostDto();
				pb.setPost_id(post_id);
				pb.setUser_id(user_id);
				pb.setCategory(category);
				pb.setSubject(subject);
				pb.setContent(content);
				pb.setFile_path(file_path);
				pb.setReadcount(readcount);
				pb.setLikecount(likecount);
				pb.setIs_blinded(is_blinded);
				pb.setRef(ref);
				pb.setRe_step(re_step);
				pb.setRe_level(re_level);
				pb.setReg_date(reg_date);

				list.add(pb);
			}
			
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs !=null) {
					rs.close();
				}
				if(pstmt !=null) {
					pstmt.close();
				}
			}catch(SQLException e) {
				e.printStackTrace();
			}
		}
		return list;


	}// getAllList
	
}
