package board;

import java.sql.Timestamp;

public class CommentDto {
	private int comment_id;
	private int post_id;
	private int user_id;
	private String content;
	private int is_blinded;
	private Timestamp reg_date;

	// 조인/화면 표시용
	private String nickname;

	public int getComment_id() {
		return comment_id;
	}

	public void setComment_id(int comment_id) {
		this.comment_id = comment_id;
	}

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

	public String getContent() {
		return content;
	}

	public void setContent(String content) {
		this.content = content;
	}

	public int getIs_blinded() {
		return is_blinded;
	}

	public void setIs_blinded(int is_blinded) {
		this.is_blinded = is_blinded;
	}

	public Timestamp getReg_date() {
		return reg_date;
	}

	public void setReg_date(Timestamp reg_date) {
		this.reg_date = reg_date;
	}

	public String getNickname() {
		return nickname;
	}

	public void setNickname(String nickname) {
		this.nickname = nickname;
	}
}