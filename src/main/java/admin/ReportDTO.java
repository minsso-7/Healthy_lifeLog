package admin;

import java.sql.Timestamp;

// 신고 1건 (content_reactions 의 REPORT 행 + 신고 대상 글·댓글 정보)
public class ReportDTO {
	private int reportId;          // reaction_id (PK)
	private int reporterId;        // 신고한 회원 user_id
	private String reporterNick;   // 신고한 회원 닉네임
	private int postId;            // 신고 대상 글 번호. 댓글 신고면 0
	private int commentId;         // 신고 대상 댓글 번호. 글 신고면 0
	private String reason;         // 신고 사유
	private String status;         // WAIT=대기, APPROVED=블라인드, REJECTED=반려
	private Timestamp regDate;     // 신고한 시각
	private String targetText;     // 글이면 제목, 댓글이면 내용
	private int writerId;          // 신고 당한 글·댓글 작성자 user_id
	private String writerNick;     // 신고 당한 글·댓글 작성자 닉네임
	private int linkPostId;        // 화면에서 열어 볼 글 번호. 댓글이면 그 댓글이 달린 글
	private String linkCategory;   // 그 글의 게시판 종류
	private int sameCount;         // 같은 대상에 들어온 같은 상태 신고 수
	private String writerEmail;    // 작성자 이메일. 회원 관리 검색 연결용
	private int writerBlindCount;  // 작성자 글·댓글 중 지금 블라인드된 개수

	// 글 신고인지 댓글 신고인지. 화면 글자, 알림 문구에 쓰기.
	public String getTargetName() {
		return postId > 0 ? "게시글" : "댓글";
	}

	public int getReportId() {
		return reportId;
	}
	public void setReportId(int reportId) {
		this.reportId = reportId;
	}
	public int getReporterId() {
		return reporterId;
	}
	public void setReporterId(int reporterId) {
		this.reporterId = reporterId;
	}
	public String getReporterNick() {
		return reporterNick;
	}
	public void setReporterNick(String reporterNick) {
		this.reporterNick = reporterNick;
	}
	public int getPostId() {
		return postId;
	}
	public void setPostId(int postId) {
		this.postId = postId;
	}
	public int getCommentId() {
		return commentId;
	}
	public void setCommentId(int commentId) {
		this.commentId = commentId;
	}
	public String getReason() {
		return reason;
	}
	public void setReason(String reason) {
		this.reason = reason;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}
	public Timestamp getRegDate() {
		return regDate;
	}
	public void setRegDate(Timestamp regDate) {
		this.regDate = regDate;
	}
	public String getTargetText() {
		return targetText;
	}
	public void setTargetText(String targetText) {
		this.targetText = targetText;
	}
	public int getWriterId() {
		return writerId;
	}
	public void setWriterId(int writerId) {
		this.writerId = writerId;
	}
	public String getWriterNick() {
		return writerNick;
	}
	public void setWriterNick(String writerNick) {
		this.writerNick = writerNick;
	}
	public int getLinkPostId() {
		return linkPostId;
	}
	public void setLinkPostId(int linkPostId) {
		this.linkPostId = linkPostId;
	}
	public String getLinkCategory() {
		return linkCategory;
	}
	public void setLinkCategory(String linkCategory) {
		this.linkCategory = linkCategory;
	}
	public int getSameCount() {
		return sameCount;
	}
	public void setSameCount(int sameCount) {
		this.sameCount = sameCount;
	}
	public String getWriterEmail() {
		return writerEmail;
	}
	public void setWriterEmail(String writerEmail) {
		this.writerEmail = writerEmail;
	}
	public int getWriterBlindCount() {
		return writerBlindCount;
	}
	public void setWriterBlindCount(int writerBlindCount) {
		this.writerBlindCount = writerBlindCount;
	}
}
