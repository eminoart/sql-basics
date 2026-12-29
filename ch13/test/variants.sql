SET NAMES utf8mb4;
-- 본문 밖 변형 풀이: 자주 하는 다른 실수와 오류를 채점기로 확인합니다.
-- ch13.sql과 같은 주석 형식('-- 채점:', '-- 예측 / 실제').

-- ■ 문제 13-1
USE game;

-- 동률 기준 없이 날짜 글자로만 정렬. 같은 날짜 안의 순서는
-- 약속이 없어 실행 계획에 따라 통과도 '정렬'도 나온다(검증 때
-- 기본 계획은 통과, 조인 순서를 바꾸면 정렬). 그래서 판정은
-- 자동 확인에 넣지 않고 행 수만 본다.
-- 채점 안 함(순서 미정)
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       DATE_FORMAT(MAX(l.login_at), '%Y-%m-%d') AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY last_login_date DESC;

-- 동률 기준의 방향이 명세와 반대(번호 큰 순). 순서가 끝까지
-- 정해지므로 늘 같은 판정
-- 채점: 틀렸습니다 (정렬)
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       DATE_FORMAT(MAX(l.login_at), '%Y-%m-%d') AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY last_login_date DESC, p.player_id DESC;

-- 정렬 기준 열이 출력한 값과 다름: 날짜가 아니라 시각 순.
-- 같은 날짜 안의 순서가 player_id 순이 아니게 됨
-- 채점: 틀렸습니다 (정렬)
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       DATE_FORMAT(MAX(l.login_at), '%Y-%m-%d') AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY MAX(l.login_at) DESC;

-- 형식 문자 %M은 달 이름(November)
-- 채점: 틀렸습니다 (값)
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       DATE_FORMAT(MAX(l.login_at), '%Y-%M-%d') AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY last_login_date DESC, p.player_id;

-- DATE()로 날짜만 꺼내도 같은 모양
-- 채점: 통과
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       DATE(MAX(l.login_at)) AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY last_login_date DESC, p.player_id;

-- 별칭을 빠뜨림: 열 이름이 식 그대로
-- 채점: 틀렸습니다 (열 이름·순서)
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       DATE(MAX(l.login_at))
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY DATE(MAX(l.login_at)) DESC, p.player_id;

-- Oracle 함수를 MySQL에서
-- 채점: 틀렸습니다 (실행 오류)
-- 예측: 15행 / 결과: 오류 1305
SELECT p.player_id,
       p.nickname,
       TO_CHAR(MAX(l.login_at), 'YYYY-MM-DD') AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY last_login_date DESC, p.player_id;

-- ■ 문제 13-2
USE shop;

-- 출력 명세 대신 모든 열
-- 채점: 틀렸습니다 (열 이름·순서)
-- 예측: 7행 / 실제: 7행
SELECT *
FROM orders
WHERE order_date = '2026-11-30'
  AND status = '완료'
ORDER BY total_amount DESC, order_id;

-- 정렬 방향을 빠뜨림(오름차순이 기본)
-- 채점: 틀렸습니다 (정렬)
-- 예측: 7행 / 실제: 7행
SELECT order_id, customer_id, pay_method, total_amount
FROM orders
WHERE order_date = '2026-11-30'
  AND status = '완료'
ORDER BY total_amount, order_id;

-- Oracle의 상위 N행 문법을 MySQL에서
-- 채점: 틀렸습니다 (실행 오류)
-- 예측: 7행 / 결과: 오류 1064
SELECT order_id, customer_id, pay_method, total_amount
FROM orders
WHERE order_date = '2026-11-30'
  AND status = '완료'
ORDER BY total_amount DESC, order_id
FETCH FIRST 7 ROWS ONLY;

-- ■ 문제 13-3
USE bank;

-- 반올림 대신 버림(TRUNCATE)
-- 채점: 틀렸습니다 (값)
-- 예측: 3행 / 실제: 3행
SELECT product_type,
       COUNT(*) AS account_count,
       MAX(balance) AS max_balance,
       TRUNCATE(AVG(balance), 0) AS avg_balance
FROM accounts
WHERE closed_date IS NULL
GROUP BY product_type
ORDER BY account_count DESC;

