<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@include file="top.jsp"%>

<% if (userId == null) { %>

    <!-- 1. 비로그인 상태 화면 -->
    <section class="hero-box">

        <span class="hero-badge">Healthy_lifeLog</span>

        <h1>매일의 작은 기록이<br>건강한 내일을 만듭니다</h1>

        <p>체중·수면 등 일일 건강 지표부터 식단 칼로리, 운동 루틴까지 한곳에서 체계적으로 관리해 보세요.</p>

        <div class="hero-btn-group">

            <a href="<%= ctx %>/user/signup.jsp" class="hero-btn primary">무료로 시작하기</a>

            <a href="<%= ctx %>/user/login.jsp" class="hero-btn outline">로그인</a>

        </div>

    </section>


    <section class="home-section">

        <h2 class="home-section-title">주요 서비스 안내</h2>

        <div class="feature-grid">

            <!-- 1. 일일 건강 -->
            <a href="<%= ctx %>/health/health_list.jsp" class="feature-card">

                <div class="card-icon">🩺</div>

                <h3>일일 건강</h3>

                <p>매일의 체중, 수면 시간, 컨디션을 기록하고 변화 추이를 확인합니다.</p>

            </a>


            <!-- 2. 식단 기록 -->
            <a href="<%= ctx %>/diet/diet_list.jsp" class="feature-card">

                <div class="card-icon">🥗</div>

                <h3>식단 기록</h3>

                <p>아침·점심·저녁별 섭취 음식과 총 칼로리를 간편하게 계산합니다.</p>

            </a>


            <!-- 3. 운동 기록 -->
            <a href="<%= ctx %>/exercise/exercise_list.jsp" class="feature-card">

                <div class="card-icon">🏃</div>

                <h3>운동 기록</h3>

                <p>오늘 수행한 운동 종목과 시간, 소모 칼로리를 꼼꼼하게 남깁니다.</p>

            </a>


            <!-- 4. 사용자 통계 추가 -->
            <a href="<%= ctx %>/health/health_calendar.jsp" class="feature-card">

                <div class="card-icon">📊</div>

                <h3>사용자 통계</h3>

                <p>건강 캘린더와 날짜별 기록을 통해 나의 건강 변화를 한눈에 확인합니다.</p>

            </a>


            <!-- 5. 커뮤니티 -->
            <a href="<%= ctx %>/board/post_list.jsp" class="feature-card">

                <div class="card-icon">💬</div>

                <h3>커뮤니티</h3>

                <p>건강 목표를 공유하고 식단·운동 팁을 다른 사용자들과 나눕니다.</p>

            </a>

        </div>

    </section>


<% } else { %>


    <!-- 2. 로그인 상태 화면 -->
    <section class="dashboard-box">

        <div class="welcome-info">

            <div class="role-badge-wrap">

                <% if ("ADMIN".equals(role)) { %>

                    <span class="role-badge admin">ADMIN</span>

                <% } else if ("COACH".equals(role)) { %>

                    <span class="role-badge coach">COACH</span>

                <% } else { %>

                    <span class="role-badge user">MEMBER</span>

                <% } %>

            </div>

            <h1>안녕하세요, <strong><%= nickname %></strong>님!</h1>

            <p>오늘의 건강 데이터와 식단·운동 기록을 업데이트해 보세요.</p>

        </div>


        <div class="dashboard-actions">

            <a href="<%= ctx %>/admin/noti_list.jsp" class="hero-btn outline">알림 확인</a>

            <a href="<%= ctx %>/user/mypage.jsp" class="hero-btn primary">마이페이지</a>

            <% if ("ADMIN".equals(role)) { %>

                <a href="<%= ctx %>/admin/admin_main.jsp" class="hero-btn dark">관리자 홈</a>

            <% } %>

        </div>

    </section>


    <section class="home-section">

        <h2 class="home-section-title">오늘의 라이프로그 바로가기</h2>

        <div class="feature-grid">


            <!-- 1. 일일 건강 체크 -->
            <a href="<%= ctx %>/health/health_list.jsp" class="feature-card">

                <div class="card-top">

                    <span class="card-icon">🩺</span>

                    <span class="card-arrow">기록하기 →</span>

                </div>

                <h3>일일 건강 체크</h3>

                <p>오늘의 체중과 컨디션 로그를 입력하고 목표 달성률을 확인하세요.</p>

            </a>


            <!-- 2. 오늘의 식단 -->
            <a href="<%= ctx %>/diet/diet_list.jsp" class="feature-card">

                <div class="card-top">

                    <span class="card-icon">🥗</span>

                    <span class="card-arrow">기록하기 →</span>

                </div>

                <h3>오늘의 식단</h3>

                <p>오늘 먹은 식단을 등록하고 섭취 칼로리 현황을 관리하세요.</p>

            </a>


            <!-- 3. 오늘의 운동 -->
            <a href="<%= ctx %>/exercise/exercise_list.jsp" class="feature-card">

                <div class="card-top">

                    <span class="card-icon">🏃</span>

                    <span class="card-arrow">기록하기 →</span>

                </div>

                <h3>오늘의 운동</h3>

                <p>진행한 운동 루틴과 소요 시간을 기록해 활동량을 채워보세요.</p>

            </a>


            <!-- 4. 사용자 통계 추가 -->
            <a href="<%= ctx %>/health/health_calendar.jsp" class="feature-card">

                <div class="card-top">

                    <span class="card-icon">📊</span>

                    <span class="card-arrow">이동하기 →</span>

                </div>

                <h3>사용자 통계</h3>

                <p>건강 캘린더와 날짜별 기록을 통해 나의 건강 변화를 확인해 보세요.</p>

            </a>


            <!-- 5. 커뮤니티 -->
            <a href="<%= ctx %>/board/post_list.jsp" class="feature-card">

                <div class="card-top">

                    <span class="card-icon">💬</span>

                    <span class="card-arrow">이동하기 →</span>

                </div>

                <h3>커뮤니티</h3>

                <p>다른 회원들의 건강 노하우와 최신 게시글을 확인해 보세요.</p>

            </a>

        </div>

    </section>

<% } %>

<%@include file="bottom.jsp"%>