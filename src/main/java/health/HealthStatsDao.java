package health;


import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class HealthStatsDao {
	private Connection getConnection() {
		Connection conn = null;
		
		try {
			Context initContext = new InitialContext();
			Context envContext = (Context) initContext.lookup("java:comp/env");
			DataSource ds = (DataSource) envContext.lookup("jdbc/OracleDB");
			conn = ds.getConnection();
			
		}catch(Exception e) {
			e.printStackTrace();
		}
		return conn;
	}
	
	public ArrayList<HealthStatsDto> getMonthlyStats(int user_id, int year, int month){
		ArrayList<HealthStatsDto> lists = new ArrayList<HealthStatsDto>();
		
		Connection conn = null;
		PreparedStatement ps = null;
		ResultSet rs = null;
		
		String yearMonth = String.format("%04d-%02d", year, month);
		
		try {
			conn = getConnection();
			
			if(conn == null) {
				return lists;
			}
			
			//건강, 식단, 운동 기록 날짜 통합
			String sql = "select log_date, "
		          + "max(has_health) as has_health, "
		          + "max(has_meal) as has_meal, "
		          + "max(has_exercise) as has_exercise "
		          + "from ( "

		          // 건강 기록 조회
		          + "select trunc(log_date) as log_date, "
		          + "1 as has_health, "
		          + "0 as has_meal, "
		          + "0 as has_exercise "
		          + "from daily_health_logs "
		          + "where user_id = ? "
		          + "and to_char(log_date, 'YYYY-MM') = ? "

		          + "union all "

		          // 식단 기록 조회
		          + "select trunc(meal_date) as log_date, "
		          + "0 as has_health, "
		          + "1 as has_meal, "
		          + "0 as has_exercise "
		          + "from v_daily_meal_sum "
		          + "where user_id = ? "
		          + "and to_char(meal_date, 'YYYY-MM') = ? "

		          + "union all "

		          // 운동 기록 조회
		          + "select trunc(exercise_date) as log_date, "
		          + "0 as has_health, "
		          + "0 as has_meal, "
		          + "1 as has_exercise "
		          + "from v_daily_exercise_sum "
		          + "where user_id = ? "
		          + "and to_char(exercise_date, 'YYYY-MM') = ? "

		          + ") "
		          + "group by log_date "
		          + "order by log_date asc";
				
			ps = conn.prepareStatement(sql);
			
			ps.setInt(1, user_id);
			 ps.setString(2, yearMonth);

		       
		        ps.setInt(3, user_id);
		        ps.setString(4, yearMonth);

		      
		        ps.setInt(5, user_id);
		        ps.setString(6, yearMonth);

		        
		        rs = ps.executeQuery();
		        
		        while(rs.next()) {
		        	HealthStatsDto dto = new HealthStatsDto();
		        	
		        	dto.setUser_id(user_id);
		        	dto.setLog_date(rs.getDate("log_date").toString());
		        	dto.setHas_health(rs.getInt("has_health")==1);
		        	dto.setHas_meal(rs.getInt("has_meal")==1);
		        	dto.setHas_exercise(rs.getInt("has_exercise")==1);
		        	
		        	lists.add(dto);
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

	    
	    return lists;
	}
	public HealthStatsDto getDailyStats(int user_id, String log_date) {
		HealthStatsDto dto = new HealthStatsDto();
		
		dto.setUser_id(user_id);
		dto.setLog_date(log_date);
		
		Connection conn = null;
		PreparedStatement ps = null;
		ResultSet rs = null;
		
		try {
			conn = getConnection();
			if(conn == null) {
				return null;
			}
			
			//일일 건강 기록 조회
			String sql =
		            "select * from daily_health_logs "
		          + "where user_id = ? "
		          + "and trunc(log_date) = "
		          + "to_date(?, 'YYYY-MM-DD')";
			
			ps = conn.prepareStatement(sql);
			
			ps.setInt(1, user_id);
			ps.setString(2, log_date);
			
			rs = ps.executeQuery();
			
			if(rs.next()) {
				dto.setHas_health(true);
				
				double weight = rs.getDouble("weight");
				
				if(rs.wasNull()) {
					dto.setWeight(null);
				}else {
					dto.setWeight(weight);
				}
				
				dto.setWater_ml(rs.getInt("water_ml"));
				
				dto.setSleep_hours(rs.getDouble("sleep_hours"));
				dto.setCondition_score(rs.getInt("condition_score"));
				dto.setMemo(rs.getString("memo"));
				
			}
			rs.close();
			rs = null;
			
			ps.close();
			ps = null;
			
			//식단 통계 조회
			  sql =
			            "select "
			          + "count(*) as record_count, "
			          + "sum(total_kcal) as total_kcal, "
			          + "sum(total_carbs) as total_carbs, "
			          + "sum(total_protein) as total_protein, "
			          + "sum(total_fat) as total_fat "
			          + "from v_daily_meal_sum "
			          + "where user_id = ? "
			          + "and trunc(meal_date) = "
			          + "to_date(?, 'YYYY-MM-DD')";
			  
			  ps = conn.prepareStatement(sql);

		        ps.setInt(1, user_id);
		        ps.setString(2, log_date);

		        rs = ps.executeQuery();

		        if(rs.next()) {
		        	if(rs.getInt("record_count") > 0) {
		        		dto.setHas_meal(true);
		        		
		        		dto.setTotal_kcal(rs.getDouble("total_kcal"));
		        		dto.setTotal_carbs(rs.getDouble("total_carbs"));
		        		dto.setTotal_protein(rs.getDouble("total_protein"));
		        		dto.setTotal_fat(rs.getDouble("total_fat"));
		        	}
		        }
		        rs.close();
		        rs = null;
		        
		        ps.close();
		        ps = null;
		        
		        //운동 통계 조회
		        sql =
		                "select "
		              + "count(*) as record_count, "
		              + "sum(total_min) as total_min, "
		              + "sum(total_burned) as total_burned "
		              + "from v_daily_exercise_sum "
		              + "where user_id = ? "
		              + "and trunc(exercise_date) = "
		              + "to_date(?, 'YYYY-MM-DD')";
		        
		        ps = conn.prepareStatement(sql);

		        ps.setInt(1, user_id);
		        ps.setString(2, log_date);

		        rs = ps.executeQuery();

		        
		        if(rs.next()) {
		        	if(rs.getInt("record_count")>0) {
		        		dto.setHas_exercise(true);
		        		
		        		dto.setTotal_min(rs.getInt("total_min"));
		        		dto.setTotal_burned(rs.getDouble("total_burned"));
		        	}
		        }
		} catch (SQLException e) {

	        e.printStackTrace();

	        return null;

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
}
