
package health;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDate;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class DailyHealthLogDao {

    // DB 연결
    private Connection getConnection() {

        Connection conn = null;

        try {

            Context initContext = new InitialContext();

            Context envContext =
                (Context) initContext.lookup("java:comp/env");

            DataSource ds =
                (DataSource) envContext.lookup("jdbc/OracleDB");

            conn = ds.getConnection();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return conn;
    }


    // 최신 체중 및 권장 섭취 칼로리 동기화
    private boolean syncCurrentWeight(
            Connection conn, int user_id) {

        PreparedStatement ps = null;
        ResultSet rs = null;

        boolean result = false;

        try {

            // 1. 가장 최근 날짜의 체중 조회
            String sql = "select weight "
                       + "from daily_health_logs "
                       + "where user_id = ? "
                       + "and weight is not null "
                       + "order by log_date desc "
                       + "fetch first 1 row only";

            ps = conn.prepareStatement(sql);

            ps.setInt(1, user_id);

            rs = ps.executeQuery();

            // 체중 기록이 없으면 기존 회원 정보 유지
            if (!rs.next()) {
                return true;
            }

            double currentWeight = rs.getDouble("weight");

            rs.close();
            rs = null;

            ps.close();
            ps = null;


            // 2. 권장 섭취 칼로리 계산에 필요한 회원 정보 조회
            sql = "select height, birth_date, gender, "
                + "activity_level "
                + "from users "
                + "where user_id = ?";

            ps = conn.prepareStatement(sql);

            ps.setInt(1, user_id);

            rs = ps.executeQuery();

            // 회원 정보가 없으면 실패 처리
            if (!rs.next()) {
                return false;
            }

            double height = rs.getDouble("height");

            String birth_date = rs.getString("birth_date");

            String gender = rs.getString("gender");

            double activityLevel =
                rs.getDouble("activity_level");

            // 활동지수가 없으면 기존 기본값 사용
            if (activityLevel <= 0) {
                activityLevel = 1.20;
            }

            rs.close();
            rs = null;

            ps.close();
            ps = null;


            // 3. 하루 권장 섭취 칼로리 재계산
            // updateUserProc.jsp의 기존 계산 공식 사용

            int dailyKcalGoal = 0;

            if (height > 0
                    && currentWeight > 0
                    && birth_date != null
                    && birth_date.length() >= 4) {

                // 출생 연도 조회
                int birthYear = Integer.parseInt(
                    birth_date.substring(0, 4)
                );

                // 기존 회원정보 수정 페이지와 동일한 나이 계산
                int age = Math.max(
                    1,
                    LocalDate.now().getYear() - birthYear
                );

                double bmr;

                // 여성 기초대사량 계산
                if ("F".equals(gender)
                        || "여".equals(gender)) {

                    bmr = (10 * currentWeight)
                        + (6.25 * height)
                        - (5 * age)
                        - 161;

                } else {

                    // 남성 기초대사량 계산
                    bmr = (10 * currentWeight)
                        + (6.25 * height)
                        - (5 * age)
                        + 5;
                }

                // 권장 섭취 칼로리 = BMR × 활동지수
                dailyKcalGoal =
                    (int) Math.round(bmr * activityLevel);
            }


            // 4. 현재 체중과 권장 섭취 칼로리 동시 업데이트
            sql = "update users set "
                + "current_weight = ?, "
                + "daily_kcal_goal = ? "
                + "where user_id = ?";

            ps = conn.prepareStatement(sql);

            ps.setDouble(1, currentWeight);

            ps.setInt(2, dailyKcalGoal);

            ps.setInt(3, user_id);

            int count = ps.executeUpdate();

            if (count == 1) {
                result = true;
            }

        } catch (SQLException | NumberFormatException e) {

            e.printStackTrace();

        } finally {

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            // Connection은 호출한 메서드에서 반환
            // 같은 트랜잭션을 사용하기 때문에 여기서 닫지 않음
        }

        return result;
    }


    // 특정 날짜의 건강 기록 조회
    public DailyHealthLogDto getDailyHealthLog(
            int user_id, String log_date) {

        DailyHealthLogDto dto = null;

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            conn = getConnection();

            if (conn == null) {
                return null;
            }

            String sql = "select * from daily_health_logs "
                       + "where user_id = ? "
                       + "and log_date = to_date(?, 'YYYY-MM-DD')";

            ps = conn.prepareStatement(sql);

            ps.setInt(1, user_id);
            ps.setString(2, log_date);

            rs = ps.executeQuery();

            if (rs.next()) {

                dto = new DailyHealthLogDto();

                dto.setHealth_log_id(
                    rs.getInt("health_log_id"));

                dto.setUser_id(rs.getInt("user_id"));

                dto.setLog_date(rs.getString("log_date"));

                double weight = rs.getDouble("weight");

                if (rs.wasNull()) {
                    dto.setWeight(null);
                } else {
                    dto.setWeight(weight);
                }

                dto.setWater_ml(rs.getInt("water_ml"));

                dto.setSleep_hours(rs.getDouble("sleep_hours"));

                dto.setCondition_score(
                    rs.getInt("condition_score"));

                dto.setMemo(rs.getString("memo"));
            }

        } catch (SQLException e) {

            e.printStackTrace();

        } finally {

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return dto;
    }


    // 건강 기록 등록
    public boolean insertDailyHealthLog(
            DailyHealthLogDto dto) {

        Connection conn = null;
        PreparedStatement ps = null;

        boolean result = false;

        try {

            conn = getConnection();

            if (conn == null) {
                return false;
            }

            // 트랜잭션 시작
            conn.setAutoCommit(false);

            String sql = "insert into daily_health_logs "
                       + "(health_log_id, user_id, log_date, weight, "
                       + "water_ml, sleep_hours, condition_score, memo) "
                       + "values (daily_health_logs_seq.nextval, ?, "
                       + "to_date(?, 'YYYY-MM-DD'), ?, ?, ?, ?, ?)";

            ps = conn.prepareStatement(sql);

            ps.setInt(1, dto.getUser_id());

            ps.setString(2, dto.getLog_date());

            if (dto.getWeight() == null) {

                ps.setNull(3, Types.NUMERIC);

            } else {

                ps.setDouble(3, dto.getWeight());
            }

            ps.setInt(4, dto.getWater_ml());

            ps.setDouble(5, dto.getSleep_hours());

            ps.setInt(6, dto.getCondition_score());

            ps.setString(7, dto.getMemo());

            int count = ps.executeUpdate();

            // 건강 기록 등록 성공 시
            // 최신 체중 및 권장 섭취 칼로리 동기화
            if (count == 1) {

                if (syncCurrentWeight(
                        conn, dto.getUser_id())) {

                    conn.commit();

                    result = true;

                } else {

                    conn.rollback();
                }

            } else {

                conn.rollback();
            }

        } catch (SQLException e) {

            e.printStackTrace();

            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

        } finally {

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return result;
    }


    // 전체 건강 기록 조회
    public ArrayList<DailyHealthLogDto> getAllDailyHealthLogs(
            int user_id) {

        ArrayList<DailyHealthLogDto> list =
            new ArrayList<>();

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            conn = getConnection();

            if (conn == null) {
                return list;
            }

            String sql = "select * from daily_health_logs "
                       + "where user_id = ? "
                       + "order by log_date desc";

            ps = conn.prepareStatement(sql);

            ps.setInt(1, user_id);

            rs = ps.executeQuery();

            while (rs.next()) {

                DailyHealthLogDto dto =
                    new DailyHealthLogDto();

                dto.setHealth_log_id(
                    rs.getInt("health_log_id"));

                dto.setUser_id(rs.getInt("user_id"));

                dto.setLog_date(rs.getString("log_date"));

                double weight = rs.getDouble("weight");

                if (rs.wasNull()) {

                    dto.setWeight(null);

                } else {

                    dto.setWeight(weight);
                }

                dto.setWater_ml(rs.getInt("water_ml"));

                dto.setSleep_hours(rs.getDouble("sleep_hours"));

                dto.setCondition_score(
                    rs.getInt("condition_score"));

                dto.setMemo(rs.getString("memo"));

                list.add(dto);
            }

        } catch (SQLException e) {

            e.printStackTrace();

        } finally {

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return list;
    }


    // 건강 기록 수정
    public boolean updateDailyHealthLog(
            DailyHealthLogDto dto) {

        Connection conn = null;
        PreparedStatement ps = null;

        boolean result = false;

        try {

            conn = getConnection();

            if (conn == null) {
                return false;
            }

            // 트랜잭션 시작
            conn.setAutoCommit(false);

            String sql = "update daily_health_logs set "
                       + "weight = ?, "
                       + "water_ml = ?, "
                       + "sleep_hours = ?, "
                       + "condition_score = ?, "
                       + "memo = ? "
                       + "where health_log_id = ? "
                       + "and user_id = ?";

            ps = conn.prepareStatement(sql);

            if (dto.getWeight() == null) {

                ps.setNull(1, Types.NUMERIC);

            } else {

                ps.setDouble(1, dto.getWeight());
            }

            ps.setInt(2, dto.getWater_ml());

            ps.setDouble(3, dto.getSleep_hours());

            ps.setInt(4, dto.getCondition_score());

            ps.setString(5, dto.getMemo());

            ps.setInt(6, dto.getHealth_log_id());

            ps.setInt(7, dto.getUser_id());

            int count = ps.executeUpdate();

            // 건강 기록 수정 성공 시
            // 최신 체중 및 권장 섭취 칼로리 동기화
            if (count == 1) {

                if (syncCurrentWeight(
                        conn, dto.getUser_id())) {

                    conn.commit();

                    result = true;

                } else {

                    conn.rollback();
                }

            } else {

                conn.rollback();
            }

        } catch (SQLException e) {

            e.printStackTrace();

            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

        } finally {

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return result;
    }


    // 건강 기록 삭제
    public boolean deleteDailyHealthLog(
            int health_log_id, int user_id) {

        Connection conn = null;
        PreparedStatement ps = null;

        boolean result = false;

        try {

            conn = getConnection();

            if (conn == null) {
                return false;
            }

            // 트랜잭션 시작
            conn.setAutoCommit(false);

            String sql = "delete from daily_health_logs "
                       + "where health_log_id = ? "
                       + "and user_id = ?";

            ps = conn.prepareStatement(sql);

            ps.setInt(1, health_log_id);

            ps.setInt(2, user_id);

            int count = ps.executeUpdate();

            // 건강 기록 삭제 성공 시
            // 남아 있는 최신 체중 및 권장 칼로리 동기화
            if (count == 1) {

                if (syncCurrentWeight(conn, user_id)) {

                    conn.commit();

                    result = true;

                } else {

                    conn.rollback();
                }

            } else {

                conn.rollback();
            }

        } catch (SQLException e) {

            e.printStackTrace();

            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

        } finally {

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return result;
    }
}
