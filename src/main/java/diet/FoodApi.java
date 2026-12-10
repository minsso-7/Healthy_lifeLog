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

    // Windows 환경 변수에서 API 인증키 가져오기
    private static final String SERVICE_KEY =
            System.getenv("FOOD_API_KEY");

    // 공공데이터 API 호출
    public String searchFood(String foodName) throws Exception {

        if(SERVICE_KEY == null || SERVICE_KEY.equals("")) {
            throw new Exception("FOOD_API_KEY 환경 변수가 설정되지 않았습니다.");
        }

        String encodedKey = URLEncoder.encode(
                SERVICE_KEY, StandardCharsets.UTF_8.toString());

        String encodedName = URLEncoder.encode(
                foodName, StandardCharsets.UTF_8.toString());

        String apiUrl =
            "https://apis.data.go.kr/1471000/FoodNtrCpntDbInfo03/getFoodNtrCpntDbInq03"
            + "?serviceKey=" + encodedKey
            + "&pageNo=1"
            + "&numOfRows=5"
            + "&type=json"
            + "&FOOD_NM_KR=" + encodedName;

        URL url = new URL(apiUrl);

        HttpURLConnection conn =
                (HttpURLConnection) url.openConnection();

        conn.setRequestMethod("GET");
        conn.setConnectTimeout(10000);
        conn.setReadTimeout(10000);

        BufferedReader br = new BufferedReader(
                new InputStreamReader(
                        conn.getInputStream(), StandardCharsets.UTF_8));

        StringBuilder sb = new StringBuilder();

        String line;

        while((line = br.readLine()) != null) {
            sb.append(line);
        }

        br.close();
        conn.disconnect();

        return sb.toString();
    }

    // JSON 데이터를 FoodDTO 목록으로 변환
    public ArrayList<FoodDTO> parseFoodList(String json) {

        ArrayList<FoodDTO> foodList = new ArrayList<FoodDTO>();

        Pattern itemPattern = Pattern.compile(
                "\"items\"\\s*:\\s*\\[(.*?)\\]",
                Pattern.DOTALL);

        Matcher itemMatcher = itemPattern.matcher(json);

        if(!itemMatcher.find()) {
            return foodList;
        }

        String items = itemMatcher.group(1);

        Pattern objectPattern = Pattern.compile(
                "\\{(.*?)\\}",
                Pattern.DOTALL);

        Matcher objectMatcher = objectPattern.matcher(items);

        while(objectMatcher.find()) {

            String item = objectMatcher.group(1);

            FoodDTO dto = new FoodDTO();

            dto.setApi_food_code(getValue(item, "FOOD_CD"));
            dto.setFood_name(getValue(item, "FOOD_NM_KR"));

            dto.setServing_size(
                    parseIntValue(getValue(item, "SERVING_SIZE")));

            // AMT_NUM1 = 칼로리
            dto.setCalories(
                    parseDoubleValue(getValue(item, "AMT_NUM1")));

            // AMT_NUM3 = 단백질
            dto.setProtein(
                    parseDoubleValue(getValue(item, "AMT_NUM3")));

            // AMT_NUM4 = 지방
            dto.setFat(
                    parseDoubleValue(getValue(item, "AMT_NUM4")));

            // AMT_NUM6 = 탄수화물
            dto.setCarbs(
                    parseDoubleValue(getValue(item, "AMT_NUM6")));

            if(dto.getApi_food_code() != null
                    && !dto.getApi_food_code().equals("")) {

                foodList.add(dto);
            }
        }

        return foodList;
    }

    // JSON에서 특정 항목의 값 가져오기
    private String getValue(String json, String key) {

        Pattern pattern = Pattern.compile(
                "\"" + key + "\"\\s*:\\s*(?:\"([^\"]*)\"|([^,}\\s]+))");

        Matcher matcher = pattern.matcher(json);

        if(matcher.find()) {

            if(matcher.group(1) != null) {
                return matcher.group(1);
            }

            return matcher.group(2);
        }

        return "";
    }

    // 숫자 변환
    private double parseDoubleValue(String value) {

        try {
            return Double.parseDouble(value);
        } catch(Exception e) {
            return 0;
        }
    }

    // 정수 변환
    private int parseIntValue(String value) {

        try {
            return Integer.parseInt(value.replaceAll("[^0-9]", ""));
        } catch(Exception e) {
            return 0;
        }
    }
}