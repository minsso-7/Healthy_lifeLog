/* =====================================================================
   개인 맞춤형 건강 및 라이프로그 관리 시스템 - 테이블 수정안 v2
   테이블 11개 / 시퀀스 11개 (초안과 같은 개수) + 뷰 3개 + 함수 1개
*/
-- ===================================================================
-- 0. 초기화 (cascade constraints 로 FK 순서 걱정 없이 삭제)
-- =====================================================================
drop table notifications     cascade constraints;
drop table content_reactions cascade constraints;
drop table comments          cascade constraints;
drop table posts             cascade constraints;
drop table exercise_logs     cascade constraints;
drop table exercise_master   cascade constraints;
drop table meal_logs         cascade constraints;
drop table food_master       cascade constraints;
drop table daily_health_logs cascade constraints;
drop table access_logs       cascade constraints;
drop table users             cascade constraints;

drop sequence users_seq;
drop sequence access_logs_seq;
drop sequence daily_health_logs_seq;
drop sequence food_master_seq;
drop sequence meal_logs_seq;
drop sequence exercise_master_seq;
drop sequence exercise_logs_seq;
drop sequence posts_seq;
drop sequence comments_seq;
drop sequence content_reactions_seq;
drop sequence notifications_seq;


-- =====================================================================
-- 1. 회원 / 인증  (담당: 박동석, 관리자 화면: 김효석)
-- =====================================================================

-- [1] users : 회원 통합 테이블
--     회원 1명당 1행. 로그인 정보, 신체 프로필, 코치 신청 정보를 한 곳에 보관
--     다른 거의 모든 테이블이 user_id 로 이 테이블을 참조함 (부모 테이블)
create table users (
    user_id          number not null primary key,     -- 회원 번호 (PK). users_seq.nextval 로 자동 부여
    email            varchar2(100) not null unique,   -- 로그인 아이디로 쓰는 이메일. unique 라서 중복 가입 불가
    password         varchar2(255) not null,          -- 비밀번호. 암호화하면 길어지므로 255자로 여유 있게
    nickname         varchar2(50)  not null unique,   -- 게시판·랭킹에 보이는 이름. 중복 불가
    birth_date       date not null,                   -- 생년월일. 나이 계산 -> BMR 계산에 사용
    gender           varchar2(1)  not null
                     check (gender in ('M', 'F')),    -- 성별 M=남, F=여. BMR 공식이 성별마다 다름
    role             varchar2(20) default 'USER' not null
                     check (role in ('USER', 'COACH', 'ADMIN')),
                                                      -- 권한. USER=일반, COACH=전문가(매거진·Q&A 답변 작성),
                                                      --       ADMIN=관리자. 페이지 접근 제어 기준
    status           varchar2(20) default 'ACTIVE' not null
                     check (status in ('ACTIVE', 'INACTIVE', 'BANNED', 'WITHDRAWN')),
                                                      -- 계정 상태. ACTIVE=정상, INACTIVE=휴면/비활성,
                                                      --   BANNED=관리자 정지(로그인 차단), WITHDRAWN=탈퇴
                                                      --   탈퇴해도 행을 지우지 않아 같은 이메일 재가입 방지
    height           number(5,2),                     -- 키(cm). 예) 175.50. 가입 후 마이페이지에서 입력
    current_weight   number(5,2),                     -- 현재 체중(kg). 운동 칼로리·BMR 계산 기준
                                                      --   daily_health_logs 에 체중 기록 시 같이 update
    target_weight    number(5,2),                     -- 목표 체중(kg). 목표까지 남은 kg 표시에 사용
    activity_level   number(3,2) default 1.20 not null
                     check (activity_level between 1.20 and 1.90),
                                                      -- 활동지수. 1.2=거의 안 움직임 ~ 1.9=매우 활동적
                                                      --   권장 칼로리 = BMR x 활동지수
    daily_kcal_goal  int,                             -- 하루 권장 섭취 칼로리. 신체 정보 저장 시 계산해서 저장
                                                      --   식단 화면에서 "오늘 남은 칼로리" 계산에 사용
    is_public        int default 1 not null
                     check (is_public in (0, 1)),     -- 건강 리포트 공개 여부. 1=공개, 0=비공개
                                                      --   다른 회원이 내 프로필·차트를 볼 수 있는지 결정
    profile_img      varchar2(500),                   -- 프로필 이미지 파일 경로. 없으면 기본 이미지 표시
    role_req_status  varchar2(20) default 'NONE' not null
                     check (role_req_status in ('NONE', 'WAIT', 'APPROVED', 'REJECTED')),
                                                      -- 코치 승급 신청 상태. NONE=신청 안 함, WAIT=승인 대기,
                                                      --   APPROVED=승인(이때 role 도 COACH 로 변경), REJECTED=반려
    license_info     varchar2(300),                   -- 코치 신청 시 적는 자격증 이름·번호. 관리자가 보고 승인
    remind_time      varchar2(5),                     -- 기록 리마인더 시간. 예) '21:00'. null 이면 리마인더 꺼짐
                                                      --   이 시간이 지나도 그날 건강·식단·운동 기록이 없으면 REMIND 알림
    reg_date         date default sysdate not null    -- 가입일. 관리자 대시보드 "신규 가입자" 통계에 사용
);

