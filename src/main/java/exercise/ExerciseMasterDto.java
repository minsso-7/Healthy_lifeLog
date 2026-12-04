package exercise;

public class ExerciseMasterDto {

    private int exercise_id;
    private String exercise_name;
    private String category;
    private double met_value;

    public int getExercise_id() {
        return exercise_id;
    }

    public void setExercise_id(int exercise_id) {
        this.exercise_id = exercise_id;
    }

    public String getExercise_name() {
        return exercise_name;
    }

    public void setExercise_name(String exercise_name) {
        this.exercise_name = exercise_name;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public double getMet_value() {
        return met_value;
    }

    public void setMet_value(double met_value) {
        this.met_value = met_value;
    }
}