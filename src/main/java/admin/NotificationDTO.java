package admin;

import java.sql.Timestamp;

// notifications 테이블 1행 (사용자 알림)
public class NotificationDTO {
	private int notiId;         // noti_id (PK)
	private int userId;         // user_id : 알림 받는 회원
	private String notiType;    // noti_type : COMMENT, COACH, REPORT, REMIND, NOTICE
	private String message;     // message : 화면에 보여줄 문구
	private String targetUrl;   // target_url : 클릭 시 이동할 주소
	private int isRead;         // is_read : 0=안 읽음, 1=읽음
	private Timestamp regDate;  // reg_date

	public int getNotiId() {
		return notiId;
	}
	public void setNotiId(int notiId) {
		this.notiId = notiId;
	}
	public int getUserId() {
		return userId;
	}
	public void setUserId(int userId) {
		this.userId = userId;
	}
	public String getNotiType() {
		return notiType;
	}
	public void setNotiType(String notiType) {
		this.notiType = notiType;
	}
	public String getMessage() {
		return message;
	}
	public void setMessage(String message) {
		this.message = message;
	}
	public String getTargetUrl() {
		return targetUrl;
	}
	public void setTargetUrl(String targetUrl) {
		this.targetUrl = targetUrl;
	}
	public int getIsRead() {
		return isRead;
	}
	public void setIsRead(int isRead) {
		this.isRead = isRead;
	}
	public Timestamp getRegDate() {
		return regDate;
	}
	public void setRegDate(Timestamp regDate) {
		this.regDate = regDate;
	}
}