-- [2] access_logs : 로그인 로그
--     로그인에 성공할 때마다 1행 insert. 관리자 접속 모니터링과 DAU(일별 접속자 수) 통계용
create table access_logs (
    log_id      number not null primary key,          -- 로그 번호 (PK). access_logs_seq
    user_id     number not null
                references users(user_id) on delete cascade,
                                                      -- 로그인한 회원 (FK). 회원 삭제 시 로그도 같이 삭제
    ip_address  varchar2(45) not null,                -- 접속 IP. request.getRemoteAddr() 값
                                                      --   45자는 IPv6 최대 길이
    login_date  date default sysdate not null         -- 로그인한 날짜·시간. insert 할 때 자동 입력
);


-- =====================================================================
-- 2. 체중 / 습관  (담당: 강다현, 체중 동기화: 박동석)
-- =====================================================================

-- [3] daily_health_logs : 일일 체중 + 습관 체크리스트
--     회원 1명이 하루에 1행만 가짐 (unique). 달력에서 날짜를 누르면 이 행을 보여줌
--     체중 꺾은선 차트의 데이터 출처
create table daily_health_logs (
    health_log_id    number not null primary key,     -- 기록 번호 (PK). daily_health_logs_seq
    user_id          number not null
                     references users(user_id) on delete cascade,
                                                      -- 기록한 회원 (FK)
    log_date         date not null,                   -- 기록 날짜. 시간 없이 to_date('2026-11-26','yyyy-mm-dd') 로 입력
    weight           number(5,2),                     -- 그날 체중(kg). 안 재면 null 가능
    water_ml         int default 0 not null
                     check (water_ml >= 0),           -- 물 섭취량(ml). 예) 1500
    sleep_hours      number(3,1) default 0 not null
                     check (sleep_hours between 0 and 24),
                                                      -- 수면 시간. 예) 7.5
    condition_score  int default 3 not null
                     check (condition_score between 1 and 5),
                                                      -- 컨디션 점수. 1=매우 나쁨 ~ 5=매우 좋음, 기본 3(보통)
    memo             varchar2(500),                   -- 하루 메모. 자유 입력
    unique (user_id, log_date)                        -- 같은 회원이 같은 날짜에 2번 기록 못 하게 막음
                                                      --   (이미 있으면 insert 대신 update)
);


-- =====================================================================
-- 3. 식단  (담당: 장안원)
-- =====================================================================