-- 반올림을 빠뜨림: AVG는 소수 넷째 자리까지
-- 채점: 틀렸습니다 (값)
-- 예측: 3행 / 실제: 3행
SELECT product_type,
       COUNT(*) AS account_count,
       MAX(balance) AS max_balance,
       AVG(balance) AS avg_balance
FROM accounts
WHERE closed_date IS NULL
GROUP BY product_type
ORDER BY account_count DESC;

-- ■ 문제 13-4
USE shop;

-- 고객 번호를 고르면서 이름으로 묶음(ONLY_FULL_GROUP_BY)
-- 채점: 틀렸습니다 (실행 오류)
-- 예측: 7행 / 결과: 오류 1055
SELECT c.customer_id,
       c.name,
       SUM(o.total_amount) AS total_sales
FROM customers c
INNER JOIN orders o ON o.customer_id = c.customer_id
WHERE c.city = '경기'
  AND o.status = '완료'
  AND o.order_date >= '2026-11-01'
  AND o.order_date < '2026-12-01'
GROUP BY c.name
HAVING SUM(o.total_amount) >= 200000
ORDER BY total_sales DESC, c.name;

-- 11월 끝을 BETWEEN 날짜로(order_date가 DATE라 이 열에선 같음)
-- 채점: 통과
-- 예측: 7행 / 실제: 7행
SELECT c.name,
       COUNT(*) AS order_count,
       SUM(o.total_amount) AS total_sales
FROM customers c
INNER JOIN orders o ON o.customer_id = c.customer_id
WHERE c.city = '경기'
  AND o.status = '완료'
  AND o.order_date BETWEEN '2026-11-01' AND '2026-11-30'
GROUP BY c.customer_id, c.name
HAVING SUM(o.total_amount) >= 200000
ORDER BY total_sales DESC, c.name;

-- ■ 문제 13-5
USE civic;

-- 빈 문자열만 바꾸고 NULL은 그대로
-- 채점: 틀렸습니다 (값)
-- 예측: 12행 / 실제: 12행
SELECT complaint_id,
       DATE_FORMAT(received_at, '%Y-%m-%d') AS received_date,
       status,
       CASE
         WHEN processed_date = '' THEN '미처리'
         ELSE processed_date
       END AS processed_date
FROM complaints
WHERE type_id = 1
  AND channel = '앱'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
ORDER BY complaint_id;

-- 접수일을 시각 그대로
-- 채점: 틀렸습니다 (값)
-- 예측: 12행 / 실제: 12행
SELECT complaint_id,
       received_at AS received_date,
       status,
       IFNULL(NULLIF(processed_date, ''), '미처리')
         AS processed_date
FROM complaints
WHERE type_id = 1
  AND channel = '앱'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
ORDER BY complaint_id;

-- DATETIME 열에 BETWEEN 끝 날짜: 11월 30일 00:00:00 뒤 접수가
-- 빠지는 조건. 이 데이터엔 11월 29~30일 앱 도로 민원이 없어 통과
-- 채점: 통과
-- 예측: 12행 / 실제: 12행
SELECT complaint_id,
       DATE_FORMAT(received_at, '%Y-%m-%d') AS received_date,
       status,
       IFNULL(NULLIF(processed_date, ''), '미처리')
         AS processed_date
FROM complaints
WHERE type_id = 1
  AND channel = '앱'
  AND received_at BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY complaint_id;

-- ■ 문제 13-6
USE game;

-- GROUP BY로 한 사람 한 행
-- 채점: 통과
-- 예측: 8행 / 실제: 8행
SELECT p.player_id, p.nickname
FROM players p
INNER JOIN purchases pu ON pu.player_id = p.player_id
INNER JOIN items i ON i.item_id = pu.item_id
WHERE p.platform = 'PC'
  AND i.category = '장식'
  AND pu.status = '완료'
GROUP BY p.player_id, p.nickname
ORDER BY p.player_id;

-- 결제 상태 조건을 빠뜨림. 이 데이터엔 장식을 환불만 한 PC
-- 플레이어가 없어 통과(채점 데이터가 다르면 틀릴 수 있음)
-- 채점: 통과
-- 예측: 8행 / 실제: 8행
SELECT DISTINCT p.player_id, p.nickname
FROM players p
INNER JOIN purchases pu ON pu.player_id = p.player_id
INNER JOIN items i ON i.item_id = pu.item_id
WHERE p.platform = 'PC'
  AND i.category = '장식'
ORDER BY p.player_id;
