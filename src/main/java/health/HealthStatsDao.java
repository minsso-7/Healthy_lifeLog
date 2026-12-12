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
	
	public ArrayList<HealthStatsDto> getWeightStats(int user_id){
		ArrayList<HealthStatsDto> lists = new ArrayList<>();
		Connection conn = null;
		PreparedStatement ps = null;
		ResultSet rs = null;
		
		try {
			conn = getConnection();
			
			if(conn == null) {
				return lists;
			}
			
			   String sql = "select log_date, weight "
	                   + "from daily_health_logs "
	                   + "where user_id = ? "
	                   + "and log_date >= trunc(sysdate) - 29 "
	                   + "and log_date < trunc(sysdate) + 1 "
	                   + "and weight is not null "
	                   + "order by log_date asc";
			   ps = conn.prepareStatement(sql);
			   
			   ps.setInt(1, user_id);
			   rs = ps.executeQuery();
			   
			   while(rs.next()) {
				   HealthStatsDto dto = new HealthStatsDto();
				   
				   dto.setUser_id(user_id);
				   dto.setLog_date(rs.getDate("log_date").toString());
				   dto.setWeight(rs.getDouble("weight"));
				   
				   lists.add(dto);
			   }
		}catch(SQLException e) {

	        e.printStackTrace();

	    } finally {

	      
	        try {
	            if(rs != null) {
	                rs.close();
	            }
	        } catch(SQLException e) {
	            e.printStackTrace();
	        }

	       
	        try {
	            if(ps != null) {
	                ps.close();
	            }
	        } catch(SQLException e) {
	            e.printStackTrace();
	        }

	        try {
	            if(conn != null) {
	                conn.close();
	            }
	        } catch(SQLException e) {
	            e.printStackTrace();
	        }
	    }

	    return lists;
		
	}
	
	public ArrayList<HealthStatsDto> getCalorieStats(int user_id){
		ArrayList<HealthStatsDto> lists = new ArrayList<>();
		Connection conn = null;
		PreparedStatement ps = null;
		ResultSet rs = null;
		
		try {
			conn = getConnection();
			if(conn == null) {
				return lists;
			}
			
			// 식단 VIEW와 운동 VIEW를 UNION ALL로 통합
	        // 같은 날짜의 섭취 및 소모 칼로리를 각각 합산
	        String sql = "select log_date, "
	                   + "sum(total_kcal) as total_kcal, "
	                   + "sum(total_burned) as total_burned "
	                   + "from ( "

	                   // 식단 기록 조회
	                   + "select trunc(meal_date) as log_date, "
	                   + "total_kcal, "
	                   + "0 as total_burned "
	                   + "from v_daily_meal_sum "
	                   + "where user_id = ? "
	                   + "and meal_date >= trunc(sysdate) - 6 "
	                   + "and meal_date < trunc(sysdate) + 1 "

	                   // 식단과 운동 조회 결과 통합
	                   + "union all "

	                   // 운동 기록 조회
	                   + "select trunc(exercise_date) as log_date, "
	                   + "0 as total_kcal, "
	                   + "total_burned "
	                   + "from v_daily_exercise_sum "
	                   + "where user_id = ? "
	                   + "and exercise_date >= trunc(sysdate) - 6 "
	                   + "and exercise_date < trunc(sysdate) + 1 "

	                   // 날짜별 칼로리 합산 및 정렬
	                   + ") "
	                   + "group by log_date "
	                   + "order by log_date asc";
	        
	        ps = conn.prepareStatement(sql);
	        
	        ps.setInt(1, user_id);
	        ps.setInt(2, user_id);
	        rs = ps.executeQuery();
	        
	        while(rs.next()) {
	        	HealthStatsDto dto = new HealthStatsDto();
	        	
	        	dto.setUser_id(user_id);
	        	dto.setLog_date(rs.getDate("log_date").toString());
	        	dto.setTotal_kcal(rs.getDouble("total_kcal"));
	        	dto.setTotal_burned(rs.getDouble("total_burned"));
	        	
	        	lists.add(dto);
	        }
		}catch(SQLException e) {

	       
	        e.printStackTrace();

	    } finally {

	        try {
	            if(rs != null) {
	                rs.close();
	            }
	        } catch(SQLException e) {
	            e.printStackTrace();
	        }

	        
	        try {
	            if(ps != null) {
	                ps.close();
	            }
	        } catch(SQLException e) {
	            e.printStackTrace();
	        }

	        
	        try {
	            if(conn != null) {
	                conn.close();
	            }
	        } catch(SQLException e) {
	            e.printStackTrace();
	        }
	    }

	   
	    return lists;
	}
	// 최근 7일간 탄수화물, 단백질, 지방 섭취량 조회
	public HealthStatsDto getNutritionStats(int user_id) {

	    HealthStatsDto dto = new HealthStatsDto();

	    Connection conn = null;
	    PreparedStatement ps = null;
	    ResultSet rs = null;

	    try {

	        conn = getConnection();

	        if (conn == null) {
	            return null;
	        }

	        // 최근 7일간 영양소별 섭취량 합산
	        // 기록이 없으면 NVL을 사용하여 0 반환
	        String sql =
	                  "select count(*) as record_count, "
	                + "nvl(sum(total_carbs), 0) as total_carbs, "
	                + "nvl(sum(total_protein), 0) as total_protein, "
	                + "nvl(sum(total_fat), 0) as total_fat "
	                + "from v_daily_meal_sum "
	                + "where user_id = ? "
	                + "and meal_date >= trunc(sysdate) - 6 "
	                + "and meal_date < trunc(sysdate) + 1";

	        ps = conn.prepareStatement(sql);

	        // 로그인한 회원의 데이터만 조회
	        ps.setInt(1, user_id);

	        rs = ps.executeQuery();

	        if (rs.next()) {

	            dto.setUser_id(user_id);

	            dto.setTotal_carbs(
	                rs.getDouble("total_carbs")
	            );

	            dto.setTotal_protein(
	                rs.getDouble("total_protein")
	            );

	            dto.setTotal_fat(
	                rs.getDouble("total_fat")
	            );

	            dto.setHas_meal(
	                rs.getInt("record_count") > 0
	            );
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
	// 최근 7일간 회원별 운동 소모 칼로리 랭킹
	public ArrayList<HealthStatsDto> getExerciseRanking() {

	    ArrayList<HealthStatsDto> lists = new ArrayList<>();

	    Connection conn = null;
	    PreparedStatement ps = null;
	    ResultSet rs = null;

	    try {

	        conn = getConnection();

	        if (conn == null) {
	            return null;
	        }

	        // 회원별 운동 소모 칼로리 합계 계산
	        // RANK()를 사용하여 순위 부여
	        // 동일한 칼로리인 경우 공동 순위 처리
	        String sql =
	                  "select u.user_id, u.nickname, "
	                + "sum(e.burned_calories) as total_burned, "
	                + "rank() over ( "
	                + "order by sum(e.burned_calories) desc "
	                + ") as ranking "
	                + "from exercise_logs e "
	                + "inner join users u "
	                + "on e.user_id = u.user_id "
	                + "where e.exercise_date >= trunc(sysdate) - 6 "
	                + "and e.exercise_date < trunc(sysdate) + 1 "
	                + "and u.status = 'ACTIVE' "
	                + "and u.is_public = 1 "
	                + "group by u.user_id, u.nickname "
	                + "order by ranking asc, u.user_id asc";

	        ps = conn.prepareStatement(sql);

	        rs = ps.executeQuery();

	        while (rs.next()) {

	            HealthStatsDto dto = new HealthStatsDto();

	            dto.setUser_id(
	                rs.getInt("user_id")
	            );

	            dto.setNickname(
	                rs.getString("nickname")
	            );

	            dto.setTotal_burned(
	                rs.getDouble("total_burned")
	            );

	            dto.setRanking(
	                rs.getInt("ranking")
	            );

	            lists.add(dto);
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

	    return lists;
	}
}
