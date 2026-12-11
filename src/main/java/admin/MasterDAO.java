package admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import diet.FoodDTO;
import exercise.ExerciseMasterDto;

/*
 * 운동 종목(exercise_master) / 음식(food_master) 관리 DAO  - 담당: 김효석
 * 관리자, 코치가 쓰는 화면 (exercise_master_list.jsp, food_master_list.jsp)
 * DTO 는 운동·식단 담당이 만든 ExerciseMasterDto, FoodDTO 그대로 사용.
 *
 * insert / update / delete 결과
 *   1  : 성공
 *   0  : 대상 없음
 *   -1 : 운동·식단 기록에서 쓰는 중이라 삭제 불가
 *   -2 : 같은 이름 운동 종목이 이미 있음 (exercise_name unique)
 *   -9 : 그 밖의 DB 오류
 */
public class MasterDAO {

	Connection conn = null;
	PreparedStatement pstmt = null;
	ResultSet rs = null;

	private static MasterDAO mdao;

	public static MasterDAO getInstance() {
		if(mdao == null) {
			mdao = new MasterDAO();
		}
		return mdao;
	}

	private MasterDAO() {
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

	// select count 1개 공통. ? 에 숫자 하나 넣기.
	private int getCount(String sql, int id) {
		int cnt = 0;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, id);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt(1);
			}
		} catch (SQLException e) {
			e.printStackTrace();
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
		return cnt;
	}// getCount

	// insert / update / delete 공통. ORA-00001(unique 위반)이면 -2, 나머지 오류는 -9
	private int executeUpdate() {
		int cnt = -9;
		try {
			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			if(e.getErrorCode() == 1) {
				cnt = -2; // 같은 이름 있음.
			} else {
				e.printStackTrace();
			}
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}// executeUpdate

	// ===================== 운동 종목 =====================

	// 분류, 이름 검색 where 절.
	private String getExerciseWhere(String category, String keyword) {
		String where = " where 1=1";
		if(category != null && !category.equals("")) {
			where += " and category = ?";
		}
		if(keyword != null && !keyword.equals("")) {
			where += " and exercise_name like ?";
		}
		return where;
	}// getExerciseWhere

	// where 절 ? 에 값 넣기. 다음 ? 번호 돌려주기.
	private int setExerciseParam(String category, String keyword) throws SQLException {
		int idx = 1;
		if(category != null && !category.equals("")) {
			pstmt.setString(idx++, category);
		}
		if(keyword != null && !keyword.equals("")) {
			pstmt.setString(idx++, "%" + keyword + "%");
		}
		return idx;
	}// setExerciseParam

	// 검색 조건에 맞는 운동 종목 수
	public int getExerciseCount(String category, String keyword) {
		int cnt = 0;
		try {
			pstmt = conn.prepareStatement("select count(*) from exercise_master" + getExerciseWhere(category, keyword));
			setExerciseParam(category, keyword);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt(1);
			}
		} catch (SQLException e) {
			e.printStackTrace();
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
		return cnt;
	}// getExerciseCount

	// 운동 종목 start ~ end 번째. 분류, 이름 순.
	public ArrayList<ExerciseMasterDto> getExerciseList(int start, int end, String category, String keyword) {
		ArrayList<ExerciseMasterDto> list = new ArrayList<ExerciseMasterDto>();
		String sql = "select exercise_id, exercise_name, category, met_value "
				+ "from (select rownum as rank, exercise_id, exercise_name, category, met_value "
				+ "from (select exercise_id, exercise_name, category, met_value from exercise_master"
				+ getExerciseWhere(category, keyword)
				+ " order by category, exercise_name)) "
				+ "where rank between ? and ?";

		try {
			pstmt = conn.prepareStatement(sql);
			int idx = setExerciseParam(category, keyword);
			pstmt.setInt(idx++, start);
			pstmt.setInt(idx, end);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				ExerciseMasterDto dto = new ExerciseMasterDto();
				dto.setExercise_id(rs.getInt("exercise_id"));
				dto.setExercise_name(rs.getString("exercise_name"));
				dto.setCategory(rs.getString("category"));
				dto.setMet_value(rs.getDouble("met_value"));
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
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	}// getExerciseList

	// 운동 종목 1개. 없으면 null
	public ExerciseMasterDto getExercise(int exerciseId) {
		ExerciseMasterDto dto = null;
		try {
			pstmt = conn.prepareStatement("select exercise_id, exercise_name, category, met_value from exercise_master where exercise_id = ?");
			pstmt.setInt(1, exerciseId);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				dto = new ExerciseMasterDto();
				dto.setExercise_id(rs.getInt("exercise_id"));
				dto.setExercise_name(rs.getString("exercise_name"));
				dto.setCategory(rs.getString("category"));
				dto.setMet_value(rs.getDouble("met_value"));
			}
		} catch (SQLException e) {
			e.printStackTrace();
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
		return dto;
	}// getExercise

	// 같은 이름 종목이 있는지. 수정할 때는 자기 자신(excludeId) 빼고 보기.
	private boolean isExerciseNameUsed(String name, int excludeId) {
		boolean used = false;
		try {
			pstmt = conn.prepareStatement("select count(*) from exercise_master where exercise_name = ? and exercise_id != ?");
			pstmt.setString(1, name);
			pstmt.setInt(2, excludeId);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				used = rs.getInt(1) > 0;
			}
		} catch (SQLException e) {
			e.printStackTrace();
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
		return used;
	}// isExerciseNameUsed

	// 이 종목을 쓴 운동 기록 수. 0 이 아니면 삭제 막기.
	public int getExerciseUseCount(int exerciseId) {
		return getCount("select count(*) from exercise_logs where exercise_id = ?", exerciseId);
	}

	// 운동 종목 추가
	public int insertExercise(String name, String category, double met) {
		if(isExerciseNameUsed(name, 0)) {
			return -2; // 같은 이름 있음. 시퀀스 번호 낭비 방지로 insert 전에 확인.
		}
		try {
			pstmt = conn.prepareStatement("insert into exercise_master(exercise_id, exercise_name, category, met_value) "
					+ "values(exercise_master_seq.nextval, ?, ?, ?)");
			pstmt.setString(1, name);
			pstmt.setString(2, category);
			pstmt.setDouble(3, met);
		} catch (SQLException e) {
			e.printStackTrace();
			return -9;
		}
		return executeUpdate();
	}// insertExercise

	// 운동 종목 수정
	public int updateExercise(int exerciseId, String name, String category, double met) {
		if(isExerciseNameUsed(name, exerciseId)) {
			return -2;
		}
		try {
			pstmt = conn.prepareStatement("update exercise_master set exercise_name = ?, category = ?, met_value = ? where exercise_id = ?");
			pstmt.setString(1, name);
			pstmt.setString(2, category);
			pstmt.setDouble(3, met);
			pstmt.setInt(4, exerciseId);
		} catch (SQLException e) {
			e.printStackTrace();
			return -9;
		}
		return executeUpdate();
	}// updateExercise

	// 운동 종목 삭제. 기록에서 쓰는 중이면 -1
	public int deleteExercise(int exerciseId) {
		if(getExerciseUseCount(exerciseId) > 0) {
			return -1;
		}
		try {
			pstmt = conn.prepareStatement("delete from exercise_master where exercise_id = ?");
			pstmt.setInt(1, exerciseId);
		} catch (SQLException e) {
			e.printStackTrace();
			return -9;
		}
		return executeUpdate();
	}// deleteExercise

	// ===================== 음식 =====================

	// 이름 검색 where 절.
	private String getFoodWhere(String keyword) {
		return (keyword != null && !keyword.equals("")) ? " where food_name like ?" : "";
	}

	// 검색 조건에 맞는 음식 수
	public int getFoodCount(String keyword) {
		int cnt = 0;
		try {
			pstmt = conn.prepareStatement("select count(*) from food_master" + getFoodWhere(keyword));
			if(keyword != null && !keyword.equals("")) {
				pstmt.setString(1, "%" + keyword + "%");
			}
			rs = pstmt.executeQuery();
			if(rs.next()) {
				cnt = rs.getInt(1);
			}
		} catch (SQLException e) {
			e.printStackTrace();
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
		return cnt;
	}// getFoodCount

	// 음식 start ~ end 번째. 최근 추가한 음식부터.
	public ArrayList<FoodDTO> getFoodList(int start, int end, String keyword) {
		ArrayList<FoodDTO> list = new ArrayList<FoodDTO>();
		String sql = "select food_id, api_food_code, food_name, serving_size, calories, carbs, protein, fat "
				+ "from (select rownum as rank, food_id, api_food_code, food_name, serving_size, calories, carbs, protein, fat "
				+ "from (select food_id, api_food_code, food_name, serving_size, calories, carbs, protein, fat from food_master"
				+ getFoodWhere(keyword)
				+ " order by food_id desc)) "
				+ "where rank between ? and ?";

		try {
			pstmt = conn.prepareStatement(sql);
			int idx = 1;
			if(keyword != null && !keyword.equals("")) {
				pstmt.setString(idx++, "%" + keyword + "%");
			}
			pstmt.setInt(idx++, start);
			pstmt.setInt(idx, end);
			rs = pstmt.executeQuery();
			while(rs.next()) {
				list.add(makeFood(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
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
		return list;
	}// getFoodList

	// rs 한 줄 -> FoodDTO
	private FoodDTO makeFood(ResultSet rs) throws SQLException {
		FoodDTO dto = new FoodDTO();
		dto.setFood_id(rs.getInt("food_id"));
		dto.setApi_food_code(rs.getString("api_food_code"));
		dto.setFood_name(rs.getString("food_name"));
		dto.setServing_size(rs.getInt("serving_size"));
		dto.setCalories(rs.getDouble("calories"));
		dto.setCarbs(rs.getDouble("carbs"));
		dto.setProtein(rs.getDouble("protein"));
		dto.setFat(rs.getDouble("fat"));
		return dto;
	}// makeFood

	// 음식 1개. 없으면 null
	public FoodDTO getFood(int foodId) {
		FoodDTO dto = null;
		try {
			pstmt = conn.prepareStatement("select food_id, api_food_code, food_name, serving_size, calories, carbs, protein, fat "
					+ "from food_master where food_id = ?");
			pstmt.setInt(1, foodId);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				dto = makeFood(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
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
		return dto;
	}// getFood

	// 이 음식을 쓴 식단 기록 수. 0 이 아니면 삭제 막기.
	public int getFoodUseCount(int foodId) {
		return getCount("select count(*) from meal_logs where food_id = ?", foodId);
	}

	// 음식 추가. 직접 넣은 음식이라 api_food_code 는 null.
	public int insertFood(FoodDTO dto) {
		try {
			pstmt = conn.prepareStatement("insert into food_master(food_id, api_food_code, food_name, serving_size, calories, carbs, protein, fat) "
					+ "values(food_master_seq.nextval, null, ?, ?, ?, ?, ?, ?)");
			pstmt.setString(1, dto.getFood_name());
			pstmt.setInt(2, dto.getServing_size());
			pstmt.setDouble(3, dto.getCalories());
			pstmt.setDouble(4, dto.getCarbs());
			pstmt.setDouble(5, dto.getProtein());
			pstmt.setDouble(6, dto.getFat());
		} catch (SQLException e) {
			e.printStackTrace();
			return -9;
		}
		return executeUpdate();
	}// insertFood

	// 음식 수정. api_food_code 는 그대로 두기.
	public int updateFood(FoodDTO dto) {
		try {
			pstmt = conn.prepareStatement("update food_master set food_name = ?, serving_size = ?, calories = ?, "
					+ "carbs = ?, protein = ?, fat = ? where food_id = ?");
			pstmt.setString(1, dto.getFood_name());
			pstmt.setInt(2, dto.getServing_size());
			pstmt.setDouble(3, dto.getCalories());
			pstmt.setDouble(4, dto.getCarbs());
			pstmt.setDouble(5, dto.getProtein());
			pstmt.setDouble(6, dto.getFat());
			pstmt.setInt(7, dto.getFood_id());
		} catch (SQLException e) {
			e.printStackTrace();
			return -9;
		}
		return executeUpdate();
	}// updateFood

	// 음식 삭제. 식단 기록에서 쓰는 중이면 -1
	public int deleteFood(int foodId) {
		if(getFoodUseCount(foodId) > 0) {
			return -1;
		}
		try {
			pstmt = conn.prepareStatement("delete from food_master where food_id = ?");
			pstmt.setInt(1, foodId);
		} catch (SQLException e) {
			e.printStackTrace();
			return -9;
		}
		return executeUpdate();
	}// deleteFood

}
