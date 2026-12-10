<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="health.HealthStatsDto"%>
<%@ page import="health.HealthStatsDao"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.time.LocalDate"%>
<%@ page import="java.time.ZoneId"%>

<%
    
    Integer loginUserId =
        (Integer) session.getAttribute("userId");

   
    if(loginUserId == null) {
        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );
        return;
    }

   
    HealthStatsDao dao = new HealthStatsDao();

   
    ArrayList<HealthStatsDto> weightLists =
        dao.getWeightStats(loginUserId);

   
    ArrayList<HealthStatsDto> calorieLists =
        dao.getCalorieStats(loginUserId);
%>

<%-- 공통 상단 메뉴 --%>
<%@ include file="../top.jsp"%>

<%-- Chart.js 라이브러리 불러오기 --%>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js"></script>

<style>

    /* 통계 페이지 전체 영역 */
    .chart-page {
        width: 100%;
    }

    /* 그래프 카드 */
    .chart-card {
        margin-bottom: 24px;
    }

    /* 그래프 제목 */
    .chart-title {
        font-size: 20px;
        font-weight: 700;
        color: #1f2937;
        margin-bottom: 8px;
    }

    /* 그래프 설명 */
    .chart-description {
        font-size: 14px;
        color: #6b7280;
        margin-bottom: 20px;
    }

    /* 그래프가 표시될 영역 */
    .chart-container {
        position: relative;
        width: 100%;
        height: 320px;
    }

    /* 조회된 기록이 없을 때 표시 */
    .chart-empty {
        display: flex;
        align-items: center;
        justify-content: center;
        min-height: 200px;
        background-color: #f5f7fa;
        border-radius: 8px;
        color: #6b7280;
        font-size: 14px;
    }

    /* 조회된 기록 개수 */
    .chart-record-count {
        font-size: 13px;
        color: #6b7280;
        margin-top: 12px;
    }

    /* 하단 버튼 영역 */
    .chart-actions {
        margin-top: 24px;
        display: flex;
        gap: 10px;
        flex-wrap: wrap;
    }

    /* 모바일 화면 대응 */
    @media (max-width: 540px) {

        .chart-container {
            height: 250px;
        }

        .chart-title {
            font-size: 18px;
        }
    }

</style>

<div class="chart-page">

    <%-- 페이지 제목 --%>
    <h2 class="page-title">나의 건강 통계</h2>

    <p class="chart-description">
        나의 건강 기록과 변화를 한눈에 확인해 보세요.
    </p>


  

    <div class="card chart-card">

        <h3 class="chart-title">
            체중 변화 추이
        </h3>

        <p class="chart-description">
            최근 30일간의 체중 변화를 확인해 보세요.
        </p>

        <%-- 체중 기록이 없는 경우 --%>
        <% if(weightLists.isEmpty()) { %>

            <div class="chart-empty">
                최근 30일간 등록된 체중 기록이 없습니다.
            </div>

        <% } else { %>

            <%-- Chart.js가 그래프를 그릴 영역 --%>
            <div class="chart-container">

                <canvas id="weightChart"></canvas>

            </div>

            <%-- 조회된 체중 기록 개수 --%>
            <p class="chart-record-count">
                조회된 체중 기록 :
                <%= weightLists.size() %>건
            </p>

        <% } %>

    </div>


   

    <div class="card chart-card">

        <h3 class="chart-title">
            섭취 vs 운동 소모 칼로리
        </h3>

        <p class="chart-description">
            최근 7일간의 섭취 칼로리와
            운동 소모 칼로리를 비교해 보세요.
        </p>

        <%-- 식단과 운동 기록이 모두 없는 경우 --%>
        <% if(calorieLists.isEmpty()) { %>

            <div class="chart-empty">
                최근 7일간 등록된 식단 및 운동 기록이 없습니다.
            </div>

        <% } else { %>

            <%-- Chart.js가 그래프를 그릴 영역 --%>
            <div class="chart-container">

                <canvas id="calorieChart"></canvas>

            </div>

            <%-- 조회된 날짜 개수 --%>
            <p class="chart-record-count">
                조회된 기록 날짜 :
                <%= calorieLists.size() %>일
            </p>
            
            <p class="chart-record-count">
   			 ※ 기록하지 않은 날짜 및 항목은 0으로 표시됩니다.
    		   운동 소모 칼로리는 기초대사량을 포함하지 않습니다.
			</p>

        <% } %>

    </div>


    <div class="chart-actions">

        <a href="health_calendar.jsp"
           class="btn btn-outline">
            건강 캘린더로 돌아가기
        </a>

        <a href="health_list.jsp"
           class="btn btn-outline">
            건강 기록으로 돌아가기
        </a>

    </div>

