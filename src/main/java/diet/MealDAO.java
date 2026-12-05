package diet;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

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
	            + "(meal_log_id, user_id, food_id, meal_date, meal_type, intake_ratio) "
	            + "values (meal_logs_seq.nextval, ?, ?, to_date(?, 'YYYY-MM-DD'), ?, ?)";

	    try {
	        pstmt = conn.prepareStatement(sql);

	        pstmt.setInt(1, dto.getUser_id());
	        pstmt.setInt(2, dto.getFood_id());
	        pstmt.setString(3, dto.getMeal_date());
	        pstmt.setString(4, dto.getMeal_type());
	        pstmt.setDouble(5, dto.getIntake_ratio());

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
}
