package diet;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class FoodDAO {
	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;
	
	private static FoodDAO dao;
	Context initContext;
	
	public static FoodDAO getInstance() {
		if(dao == null) {
			dao = new FoodDAO();
		}
		return dao;
	}
	private FoodDAO() {
	       try {
	           initContext = new InitialContext();
	           Context envContext = (Context)initContext.lookup("java:comp/env");
	           DataSource ds = (DataSource)envContext.lookup("jdbc/OracleDB");
	           conn = ds.getConnection();
	       } catch(Exception e) {
	           e.printStackTrace();
	       }
	   }
	// 음식 목록 전체 조회
	public ArrayList<FoodDTO> getFoodlist(){
		ArrayList<FoodDTO> list = new ArrayList<FoodDTO>();
		
		String sql = "select * from food_master order by food_name";
		
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				FoodDTO dto = new FoodDTO();
				dto.setFood_id(rs.getInt("food_id"));
				dto.setApi_food_code(rs.getString("api_food_code"));
				dto.setFood_name(rs.getString("food_name"));
				dto.setServing_size(rs.getInt("serving_size"));
				dto.setCalories(rs.getDouble("calories"));
				dto.setCarbs(rs.getDouble("carbs"));
				dto.setProtein(rs.getDouble("protein"));
				dto.setFat(rs.getDouble("fat"));
				list.add(dto);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}  finally {
	        try {
	            if(rs != null)
	            rs.close();
	            if(pstmt != null) 
	            pstmt.close();
	        } catch(Exception e) {
	            e.printStackTrace();
	        }
	    }
	    return list;
	}
	// 음식 이름으로 검색
	public ArrayList<FoodDTO> searchFood(String food_name){
		ArrayList<FoodDTO> list = new ArrayList<FoodDTO>();
		String sql = "select * from food_master where food_name like ? order by food_name";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, "%" + food_name + "%");
			rs = pstmt.executeQuery();
			while(rs.next()) {
				FoodDTO dto = new FoodDTO();
				dto.setFood_id(rs.getInt("food_id"));
				dto.setApi_food_code(rs.getString("api_food_code"));
				dto.setFood_name(rs.getString("food_name"));
				dto.setServing_size(rs.getInt("serving_size"));
				dto.setCalories(rs.getDouble("calories"));
				dto.setCarbs(rs.getDouble("carbs"));
				dto.setProtein(rs.getDouble("protein"));
				dto.setFat(rs.getDouble("fat"));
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
	        } catch(Exception e) {
	            e.printStackTrace();
	        }
	    }
	    return list;
	}
	// 음식 ID로 특정 음식 한 개 조회
	public FoodDTO getFood(int food_id){
		FoodDTO dto = null;
		String sql = "select * from food_master where food_id=?";
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, food_id);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				dto = new FoodDTO();
				dto.setFood_id(rs.getInt("food_id"));
				dto.setApi_food_code(rs.getString("api_food_code"));
				dto.setFood_name(rs.getString("food_name"));
				dto.setServing_size(rs.getInt("serving_size"));
				dto.setCalories(rs.getDouble("calories"));
				dto.setCarbs(rs.getDouble("carbs"));
				dto.setProtein(rs.getDouble("protein"));
				dto.setFat(rs.getDouble("fat"));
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
	    return dto;
		
	}
	// API에서 가져온 음식 정보를 DB에 저장
	public int insertApiFood(ArrayList<FoodDTO> foodList) {

	    int insertCount = 0;

	    String sql = "INSERT INTO food_master "
	               + "(food_id, api_food_code, food_name, serving_size, "
	               + "calories, carbs, protein, fat) "
	               + "VALUES (food_master_seq.NEXTVAL, ?, ?, ?, ?, ?, ?, ?)";

	    try {
	        for(int i = 0; i < foodList.size(); i++) {

	            FoodDTO dto = foodList.get(i);

	            // 이미 저장된 음식인지 확인
	            String checkSql = "SELECT COUNT(*) FROM food_master WHERE api_food_code = ?";

	            pstmt = conn.prepareStatement(checkSql);
	            pstmt.setString(1, dto.getApi_food_code());

	            rs = pstmt.executeQuery();

	            boolean exists = false;

	            if(rs.next()) {
	                if(rs.getInt(1) > 0) {
	                    exists = true;
	                }
	            }

	            rs.close();
	            pstmt.close();

	            // 중복된 음식이 아니면 저장
	            if(!exists) {

	                pstmt = conn.prepareStatement(sql);

	                pstmt.setString(1, dto.getApi_food_code());
	                pstmt.setString(2, dto.getFood_name());
	                pstmt.setInt(3, dto.getServing_size());
	                pstmt.setDouble(4, dto.getCalories());
	                pstmt.setDouble(5, dto.getCarbs());
	                pstmt.setDouble(6, dto.getProtein());
	                pstmt.setDouble(7, dto.getFat());

	                insertCount += pstmt.executeUpdate();

	                pstmt.close();
	            }
	        }

	    } catch(Exception e) {
	        e.printStackTrace();

	    } finally {
	        try {
	            if(rs != null) rs.close();
	            if(pstmt != null) pstmt.close();
	        } catch(Exception e) {
	            e.printStackTrace();
	        }
	    }

	    return insertCount;
	}
}
