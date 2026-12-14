package board;

public class ReactionDto {
	private int reaction_id;
	private int user_id;
	private String reaction_type;
	private Integer post_id;
	private Integer comment_id;
	private String reason;

	public int getReaction_id() {
		return reaction_id;
	}

	public void setReaction_id(int reaction_id) {
		this.reaction_id = reaction_id;
	}

	public int getUser_id() {
		return user_id;
	}

	public void setUser_id(int user_id) {
		this.user_id = user_id;
	}

	public String getReaction_type() {
		return reaction_type;
	}

	public void setReaction_type(String reaction_type) {
		this.reaction_type = reaction_type;
	}

	public Integer getPost_id() {
		return post_id;
	}

	public void setPost_id(Integer post_id) {
		this.post_id = post_id;
	}

	public Integer getComment_id() {
		return comment_id;
	}

	public void setComment_id(Integer comment_id) {
		this.comment_id = comment_id;
	}

	public String getReason() {
		return reason;
	}

	public void setReason(String reason) {
		this.reason = reason;
	}
}