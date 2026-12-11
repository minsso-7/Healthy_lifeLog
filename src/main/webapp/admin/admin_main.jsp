<%@page import="java.util.Map"%>
<%@page import="java.util.LinkedHashMap"%>
<%@page import="admin.AdminDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/admin/admin_check.jsp" %>
<%!
	// 차트에 넘길 이름 목록. JS 배열 글자로 만들기. 따옴표, 태그 깨짐 방지.
	String toJsLabels(LinkedHashMap<String, Integer> map, boolean shortDate) {
		StringBuilder sb = new StringBuilder("[");
		for(String key : map.keySet()) {
			if(sb.length() > 1) {
				sb.append(",");
			}
			String label = shortDate ? key.substring(5).replace("-", ".") : key; // 2026-12-10 -> 12.10
			label = label.replace("\\", "\\\\").replace("'", "\\'").replace("<", "\\u003c").replace(">", "\\u003e");
			sb.append("'").append(label).append("'");
		}
		return sb.append("]").toString();
	}

	// 차트에 넘길 숫자 목록. 예) [3,0,5]
	String toJsValues(LinkedHashMap<String, Integer> map) {
		StringBuilder sb = new StringBuilder("[");
		for(Map.Entry<String, Integer> e : map.entrySet()) {
			if(sb.length() > 1) {
				sb.append(",");
			}
			sb.append(e.getValue());
		}
		return sb.append("]").toString();
	}
%>
<%
	AdminDAO addao = AdminDAO.getInstance();
	int totalUser   = addao.getTotalUserCount();
	int todayJoin   = addao.getTodayJoinCount();
	int todayVisit  = addao.getTodayVisitorCount();
	int coachWait   = addao.getCoachWaitCount();
	int reportWait  = addao.getReportWaitCount();

	// 차트 데이터
	LinkedHashMap<String, Integer> joinMap   = addao.getDailyJoin(30);    // 최근 30일 가입자. 7일은 화면에서 잘라 쓰기.
	LinkedHashMap<String, Integer> visitMap  = addao.getDailyVisit(30);   // 최근 30일 접속자
	LinkedHashMap<String, Integer> topMap    = addao.getTopExercise(5);   // 인기 운동 TOP 5
	LinkedHashMap<String, Integer> hourMap   = addao.getHourlyVisit(30);  // 최근 30일 시간대별 접속
	LinkedHashMap<String, Integer> memberMap = addao.getMemberComposition(); // 회원 구성
	int reportApproved = addao.getReportCount("APPROVED");
	int reportRejected = addao.getReportCount("REJECTED");
%>
<%@ include file="/top.jsp" %>
<link href="<%= ctx %>/admin/admin.css" rel="stylesheet" type="text/css">

<div class="admin-wrap">
	<%@ include file="/admin/admin_sidebar.jsp" %>

	<section class="admin-content">
		<h2 class="page-title">관리자 대시보드</h2>

		<div class="admin-stats">
			<a href="<%= ctx %>/admin/member_list.jsp" class="admin-stat">
				<span class="label">전체 회원</span>
				<span class="value"><%= totalUser %></span>
			</a>
			<a href="<%= ctx %>/admin/member_list.jsp" class="admin-stat">
				<span class="label">오늘 가입</span>
				<span class="value"><%= todayJoin %></span>
			</a>
			<a href="<%= ctx %>/admin/log_list.jsp" class="admin-stat">
				<span class="label">오늘 접속자</span>
				<span class="value"><%= todayVisit %></span>
			</a>	
			<a href="<%= ctx %>/admin/coach_list.jsp" class="admin-stat <%= coachWait > 0 ? "warn" : "" %>">
				<span class="label">코치 승인 대기</span>
				<span class="value"><%= coachWait %></span>
			</a>
			<a href="<%= ctx %>/admin/report_list.jsp" class="admin-stat <%= reportWait > 0 ? "warn" : "" %>">
				<span class="label">신고 처리 대기</span>
				<span class="value"><%= reportWait %></span>
			</a>
		</div>

		<div class="admin-chart-period">
			<button type="button" class="on" onclick="setDays(7, this)">7일</button>
			<button type="button" onclick="setDays(30, this)">30일</button>
		</div>

		<div class="admin-charts">
			<div class="admin-chart">
				<h3>최근 <span class="chart-days">7</span>일 신규 가입자</h3>
				<canvas id="joinChart"></canvas>
			</div>
			<div class="admin-chart">
				<h3>최근 <span class="chart-days">7</span>일 접속자</h3>
				<canvas id="visitChart"></canvas>
			</div>
			<div class="admin-chart">
				<h3>인기 운동 TOP 5</h3>
