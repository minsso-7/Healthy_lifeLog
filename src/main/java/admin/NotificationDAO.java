package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

/*
 *(사용자 알림) DAO
 *
 * 알림을 보내야 하는 시점에 insertNoti 호출
 *
 *   <%@ page import="admin.NotificationDAO" %>
 *   NotificationDAO ndao = NotificationDAO.getInstance();
 *   ndao.insertNoti(사용자 아이디, NotificationDAO.TYPE_COMMENT,
 *                   nickname + "님이 회원님의 글에 댓글을 남겼습니다.",
 *                   "/board/post_content.jsp?post_id=" + post_id);
 *
 *   - target_url 은 컨텍스트 경로(ctx) 없이 "/" 로 시작하게 넣기.
 *     알림 목록 화면에서 <%= ctx %> 를 앞에 붙여서 이동.
 *   - 이동할 곳이 없으면 null 을 넣기.
 */
public class NotificationDAO {

	// noti_type 체크 제약조건 값 (오타 방지용 상수)
	public static final String TYPE_COMMENT = "COMMENT"; // 내 글에 댓글 (김민서)
	public static final String TYPE_COACH   = "COACH";   // 코치 승인/반려 결과 (김효석)
	public static final String TYPE_REPORT  = "REPORT";  // 신고 처리 결과 (김효석)
	public static final String TYPE_REMIND  = "REMIND";  // 기록 안 한 날 리마인더 (김효석)
	public static final String TYPE_NOTICE  = "NOTICE";  // 새 공지사항 (김효석)

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static NotificationDAO ndao;

	public static NotificationDAO getInstance() {
		if(ndao == null) {
			ndao = new NotificationDAO();
		}
		return ndao;
	}

	private NotificationDAO() {
		Context initContext;
		try {
			initContext = new InitialContext();
			Context envContext = (Context)initContext.lookup("java:comp/env");
			DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}// 생성자

	// 알림 1행 추가 (is_read=0, reg_date=sysdate). 성공하면 1, 실패하면 -1
	public int insertNoti(int userId, String notiType, String message, String targetUrl) {
		int cnt = -1;
		String sql = "insert into notifications(noti_id, user_id, noti_type, message, target_url, is_read, reg_date) "
				+ "values(notifications_seq.nextval, ?, ?, ?, ?, 0, sysdate)";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setString(2, notiType);
			pstmt.setString(3, message);
			pstmt.setString(4, targetUrl);
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// insertNoti

	// DTO 로 넘기는 버전 (jsp:useBean / setProperty 로 받은 경우)
	public int insertNoti(NotificationDTO dto) {
		return insertNoti(dto.getUserId(), dto.getNotiType(), dto.getMessage(), dto.getTargetUrl());
	}// insertNoti

}
