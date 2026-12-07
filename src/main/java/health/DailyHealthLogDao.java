package health;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class DailyHealthLogDao {


	private Connection getConnection() {

		Connection conn = null;

		try {

			Context initContext = new InitialContext();


			Context envContext = (Context) initContext.lookup("java:comp/env");


			DataSource ds = (DataSource) envContext.lookup("jdbc/OracleDB");


			conn = ds.getConnection();

		} catch (Exception e) {
			e.printStackTrace();
		}

		return conn;
	}

	public DailyHealthLogDto getDailyHealthLog(int user_id, String log_date) {
		DailyHealthLogDto dto = null;
		Connection conn = null;
		PreparedStatement ps = null;
		ResultSet rs = null;

		try {
			conn = getConnection();
			if(conn == null) {
				return null;

			}

			String sql = "select * from daily_health_logs "
					+ "where user_id = ? "
					+ "and log_date = to_date(?, 'YYYY-MM-DD')";

			ps = conn.prepareStatement(sql);
			ps.setInt(1, user_id);
			ps.setString(2, log_date);
			rs = ps.executeQuery();

			if(rs.next()) {
				dto = new DailyHealthLogDto();

				dto.setHealth_log_id(rs.getInt("health_log_id"));
				dto.setUser_id(rs.getInt("user_id"));
				dto.setLog_date(rs.getString("log_date"));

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

		}catch(SQLException e) {
			e.printStackTrace();
		}finally {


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
		}return dto;
	}

	public boolean insertDailyHealthLog(DailyHealthLogDto dto) {
		Connection conn = null;
		PreparedStatement ps = null;
		boolean result = false;

		try {
			conn = getConnection();

			if(conn == null) {
				return false;
			}

			String sql = "insert into daily_health_logs "
					+ "(health_log_id, user_id, log_date, weight, "
					+ "water_ml, sleep_hours, condition_score, memo) "
					+ "values (daily_health_logs_seq.nextval, ?, "
					+ "to_date(?, 'YYYY-MM-DD'), ?, ?, ?, ?, ?)";

			ps = conn.prepareStatement(sql);
			ps.setInt(1, dto.getUser_id());
			ps.setString(2, dto.getLog_date());

			if(dto.getWeight() == null) {
				ps.setNull(3, Types.NUMERIC);
			}else {
				ps.setDouble(3, dto.getWeight());
			}
			ps.setInt(4, dto.getWater_ml());
			ps.setDouble(5, dto.getSleep_hours());
			ps.setInt(6, dto.getCondition_score());
			ps.setString(7, dto.getMemo());

			int count = ps.executeUpdate();

			if(count == 1) {
				result = true;
			}
		}catch(SQLException e) {
			e.printStackTrace();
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

	public ArrayList<DailyHealthLogDto> getAllDailyHealthLogs(int user_id){
		ArrayList<DailyHealthLogDto> list = new ArrayList<>();
		Connection conn = null;
		PreparedStatement ps = null;
		ResultSet rs = null;

		try {
			conn = getConnection();
			if(conn == null) {
				return list;
			}
			String sql = "select * from daily_health_logs "
					+ "where user_id = ? "
					+ "order by log_date desc";

			ps = conn.prepareStatement(sql);
			ps.setInt(1, user_id);

			rs = ps.executeQuery();

			while(rs.next()) {
				DailyHealthLogDto dto = new DailyHealthLogDto();
				dto.setHealth_log_id(rs.getInt("health_log_id"));
				dto.setUser_id(rs.getInt("user_id"));
				dto.setLog_date(rs.getString("log_date"));

				double weight = rs.getDouble("weight");

				if(rs.wasNull()) {
					dto.setWeight(null);
				}else{
					dto.setWeight(weight);
				}
				dto.setWater_ml(rs.getInt("water_ml"));
				dto.setSleep_hours(rs.getDouble("sleep_hours"));
				dto.setCondition_score(rs.getInt("condition_score"));
				dto.setMemo(rs.getString("memo"));

				list.add(dto);
			}
		}catch (SQLException e) {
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

	public boolean updateDailyHealthLog(DailyHealthLogDto dto) {
		Connection conn = null;
		PreparedStatement ps = null;
		boolean result = false;
		
		try {
			conn = getConnection();
			
			if(conn == null) {
				return false;
			}
			
			 String sql = "update daily_health_logs set "
	                   + "weight = ?, "
	                   + "water_ml = ?, "
	                   + "sleep_hours = ?, "
	                   + "condition_score = ?, "
	                   + "memo = ? "
	                   + "where health_log_id = ? "
	                   + "and user_id = ?";
			 
			 ps = conn.prepareStatement(sql);
			 
			 if(dto.getWeight() == null) {
				 ps.setNull(1,  Types.NUMERIC);
			 }else {
				 ps.setDouble(1, dto.getWeight());
			 }
			 
			 ps.setInt(2, dto.getWater_ml());
			 ps.setDouble(3,dto.getSleep_hours());
			 ps.setInt(4, dto.getCondition_score());
			 ps.setString(5, dto.getMemo());
			 ps.setInt(6, dto.getHealth_log_id());
			 ps.setInt(7, dto.getUser_id());
			 
			 int count = ps.executeUpdate();
			 
			 if(count == 1) {
				 result = true;
			 }
		}catch (SQLException e) {
	        e.printStackTrace();
	        
		}finally {

	        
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
		public boolean deleteDailyHealthLog(int health_log_id, int user_id) {
			Connection conn = null;
			PreparedStatement ps = null;
			boolean result = false;
			
			try {
				conn = getConnection();
				if(conn == null) {
					return false;
				}
				
				String sql = "delete from daily_health_logs "
		                   + "where health_log_id = ? "
		                   + "and user_id = ?";
				
				ps = conn.prepareStatement(sql);
				
				ps.setInt(1, health_log_id);
				ps.setInt(2, user_id);
				
				int count = ps.executeUpdate();
				
				if(count == 1) {
					result = true;
				}
			} catch (SQLException e) {
		        e.printStackTrace();

		    } finally {

		        // 10. PreparedStatement 자원 반환
		        try {
		            if (ps != null) {
		                ps.close();
		            }
		        } catch (SQLException e) {
		            e.printStackTrace();
		        }

		        // 11. Connection 자원 반환
		        try {
		            if (conn != null) {
		                conn.close();
		            }
		        } catch (SQLException e) {
		            e.printStackTrace();
		        }
		    }return result;
			
		}
}