package board;

/*import java.security.Timestamp;*/
import java.sql.Timestamp;

public class PostDto {
	private int post_id;
	private int user_id;
	private String category;
	private String subject;
	private String content;
	private String file_path;
	private int readcount;
	private int likecount;
	private int is_blinded;
	private int ref;
	private int re_step;
	private int re_level;
	private Timestamp reg_date;
	
	public int getPost_id() {
		return post_id;
	}
	
	public void setPost_id(int post_id) {
		this.post_id = post_id;
	}
	
	public int getUser_id() {
		return user_id;
	}
	
	public void setUser_id(int user_id) {
		this.user_id = user_id;
	}
	
	public String getCategory() {
		return category;
	}
	
	public void setCategory(String category) {
		this.category = category;
	}
	
	public String getSubject() {
		return subject;
	}
	
	public void setSubject(String subject) {
		this.subject = subject;
	}
	
	public String getContent() {
		return content;
	}
	
	public void setContent(String content) {
		this.content = content;
	}
	
	public String getFile_path() {
		return file_path;
	}
	
	public void setFile_path(String file_path) {
		this.file_path = file_path;
	}
	
	public int getReadcount() {
		return readcount;
	}
	
	public void setReadcount(int readcount) {
		this.readcount = readcount;
	}
	
	public int getLikecount() {
		return likecount;
	}
	
	public void setLikecount(int likecount) {
		this.likecount = likecount;
	}
	
	public int getIs_blinded() {
		return is_blinded;
	}
	
	public void setIs_blinded(int is_blinded) {
		this.is_blinded = is_blinded;
	}
	
	public int getRef() {
		return ref;
	}
	
	public void setRef(int ref) {
		this.ref = ref;
	}
	
	public int getRe_step() {
		return re_step;
	}
	
	public void setRe_step(int re_step) {
		this.re_step = re_step;
	}
	
	public int getRe_level() {
		return re_level;
	}
	
	public void setRe_level(int re_level) {
		this.re_level = re_level;
	}
	
	public Timestamp getReg_date() {
		return reg_date;
	}
	
	public void setReg_date(Timestamp reg_date) {
		this.reg_date = reg_date;
	}
	
}
