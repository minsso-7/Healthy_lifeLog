package health;

public class DailyHealthLogDto {
	private int health_log_id;
	private int user_id;
	private String log_date;
	private Double weight;
	private int water_ml;
	private double sleep_hours;
	private int condition_score;
	private String memo;
	public int getHealth_log_id() {
		return health_log_id;
	}
	public void setHealth_log_id(int health_log_id) {
		this.health_log_id = health_log_id;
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
	
	
}
