package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.Calendar;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.servlet.http.HttpSession;
import javax.sql.DataSource;

/*
 * 기록 리마인더 DAO
 *
 * 회원이 정한 시간(users.remind_time) 이 지나고 사이트에 들어왔을 때 확인.
 *   - 오늘 건강·식단·운동 기록이 하나도 없으면 "오늘 기록" REMIND 알림 넣기.
 *   - 다음 날 처음 들어왔을 때 어제 기록이 없었으면 "어제 기록 안 함" REMIND 알림 넣기.
 *   - 둘 다 하루에 한 번만. 시간을 안 정한 회원(remind_time null)은 안 보냄.
 *
 * noti_badge.jsp(모든 페이지 상단), noti_list.jsp 에서 checkOncePerDay 호출.
 * remind_time 컬럼이 없는 DB 에서는 에러 없이 리마인더만 꺼지게 하기.
 */
public class ReminderDAO {

	public static final String TODAY_MSG = "오늘의 건강·식단·운동 기록을 아직 남기지 않았어요.";
	public static final String TARGET_URL = "/health/health_list.jsp";

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static ReminderDAO rdao;

	public static ReminderDAO getInstance() {
		if(rdao == null) {
			rdao = new ReminderDAO();
		}
		return rdao;
	}

	private ReminderDAO() {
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

	// 내 리마인더 시간 가져오기. 예) "21:00". 안 정했거나 컬럼이 없으면 null.
	public String getRemindTime(int userId) {
		String remindTime = null;
		String sql = "select remind_time from users where user_id = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				remindTime = rs.getString("remind_time");
			}
		} catch (SQLException e) {
			// remind_time 컬럼이 아직 없는 DB. 리마인더만 끄기.
			System.out.println("[ReminderDAO] users.remind_time 컬럼 없음 -> alter table users add remind_time varchar2(5); 실행 필요");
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
		return remindTime;
	}// getRemindTime

	// 내 리마인더 시간 저장. null 넣으면 리마인더 끄기. 성공하면 1, 실패하면 -1
	public int updateRemindTime(int userId, String remindTime) {
		int cnt = -1;
		String sql = "update users set remind_time = ? where user_id = ?";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, remindTime);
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
	}// updateRemindTime

	// daysAgo 날(0=오늘, 1=어제)에 건강·식단·운동 기록이 하나라도 있으면 true.
	public boolean hasRecord(int userId, int daysAgo) {
		boolean has = false;
		Calendar cal = Calendar.getInstance();
		cal.add(Calendar.DATE, -daysAgo);
		String day = new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()); // 확인할 날짜. 예) 2026-12-06

		// 그날 00:00 ~ 다음 날 00:00 사이 기록 수를 테이블 3개 더해서 세기.
		String sql = "select (select count(*) from daily_health_logs where user_id = ? and log_date >= to_date(?, 'yyyy-mm-dd') and log_date < to_date(?, 'yyyy-mm-dd') + 1)"
				+ " + (select count(*) from meal_logs where user_id = ? and meal_date >= to_date(?, 'yyyy-mm-dd') and meal_date < to_date(?, 'yyyy-mm-dd') + 1)"
				+ " + (select count(*) from exercise_logs where user_id = ? and exercise_date >= to_date(?, 'yyyy-mm-dd') and exercise_date < to_date(?, 'yyyy-mm-dd') + 1) as cnt"
				+ " from dual";

		try {
			pstmt = conn.prepareStatement(sql);
			for(int i = 0; i < 3; i++) { // 테이블 3개 모두 같은 값 넣기.
				pstmt.setInt(i * 3 + 1, userId);
				pstmt.setString(i * 3 + 2, day);
				pstmt.setString(i * 3 + 3, day);
			}
			rs = pstmt.executeQuery();
			if(rs.next() && rs.getInt("cnt") > 0) {
				has = true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
			has = true; // 확인 못 하면 알림 안 보내기.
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
		return has;
	}// hasRecord

	// 오늘 같은 문구의 REMIND 알림을 이미 받았으면 true. 하루 한 번만 보내기용.
	public boolean hasRemindToday(int userId, String message) {
		boolean has = false;
		String sql = "select count(*) as cnt from notifications "
				+ "where user_id = ? and noti_type = 'REMIND' and message = ? and reg_date >= trunc(sysdate)";

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setString(2, message);
			rs = pstmt.executeQuery();
			if(rs.next() && rs.getInt("cnt") > 0) {
				has = true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
			has = true; // 확인 못 하면 알림 안 보내기.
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
		return has;
	}// hasRemindToday

	// 리마인더 확인 후 필요하면 알림 넣기. 페이지 열 때마다 호출.
	// 오늘 할 일이 다 끝났으면 true 돌려주기 (세션에 적어 두고 오늘은 다시 안 부르기용).
	public boolean checkReminder(int userId) {
		String remindTime = getRemindTime(userId);
		if(remindTime == null || !remindTime.matches("([01]\\d|2[0-3]):[0-5]\\d")) {
			return true; // 리마인더 꺼짐.
		}

		NotificationDAO ndao = NotificationDAO.getInstance();

		// 1. 어제 기록 안 함 알림. 오늘 처음 들어왔을 때 한 번.
		Calendar cal = Calendar.getInstance();
		cal.add(Calendar.DATE, -1);
		String yesterdayMsg = new SimpleDateFormat("MM.dd").format(cal.getTime()) + " 기록을 남기지 않았어요.";
		if(!hasRemindToday(userId, yesterdayMsg) && !hasRecord(userId, 1)) {
			ndao.insertNoti(userId, NotificationDAO.TYPE_REMIND, yesterdayMsg, TARGET_URL);
		}

		// 2. 오늘 기록 알림. 정한 시간이 지났을 때만.
		String now = new SimpleDateFormat("HH:mm").format(new java.util.Date());
		if(now.compareTo(remindTime) < 0) {
			return false; // 아직 시간 전. 다음 페이지에서 다시 확인.
		}
		if(!hasRemindToday(userId, TODAY_MSG) && !hasRecord(userId, 0)) {
			ndao.insertNoti(userId, NotificationDAO.TYPE_REMIND, TODAY_MSG, TARGET_URL);
		}
		return true;
	}// checkReminder

	// 세션에 오늘 날짜가 적혀 있으면 건너뛰기. 확인이 끝나면 오늘 날짜 적기.
	// 페이지마다 쿼리 여러 번 도는 것 방지. 시간 설정을 바꾸면 noti_setting_proc.jsp 에서 지우기.
	public void checkOncePerDay(int userId, HttpSession session) {
		String today = new SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date());
		if(today.equals(session.getAttribute("remindChecked"))) {
			return;
		}
		if(checkReminder(userId)) {
			session.setAttribute("remindChecked", today);
		}
	}// checkOncePerDay

}
