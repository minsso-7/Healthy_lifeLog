<%@page import="java.io.File"%>
<%@page import="java.util.ArrayList"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="diet.MealDTO"%>
<%@page import="diet.MealDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ include file="../top.jsp"%>

<%
request.setCharacterEncoding("UTF-8");

// 로그인 확인
if(userId == null) {
%>

<script>
    alert("로그인이 필요합니다.");
    history.back();
</script>

<%
    return;
}

// 사진 저장 경로
String uploadPath = application.getRealPath("/upload/meal");

File uploadDir = new File(uploadPath);

// 폴더가 없으면 생성
if(!uploadDir.exists()) {
    uploadDir.mkdirs();
}

// 최대 업로드 크기 50MB
int maxSize = 50 * 1024 * 1024;

try {

    // 사진 및 입력 데이터 받기
    MultipartRequest multi = new MultipartRequest(
        request,
        uploadPath,
        maxSize,
        "UTF-8",
        new DefaultFileRenamePolicy()
    );

    // 식단 날짜
    String mealDate = multi.getParameter("meal_date");

    // 날짜 확인
    if(mealDate == null || mealDate.equals("")) {
%>

<script>
    alert("식단 날짜를 선택해주세요.");
    history.back();
</script>

<%
        return;
    }

    // 미래 날짜 기록 방지
    java.time.LocalDate selectedDate =
        java.time.LocalDate.parse(mealDate);

    if(selectedDate.isAfter(java.time.LocalDate.now())) {
%>

<script>
    alert("미래 날짜는 기록할 수 없습니다.");
    history.back();
</script>

<%
        return;
    }

    // 선택한 음식 개수
    int foodCount =
        Integer.parseInt(multi.getParameter("food_count"));

    if(foodCount <= 0) {
%>

<script>
    alert("기록할 음식을 선택해주세요.");
    history.back();
</script>

<%
        return;
    }

    // 여러 음식 정보를 저장할 ArrayList
    ArrayList<MealDTO> mealList =
        new ArrayList<MealDTO>();

    // 선택한 음식 개수만큼 반복
    for(int i = 0; i < foodCount; i++) {

        String foodId =
            multi.getParameter("food_id" + i);

        String mealType =
            multi.getParameter("meal_type" + i);

        String intakeRatio =
            multi.getParameter("intake_ratio" + i);

        // 음식별 사진 파일명
        String fileName =
            multi.getFilesystemName("mealPhoto" + i);

        String mealImg = null;

        // 사진을 등록한 경우
        if(fileName != null && !fileName.equals("")) {

            mealImg = "upload/meal/" + fileName;

        }

        // 입력값 확인
        if(foodId == null ||
           mealType == null ||
           intakeRatio == null) {

            throw new Exception("음식 정보가 누락되었습니다.");

        }

        if(!"BREAKFAST".equals(mealType) &&
           !"LUNCH".equals(mealType) &&
           !"DINNER".equals(mealType) &&
           !"SNACK".equals(mealType)) {

            throw new Exception("잘못된 식사 종류입니다.");

        }

        int selectedFoodId = Integer.parseInt(foodId);

        double ratio = Double.parseDouble(intakeRatio);

        if(selectedFoodId <= 0 ||
           Double.isNaN(ratio) ||
           Double.isInfinite(ratio) ||
           ratio <= 0) {

            throw new Exception("잘못된 음식 정보입니다.");

        }

        // 음식별 DTO 생성
        MealDTO meal = new MealDTO();

        meal.setUser_id(userId);

        meal.setFood_id(selectedFoodId);

        meal.setMeal_date(mealDate);

        meal.setMeal_type(mealType);

        meal.setIntake_ratio(ratio);

        meal.setMeal_img(mealImg);

        // ArrayList에 음식 추가
        mealList.add(meal);

    }

    // DAO 객체 생성
    MealDAO mealDao = MealDAO.getInstance();

    // 여러 음식 한 번에 DB 저장
    int cnt = mealDao.insertMeals(mealList);

    // 저장 성공
    if(cnt == mealList.size()) {
%>

<script>
    alert("<%= cnt %>개의 음식이 기록되었습니다.");

    location.href =
        "diet_list.jsp?mealDate=<%= mealDate %>";
</script>

<%
    } else {
%>

<script>
    alert("식단 기록에 실패했습니다.");
    history.back();
</script>

<%
    }

} catch(Exception e) {

    e.printStackTrace();
%>

<script>
    alert("식단 저장 중 오류가 발생했습니다.");
    history.back();
</script>

<%
}
%>

<%@ include file="../bottom.jsp"%>