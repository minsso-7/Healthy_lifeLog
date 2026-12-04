package exercise;

public class ExerciseLogDto {

	private int exercise_log_id;

	private int user_id;

	private int exercise_id;

	private String exercise_date;

	private int duration_min;

	private double burned_calories;

	private String reg_date;

	public int getExercise_log_id() {

		return exercise_log_id;

	}

	public void setExercise_log_id(int exercise_log_id) {

		this.exercise_log_id = exercise_log_id;

	}

	public int getUser_id() {

		return user_id;

	}

	public void setUser_id(int user_id) {

		this.user_id = user_id;

	}

	public int getExercise_id() {

		return exercise_id;

	}

	public void setExercise_id(int exercise_id) {

		this.exercise_id = exercise_id;

	}

	public String getExercise_date() {

		return exercise_date;

	}

	public void setExercise_date(String exercise_date) {

		this.exercise_date = exercise_date;

	}

	public int getDuration_min() {

		return duration_min;

	}

	public void setDuration_min(int duration_min) {

		this.duration_min = duration_min;

	}

	public double getBurned_calories() {

		return burned_calories;

	}

	public void setBurned_calories(double burned_calories) {

		this.burned_calories = burned_calories;

	}

	public String getReg_date() {

		return reg_date;

	}

	public void setReg_date(String reg_date) {

		this.reg_date = reg_date;

	}




}