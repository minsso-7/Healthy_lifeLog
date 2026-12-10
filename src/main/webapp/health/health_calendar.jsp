<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="health.HealthStatsDto" %>
<%@ page import="health.HealthStatsDao" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.YearMonth" %>
<%@ page import="java.time.ZoneId" %>

<%
    Integer loginUserId =
        (Integer) session.getAttribute("userId");

    // 로그인 여부 확인
    if (loginUserId == null) {

        response.sendRedirect(
            request.getContextPath() + "/user/login.jsp"
        );

        return;
    }


    LocalDate today =
        LocalDate.now(ZoneId.of("Asia/Seoul"));

    int year = today.getYear();
    int month = today.getMonthValue();


   
    try {

        if (request.getParameter("year") != null
            && request.getParameter("month") != null) {

            year = Integer.parseInt(
                request.getParameter("year")
            );

            month = Integer.parseInt(
                request.getParameter("month")
            );

            // 연도와 월 유효성 검사
            if (year < 1900 || year > 9999
                || month < 1 || month > 12) {

                throw new IllegalArgumentException();
            }
        }

    } catch (Exception e) {

        // 잘못된 값이면 현재 연월 사용
        year = today.getYear();
        month = today.getMonthValue();
    }


    YearMonth currentMonth =YearMonth.of(year, month);


    YearMonth prevMonth = currentMonth.minusMonths(1);

    YearMonth nextMonth =currentMonth.plusMonths(1);


   
    LocalDate firstDate = currentMonth.atDay(1);


    int startDay = firstDate.getDayOfWeek().getValue() % 7;



    int lastDay = currentMonth.lengthOfMonth();


    
    int rowCount = (startDay + lastDay + 6) / 7;


   
    HealthStatsDao dao = new HealthStatsDao();

    ArrayList<HealthStatsDto> lists =
        dao.getMonthlyStats(
            loginUserId, year, month
        );
%>

<%@ include file="../top.jsp" %>

<style>

    .health-calendar {
        width: 100%;
        table-layout: fixed;
        border-collapse: collapse;
        margin-top: 20px;
    }

    .health-calendar th {
        padding: 12px 0;
        background-color: #f5f7fa;
        border: 1px solid #e5e7eb;
        text-align: center;
    }

    .health-calendar td {
        height: 90px;
        border: 1px solid #e5e7eb;
        vertical-align: top;
    }

    .calendar-day {
        display: block;
        min-height: 90px;
        padding: 10px;
        box-sizing: border-box;
        color: #333;
        text-decoration: none;
    }

    .calendar-day:hover {
        background-color: #f0fdf4;
    }

    .calendar-empty {
        background-color: #f9fafb;
    }

    .calendar-today {
        background-color: #dcfce7;
    }

    .calendar-sunday {
        color: #dc2626;
    }

    .calendar-saturday {
        color: #2563eb;
    }

    .calendar-navigation {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin: 20px 0;
    }

    .calendar-dots {
        display: flex;
        gap: 5px;
        margin-top: 10px;
    }

    .calendar-dot {
        display: inline-block;
        width: 9px;
        height: 9px;
        border-radius: 50%;
    }

    .health-dot {
        background-color: #16a34a;
    }

    .meal-dot {
        background-color: #d97706;
    }

    .exercise-dot {
        background-color: #2563eb;
    }

    .calendar-legend {
        display: flex;
        justify-content: center;
        gap: 20px;
        margin-top: 20px;
        flex-wrap: wrap;
    }

</style>

<div class="card">

    <h2 class="page-title">
        나의 건강 캘린더
    </h2>

    <a href="health_chart.jsp"
       class="btn btn-primary">
        📊 건강 통계 보기
    </a>

