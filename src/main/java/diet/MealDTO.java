package diet;

public class MealDTO {
	private int meal_log_id;
	private int user_id;
	private int food_id;
	private String meal_date;
	private String meal_type;
	private double intake_ratio;
	private String meal_img;
	private String reg_date;
	private String food_name;
	private double calories;
	private double carbs;
	private double protein;
	private double fat;
	
	public double getCarbs() {
		return carbs;
	}
	public void setCarbs(double carbs) {
		this.carbs = carbs;
	}
	public double getProtein() {
		return protein;
	}
	public void setProtein(double protein) {
		this.protein = protein;
	}
	public double getFat() {
		return fat;
	}
	public void setFat(double fat) {
		this.fat = fat;
	}
	public String getFood_name() {
		return food_name;
	}
	public void setFood_name(String food_name) {
		this.food_name = food_name;
	}
	public double getCalories() {
		return calories;
	}
	public void setCalories(double calories) {
		this.calories = calories;
	}
	public int getMeal_log_id() {
		return meal_log_id;
	}
	public void setMeal_log_id(int meal_log_id) {
		this.meal_log_id = meal_log_id;
	}
	public int getUser_id() {
		return user_id;
	}
	public void setUser_id(int user_id) {
		this.user_id = user_id;
	}
	public int getFood_id() {
		return food_id;
	}
	public void setFood_id(int food_id) {
		this.food_id = food_id;
	}
	public String getMeal_date() {
		return meal_date;
	}
	public void setMeal_date(String meal_date) {
		this.meal_date = meal_date;
	}
	public String getMeal_type() {
		return meal_type;
	}
	public void setMeal_type(String meal_type) {
		this.meal_type = meal_type;
	}
	public double getIntake_ratio() {
		return intake_ratio;
	}
	public void setIntake_ratio(double intake_ratio) {
		this.intake_ratio = intake_ratio;
	}
	public String getMeal_img() {
		return meal_img;
	}
	public void setMeal_img(String meal_img) {
		this.meal_img = meal_img;
	}
	public String getReg_date() {
		return reg_date;
	}
	public void setReg_date(String reg_date) {
		this.reg_date = reg_date;
	}
	
}
