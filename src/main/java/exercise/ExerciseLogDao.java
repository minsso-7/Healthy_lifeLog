package exercise;

import java.sql.Connection;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

public class ExerciseLogDao {
	
	private Connection getConnection() {

		Connection conn = null;

		try {
			Context initContext = new InitialContext();

			Context envContext = (Context)
					initContext.lookup("java:comp/env");

			DataSource ds = (DataSource)
					envContext.lookup("jdbc/OracleDB");

			conn = ds.getConnection();

		} catch (Exception e) {
			e.printStackTrace();
		}

		return conn;
	}
	
	public double getCurrentWeight(int user_id) {
		double weight = 0.0;
		
		Connection conn = null;
		PreparedStatement ps = null;
		ResultSet rs = null;
		
		try {
			conn = getConnection();
			
			if(conn == null) {
				return 0.0;
			}
			String sql = "select current_weight from users where user_id = ?";
			
			ps = conn.prepareStatement(sql);
			
			ps.setInt(1, user_id);
			
			rs = ps.executeQuery();
			
			if(rs.next()) {
				weight = rs.getDouble("current_weight");
			}
		}catch(SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if (rs != null)
	                rs.close();
			}catch (SQLException e) {
	            e.printStackTrace();
	        }

	        // PreparedStatement 자원 반환
	        try {
	            if (ps != null)
	                ps.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }

	        // Connection 자원 반환
	        try {
	            if (conn != null)
	                conn.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    }return weight;	
	}
	public double calculateCalories(int user_id, int exercise_id, int duration_min) {
		double weight = getCurrentWeight(user_id);
		ExerciseMasterDao dao = new ExerciseMasterDao();
		ExerciseMasterDto dto = dao.getExercise(exercise_id);
		
		if(weight <= 0 || dto == null || duration_min <= 0) {
			return 0.0;
		}
		
		double met = dto.getMet_value();
		double calories = met * weight * (duration_min / 60.0);
		
		return calories;
		
	}
	
	public boolean insertExerciseLog(ExerciseLogDto dto) {
		double calories = calculateCalories(dto.getUser_id(), dto.getExercise_id(), dto.getDuration_min());
		
		if(calories <= 0) {
			return false;
		}
		
		Connection conn = null;
		PreparedStatement ps = null;
		
		boolean success = false;
		try {
			conn = getConnection();
			
			if(conn == null) {
				return false;
			}
			String sql = "insert into exercise_logs "
			           + "(exercise_log_id, user_id, exercise_id, "
			           + "exercise_date, duration_min, burned_calories, reg_date) "
			           + "values (exercise_logs_seq.nextval, ?, ?, "
			           + "to_date(?, 'YYYY-MM-DD'), ?, ?, sysdate)";
			
			ps = conn.prepareStatement(sql);
			ps.setInt(1, dto.getUser_id());
			ps.setInt(2, dto.getExercise_id());
			ps.setString(3, dto.getExercise_date());
			ps.setInt(4, dto.getDuration_min());
			ps.setDouble(5, calories);
			int result = ps.executeUpdate();
			
			if(result == 1) {
				success = true;
			}
		}catch(SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(ps != null)
					ps.close();
			}catch (SQLException e) {
	            e.printStackTrace();
	        }

	        // Connection 자원 반환
	        try {
	            if (conn != null)
	                conn.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    
		}
		return success;
	}
	
	// 회원별 운동 기록 조회
	public ArrayList<ExerciseLogDto> getExerciseLogs(int user_id) {

	    
	    ArrayList<ExerciseLogDto> lists = new ArrayList<ExerciseLogDto>();

	    Connection conn = null;
	    PreparedStatement ps = null;
	    ResultSet rs = null;

	    try {

	        
	        conn = getConnection();

	        if (conn == null) {
	            return lists;
	        }

	       
	        String sql = "select * from exercise_logs "
	                   + "where user_id = ? "
	                   + "order by exercise_date desc, exercise_log_id desc";

	        
	        ps = conn.prepareStatement(sql);

	        
	        ps.setInt(1, user_id);

	        
	        rs = ps.executeQuery();

	       
	        while (rs.next()) {

	            
	            ExerciseLogDto dto = new ExerciseLogDto();

	           
	            dto.setExercise_log_id(rs.getInt("exercise_log_id"));
	            dto.setUser_id(rs.getInt("user_id"));
	            dto.setExercise_id(rs.getInt("exercise_id"));
	            dto.setExercise_date(rs.getString("exercise_date"));
	            dto.setDuration_min(rs.getInt("duration_min"));
	            dto.setBurned_calories(rs.getDouble("burned_calories"));
	            dto.setReg_date(rs.getString("reg_date"));

	            
	            lists.add(dto);
	        }

	    } catch (SQLException e) {
	        e.printStackTrace();

	    } finally {

	        
	        try {
	            if (rs != null)
	                rs.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }

	        
	        try {
	            if (ps != null)
	                ps.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }

	       
	        try {
	            if (conn != null)
	                conn.close();
	        } catch (SQLException e) {
	            e.printStackTrace();
	        }
	    }

	  
	    return lists;
	}
}