-- [4] food_master : 음식 영양성분 사전
--     음식 1개당 1행. 공공 API 검색 결과를 여기에 저장(캐싱)해 두고, 다음부터는 DB 에서 바로 검색
--     관리자가 직접 등록·수정·삭제도 가능
create table food_master (
    food_id        number not null primary key,       -- 음식 번호 (PK). food_master_seq
    api_food_code  varchar2(50) unique,               -- 식약처 API 의 식품코드. 이미 있는 코드면 다시 저장 안 함
                                                      --   관리자가 직접 넣은 음식은 null
    food_name      varchar2(100) not null,            -- 음식 이름. 예) 쌀밥, 닭가슴살. 검색 대상(like)
    serving_size   int default 100 not null
                   check (serving_size > 0),          -- 1회 제공량(g). 아래 영양성분이 몇 g 기준인지
    calories       number(7,2) not null,              -- 1회 제공량의 칼로리(kcal)
    carbs          number(6,2) default 0 not null,    -- 탄수화물(g)
    protein        number(6,2) default 0 not null,    -- 단백질(g)
    fat            number(6,2) default 0 not null     -- 지방(g)
);

-- [5] meal_logs : 식단 기록
--     "누가, 언제, 어느 끼니에, 어떤 음식을, 몇 인분" 먹었는지 1행씩 저장
--     칼로리·탄단지는 저장하지 않고 food_master 값 x intake_ratio 로 계산 (뷰 v_daily_meal_sum)
create table meal_logs (
    meal_log_id   number not null primary key,        -- 식단 기록 번호 (PK). meal_logs_seq
    user_id       number not null
                  references users(user_id) on delete cascade,
                                                      -- 먹은 회원 (FK)
    food_id       number not null
                  references food_master(food_id),    -- 먹은 음식 (FK). cascade 가 없어서
                                                      --   기록에 쓰인 음식은 food_master 에서 삭제 불가
    meal_date     date not null,                      -- 먹은 날짜
    meal_type     varchar2(20) not null
                  check (meal_type in ('BREAKFAST', 'LUNCH', 'DINNER', 'SNACK')),
                                                      -- 끼니. 아침 / 점심 / 저녁 / 간식
    intake_ratio  number(4,2) default 1.00 not null
                  check (intake_ratio > 0),           -- 섭취 배율. 1.00=1인분, 0.5=반 인분, 2.00=2인분
    meal_img      varchar2(500),                      -- 식단 인증 사진 파일 경로. 없으면 null
    reg_date      date default sysdate not null       -- 기록을 입력한 시각 (meal_date 와 다를 수 있음)
);


-- =====================================================================
-- 4. 운동  (담당: 강다현)
-- =====================================================================

-- [6] exercise_master : 운동 종목 사전
--     운동 1종목당 1행. 관리자가 관리하고, 회원은 운동 기록 시 여기서 종목을 고름
create table exercise_master (
    exercise_id    number not null primary key,       -- 종목 번호 (PK). exercise_master_seq
    exercise_name  varchar2(100) not null unique,     -- 종목 이름. 예) 걷기, 달리기. 중복 불가
    category       varchar2(30) not null
                   check (category in ('유산소', '근력', '유연성', '기타')),
                                                      -- 운동 분류. 목록 필터·통계 분류에 사용
    met_value      number(4,2) not null
                   check (met_value > 0)              -- MET(운동 강도 계수). 예) 걷기 3.5, 달리기 8.3
                                                      --   소모 칼로리 = MET x 체중(kg) x 운동시간(시간)
);

