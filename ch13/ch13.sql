SET NAMES utf8mb4;
-- 13장 완성물: 자체 코테 문제 여섯 개(문제지는 problems.md)
-- 문제마다 행 수 먼저 → 먼저 틀리는 풀이 → 고친 풀이 → 검산
-- '채점'은 이 책의 채점기(test/grade.py)로 매긴 결과입니다.

-- ■ 문제 13-1: 고레벨 플레이어의 마지막 접속일 (String, Date)
USE game;

-- 행 수 먼저: 레벨 20 이상 플레이어 수
-- 예측: 15행 / 실제: 1행 (15)
SELECT COUNT(*) AS player_count
FROM players
WHERE level >= 20;

-- 제출 1: 시각 그대로, 정렬 없음
-- 채점: 틀렸습니다 (값)
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       MAX(l.login_at) AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname;

-- 제출 2: 날짜 형식만 고침, 정렬은 아직 없음
-- 채점: 틀렸습니다 (정렬)
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       DATE_FORMAT(MAX(l.login_at), '%Y-%m-%d') AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname;

-- 제출 3: 명세대로 날짜 최근 순, 같은 날짜면 player_id
-- 채점: 통과
-- 예측: 15행 / 실제: 15행
SELECT p.player_id,
       p.nickname,
       DATE_FORMAT(MAX(l.login_at), '%Y-%m-%d') AS last_login_date
FROM players p
INNER JOIN logins l ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY last_login_date DESC, p.player_id;

-- 검산: 마지막 접속일이 같은 플레이어 수
-- 예측: 2행 / 실제: 2행
SELECT last_login_date,
       COUNT(*) AS player_count
FROM (
    SELECT DATE_FORMAT(MAX(l.login_at), '%Y-%m-%d')
             AS last_login_date
    FROM players p
    INNER JOIN logins l ON l.player_id = p.player_id
    WHERE p.level >= 20
    GROUP BY p.player_id
) last_days
GROUP BY last_login_date
ORDER BY last_login_date DESC;

-- ■ 문제 13-2: 11월 30일 완료 주문 (SELECT)
USE shop;

-- 행 수 먼저
-- 예측: 7행 / 실제: 1행 (7)
SELECT COUNT(*) AS order_count
FROM orders
WHERE order_date = '2026-11-30'
  AND status = '완료';

-- 제출 1: 문제 문장에 나온 순서대로 열을 적음
-- 채점: 틀렸습니다 (열 이름·순서)
-- 예측: 7행 / 실제: 7행
SELECT order_id, total_amount, customer_id, pay_method
FROM orders
WHERE order_date = '2026-11-30'
  AND status = '완료'
ORDER BY total_amount DESC, order_id;

-- 제출 2: 출력 명세의 열 순서대로
-- 채점: 통과
-- 예측: 7행 / 실제: 7행
SELECT order_id, customer_id, pay_method, total_amount
FROM orders
WHERE order_date = '2026-11-30'
  AND status = '완료'
ORDER BY total_amount DESC, order_id;

-- ■ 문제 13-3: 상품 종류별 잔액 (SUM, MAX, MIN)
USE bank;

-- 행 수 먼저: 상품 종류 수
-- 예측: 3행 / 실제: 1행 (3)
SELECT COUNT(DISTINCT product_type) AS type_count
FROM accounts
WHERE closed_date IS NULL;

-- 제출 1: '소수 첫째 자리에서 반올림'을 자릿수 1로 읽음
-- 채점: 틀렸습니다 (값)
-- 예측: 3행 / 실제: 3행
SELECT product_type,
       COUNT(*) AS account_count,
       MAX(balance) AS max_balance,
       ROUND(AVG(balance), 1) AS avg_balance
FROM accounts
WHERE closed_date IS NULL
GROUP BY product_type
ORDER BY account_count DESC;

-- 제출 2: 첫째 자리에서 반올림하면 정수(자릿수 0)
-- 채점: 통과
-- 예측: 3행 / 실제: 3행
SELECT product_type,
       COUNT(*) AS account_count,
       MAX(balance) AS max_balance,
       ROUND(AVG(balance), 0) AS avg_balance
FROM accounts
WHERE closed_date IS NULL
GROUP BY product_type
ORDER BY account_count DESC;

