package diet;

public class FoodDTO {
	private int food_id;
	private String api_food_code;
	private String food_name;
	private int serving_size;
	private double calories;
	private double carbs;
	private double protein;
	private double fat;
	
	public int getFood_id() {
		return food_id;
	}
	public void setFood_id(int food_id) {
		this.food_id = food_id;
	}
	public String getApi_food_code() {
		return api_food_code;
	}
	public void setApi_food_code(String api_food_code) {
		this.api_food_code = api_food_code;
	}
	public String getFood_name() {
		return food_name;
	}
	public void setFood_name(String food_name) {
		this.food_name = food_name;
	}
	public int getServing_size() {
		return serving_size;
	}
	public void setServing_size(int serving_size) {
		this.serving_size = serving_size;
	}
	public double getCalories() {
		return calories;
	}
	public void setCalories(double calories) {
		this.calories = calories;
	}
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
	
}