-- [7] exercise_logs : 운동 기록
--     "누가, 언제, 어떤 운동을, 몇 분" 했는지 1행씩 저장
create table exercise_logs (
    exercise_log_id  number not null primary key,     -- 운동 기록 번호 (PK). exercise_logs_seq
    user_id          number not null
                     references users(user_id) on delete cascade,
                                                      -- 운동한 회원 (FK)
    exercise_id      number not null
                     references exercise_master(exercise_id),
                                                      -- 수행한 운동 종목 (FK). 기록에 쓰인 종목은 삭제 불가
    exercise_date    date not null,                   -- 운동한 날짜
    duration_min     int not null
                     check (duration_min > 0),        -- 운동 시간(분). 예) 30
    burned_calories  number(7,2) not null,            -- 소모 칼로리(kcal). 저장 시점 체중으로 계산해서 저장
                                                      --   나중에 체중이 바뀌어도 과거 기록이 안 바뀌게 하려고 저장
    reg_date         date default sysdate not null    -- 기록을 입력한 시각
);


-- =====================================================================
-- 5. 커뮤니티  (담당: 김민서, 신고 처리: 김효석)
-- =====================================================================

-- [8] posts : 모든 게시판의 글
--     게시판을 테이블로 나누지 않고 category 로 구분 -> 목록·상세·수정 코드를 한 벌로 재사용
create table posts (
    post_id     number not null primary key,          -- 글 번호 (PK). posts_seq
    user_id     number not null
                references users(user_id) on delete cascade,
                                                      -- 작성자 (FK)
    category    varchar2(20) not null
                check (category in ('NOTICE', 'FREE', 'CERT', 'MAGAZINE', 'QNA')),
                                                      -- 게시판 종류. NOTICE=공지(관리자만), FREE=자유,
                                                      --   CERT=식단·운동 인증, MAGAZINE=건강 매거진(코치·관리자만),
                                                      --   QNA=코치 Q&A(답글 가능)
    subject     varchar2(200) not null,               -- 제목
    content     varchar2(4000) not null,              -- 본문. 에디터 사용 시 HTML 태그도 포함되니 길이 주의
    file_path   varchar2(500),                        -- 첨부파일 경로. 없으면 null
    readcount   int default 0 not null,               -- 조회수. 상세보기 할 때마다 +1 (15_Board 방식)
    likecount   int default 0 not null,               -- 좋아요 수. content_reactions 에 LIKE 를 넣고 뺄 때
                                                      --   같은 트랜잭션에서 +1 / -1 (목록에서 매번 count 안 하려고)
    is_blinded  int default 0 not null
                check (is_blinded in (0, 1)),         -- 블라인드 여부. 1=신고 승인으로 숨김 처리됨
    ref         number default 0 not null,            -- [Q&A 전용] 글 묶음 번호. 원글과 그 답글들이 같은 값
    re_step     number default 0 not null,            -- [Q&A 전용] 묶음 안에서의 표시 순서
    re_level    number default 0 not null,            -- [Q&A 전용] 들여쓰기 깊이. 0=원글, 1=답글, 2=답글의 답글
                                                      --   ref/re_step/re_level 은 15_Board 와 동일. 다른 게시판은 0
    reg_date    date default sysdate not null         -- 작성일
);

-- [9] comments : 댓글
--     게시글 1개에 여러 댓글 (1:N). 댓글 작성 시 글 작성자에게 알림 발송
create table comments (
    comment_id  number not null primary key,          -- 댓글 번호 (PK). comments_seq
    post_id     number not null
                references posts(post_id) on delete cascade,
                                                      -- 어느 글의 댓글인지 (FK). 글이 지워지면 댓글도 삭제
    user_id     number not null
                references users(user_id) on delete cascade,
                                                      -- 댓글 작성자 (FK)
    content     varchar2(1000) not null,              -- 댓글 내용
    is_blinded  int default 0 not null
                check (is_blinded in (0, 1)),         -- 블라인드 여부. 1=신고 승인으로 숨김 처리됨
    reg_date    date default sysdate not null         -- 작성일
);

