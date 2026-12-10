package diet;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FoodApi {

    // 공공데이터포털에서 발급받은 일반 인증키 입력
	private static final String SERVICE_KEY =
	        System.getenv("FOOD_API_KEY");
    public String searchFood(String foodName) {

        HttpURLConnection conn = null;
        BufferedReader br = null;

        try {

            String encodedName = URLEncoder.encode(
                foodName, StandardCharsets.UTF_8
            );

            String encodedKey = URLEncoder.encode(
                SERVICE_KEY, StandardCharsets.UTF_8
            );

            String urlStr =
                "https://apis.data.go.kr/1471000/FoodNtrCpntDbInfo03/getFoodNtrCpntDbInq03"
                + "?serviceKey=" + encodedKey
                + "&pageNo=1"
                + "&numOfRows=5"
                + "&type=json"
                + "&FOOD_NM_KR=" + encodedName;

            URL url = new URL(urlStr);

            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(10000);

            int responseCode = conn.getResponseCode();

            if(responseCode == 200) {
                br = new BufferedReader(
                    new InputStreamReader(
                        conn.getInputStream(),
                        StandardCharsets.UTF_8
                    )
                );
            } else {
                br = new BufferedReader(
                    new InputStreamReader(
                        conn.getErrorStream(),
                        StandardCharsets.UTF_8
                    )
                );
            }

            StringBuilder result = new StringBuilder();
            String line;

            while((line = br.readLine()) != null) {
                result.append(line);
            }

            return result.toString();

        } catch(Exception e) {
            e.printStackTrace();
            return "API 요청 실패: " + e.getMessage();

        } finally {

            try {
                if(br != null) 
                	br.close();
            } catch(Exception e) {
                e.printStackTrace();
            }

            if(conn != null) {
                conn.disconnect();
            }
        }
    }
 // JSON에서 음식 목록 추출
    public ArrayList<FoodDTO> parseFoodList(String json) {

        ArrayList<FoodDTO> foodList = new ArrayList<>();

        // JSON 안의 음식 정보 객체 찾기
        Pattern itemPattern = Pattern.compile("\\{[^{}]*\\}");
        Matcher itemMatcher = itemPattern.matcher(json);

        while(itemMatcher.find()) {

            String item = itemMatcher.group();

            // 음식 코드가 있는 객체만 처리
            String foodCode = getValue(item, "FOOD_CD");

            if(foodCode == null) {
                continue;
            }

            FoodDTO dto = new FoodDTO();

            dto.setApi_food_code(foodCode);
            dto.setFood_name(getValue(item, "FOOD_NM_KR"));

            String servingSize = getValue(item, "SERVING_SIZE");
            dto.setServing_size(parseIntValue(servingSize));

            dto.setCalories(parseDoubleValue(getValue(item, "AMT_NUM1")));
            dto.setProtein(parseDoubleValue(getValue(item, "AMT_NUM3")));
            dto.setFat(parseDoubleValue(getValue(item, "AMT_NUM4")));
            dto.setCarbs(parseDoubleValue(getValue(item, "AMT_NUM6")));

            foodList.add(dto);
        }

        return foodList;
    }


    // JSON에서 특정 항목의 값 추출
    private String getValue(String json, String key) {

        Pattern pattern = Pattern.compile(
            "\"" + key + "\"\\s*:\\s*\"?([^\",}]*)\"?"
        );

        Matcher matcher = pattern.matcher(json);

        if(matcher.find()) {
            String value = matcher.group(1);

            if(value.equals("null")) {
                return null;
            }

            return value;
        }

        return null;
    }

    // 숫자 변환
    private double parseDoubleValue(String value) {

        if(value == null || value.equals("")) {
            return 0;
        }

        return Double.parseDouble(value.replace(",", ""));
    }

    // 정수 변환
    private int parseIntValue(String value) {

        if(value == null || value.equals("")) {
            return 0;
        }

        String number = value.replaceAll("[^0-9]", "");

        if(number.equals("")) {
            return 0;
        }

        return Integer.parseInt(number);
    }
}