-- 검산: 세 종류 계좌 수의 합 = 해지 안 한 계좌 수
-- 예측: 1행 / 실제: 1행 (507)
SELECT COUNT(*) AS open_accounts
FROM accounts
WHERE closed_date IS NULL;

-- ■ 문제 13-4: 경기 고객의 11월 완료 매출 (GROUP BY)
USE shop;

-- 제출 1: 출력할 열(name)로 묶음
-- 채점: 틀렸습니다 (값)
-- 예측: 7행 / 실제: 7행
SELECT c.name,
       COUNT(*) AS order_count,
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

-- 제출 2: 고객 한 명 = customer_id 하나로 묶음
-- 채점: 통과
-- 예측: 7행 / 실제: 7행
SELECT c.name,
       COUNT(*) AS order_count,
       SUM(o.total_amount) AS total_sales
FROM customers c
INNER JOIN orders o ON o.customer_id = c.customer_id
WHERE c.city = '경기'
  AND o.status = '완료'
  AND o.order_date >= '2026-11-01'
  AND o.order_date < '2026-12-01'
GROUP BY c.customer_id, c.name
HAVING SUM(o.total_amount) >= 200000
ORDER BY total_sales DESC, c.name;

-- 검산: 경기 고객의 번호 수와 이름 수
-- 예측: 1행 / 실제: 1행 (45, 43)
SELECT COUNT(DISTINCT customer_id) AS id_count,
       COUNT(DISTINCT name) AS name_count
FROM customers
WHERE city = '경기';

-- ■ 문제 13-5: 도로·교통 앱 민원의 처리일 (IS NULL)
USE civic;

-- 행 수 먼저
-- 예측: 12행 / 실제: 1행 (12)
SELECT COUNT(*) AS complaint_count
FROM complaints
WHERE type_id = 1
  AND channel = '앱'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01';

-- 제출 1: NULL만 '미처리'로 바꿈
-- 채점: 틀렸습니다 (값)
-- 예측: 12행 / 실제: 12행
SELECT complaint_id,
       DATE_FORMAT(received_at, '%Y-%m-%d') AS received_date,
       status,
       IFNULL(processed_date, '미처리') AS processed_date
FROM complaints
WHERE type_id = 1
  AND channel = '앱'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
ORDER BY complaint_id;

-- 제출 2: 빈 문자열도 NULL로 바꾼 뒤 '미처리'로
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
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
ORDER BY complaint_id;

-- 검산: 처리일이 NULL인 것과 빈 문자열인 것
-- 예측: 1행 / 실제: 1행 (6, 2)
SELECT SUM(processed_date IS NULL) AS null_count,
       SUM(processed_date = '') AS empty_count
FROM complaints
WHERE type_id = 1
  AND channel = '앱'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01';

-- ■ 문제 13-6: 장식 아이템을 산 PC 플레이어 (JOIN)
USE game;

-- 행 수 먼저: 조건에 맞는 플레이어 수
-- 예측: 1행 / 실제: 1행 (12, 8)
SELECT COUNT(*) AS purchase_rows,
       COUNT(DISTINCT p.player_id) AS player_count
FROM players p
INNER JOIN purchases pu ON pu.player_id = p.player_id
INNER JOIN items i ON i.item_id = pu.item_id
WHERE p.platform = 'PC'
  AND i.category = '장식'
  AND pu.status = '완료';

-- 제출 1: 결제 한 건이 한 행이라 같은 사람이 되풀이됨
-- 채점: 틀렸습니다 (행 수)
-- 예측: 8행 / 실제: 12행
SELECT p.player_id, p.nickname
FROM players p
INNER JOIN purchases pu ON pu.player_id = p.player_id
INNER JOIN items i ON i.item_id = pu.item_id
WHERE p.platform = 'PC'
  AND i.category = '장식'
  AND pu.status = '완료'
ORDER BY p.player_id;

-- 제출 2: 플레이어마다 한 행으로
-- 채점: 통과
-- 예측: 8행 / 실제: 8행
SELECT DISTINCT p.player_id, p.nickname
FROM players p
INNER JOIN purchases pu ON pu.player_id = p.player_id
INNER JOIN items i ON i.item_id = pu.item_id
WHERE p.platform = 'PC'
  AND i.category = '장식'
  AND pu.status = '완료'
ORDER BY p.player_id;