</div>

<script>

    // ======================================
    // C-2. 체중 변화 꺾은선 그래프
    // ======================================

    // 1. 체중 그래프가 들어갈 canvas 가져오기
    const weightCanvas =
        document.getElementById("weightChart");

    // 체중 기록이 있고 Chart.js가 로드된 경우에만 실행
    if(weightCanvas && typeof Chart !== "undefined") {

        // 2. X축에 표시할 날짜 배열
        const weightLabels = [

            <% for(int i = 0; i < weightLists.size(); i++) { %>

                "<%= weightLists.get(i).getLog_date() %>"

                <% if(i < weightLists.size() - 1) { %>
                    ,
                <% } %>

            <% } %>

        ];


        // 3. Y축에 표시할 체중 배열
        const weightData = [

            <% for(int i = 0; i < weightLists.size(); i++) { %>

                <%= weightLists.get(i).getWeight() %>

                <% if(i < weightLists.size() - 1) { %>
                    ,
                <% } %>

            <% } %>

        ];


        // 4. Chart.js 그래프 생성
        new Chart(weightCanvas, {

            // 그래프 종류 : 꺾은선 그래프
            type: "line",

            // 그래프에 사용할 데이터
            data: {

                // X축 : 기록 날짜
                labels: weightLabels,

                datasets: [{

                    // 그래프 범례
                    label: "체중 (kg)",

                    // Y축 : 체중 데이터
                    data: weightData,

                    // 꺾은선 색상
                    borderColor: "#16a34a",

                    // 꺾은선 아래 배경색
                    backgroundColor: "rgba(22, 163, 74, 0.1)",

                    // 선 두께
                    borderWidth: 2,

                    // 데이터 지점의 원 크기
                    pointRadius: 4,

                    // 마우스를 올렸을 때 원 크기
                    pointHoverRadius: 6,

                    // 데이터 지점 색상
                    pointBackgroundColor: "#16a34a",

                    // 데이터 지점 테두리 색상
                    pointBorderColor: "#ffffff",

                    // 꺾은선 아래 영역 색상 채우기
                    fill: true,

                    // 선을 부드럽게 표현
                    tension: 0.3

                }]

            },

            // 5. 그래프 옵션 설정
            options: {

                // 화면 크기에 따라 그래프 크기 변경
                responsive: true,

                // 부모 요소의 높이에 맞게 그래프 표시
                maintainAspectRatio: false,

                // 마우스 상호작용 설정
                interaction: {
                    mode: "index",
                    intersect: false
                },

                // 범례 설정
                plugins: {

                    legend: {

                        // 범례 표시 여부
                        display: true,

                        // 범례 위치
                        position: "bottom"

                    }

                },

                // X축, Y축 설정
                scales: {

                    // X축 : 날짜
                    x: {

                        title: {
                            display: true,
                            text: "기록 날짜"
                        },

                        ticks: {

                            // 날짜가 많을 때 자동 생략
                            autoSkip: true,

                            // 최대 표시 날짜 개수
                            maxTicksLimit: 10

                        },

                        // 세로 격자선 숨기기
                        grid: {
                            display: false
                        }

                    },

                    // Y축 : 체중
                    y: {

                        title: {
                            display: true,
                            text: "체중 (kg)"
                        },

                        // 체중 변화가 잘 보이도록
                        // Y축을 0부터 시작하지 않음
                        beginAtZero: false

                    }

                }

            }

        });

    } else if(weightCanvas) {

        // Chart.js 라이브러리 로드 실패 시
        weightCanvas.parentElement.textContent =
            "그래프를 불러오지 못했습니다.";

    }


    // ======================================
    // C-3. 섭취 및 운동 소모 칼로리 막대 그래프
    // ======================================

    // 1. 칼로리 그래프가 들어갈 canvas 가져오기
    const calorieCanvas =
        document.getElementById("calorieChart");

    // 기록이 있고 Chart.js가 로드된 경우에만 실행
    if(calorieCanvas && typeof Chart !== "undefined") {

        <%
            // 한국 시간 기준 오늘 날짜
            LocalDate calorieToday =
                LocalDate.now(ZoneId.of("Asia/Seoul"));

            // 최근 7일의 시작 날짜
            LocalDate calorieStartDate =
                calorieToday.minusDays(6);

            // 날짜, 섭취, 운동 소모 칼로리를 저장할 배열
            String[] calorieDates = new String[7];
            double[] intakeCalories = new double[7];
            double[] burnedCalories = new double[7];

            // 최근 7일간의 날짜 생성
            for(int i = 0; i < 7; i++) {

                calorieDates[i] =
                    calorieStartDate.plusDays(i).toString();

                // 해당 날짜의 DB 기록 찾기
                for(HealthStatsDto dto : calorieLists) {

                    if(calorieDates[i].equals(
                            dto.getLog_date())) {

                        // 섭취 칼로리 저장
                        intakeCalories[i] =
                            dto.getTotal_kcal();

                        // 운동 소모 칼로리 저장
                        burnedCalories[i] =
                            dto.getTotal_burned();

                        break;
                    }
                }
            }
        %>


        // 2. X축에 표시할 날짜 배열
        const calorieLabels = [

            <% for(int i = 0; i < 7; i++) { %>

                "<%= calorieDates[i] %>"

                <% if(i < 6) { %>
                    ,
                <% } %>

            <% } %>

        ];


        // 3. 섭취 칼로리 배열
        const intakeData = [

            <% for(int i = 0; i < 7; i++) { %>

                <%= intakeCalories[i] %>

                <% if(i < 6) { %>
                    ,
                <% } %>

            <% } %>

        ];


        // 4. 운동 소모 칼로리 배열
        const burnedData = [

            <% for(int i = 0; i < 7; i++) { %>

                <%= burnedCalories[i] %>

                <% if(i < 6) { %>
                    ,
                <% } %>

            <% } %>

        ];


        // 5. Chart.js 막대 그래프 생성
        new Chart(calorieCanvas, {

            // 그래프 종류 : 막대 그래프
            type: "bar",

            data: {

                // X축 : 최근 7일간의 날짜
                labels: calorieLabels,

                // 두 종류의 데이터를 하나의 그래프에 표시
                datasets: [

                    {

                        // 첫 번째 데이터 : 섭취 칼로리
                        label: "섭취 칼로리",

                        data: intakeData,

                        // 초록색 막대
                        backgroundColor:
                            "rgba(22, 163, 74, 0.75)",

                        borderColor: "#16a34a",

                        borderWidth: 1,

                        // 막대 모서리를 둥글게 표현
                        borderRadius: 5,

                        // 막대 최대 너비
                        maxBarThickness: 40

                    },

                    {

                        // 두 번째 데이터 : 운동 소모 칼로리
                        label: "운동 소모 칼로리",

                        data: burnedData,

                        // 파란색 막대
                        backgroundColor:
                            "rgba(96, 165, 250, 0.75)",

                        borderColor: "#2563eb",

                        borderWidth: 1,

                        borderRadius: 5,

                        maxBarThickness: 40

                    }

                ]

            },

            // 6. 그래프 옵션 설정
            options: {

                // 화면 크기에 맞춰 그래프 크기 조절
                responsive: true,

                // 부모 요소 높이에 맞춰 표시
                maintainAspectRatio: false,

                // 같은 날짜의 두 데이터를 함께 표시
                interaction: {

                    mode: "index",

                    intersect: false

                },

                plugins: {

                    // 그래프 범례 설정
                    legend: {

                        display: true,

                        position: "bottom"

                    },

                    // 마우스를 올렸을 때 표시할 정보
                    tooltip: {

                        callbacks: {

                            label: function(context) {

                                return context.dataset.label
                                    + ": "
                                    + context.parsed.y
                                    + " kcal";

                            }

                        }

                    }

                },

                scales: {

                    // X축 : 날짜
                    x: {

                        title: {

                            display: true,

                            text: "기록 날짜"

                        },

                        // 막대를 쌓지 않고 나란히 표시
                        stacked: false,

                        grid: {

                            display: false

                        }

                    },

                    // Y축 : 칼로리
                    y: {

                        title: {

                            display: true,

                            text: "칼로리 (kcal)"

                        },

                        // 칼로리 그래프는 0부터 시작
                        beginAtZero: true,

                        stacked: false

                    }

                }

            }

        });

    } else if(calorieCanvas) {

        // Chart.js 라이브러리 로드 실패 시
        calorieCanvas.parentElement.textContent =
            "그래프를 불러오지 못했습니다.";

    }


</script>

<%@ include file="../bottom.jsp"%>