<%
	if(topMap.isEmpty()) {
%>
				<p class="admin-chart-empty">아직 운동 기록이 없습니다.</p>
<%
	} else {
%>
				<canvas id="topChart"></canvas>
<%
	}
%>
			</div>
			<div class="admin-chart">
				<h3>시간대별 접속 (최근 30일)</h3>
				<canvas id="hourChart"></canvas>
			</div>
			<div class="admin-chart">
				<h3>회원 구성</h3>
				<canvas id="memberChart"></canvas>
			</div>
			<div class="admin-chart">
				<h3>신고 처리 현황</h3>
<%
	if(reportWait + reportApproved + reportRejected == 0) {
%>
				<p class="admin-chart-empty">아직 신고가 없습니다.</p>
<%
	} else {
%>
				<canvas id="reportChart"></canvas>
<%
	}
%>
			</div>
		</div>
	</section>
</div>

<!-- 차트 크게 보기 팝업 -->
<div id="chartModal" class="chart-modal" onclick="if(event.target == this) closeChart();">
	<div class="chart-modal-box">
		<div class="chart-modal-head">
			<h3 id="chartModalTitle"></h3>
			<button type="button" onclick="closeChart()">닫기</button>
		</div>
		<div class="chart-modal-body">
			<canvas id="chartModalCanvas"></canvas>
		</div>
	</div>
</div>

