package exercise;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class ExerciseMasterDao {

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

	// 전체 조회
	public ArrayList<ExerciseMasterDto> getAllExercises(){
		ArrayList<ExerciseMasterDto> lists = new ArrayList<ExerciseMasterDto>();

		Connection conn = null;
		PreparedStatement ps = null;
		ResultSet rs = null;

		try {
			conn = getConnection();

			if(conn == null) {
				return lists;
			}

			String sql ="select * from exercise_master order by exercise_id";

			ps = conn.prepareStatement(sql);

			rs = ps.executeQuery();

			while(rs.next()) {
				ExerciseMasterDto dto = new ExerciseMasterDto();
				dto.setExercise_id(rs.getInt("exercise_id"));
				dto.setExercise_name(rs.getString("exercise_name"));
				dto.setCategory(rs.getString("category"));
				dto.setMet_value(rs.getDouble("met_value"));

				lists.add(dto);
			}
		}catch (SQLException e){
			e.printStackTrace();
		}finally {
			try {
				if(rs != null)
					rs.close();
				
				if(ps != null)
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
			}return lists;
		}
	
		// 특정 조회
		public ExerciseMasterDto getExercise(int exercise_id) {
			ExerciseMasterDto dto = null;
			
			Connection conn = null;
			PreparedStatement ps = null;
			ResultSet rs = null;
			
			try {
				conn = getConnection();
				
				if(conn == null) {
					return null;
				}
				
				String sql = "select * from exercise_master where exercise_id = ?";
				
				ps = conn.prepareStatement(sql);
				ps.setInt(1, exercise_id);
				
				rs = ps.executeQuery();
				
				if(rs.next()) {
					dto = new ExerciseMasterDto();
					
					dto.setExercise_id(rs.getInt("exercise_id"));
					dto.setExercise_name(rs.getString("exercise_name"));
					dto.setCategory(rs.getString("category"));
					dto.setMet_value(rs.getDouble("met_value"));
					
				}
			}catch(SQLException e) {
				e.printStackTrace();
			} finally {

		        // ResultSet 자원 반환
		        try {
		            if (rs != null)
		                rs.close();
		        } catch (SQLException e) {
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
		    }return dto;
		}
	}


