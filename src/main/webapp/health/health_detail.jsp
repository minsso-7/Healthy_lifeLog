<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="health.HealthStatsDto" %>
<%@ page import="health.HealthStatsDao" %>
<%@ page import="java.time.LocalDate" %>

<%!
    // HTML 특수문자 처리
    private String escapeHtml(String str) {

        if (str == null) {
            return "";
        }

        return str.replace("&", "&amp;")
                  .replace("<", "&lt;")
                  .replace(">", "&gt;")
                  .replace("\"", "&quot;")
                  .replace("'", "&#39;");
    }
%>

<%
    // 로그인 회원 확인
    Integer loginUserId =
        (Integer) session.getAttribute("userId");

    if (loginUserId == null) {

        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );

        return;
    }


    // 캘린더에서 선택한 날짜 가져오기
    String log_date =
        request.getParameter("log_date");

    LocalDate selectedDate = null;


    // 날짜 유효성 검사
    try {

        selectedDate = LocalDate.parse(log_date);

        if (selectedDate.getYear() < 1900
            || selectedDate.getYear() > 9999) {

            throw new IllegalArgumentException();
        }

        log_date = selectedDate.toString();

    } catch (Exception e) {

        response.sendRedirect("health_calendar.jsp");

        return;
    }


    // 날짜별 상세 기록 조회
    HealthStatsDao dao = new HealthStatsDao();

    HealthStatsDto dto =
        dao.getDailyStats(loginUserId, log_date);


    // 캘린더 복귀 시 사용할 연월
    int year = selectedDate.getYear();
    int month = selectedDate.getMonthValue();

%>

<%@ include file="../top.jsp" %>

<style>

    .stats-section {
        margin-top: 25px;
        padding-top: 20px;
        border-top: 1px solid #e5e7eb;
    }

    .stats-grid {
        display: grid;
        grid-template-columns:
            repeat(auto-fit, minmax(130px, 1fr));
        gap: 15px;
        margin-top: 15px;
    }

    .stats-item {
        padding: 20px;
        border-radius: 8px;
        background-color: #f5f7fa;
    }

    .stats-label {
        font-size: 14px;
        color: #6b7280;
        margin-bottom: 8px;
    }

    .stats-value {
        font-size: 23px;
        font-weight: bold;
        color: #1f2937;
    }

    .health-stats {
        background-color: #f0fdf4;
    }

    .meal-stats {
        background-color: #fffbeb;
    }

    .exercise-stats {
        background-color: #eff6ff;
    }

    .stats-memo {
        padding: 15px;
        margin-top: 15px;
        border-radius: 8px;
        background-color: #f5f7fa;
        white-space: pre-wrap;
        overflow-wrap: anywhere;
    }

    .stats-empty {
        padding: 25px;
        margin-top: 15px;
        text-align: center;
        background-color: #f9fafb;
        color: #6b7280;
        border-radius: 8px;
    }

</style>


<div class="card">

    <h2 class="page-title">

        <%=year%>년
        <%=month%>월
        <%=selectedDate.getDayOfMonth()%>일 건강 기록

    </h2>

    <p>
        하루의 건강, 식단, 운동 기록을 확인하세요.
    </p>


    <% if (dto == null) { %>

        <div class="stats-empty">

            기록을 조회하지 못했습니다.
            잠시 후 다시 시도해 주세요.

        </div>

    <% } else { %>



        <div class="stats-section">

            <h3 style="color: #16a34a;">
                🩺 일일 건강 기록
            </h3>

            <% if (dto.isHas_health()) { %>

                <div class="stats-grid">

                    <div class="stats-item health-stats">

                        <div class="stats-label">
                            체중
                        </div>

                        <div class="stats-value">

                            <% if (dto.getWeight() != null) { %>

                                <%=String.format("%.1f",
                                    dto.getWeight())%> kg

                            <% } else { %>

                                미기록

                            <% } %>

                        </div>

                    </div>


                   
                    <div class="stats-item health-stats">

                        <div class="stats-label">
                            수분 섭취
                        </div>

                        <div class="stats-value">
                            <%=dto.getWater_ml()%> ml
                        </div>

                    </div>


                    <div class="stats-item health-stats">

                        <div class="stats-label">
                            수면 시간
                        </div>

                        <div class="stats-value">

                            <%=String.format("%.1f",
                                dto.getSleep_hours())%> 시간

                        </div>

                    </div>


              
                    <div class="stats-item health-stats">

                        <div class="stats-label">
                            컨디션
                        </div>

                        <div class="stats-value">
                            <%=dto.getCondition_score()%> / 5
                        </div>

                    </div>

                </div>


                <!-- 메모 -->
                <div class="stats-memo"><strong>오늘의 메모</strong>
<%=dto.getMemo() == null
    || dto.getMemo().trim().isEmpty()
    ? "작성된 메모가 없습니다."
    : escapeHtml(dto.getMemo())%></div>

            <% } else { %>

                <div class="stats-empty">

                    등록된 건강 기록이 없습니다.

                </div>

            <% } %>

        </div>


       

        <div class="stats-section">

            <h3 style="color: #d97706;">
                🥗 식단 기록
            </h3>

            <% if (dto.isHas_meal()) { %>

                
                <div class="stats-item meal-stats"
                     style="margin-top: 15px;">

                    <div class="stats-label">
                        총 섭취 칼로리
                    </div>

                    <div class="stats-value">

                        <%=String.format("%.1f",
                            dto.getTotal_kcal())%> kcal

                    </div>

                </div>


                <div class="stats-grid">

                 
                    <div class="stats-item">

                        <div class="stats-label">
                            탄수화물
                        </div>

                        <div class="stats-value">

                            <%=String.format("%.1f",
                                dto.getTotal_carbs())%> g

                        </div>

                    </div>


                    <div class="stats-item">

                        <div class="stats-label">
                            단백질
                        </div>

                        <div class="stats-value">

                            <%=String.format("%.1f",
                                dto.getTotal_protein())%> g

                        </div>

                    </div>


          
                    <div class="stats-item">

                        <div class="stats-label">
                            지방
                        </div>

                        <div class="stats-value">

                            <%=String.format("%.1f",
                                dto.getTotal_fat())%> g

                        </div>

                    </div>

                </div>

            <% } else { %>

                <div class="stats-empty">

                    등록된 식단 기록이 없습니다.

                </div>

            <% } %>

        </div>


      

        <div class="stats-section">

            <h3 style="color: #2563eb;">
                🏃 운동 기록
            </h3>

            <% if (dto.isHas_exercise()) { %>

                <div class="stats-grid">

                    <!-- 총 운동 시간 -->
                    <div class="stats-item exercise-stats">

                        <div class="stats-label">
                            총 운동 시간
                        </div>

                        <div class="stats-value">

                            <%=dto.getTotal_min()%> 분

                        </div>

                    </div>


                    <!-- 총 소모 칼로리 -->
                    <div class="stats-item exercise-stats">

                        <div class="stats-label">
                            총 소모 칼로리
                        </div>

                        <div class="stats-value">

                            <%=String.format("%.1f",
                                dto.getTotal_burned())%> kcal

                        </div>

                    </div>

                </div>

            <% } else { %>

                <div class="stats-empty">

                    등록된 운동 기록이 없습니다.

                </div>

            <% } %>

        </div>

    <% } %>


    <!-- 캘린더로 돌아가기 -->
    <div style="margin-top: 30px;">

        <a class="btn btn-primary"
           href="health_calendar.jsp?year=<%=year%>&month=<%=month%>">

            캘린더로 돌아가기

        </a>

    </div>

</div>

<%@ include file="../bottom.jsp" %>