</div>
    <!-- 이전 달 / 현재 연월 / 다음 달 -->
    <div class="calendar-navigation">

        <% if (prevMonth.getYear() >= 1900) { %>

            <a class="btn btn-outline"
               href="health_calendar.jsp?year=<%=prevMonth.getYear()%>&month=<%=prevMonth.getMonthValue()%>">

                이전 달

            </a>

        <% } else { %>

            <span></span>

        <% } %>


        <h3>
            <%=year%>년 <%=month%>월
        </h3>


        <% if (nextMonth.getYear() <= 9999) { %>

            <a class="btn btn-outline"
               href="health_calendar.jsp?year=<%=nextMonth.getYear()%>&month=<%=nextMonth.getMonthValue()%>">

                다음 달

            </a>

        <% } else { %>

            <span></span>

        <% } %>

    </div>


    <!-- 현재 달로 이동 -->
    <a href="health_calendar.jsp"
       class="btn btn-outline">

        이번 달

    </a>


    <!-- 달력 출력 -->
    <table class="health-calendar">

        <thead>
            <tr>
                <th class="calendar-sunday">일</th>
                <th>월</th>
                <th>화</th>
                <th>수</th>
                <th>목</th>
                <th>금</th>
                <th class="calendar-saturday">토</th>
            </tr>
        </thead>

        <tbody>

        <%
            
            int day = 1;

            for (int i = 0; i < rowCount; i++) {
        %>

            <tr>

            <%
                
                for (int j = 0; j < 7; j++) {

                    // 첫 주의 빈칸 또는 마지막 날짜 이후
                    if ((i == 0 && j < startDay)
                        || day > lastDay) {
            %>

                        <td class="calendar-empty"></td>

            <%
                    } else {

                        // 현재 출력할 날짜
                        LocalDate date =
                            currentMonth.atDay(day);

                        String dateStr =
                            date.toString();


                        // 해당 날짜의 기록 여부
                        boolean hasHealth = false;
                        boolean hasMeal = false;
                        boolean hasExercise = false;


                        // 월간 기록 리스트에서 날짜 검색
                        for (HealthStatsDto dto : lists) {

                            if (dateStr.equals(
                                dto.getLog_date())) {

                                hasHealth =
                                    dto.isHas_health();

                                hasMeal =
                                    dto.isHas_meal();

                                hasExercise =
                                    dto.isHas_exercise();

                                break;
                            }
                        }


                        // 오늘 날짜 CSS 설정
                        String todayClass = "";

                        if (date.equals(today)) {
                            todayClass = "calendar-today";
                        }


                        // 일요일, 토요일 글자색 설정
                        String dayClass = "";

                        if (j == 0) {
                            dayClass = "calendar-sunday";
                        } else if (j == 6) {
                            dayClass = "calendar-saturday";
                        }
            %>

                    <td class="<%=todayClass%>">

                        <!-- 날짜 클릭 시 상세 페이지 이동 -->
                        <a class="calendar-day"
                           href="health_detail.jsp?log_date=<%=dateStr%>">

                            <span class="<%=dayClass%>">
                                <%=day%>
                            </span>

                            <div class="calendar-dots">

                                <% if (hasHealth) { %>

                                    <span
                                        class="calendar-dot health-dot"
                                        title="건강 기록">
                                    </span>

                                <% } %>

                                <% if (hasMeal) { %>

                                    <span
                                        class="calendar-dot meal-dot"
                                        title="식단 기록">
                                    </span>

                                <% } %>

                                <% if (hasExercise) { %>

                                    <span
                                        class="calendar-dot exercise-dot"
                                        title="운동 기록">
                                    </span>

                                <% } %>

                            </div>

                        </a>

                    </td>

            <%
                        // 다음 날짜로 이동
                        day++;
                    }
                }
            %>

            </tr>

        <%
            }
        %>

        </tbody>

    </table>


    <!-- 기록 종류 안내 -->
    <div class="calendar-legend">

        <span>
            <span class="calendar-dot health-dot"></span>
            건강 기록
        </span>

        <span>
            <span class="calendar-dot meal-dot"></span>
            식단 기록
        </span>

        <span>
            <span class="calendar-dot exercise-dot"></span>
            운동 기록
        </span>

    </div>


    <div style="margin-top: 20px;">

        <a href="health_list.jsp"
           class="btn btn-outline">

            건강 기록 목록

        </a>

    </div>

</div>

<%@ include file="../bottom.jsp" %>