-- [10] content_reactions : 좋아요 + 신고
--      좋아요 1번 = 1행, 신고 1번 = 1행
--      post_id / comment_id 중 하나만 채워서 "무엇에 대한" 반응인지 표시
create table content_reactions (
    reaction_id    number not null primary key,       -- 반응 번호 (PK). content_reactions_seq
    user_id        number not null
                   references users(user_id) on delete cascade,
                                                      -- 좋아요를 누르거나 신고한 회원 (FK)
    reaction_type  varchar2(10) not null
                   check (reaction_type in ('LIKE', 'REPORT')),
                                                      -- 반응 종류. LIKE=좋아요, REPORT=신고
    post_id        number
                   references posts(post_id) on delete cascade,
                                                      -- 대상 게시글 (FK). 게시글에 대한 반응일 때만 채움
    comment_id     number
                   references comments(comment_id) on delete cascade,
                                                      -- 대상 댓글 (FK). 댓글 신고일 때만 채움
    reason         varchar2(300),                     -- 신고 사유. 신고일 때 필수, 좋아요는 null
    status         varchar2(20) default 'WAIT' not null
                   check (status in ('WAIT', 'APPROVED', 'REJECTED')),
                                                      -- [신고 전용] 관리자 처리 상태. WAIT=대기,
                                                      --   APPROVED=승인(대상 글·댓글 is_blinded=1), REJECTED=반려
                                                      --   좋아요는 의미 없이 기본값 WAIT 로 둠
    reg_date       date default sysdate not null,     -- 좋아요·신고한 시각
    -- 게시글/댓글 중 정확히 하나만 채워야 함
    check ((post_id is not null and comment_id is null)
        or (post_id is null and comment_id is not null)),
    -- 좋아요는 게시글에만 가능
    check (reaction_type = 'REPORT' or post_id is not null),
    -- 신고는 사유 필수
    check (reaction_type = 'LIKE' or reason is not null),
    -- 같은 사람이 같은 대상에 좋아요 2번 / 신고 2번 불가
    unique (user_id, reaction_type, post_id, comment_id)
);


-- =====================================================================
-- 6. 알림  (담당: 김효석)
-- =====================================================================

-- [11] notifications : 사용자 알림
--      다른 기능에서 NotificationDAO.insertNoti() 를 호출해 1행씩 쌓임
--      헤더에 "안 읽은 알림 n개" 표시, 클릭하면 target_url 로 이동
create table notifications (
    noti_id     number not null primary key,          -- 알림 번호 (PK). notifications_seq
    user_id     number not null
                references users(user_id) on delete cascade,
                                                      -- 알림을 받는 회원 (FK)
    noti_type   varchar2(30) not null
                check (noti_type in ('COMMENT', 'COACH', 'REPORT', 'REMIND', 'NOTICE')),
                                                      -- 알림 종류. COMMENT=내 글에 댓글, COACH=코치 승인/반려 결과,
                                                      --   REPORT=신고 처리 결과, REMIND=기록 안 한 날 알림,
                                                      --   NOTICE=새 공지사항
    message     varchar2(300) not null,               -- 화면에 보여줄 알림 문구. 예) "OO님이 댓글을 남겼습니다."
    target_url  varchar2(300),                        -- 알림 클릭 시 이동할 주소. 예) content.jsp?post_id=12
    is_read     int default 0 not null
                check (is_read in (0, 1)),            -- 읽음 여부. 0=안 읽음, 1=읽음
    reg_date    date default sysdate not null         -- 알림 생성 시각
);

-- =====================================================================
-- 7. 시퀀스 11개
-- =====================================================================
create sequence users_seq             increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence access_logs_seq       increment by 1 start with 1 minvalue 1 maxvalue 1000000 nocache;
create sequence daily_health_logs_seq increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence food_master_seq       increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence meal_logs_seq         increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence exercise_master_seq   increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence exercise_logs_seq     increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence posts_seq             increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence comments_seq          increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence content_reactions_seq increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;
create sequence notifications_seq     increment by 1 start with 1 minvalue 1 maxvalue 100000  nocache;


