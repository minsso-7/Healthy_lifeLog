package health;

public class HealthStatsDto {
	private int user_id;
	private String log_date;
	private Double weight;
	private int water_ml;
	private double sleep_hours;
	private int condition_score;
	private String memo;
	
	private double total_kcal;
	private double total_carbs;
	private double total_protein;
	private double total_fat;
	
	private int total_min;
	private double total_burned;
	
	//날짜별 기록 존재 여부
	private boolean has_health;
	private boolean has_meal;
	private boolean has_exercise;
	
	//운동 랭킹에 필요한 필드
	private String nickname;
	private int ranking;
	
	public String getNickname() {
	    return nickname;
	}

	public void setNickname(String nickname) {
	    this.nickname = nickname;
	}

	public int getRanking() {
	    return ranking;
	}

	public void setRanking(int ranking) {
	    this.ranking = ranking;
	}
	
	public int getUser_id() {
		return user_id;
	}
	public void setUser_id(int user_id) {
		this.user_id = user_id;
	}
	public String getLog_date() {
		return log_date;
	}
	public void setLog_date(String log_date) {
		this.log_date = log_date;
	}
	public Double getWeight() {
		return weight;
	}
	public void setWeight(Double weight) {
		this.weight = weight;
	}
	public int getWater_ml() {
		return water_ml;
	}
	public void setWater_ml(int water_ml) {
		this.water_ml = water_ml;
	}
	public double getSleep_hours() {
		return sleep_hours;
	}
	public void setSleep_hours(double sleep_hours) {
		this.sleep_hours = sleep_hours;
	}
	public int getCondition_score() {
		return condition_score;
	}
	public void setCondition_score(int condition_score) {
		this.condition_score = condition_score;
	}
	public String getMemo() {
		return memo;
	}
	public void setMemo(String memo) {
		this.memo = memo;
	}
	public double getTotal_kcal() {
		return total_kcal;
	}
	public void setTotal_kcal(double total_kcal) {
		this.total_kcal = total_kcal;
	}
	public double getTotal_carbs() {
		return total_carbs;
	}
	public void setTotal_carbs(double total_carbs) {
		this.total_carbs = total_carbs;
	}
	public double getTotal_protein() {
		return total_protein;
	}
	public void setTotal_protein(double total_protein) {
		this.total_protein = total_protein;
	}
	public double getTotal_fat() {
		return total_fat;
	}
	public void setTotal_fat(double total_fat) {
		this.total_fat = total_fat;
	}
	public int getTotal_min() {
		return total_min;
	}
	public void setTotal_min(int total_min) {
		this.total_min = total_min;
	}
	public double getTotal_burned() {
		return total_burned;
	}
	public void setTotal_burned(double total_burned) {
		this.total_burned = total_burned;
	}
	public boolean isHas_health() {
		return has_health;
	}
	public void setHas_health(boolean has_health) {
		this.has_health = has_health;
	}
	public boolean isHas_meal() {
		return has_meal;
	}
	public void setHas_meal(boolean has_meal) {
		this.has_meal = has_meal;
	}
	public boolean isHas_exercise() {
		return has_exercise;
	}
	public void setHas_exercise(boolean has_exercise) {
		this.has_exercise = has_exercise;
	}
	
	
	
}
