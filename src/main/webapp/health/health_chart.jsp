<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="health.HealthStatsDto"%>
<%@ page import="health.HealthStatsDao"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.time.LocalDate"%>
<%@ page import="java.time.ZoneId"%>

<%!
    // 닉네임 출력 시 HTML 특수문자 처리
    private String escapeRankingHtml(String value) {

        if (value == null) {
            return "";
        }

        return value
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
%>

<%
    // ======================================
    // 1. 로그인 여부 확인
    // ======================================

    Integer loginUserId =
        (Integer) session.getAttribute("userId");

    if (loginUserId == null) {

        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );

        return;
    }

    // ======================================
    // 2. 건강 통계 DAO 생성
    // ======================================

    HealthStatsDao dao = new HealthStatsDao();

    // 최근 30일 체중 기록 조회
    ArrayList<HealthStatsDto> weightLists =
        dao.getWeightStats(loginUserId);

    // 최근 7일 섭취 및 운동 소모 칼로리 조회
    ArrayList<HealthStatsDto> calorieLists =
        dao.getCalorieStats(loginUserId);

    // 최근 7일 영양소 통계 조회
    HealthStatsDto nutritionDto =
        dao.getNutritionStats(loginUserId);

    // 최근 7일 전체 회원 운동 랭킹 조회
    ArrayList<HealthStatsDto> rankingLists =
        dao.getExerciseRanking();

    // ======================================
    // 3. 영양소 섭취량 및 비율 계산
    // ======================================

    double totalCarbs = 0;
    double totalProtein = 0;
    double totalFat = 0;

    // 조회된 영양소 데이터 저장
    if (nutritionDto != null) {

        totalCarbs = nutritionDto.getTotal_carbs();
        totalProtein = nutritionDto.getTotal_protein();
        totalFat = nutritionDto.getTotal_fat();
    }

    // 전체 영양소 섭취량
    double totalNutrition =
        totalCarbs + totalProtein + totalFat;

    // 영양소별 비율 초기화
    double carbsPercent = 0;
    double proteinPercent = 0;
    double fatPercent = 0;

    // 0으로 나누는 오류 방지
    if (totalNutrition > 0) {

        carbsPercent =
            totalCarbs / totalNutrition * 100;

        proteinPercent =
            totalProtein / totalNutrition * 100;

        fatPercent =
            totalFat / totalNutrition * 100;
    }

    // ======================================
    // 4. 최근 7일 칼로리 그래프 데이터 생성
    // ======================================

    // 한국 시간 기준 오늘 날짜
    LocalDate calorieToday =
        LocalDate.now(ZoneId.of("Asia/Seoul"));

    // 최근 7일의 시작 날짜
    LocalDate calorieStartDate =
        calorieToday.minusDays(6);

    // 날짜 및 칼로리 데이터를 저장할 배열
    String[] calorieDates = new String[7];
    double[] intakeCalories = new double[7];
    double[] burnedCalories = new double[7];

    // 최근 7일간 날짜 생성
    for (int i = 0; i < 7; i++) {

        calorieDates[i] =
            calorieStartDate.plusDays(i).toString();

        // 해당 날짜의 DB 기록 찾기
        for (HealthStatsDto dto : calorieLists) {

            if (calorieDates[i].equals(dto.getLog_date())) {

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

<%-- 공통 상단 메뉴 --%>
<%@ include file="../top.jsp"%>

<%-- 프로젝트 내부 Chart.js 라이브러리 --%>
<script src="<%= request.getContextPath() %>/js/chart.umd.min.js"></script>



<div class="chart-page">

    <%-- 페이지 제목 --%>

    <h2 class="page-title">나의 건강 통계</h2>

    <p class="chart-description">
        나의 건강 기록과 변화를 한눈에 확인해 보세요.
    </p>

    <%-- ======================================
         1. 체중 변화 꺾은선 그래프
         ====================================== --%>

    <div class="card chart-card">

        <h3 class="chart-title">
            체중 변화 추이
        </h3>

        <p class="chart-description">
            최근 30일간의 체중 변화를 확인해 보세요.
        </p>

        <% if (weightLists.isEmpty()) { %>

            <div class="chart-empty">
                최근 30일간 등록된 체중 기록이 없습니다.
            </div>

        <% } else { %>

            <div class="chart-container">
                <canvas id="weightChart"></canvas>
            </div>

            <p class="chart-record-count">
                조회된 체중 기록 :
                <%= weightLists.size() %>건
            </p>

        <% } %>

    </div>

    <%-- ======================================
         2. 섭취 및 운동 소모 칼로리 비교
         ====================================== --%>

    <div class="card chart-card">

        <h3 class="chart-title">
            섭취 vs 운동 소모 칼로리
        </h3>

        <p class="chart-description">
            최근 7일간의 섭취 칼로리와
            운동 소모 칼로리를 비교해 보세요.
        </p>

        <% if (calorieLists.isEmpty()) { %>

            <div class="chart-empty">
                최근 7일간 등록된 식단 및 운동 기록이 없습니다.
            </div>

        <% } else { %>

            <div class="chart-container">
                <canvas id="calorieChart"></canvas>
            </div>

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

    <%-- ======================================
         3. 최근 7일 영양소 분석
         ====================================== --%>

    <div class="card chart-card">

        <h3 class="chart-title">
            영양소 섭취 비율
        </h3>

        <p class="chart-description">
            최근 7일간 탄수화물, 단백질, 지방의
            섭취량과 비율을 확인하세요.
        </p>

        <% if (nutritionDto == null) { %>

            <div class="chart-empty">
                영양소 통계를 불러오지 못했습니다.
            </div>

        <% } else if (!nutritionDto.isHas_meal()) { %>

            <div class="chart-empty">
                최근 7일간 등록된 식단 기록이 없습니다.
            </div>

        <% } else if (totalNutrition <= 0) { %>

            <div class="chart-empty">
                표시할 영양소 섭취량이 없습니다.
            </div>

        <% } else { %>

            <div class="nutrition-layout">

                <%-- 도넛 차트 영역 --%>

                <div class="nutrition-chart-container">
                    <canvas id="nutritionChart"></canvas>
                </div>

                <%-- 영양소별 상세 수치 --%>

                <div class="nutrition-summary">

                    <%-- 탄수화물 --%>

                    <div class="nutrition-item nutrition-carbs">

                        <span>탄수화물</span>

                        <strong>
                            <%= String.format("%.1f", totalCarbs) %> g
                        </strong>

                        <small>
                            전체 섭취량의
                            <%= String.format("%.1f", carbsPercent) %>%
                        </small>

                    </div>

                    <%-- 단백질 --%>

                    <div class="nutrition-item nutrition-protein">

                        <span>단백질</span>

                        <strong>
                            <%= String.format("%.1f", totalProtein) %> g
                        </strong>

                        <small>
                            전체 섭취량의
                            <%= String.format("%.1f", proteinPercent) %>%
                        </small>

                    </div>

                    <%-- 지방 --%>

                    <div class="nutrition-item nutrition-fat">

                        <span>지방</span>

                        <strong>
                            <%= String.format("%.1f", totalFat) %> g
                        </strong>

                        <small>
                            전체 섭취량의
                            <%= String.format("%.1f", fatPercent) %>%
                        </small>

                    </div>

                </div>

            </div>

            <p class="chart-record-count">
                ※ 영양소 비율은 섭취량(g)을 기준으로 계산됩니다.
            </p>

        <% } %>

    </div>

    <%-- ======================================
         4. 최근 7일 전체 회원 운동 랭킹
         ====================================== --%>

    <div class="card chart-card">

        <h3 class="chart-title">
            🏆 주간 운동 랭킹
        </h3>

        <p class="chart-description">
            최근 7일간 회원별 운동 소모 칼로리를
            기준으로 순위를 확인하세요.
        </p>

        <% if (rankingLists == null) { %>

            <div class="chart-empty">
                운동 랭킹을 불러오지 못했습니다.
            </div>

        <% } else if (rankingLists.isEmpty()) { %>

            <div class="chart-empty">
                최근 7일간 공개된 운동 기록이 없습니다.
            </div>

        <% } else { %>

            <div class="ranking-table-wrapper">

                <table class="ranking-table">

                    <thead>

                        <tr>
                            <th>순위</th>
                            <th>닉네임</th>
                            <th>총 소모 칼로리</th>
                        </tr>

                    </thead>

                    <tbody>

                    <%
                        for (HealthStatsDto rankDto : rankingLists) {

                            int ranking = rankDto.getRanking();

                            // 로그인한 회원의 기록인지 확인
                            boolean isMe =
                                rankDto.getUser_id() == loginUserId;
                    %>

                        <tr class="<%= isMe ? "ranking-me" : "" %>">

                            <%-- 순위 --%>

                            <td>

                                <% if (ranking == 1) { %>

                                    <span class="rank-medal"
                                          title="1위">🥇</span>

                                <% } else if (ranking == 2) { %>

                                    <span class="rank-medal"
                                          title="2위">🥈</span>

                                <% } else if (ranking == 3) { %>

                                    <span class="rank-medal"
                                          title="3위">🥉</span>

                                <% } else { %>

                                    <%= ranking %>위

                                <% } %>

                            </td>

                            <%-- 닉네임 --%>

                            <td>

                                <%= escapeRankingHtml(
                                    rankDto.getNickname()
                                ) %>

                                <% if (isMe) { %>

                                    <span class="ranking-me-label">
                                        나
                                    </span>

                                <% } %>

                            </td>

                            <%-- 총 운동 소모 칼로리 --%>

                            <td>

                                <strong>

                                    <%= String.format(
                                        "%,.1f",
                                        rankDto.getTotal_burned()
                                    ) %>

                                </strong>

                                kcal

                            </td>

                        </tr>

                    <% } %>

                    </tbody>

                </table>

            </div>

            <p class="chart-record-count">
                ※ 건강 리포트를 공개한 정상 회원의 운동 기록만
                랭킹에 반영됩니다.
            </p>

        <% } %>

    </div>

    <%-- ======================================
         5. 하단 이동 버튼
         ====================================== --%>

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
    // 1. 체중 변화 꺾은선 그래프
    // ======================================

    const weightCanvas =
        document.getElementById("weightChart");

    if (weightCanvas && typeof Chart !== "undefined") {

        // X축에 표시할 날짜 배열

        const weightLabels = [

            <% for (int i = 0; i < weightLists.size(); i++) { %>

                "<%= weightLists.get(i).getLog_date() %>"

                <% if (i < weightLists.size() - 1) { %>
                    ,
                <% } %>

            <% } %>

        ];

        // Y축에 표시할 체중 배열

        const weightData = [

            <% for (int i = 0; i < weightLists.size(); i++) { %>

                <%= weightLists.get(i).getWeight() %>

                <% if (i < weightLists.size() - 1) { %>
                    ,
                <% } %>

            <% } %>

        ];

        // Chart.js 꺾은선 그래프 생성

        new Chart(weightCanvas, {

            type: "line",

            data: {

                labels: weightLabels,

                datasets: [{

                    label: "체중 (kg)",

                    data: weightData,

                    borderColor: "#16a34a",

                    backgroundColor:
                        "rgba(22, 163, 74, 0.1)",

                    borderWidth: 2,

                    pointRadius: 4,

                    pointHoverRadius: 6,

                    pointBackgroundColor: "#16a34a",

                    pointBorderColor: "#ffffff",

                    fill: true,

                    tension: 0.3

                }]

            },

            options: {

                responsive: true,

                maintainAspectRatio: false,

                interaction: {

                    mode: "index",

                    intersect: false

                },

                plugins: {

                    legend: {

                        display: true,

                        position: "bottom"

                    }

                },

                scales: {

                    x: {

                        title: {

                            display: true,

                            text: "기록 날짜"

                        },

                        ticks: {

                            autoSkip: true,

                            maxTicksLimit: 10

                        },

                        grid: {

                            display: false

                        }

                    },

                    y: {

                        title: {

                            display: true,

                            text: "체중 (kg)"

                        },

                        beginAtZero: false

                    }

                }

            }

        });

    } else if (weightCanvas) {

        // Chart.js 로드 실패 처리

        weightCanvas.parentElement.textContent =
            "그래프를 불러오지 못했습니다.";

    }


    // ======================================
    // 2. 섭취 및 운동 소모 칼로리 막대 그래프
    // ======================================

    const calorieCanvas =
        document.getElementById("calorieChart");

    if (calorieCanvas && typeof Chart !== "undefined") {

        // X축에 표시할 최근 7일 날짜 배열

        const calorieLabels = [

            <% for (int i = 0; i < 7; i++) { %>

                "<%= calorieDates[i] %>"

                <% if (i < 6) { %>
                    ,
                <% } %>

            <% } %>

        ];

        // 섭취 칼로리 배열

        const intakeData = [

            <% for (int i = 0; i < 7; i++) { %>

                <%= intakeCalories[i] %>

                <% if (i < 6) { %>
                    ,
                <% } %>

            <% } %>

        ];

        // 운동 소모 칼로리 배열

        const burnedData = [

            <% for (int i = 0; i < 7; i++) { %>

                <%= burnedCalories[i] %>

                <% if (i < 6) { %>
                    ,
                <% } %>

            <% } %>

        ];

        // Chart.js 막대 그래프 생성

        new Chart(calorieCanvas, {

            type: "bar",

            data: {

                labels: calorieLabels,

                datasets: [

                    {

                        label: "섭취 칼로리",

                        data: intakeData,

                        backgroundColor:
                            "rgba(22, 163, 74, 0.75)",

                        borderColor: "#16a34a",

                        borderWidth: 1,

                        borderRadius: 5,

                        maxBarThickness: 40

                    },

                    {

                        label: "운동 소모 칼로리",

                        data: burnedData,

                        backgroundColor:
                            "rgba(96, 165, 250, 0.75)",

                        borderColor: "#2563eb",

                        borderWidth: 1,

                        borderRadius: 5,

                        maxBarThickness: 40

                    }

                ]

            },

            options: {

                responsive: true,

                maintainAspectRatio: false,

                interaction: {

                    mode: "index",

                    intersect: false

                },

                plugins: {

                    legend: {

                        display: true,

                        position: "bottom"

                    },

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

                    x: {

                        title: {

                            display: true,

                            text: "기록 날짜"

                        },

                        stacked: false,

                        grid: {

                            display: false

                        }

                    },

                    y: {

                        title: {

                            display: true,

                            text: "칼로리 (kcal)"

                        },

                        beginAtZero: true,

                        stacked: false

                    }

                }

            }

        });

    } else if (calorieCanvas) {

        // Chart.js 로드 실패 처리

        calorieCanvas.parentElement.textContent =
            "그래프를 불러오지 못했습니다.";

    }


    // ======================================
    // 3. 영양소 섭취 비율 도넛 차트
    // ======================================

    (function () {

        const nutritionCanvas =
            document.getElementById("nutritionChart");

        // 표시할 영양소 데이터가 없는 경우

        if (!nutritionCanvas) {

            return;

        }

        // Chart.js 로드 실패 처리

        if (typeof Chart === "undefined") {

            const message =
                document.createElement("p");

            message.className = "chart-empty";

            message.textContent =
                "그래프 라이브러리를 불러오지 못했습니다.";

            nutritionCanvas.replaceWith(message);

            return;

        }

        // 영양소별 섭취량 배열

        const nutritionValues = [

            <%= totalCarbs %>,

            <%= totalProtein %>,

            <%= totalFat %>

        ];

        // Chart.js 도넛 차트 생성

        new Chart(nutritionCanvas, {

            type: "doughnut",

            data: {

                labels: [

                    "탄수화물",

                    "단백질",

                    "지방"

                ],

                datasets: [{

                    data: nutritionValues,

                    backgroundColor: [

                        "#fbbf24",

                        "#22c55e",

                        "#60a5fa"

                    ],

                    borderColor: "#ffffff",

                    borderWidth: 3,

                    hoverOffset: 8

                }]

            },

            options: {

                responsive: true,

                maintainAspectRatio: false,

                // 도넛 차트 중앙의 빈 공간 크기

                cutout: "65%",

                plugins: {

                    legend: {

                        position: "bottom",

                        labels: {

                            padding: 20,

                            usePointStyle: true,

                            font: {

                                size: 13

                            }

                        }

                    },

                    tooltip: {

                        callbacks: {

                            label: function(context) {

                                // 해당 영양소 섭취량

                                const value = context.raw;

                                // 전체 영양소 섭취량 합계

                                const total =
                                    nutritionValues.reduce(
                                        (sum, item) => sum + item,
                                        0
                                    );

                                // 영양소별 비율 계산

                                const percent = total > 0

                                    ? (value / total * 100)
                                        .toFixed(1)

                                    : "0.0";

                                // 마우스를 올렸을 때 표시할 내용

                                return context.label
                                    + ": "
                                    + value.toFixed(1)
                                    + "g ("
                                    + percent
                                    + "%)";

                            }

                        }

                    }

                }

            }

        });

    })();

</script>

<%-- 공통 하단 메뉴 --%>
<%@ include file="../bottom.jsp"%>