-- =====================================================================
-- 8. 뷰 (Chart.js 통계 / 목록용, 테이블 개수에는 포함 안 됨)
-- =====================================================================

-- 일자별 섭취 합계 -> 섭취 vs 소모 막대, 탄단지 도넛 차트
create or replace view v_daily_meal_sum
as
select m.user_id, m.meal_date,
       round(sum(f.calories * m.intake_ratio), 1) as total_kcal,
       round(sum(f.carbs    * m.intake_ratio), 1) as total_carbs,
       round(sum(f.protein  * m.intake_ratio), 1) as total_protein,
       round(sum(f.fat      * m.intake_ratio), 1) as total_fat
from meal_logs m inner join food_master f
on m.food_id = f.food_id
group by m.user_id, m.meal_date;

-- 일자별 운동 합계 -> 섭취 vs 소모 막대 차트
create or replace view v_daily_exercise_sum
as
select user_id, exercise_date,
       sum(duration_min)    as total_min,
       sum(burned_calories) as total_burned
from exercise_logs
group by user_id, exercise_date;

-- 게시글 목록 (작성자 닉네임 포함, 블라인드 글 제외)
create or replace view v_post_list
as
select p.post_id, p.category, p.subject, u.nickname, p.user_id,
       p.readcount, p.likecount, p.ref, p.re_step, p.re_level, p.reg_date
from posts p inner join users u
on p.user_id = u.user_id
where p.is_blinded = 0;


-- =====================================================================
-- 9. PL/SQL 함수 - 기초대사량(BMR), Mifflin-St Jeor 공식
-- =====================================================================
create or replace function fn_bmr(v_weight number, v_height number, v_age number, v_gender varchar2)
    return number is
    result number;
begin
    if v_gender = 'M' then
        result := 10 * v_weight + 6.25 * v_height - 5 * v_age + 5;
    else
        result := 10 * v_weight + 6.25 * v_height - 5 * v_age - 161;
    end if;
    return round(result);
end;
/


-- =====================================================================
-- 10. 시연/테스트용 기본 데이터 (영양성분, MET 값은 시연용 근사치)
--     공공 API 가 안 될 때도 식단 등록·차트 개발을 먼저 할 수 있게 선적재
-- =====================================================================
insert into users (user_id, email, password, nickname, birth_date, gender, role)
values (users_seq.nextval, 'admin@health.com', '1234', '관리자', to_date('1990-01-01', 'yyyy-mm-dd'), 'M', 'ADMIN');

insert into exercise_master values (exercise_master_seq.nextval, '걷기',            '유산소', 3.5);
insert into exercise_master values (exercise_master_seq.nextval, '빠르게 걷기',     '유산소', 4.3);
insert into exercise_master values (exercise_master_seq.nextval, '달리기',          '유산소', 8.3);
insert into exercise_master values (exercise_master_seq.nextval, '자전거',          '유산소', 6.8);
insert into exercise_master values (exercise_master_seq.nextval, '수영',            '유산소', 6.0);
insert into exercise_master values (exercise_master_seq.nextval, '줄넘기',          '유산소', 11.0);
insert into exercise_master values (exercise_master_seq.nextval, '웨이트 트레이닝', '근력',   5.0);
insert into exercise_master values (exercise_master_seq.nextval, '요가',            '유연성', 2.5);

insert into food_master (food_id, food_name, serving_size, calories, carbs, protein, fat)
values (food_master_seq.nextval, '쌀밥', 210, 315, 69.0, 5.7, 0.6);
insert into food_master (food_id, food_name, serving_size, calories, carbs, protein, fat)
values (food_master_seq.nextval, '닭가슴살(삶은 것)', 100, 165, 0, 31.0, 3.6);
insert into food_master (food_id, food_name, serving_size, calories, carbs, protein, fat)
values (food_master_seq.nextval, '삶은 달걀', 50, 77, 0.6, 6.3, 5.3);
insert into food_master (food_id, food_name, serving_size, calories, carbs, protein, fat)
values (food_master_seq.nextval, '바나나', 100, 89, 22.8, 1.1, 0.3);
insert into food_master (food_id, food_name, serving_size, calories, carbs, protein, fat)
values (food_master_seq.nextval, '고구마(찐 것)', 100, 90, 20.7, 2.0, 0.2);

