package diet;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class MealDAO {
	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;
	private static MealDAO dao;
	Context initContext;
	
	public static MealDAO getInstance() {
		if(dao == null) {
			dao = new MealDAO();
		}
		return dao;
	}
	
	private MealDAO() {
        try {
            initContext = new InitialContext();
            Context envContext = (Context)initContext.lookup("java:comp/env");
            DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
            conn = ds.getConnection();

        } catch(Exception e) {
            e.printStackTrace();
        }
    }
	// 식단 기록 저장
	public int insertMeal(MealDTO dto) {

	    int cnt = 0;

	    String sql = "insert into meal_logs "
	    	    + "(meal_log_id, user_id, food_id, meal_date, meal_type, intake_ratio, meal_img) "
	    	    + "values (meal_logs_seq.nextval, ?, ?, to_date(?, 'YYYY-MM-DD'), ?, ?, ?)";

	    try {
	        pstmt = conn.prepareStatement(sql);

	        pstmt.setInt(1, dto.getUser_id());
	        pstmt.setInt(2, dto.getFood_id());
	        pstmt.setString(3, dto.getMeal_date());
	        pstmt.setString(4, dto.getMeal_type());
	        pstmt.setDouble(5, dto.getIntake_ratio());
	        pstmt.setString(6, dto.getMeal_img());

	        cnt = pstmt.executeUpdate();

	    } catch(SQLException e) {
	        e.printStackTrace();

	    } finally {
	        try {
	            if(pstmt != null)
	            pstmt.close();
	        } catch(Exception e) {
	            e.printStackTrace();
	        }
	    }

	    return cnt;
	}
	// 여러 음식 한 번에 저장
	public synchronized int insertMeals(ArrayList<MealDTO> list) {

	    if (conn == null || list == null || list.size() == 0) {
	        return 0;
	    }

	    String sql = "INSERT INTO meal_logs "
	               + "(meal_log_id, user_id, food_id, meal_date, meal_type, intake_ratio, meal_img) "
	               + "VALUES (meal_logs_seq.NEXTVAL, ?, ?, TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?)";

	    boolean originalAutoCommit = true;

	    try {
	        originalAutoCommit = conn.getAutoCommit();
	        conn.setAutoCommit(false);

	        try (PreparedStatement ps = conn.prepareStatement(sql)) {

	            for (MealDTO dto : list) {
	                ps.setInt(1, dto.getUser_id());
	                ps.setInt(2, dto.getFood_id());
	                ps.setString(3, dto.getMeal_date());
	                ps.setString(4, dto.getMeal_type());
	                ps.setDouble(5, dto.getIntake_ratio());
	                ps.setString(6, dto.getMeal_img());

	                ps.addBatch();
	            }

	            ps.executeBatch();
	            conn.commit();

	            return list.size();
	        }

	    } catch (Exception e) {
	        try {
	            conn.rollback();
	        } catch (Exception rollbackError) {
	            rollbackError.printStackTrace();
	        }

	        e.printStackTrace();
	        return 0;

	    } finally {
	        try {
	            conn.setAutoCommit(originalAutoCommit);
	        } catch (Exception e) {
	            e.printStackTrace();
	        }
	    }
	}
	//날짜별 식단 기록 조회
	public ArrayList<MealDTO> getMeallist(int user_id, String meal_date){
	
	    ArrayList<MealDTO> list = new ArrayList<MealDTO>();
	
	    String sql = "select m.meal_log_id, m.user_id, m.food_id, "
	               + "f.food_name, f.calories, "
	               + "m.meal_date, m.meal_type, m.intake_ratio, m.meal_img "
	               + "from meal_logs m "
	               + "join food_master f on m.food_id = f.food_id "
	               + "where m.user_id = ? "
	               + "and m.meal_date >= to_date(?, 'YYYY-MM-DD') "
	               + "and m.meal_date < to_date(?, 'YYYY-MM-DD') + 1 "
	               + "order by m.meal_type";
	
	    try {
	
	        pstmt = conn.prepareStatement(sql);
	
	        pstmt.setInt(1, user_id);
	        pstmt.setString(2, meal_date);
	        pstmt.setString(3, meal_date);
	
	        rs = pstmt.executeQuery();
	
	        while(rs.next()) {
	
	            MealDTO dto = new MealDTO();
	
	            dto.setMeal_log_id(rs.getInt("meal_log_id"));
	            dto.setUser_id(rs.getInt("user_id"));
	            dto.setFood_id(rs.getInt("food_id"));
	            dto.setMeal_date(meal_date);
	            dto.setMeal_type(rs.getString("meal_type"));
	            dto.setIntake_ratio(rs.getDouble("intake_ratio"));
	            dto.setFood_name(rs.getString("food_name"));
	            dto.setCalories(rs.getDouble("calories"));
	
	            // 식단 사진 경로 저장
	            dto.setMeal_img(rs.getString("meal_img"));
	
	            list.add(dto);
	        }
	
	    } catch (SQLException e) {
	        e.printStackTrace();
	
	    } finally {
	
	        try {
	            if(rs != null) rs.close();
	            if(pstmt != null) pstmt.close();
	
	        } catch(Exception e) {
	            e.printStackTrace();
	        }
	    }
	
	    return list;
	}

	// 하루 영양소 총합 조회(food_master 값 x intake_ratio계산)
	public MealDTO getDailyNutrition(int user_id, String meal_date) {
		MealDTO dto = new MealDTO();
		
		double totalCalories = 0;
		double totalCarbs = 0;
		double totalProtein = 0;
		double totalFat = 0;
		
		String sql = "select f.calories,f.carbs,f.protein,f.fat,m.intake_ratio from meal_logs m "
				+"join food_master f on m.food_id = f.food_id "
				+"where m.user_id=? "
				+ "and m.meal_date >= to_date(?, 'YYYY-MM-DD') "
			    + "and m.meal_date < to_date(?, 'YYYY-MM-DD') + 1";
		
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, user_id);
			pstmt.setString(2, meal_date);
			pstmt.setString(3, meal_date);
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
	            double ratio = rs.getDouble("intake_ratio");

	            totalCalories += rs.getDouble("calories") * ratio;
	            totalCarbs += rs.getDouble("carbs") * ratio;
	            totalProtein += rs.getDouble("protein") * ratio;
	            totalFat += rs.getDouble("fat") * ratio;
	        }

	        dto.setCalories(totalCalories);
	        dto.setCarbs(totalCarbs);
	        dto.setProtein(totalProtein);
	        dto.setFat(totalFat);
	        
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
	        try {
	            if(rs != null) rs.close();
	            if(pstmt != null) pstmt.close();
	        } catch(Exception e) {
	            e.printStackTrace();
	        }
	    }
	    return dto;
	}
	// 식단 기록 삭제
	public int deleteMeal(int meal_log_id, int user_id) {
	    int cnt = 0;
	    String sql = "delete from meal_logs where meal_log_id = ? and user_id = ?";
	    try {
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, meal_log_id);
	        pstmt.setInt(2, user_id);
	        cnt = pstmt.executeUpdate();
	    } catch(SQLException e) {
	        e.printStackTrace();
	    } finally {
	        try {
	            if(pstmt != null) pstmt.close();
	        } catch(Exception e) {
	            e.printStackTrace();
	        }
	    }
	    return cnt;
	}
}
