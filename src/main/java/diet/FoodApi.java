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

    // Windows 환경 변수에 저장한 공공데이터 API 인증키 가져오기
    // API 키를 코드에 직접 작성하지 않아도 됨
    private static final String SERVICE_KEY =
            System.getenv("FOOD_API_KEY");

    // 공공데이터 API에 음식 이름을 전달하고 검색 결과를 가져오는 메서드
    public String searchFood(String foodName) throws Exception {

        // API 인증키가 설정되어 있는지 확인
        if(SERVICE_KEY == null || SERVICE_KEY.equals("")) {
            throw new Exception("FOOD_API_KEY 환경 변수가 설정되지 않았습니다.");
        }

        // API 인증키를 URL에 사용할 수 있는 형태로 변환
        String encodedKey = URLEncoder.encode(
                SERVICE_KEY, StandardCharsets.UTF_8.toString());

        // 검색할 음식 이름을 URL에 사용할 수 있는 형태로 변환
        String encodedName = URLEncoder.encode(
                foodName, StandardCharsets.UTF_8.toString());

        // 공공데이터 API 주소와 요청에 필요한 매개변수 설정
        String apiUrl =
            "https://apis.data.go.kr/1471000/FoodNtrCpntDbInfo03/getFoodNtrCpntDbInq03"
            + "?serviceKey=" + encodedKey
            + "&pageNo=1"       // 검색할 페이지 번호
            + "&numOfRows=5"    // 한 번에 가져올 음식 데이터 개수
            + "&type=json"      // 응답 데이터를 JSON 형식으로 요청
            + "&FOOD_NM_KR=" + encodedName; // 검색할 음식 이름

        // API 주소를 URL 객체로 생성
        URL url = new URL(apiUrl);

        // API 서버와 연결
        HttpURLConnection conn =
                (HttpURLConnection) url.openConnection();

        // GET 방식으로 데이터 요청
        conn.setRequestMethod("GET");

        // 서버 연결 제한 시간 설정 (10초)
        conn.setConnectTimeout(10000);

        // 서버 응답 대기 시간 설정 (10초)
        conn.setReadTimeout(10000);

        // API 서버에서 전달한 데이터를 UTF-8 형식으로 읽기
        BufferedReader br = new BufferedReader(
                new InputStreamReader(
                        conn.getInputStream(), StandardCharsets.UTF_8));

        // 서버에서 받은 데이터를 저장할 문자열 객체
        StringBuilder sb = new StringBuilder();

        String line;

        // 서버에서 받은 데이터를 한 줄씩 읽어서 저장
        while((line = br.readLine()) != null) {
            sb.append(line);
        }

        // 데이터 읽기가 끝나면 스트림 닫기
        br.close();

        // 서버 연결 종료
        conn.disconnect();

        // API에서 받아온 JSON 데이터 반환
        return sb.toString();
    }

    // JSON 데이터를 FoodDTO 객체 목록으로 변환하는 메서드
    public ArrayList<FoodDTO> parseFoodList(String json) {

        // 변환한 음식 정보를 저장할 리스트 생성
        ArrayList<FoodDTO> foodList = new ArrayList<FoodDTO>();

        // JSON 데이터에서 items 배열 부분을 찾기 위한 정규식
        Pattern itemPattern = Pattern.compile(
                "\"items\"\\s*:\\s*\\[(.*?)\\]",
                Pattern.DOTALL);
//		  정규식	의미
//        \"items\"	JSON에서 "items"라는 글자를 찾음
//        \\s*	공백이나 줄바꿈이 0개 이상 있어도 허용
//        :	콜론 문자 찾기
//        \\[	여는 대괄호 [ 찾기
//        (.*?)	배열 안의 내용을 가능한 짧게 찾아 그룹으로 저장
//        \\]	닫는 대괄호 ] 찾기
//        Pattern.DOTALL	.이 줄바꿈 문자까지 포함하도록 설정
        // JSON 데이터에서 items 배열 검색
        Matcher itemMatcher = itemPattern.matcher(json);

        // items 배열을 찾지 못하면 빈 리스트 반환
        if(!itemMatcher.find()) {
            return foodList;
        }

        // items 배열 안에 있는 데이터만 가져오기
        String items = itemMatcher.group(1);

        // items 안에서 각각의 음식 정보 객체를 찾기 위한 정규식
        Pattern objectPattern = Pattern.compile(
                "\\{(.*?)\\}",
                Pattern.DOTALL);

        // 음식 정보 객체 검색
        Matcher objectMatcher = objectPattern.matcher(items);

        // 음식 정보 객체를 하나씩 반복해서 처리
        while(objectMatcher.find()) {

            // 현재 검색된 음식 하나의 데이터 가져오기
            String item = objectMatcher.group(1);

            // 음식 정보를 저장할 FoodDTO 객체 생성
            FoodDTO dto = new FoodDTO();

            // API 음식 코드 저장
            dto.setApi_food_code(getValue(item, "FOOD_CD"));

            // 음식 이름 저장
            dto.setFood_name(getValue(item, "FOOD_NM_KR"));

            // 1회 제공량 저장
            dto.setServing_size(
                    parseIntValue(getValue(item, "SERVING_SIZE")));

            // AMT_NUM1 = 칼로리 저장
            dto.setCalories(
                    parseDoubleValue(getValue(item, "AMT_NUM1")));

            // AMT_NUM3 = 단백질 저장
            dto.setProtein(
                    parseDoubleValue(getValue(item, "AMT_NUM3")));

            // AMT_NUM4 = 지방 저장
            dto.setFat(
                    parseDoubleValue(getValue(item, "AMT_NUM4")));

            // AMT_NUM6 = 탄수화물 저장
            dto.setCarbs(
                    parseDoubleValue(getValue(item, "AMT_NUM6")));

            // 음식 코드가 정상적으로 존재하는 데이터만 리스트에 추가
            if(dto.getApi_food_code() != null
                    && !dto.getApi_food_code().equals("")) {

                foodList.add(dto);
            }
        }

        // 변환이 완료된 음식 정보 목록 반환
        return foodList;
    }

    // JSON 데이터에서 원하는 항목의 값을 찾아 반환하는 메서드
    private String getValue(String json, String key) {

        // 전달받은 key 이름에 해당하는 값을 찾기 위한 정규식
        // 문자열과 숫자 형태의 값을 모두 찾을 수 있음
        Pattern pattern = Pattern.compile(
                "\"" + key + "\"\\s*:\\s*(?:\"([^\"]*)\"|([^,}\\s]+))");

        Matcher matcher = pattern.matcher(json);

        // 해당 항목을 찾았는지 확인
        if(matcher.find()) {

            // 값이 문자열 형태라면 첫 번째 그룹 반환
            if(matcher.group(1) != null) {
                return matcher.group(1);
            }

            // 값이 숫자 형태라면 두 번째 그룹 반환
            return matcher.group(2);
        }

        // 해당 항목이 없으면 빈 문자열 반환
        return "";
    }

    // 문자열을 실수(double)로 변환하는 메서드
    private double parseDoubleValue(String value) {

        try {
            // 문자열을 실수형 숫자로 변환
            return Double.parseDouble(value);
        } catch(Exception e) {
            // 변환에 실패하면 0 반환
            return 0;
        }
    }

    // 문자열을 정수(int)로 변환하는 메서드
    private int parseIntValue(String value) {

        try {
            // 숫자가 아닌 문자(g 등)를 제거한 후 정수로 변환
            return Integer.parseInt(value.replaceAll("[^0-9]", ""));
        } catch(Exception e) {
            // 변환에 실패하면 0 반환
            return 0;
        }
    }
}