commit;


-- =====================================================================
-- 11. 자주 쓸 쿼리 예시 (실행 확인용)
-- =====================================================================

-- (1) 회원별 BMR / 권장 칼로리  (나이 계산은 수업의 to_char 방식)
select nickname,
       fn_bmr(current_weight, height, to_char(sysdate, 'yyyy') - to_char(birth_date, 'yyyy'), gender) as bmr,
       round(fn_bmr(current_weight, height, to_char(sysdate, 'yyyy') - to_char(birth_date, 'yyyy'), gender) * activity_level) as kcal_goal
from users
where height is not null and current_weight is not null;

-- (2) 게시판 페이징 - 15_Board 3단계 top-N (FREE 게시판 1~10번째 글)
select rank, post_id, subject, nickname, readcount, likecount, reg_date
from (select rownum as rank, post_id, subject, nickname, readcount, likecount, reg_date
      from (select post_id, subject, nickname, readcount, likecount, reg_date
            from v_post_list
            where category = 'FREE'
            order by post_id desc))
where rank between 1 and 10;

-- (3) Q&A 답글 순서 정렬 - 15_Board 와 동일
select post_id, subject, ref, re_step, re_level
from v_post_list
where category = 'QNA'
order by ref desc, re_step asc;

-- (4) Chart.js 꺾은선: 회원 1번의 체중 변화 (최근 30일)
select to_char(log_date, 'yyyy-mm-dd') as 날짜, weight
from daily_health_logs
where user_id = 1 and weight is not null and log_date >= sysdate - 30
order by log_date;

-- (5) Chart.js 막대: 회원 1번의 일자별 섭취 칼로리 / 소모 칼로리 (최근 7일)
select to_char(meal_date, 'yyyy-mm-dd') as 날짜, total_kcal
from v_daily_meal_sum
where user_id = 1 and meal_date >= sysdate - 7
order by meal_date;

select to_char(exercise_date, 'yyyy-mm-dd') as 날짜, total_burned
from v_daily_exercise_sum
where user_id = 1 and exercise_date >= sysdate - 7
order by exercise_date;

-- (6) 최근 7일 운동 소모 칼로리 랭킹 - rank() over
select u.nickname, sum(e.burned_calories) as total_burned,
       rank() over (order by sum(e.burned_calories) desc) as 순위
from exercise_logs e inner join users u
on e.user_id = u.user_id
where e.exercise_date >= sysdate - 7
group by u.nickname;

-- (7) 관리자 대시보드: 일별 접속자 수 (DAU)
select to_char(login_date, 'yyyy-mm-dd') as 날짜, count(distinct user_id) as 접속자수
from access_logs
group by to_char(login_date, 'yyyy-mm-dd')
order by 날짜 desc;

-- (8) 관리자 대시보드: 인기 운동 TOP 5 - rownum top-N
select rownum as 순위, exercise_name, cnt
from (select m.exercise_name, count(*) as cnt
      from exercise_logs e inner join exercise_master m
      on e.exercise_id = m.exercise_id
      group by m.exercise_name
      order by cnt desc)
where rownum <= 5;

-- (9) 관리자: 처리 대기 중인 신고 목록
select r.reaction_id, u.nickname as 신고자, r.post_id, r.comment_id, r.reason, r.reg_date
from content_reactions r inner join users u
on r.user_id = u.user_id
where r.reaction_type = 'REPORT' and r.status = 'WAIT'
order by r.reg_date;
