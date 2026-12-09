package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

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

	// 활동 중(ACTIVE)인 회원 전체에게 같은 알림 보내기. 새 공지 같은 경우.
	// excludeUserId 는 보낸 사람 본인 제외용. 넣은 알림 개수 돌려주기.
	public int insertNotiAll(String notiType, String message, String targetUrl, int excludeUserId) {
		int cnt = 0;
		String sql = "insert into notifications(noti_id, user_id, noti_type, message, target_url, is_read, reg_date) "
				+ "select notifications_seq.nextval, user_id, ?, ?, ?, 0, sysdate "
				+ "from users where status = 'ACTIVE' and user_id != ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, notiType);
			pstmt.setString(2, message);
			pstmt.setString(3, targetUrl);
			pstmt.setInt(4, excludeUserId);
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
	}// insertNotiAll

	// 관리자 전원(정상 상태)에게 알림. 새 신고, 새 코치 신청 같은 경우. 넣은 알림 개수 돌려주기.
	//   신고: NotificationDAO.getInstance().insertNotiAdmin("새 신고가 들어왔어요: 게시글 '" + 제목 + "'");
	//   코치: NotificationDAO.getInstance().insertNotiAdmin(NotificationDAO.TYPE_COACH,
	//             nickname + "님이 코치 승급을 신청했어요.", "/admin/coach_list.jsp");
	public int insertNotiAdmin(String notiType, String message, String targetUrl) {
		int cnt = 0;
		String sql = "insert into notifications(noti_id, user_id, noti_type, message, target_url, is_read, reg_date) "
				+ "select notifications_seq.nextval, user_id, ?, ?, ?, 0, sysdate "
				+ "from users where role = 'ADMIN' and status = 'ACTIVE'";

		// 알림 문구 칸(300byte) 넘침 방지. 제목이 길면 잘라서 넣기.
		if(message != null && message.length() > 90) {
			message = message.substring(0, 90) + "...";
		}

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, notiType);
			pstmt.setString(2, message);
			pstmt.setString(3, targetUrl);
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
	}// insertNotiAdmin

	// 새 신고용 짧은 버전. REPORT 알림, 누르면 신고 관리로 이동.
	public int insertNotiAdmin(String message) {
		return insertNotiAdmin(TYPE_REPORT, message, "/admin/report_list.jsp");
	}// insertNotiAdmin

	// DTO 로 넘기는 버전 (jsp:useBean / setProperty 로 받은 경우)
	public int insertNoti(NotificationDTO dto) {
		return insertNoti(dto.getUserId(), dto.getNotiType(), dto.getMessage(), dto.getTargetUrl());
	}// insertNoti

	// 내 알림 전체 개수. 페이징 계산에 쓰기.
	public int getNotiCount(int userId) {
		return getNotiCount(userId, null);
	}// getNotiCount

	// 내 알림 중 종류(noti_type)별 개수. 종류가 비어 있으면 전체 개수.
	public int getNotiCount(int userId, String notiType) {
		String sql = "select count(*) as cnt from notifications where user_id = ?";
		if(notiType != null && !notiType.equals("")) {
			sql += " and noti_type = ?";
		}
		return getCount(sql, userId, notiType);
	}// getNotiCount

	// 내 안 읽은 알림 개수.
	public int getUnreadCount(int userId) {
		return getCount("select count(*) as cnt from notifications where user_id = ? and is_read = 0", userId, null);
	}// getUnreadCount

	// count 쿼리 공통. 1번 ? 에 user_id, 종류가 있으면 2번 ? 에 noti_type 넣기.
	private int getCount(String sql, int userId, String notiType) {
		int cnt = 0;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			if(notiType != null && !notiType.equals("")) {
				pstmt.setString(2, notiType);
			}
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt("cnt");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// getCount

	// 내 알림 start ~ end 번째만 가져오기. 최신순. 종류가 비어 있으면 전체.
	public ArrayList<NotificationDTO> getNotiList(int userId, String notiType, int start, int end) {
		ArrayList<NotificationDTO> list = new ArrayList<NotificationDTO>();
		boolean hasType = notiType != null && !notiType.equals("");
		String sql = "select noti_id, user_id, noti_type, message, target_url, is_read, reg_date "
				+ "from (select rownum as rank, noti_id, user_id, noti_type, message, target_url, is_read, reg_date "
				+ "from (select noti_id, user_id, noti_type, message, target_url, is_read, reg_date "
				+ "from notifications where user_id = ? "
				+ (hasType ? "and noti_type = ? " : "")
				+ "order by reg_date desc, noti_id desc)) "
				+ "where rank between ? and ?";

		try {
			pstmt = conn.prepareStatement(sql);
			int idx = 1;
			pstmt.setInt(idx++, userId);
			if(hasType) {
				pstmt.setString(idx++, notiType);
			}
			pstmt.setInt(idx++, start);
			pstmt.setInt(idx, end);
			rs = pstmt.executeQuery();

			while(rs.next()) {
				NotificationDTO dto = new NotificationDTO();
				dto.setNotiId(rs.getInt("noti_id"));
				dto.setUserId(rs.getInt("user_id"));
				dto.setNotiType(rs.getString("noti_type"));
				dto.setMessage(rs.getString("message"));
				dto.setTargetUrl(rs.getString("target_url"));
				dto.setIsRead(rs.getInt("is_read"));
				dto.setRegDate(rs.getTimestamp("reg_date"));
				list.add(dto);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	}// getNotiList

	// 알림 1개 가져오기. user_id 도 같이 확인해서 남의 알림은 null.
	public NotificationDTO getNoti(int notiId, int userId) {
		NotificationDTO dto = null;
		String sql = "select noti_id, user_id, noti_type, message, target_url, is_read, reg_date "
				+ "from notifications where noti_id = ? and user_id = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, notiId);
			pstmt.setInt(2, userId);
			rs = pstmt.executeQuery();

			if(rs.next()) {
				dto = new NotificationDTO();
				dto.setNotiId(rs.getInt("noti_id"));
				dto.setUserId(rs.getInt("user_id"));
				dto.setNotiType(rs.getString("noti_type"));
				dto.setMessage(rs.getString("message"));
				dto.setTargetUrl(rs.getString("target_url"));
				dto.setIsRead(rs.getInt("is_read"));
				dto.setRegDate(rs.getTimestamp("reg_date"));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return dto;
	}// getNoti

	// 알림 1개 읽음 처리. 내 알림일 때만 바뀜. 바뀐 행 수 돌려주기.
	public int readNoti(int notiId, int userId) {
		int cnt = -1;
		String sql = "update notifications set is_read = 1 where noti_id = ? and user_id = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, notiId);
			pstmt.setInt(2, userId);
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
	}// readNoti

	// 내 안 읽은 알림 모두 읽음 처리. 바뀐 행 수 돌려주기.
	public int readAllNoti(int userId) {
		int cnt = -1;
		String sql = "update notifications set is_read = 1 where user_id = ? and is_read = 0";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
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
	}// readAllNoti

	// 알림 1개 삭제. 내 알림일 때만 지워짐. 지운 행 수 돌려주기.
	public int deleteNoti(int notiId, int userId) {
		int cnt = -1;
		String sql = "delete from notifications where noti_id = ? and user_id = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, notiId);
			pstmt.setInt(2, userId);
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
	}// deleteNoti

	// 내 읽은 알림 모두 삭제. 안 읽은 알림은 남기기. 지운 행 수 돌려주기.
	public int deleteReadNoti(int userId) {
		int cnt = -1;
		String sql = "delete from notifications where user_id = ? and is_read = 1";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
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
	}// deleteReadNoti

}