<script src="<%= ctx %>/js/chart.umd.min.js"></script> <!-- Chart.js 4.6.3. 인터넷 없어도 되게 프로젝트에 넣어 둠. -->
<script type="text/javascript">
	var chartDays = 7;      // 가입자, 접속자 차트 기간
	var chartMakers = {};   // 캔버스 id -> 차트 설정 만드는 함수. 팝업에서 같은 차트 다시 그릴 때 쓰기.
	var bigChart = null;    // 팝업에 떠 있는 차트

	// 숫자 축은 0 부터, 소수점 없이. 차트마다 새로 만들어 쓰기.
	function countAxis() {
		return { beginAtZero: true, ticks: { precision: 0 } };
	}

	// 차트 그리고 설정 함수 저장해 두기.
	function addChart(id, maker) {
		chartMakers[id] = maker;
		return new Chart(document.getElementById(id), maker());
	}

	// Chart.js 파일을 못 불러오면 차트 칸에 안내만 띄우기.
	if(typeof Chart == "undefined") {
		var boxes = document.querySelectorAll(".admin-chart canvas");
		for(var i = 0; i < boxes.length; i++) {
			boxes[i].outerHTML = '<p class="admin-chart-empty">차트를 불러오지 못했습니다. (js/chart.umd.min.js 확인)</p>';
		}
	} else {
		Chart.defaults.font.family = "'Pretendard', 'Malgun Gothic', sans-serif";
		Chart.defaults.plugins.legend.display = false;

		// 30일치 받아 두고 7일 / 30일 버튼에 맞게 뒤에서부터 잘라 쓰기.
		var dayLabels   = <%= toJsLabels(joinMap, true) %>;
		var joinValues  = <%= toJsValues(joinMap) %>;
		var visitValues = <%= toJsValues(visitMap) %>;

		var joinChart = addChart("joinChart", function() {
			return {
				type: "bar",
				data: {
					labels: dayLabels.slice(-chartDays),
					datasets: [{ label: "가입자", data: joinValues.slice(-chartDays), backgroundColor: "#16a34a", borderRadius: 4 }]
				},
				options: { scales: { y: countAxis() } }
			};
		});

		// monotone : 곡선이 실제 값보다 위아래로 튀는 것 방지.
		var visitChart = addChart("visitChart", function() {
			return {
				type: "line",
				data: {
					labels: dayLabels.slice(-chartDays),
					datasets: [{ label: "접속자", data: visitValues.slice(-chartDays), borderColor: "#2563eb",
						backgroundColor: "rgba(37, 99, 235, 0.1)", fill: true, tension: 0.3, cubicInterpolationMode: "monotone" }]
				},
				options: { scales: { y: countAxis() } }
			};
		});

		addChart("hourChart", function() {
			return {
				type: "bar",
				data: {
					labels: <%= toJsLabels(hourMap, false) %>,
					datasets: [{ label: "접속 수", data: <%= toJsValues(hourMap) %>, backgroundColor: "#8b5cf6", borderRadius: 3 }]
				},
				options: { scales: { y: countAxis() } }
			};
		});

		addChart("memberChart", function() {
			return {
				type: "doughnut",
				data: {
					labels: <%= toJsLabels(memberMap, false) %>,
					datasets: [{ data: <%= toJsValues(memberMap) %>,
						backgroundColor: ["#16a34a", "#2563eb", "#111827", "#dc2626"] }]
				},
				options: { plugins: { legend: { display: true, position: "bottom" } } }
			};
		});
<%
	if(!topMap.isEmpty()) {
%>
		addChart("topChart", function() {
			return {
				type: "bar",
				data: {
					labels: <%= toJsLabels(topMap, false) %>,
					datasets: [{ label: "기록 수", data: <%= toJsValues(topMap) %>, backgroundColor: "#f59e0b", borderRadius: 4 }]
				},
				options: { indexAxis: "y", scales: { x: countAxis() } }
			};
		});
<%
	}
	if(reportWait + reportApproved + reportRejected > 0) {
%>
		addChart("reportChart", function() {
			return {
				type: "doughnut",
				data: {
					labels: ["대기", "블라인드", "반려"],
					datasets: [{ data: [<%= reportWait %>, <%= reportApproved %>, <%= reportRejected %>],
						backgroundColor: ["#f59e0b", "#dc2626", "#9ca3af"] }]
				},
				options: { plugins: { legend: { display: true, position: "bottom" } } }
			};
		});
<%
	}
%>

		// 차트 있는 칸만 누르면 크게 보기.
		var chartBoxes = document.querySelectorAll(".admin-chart");
		for(var i = 0; i < chartBoxes.length; i++) {
			var cv = chartBoxes[i].querySelector("canvas");
			if(cv != null) {
				chartBoxes[i].className += " zoomable";
				chartBoxes[i].title = "누르면 크게 보기";
				chartBoxes[i].setAttribute("data-chart", cv.id);
				chartBoxes[i].onclick = function() {
					openChart(this.getAttribute("data-chart"), this.querySelector("h3").textContent);
				};
			}
		}
	}

	// 7일 / 30일 버튼. 가입자, 접속자 차트 기간 바꾸기.
	function setDays(days, btn) {
		if(typeof Chart == "undefined") {
			return;
		}
		chartDays = days;
		joinChart.data.labels = dayLabels.slice(-days);
		joinChart.data.datasets[0].data = joinValues.slice(-days);
		joinChart.update();
		visitChart.data.labels = dayLabels.slice(-days);
		visitChart.data.datasets[0].data = visitValues.slice(-days);
		visitChart.update();

		var spans = document.querySelectorAll(".chart-days");
		for(var i = 0; i < spans.length; i++) {
			spans[i].innerHTML = days;
		}
		var btns = document.querySelectorAll(".admin-chart-period button");
		for(var i = 0; i < btns.length; i++) {
			btns[i].className = (btns[i] == btn) ? "on" : "";
		}
	}

	// 팝업에 같은 차트 크게 다시 그리기. 팝업 높이에 맞게 비율 고정 끄기.
	function openChart(id, title) {
		var config = chartMakers[id]();
		config.options.maintainAspectRatio = false;
		document.getElementById("chartModalTitle").textContent = title;
		document.getElementById("chartModal").className = "chart-modal show";
		if(bigChart != null) {
			bigChart.destroy();
		}
		bigChart = new Chart(document.getElementById("chartModalCanvas"), config);
	}

	function closeChart() {
		document.getElementById("chartModal").className = "chart-modal";
		if(bigChart != null) {
			bigChart.destroy();
			bigChart = null;
		}
	}

	// ESC 로 팝업 닫기.
	document.addEventListener("keydown", function(e) {
		if(e.key == "Escape") {
			closeChart();
		}
	});
</script>

<%@ include file="/bottom.jsp" %>
