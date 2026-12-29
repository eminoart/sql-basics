SET NAMES utf8mb4;
-- 14장 완성물: 유형별 세트 12문제, 한 단계 위 4문제, 모의 코테 5문제
-- 문제지는 problems.md(유형별·한 단계 위)와 mock.md(모의 코테)입니다.
-- 문제마다 '먼저 떠올릴 것' 한 줄 → 행 수 먼저 → 풀이 → (시간이
-- 남으면) 더 볼 검산. '채점'은 이 책의 채점기(test/grade.py) 결과입니다.

-- ■■ 유형별 세트: 여섯 카테고리 × 2

-- ■ 문제 14-1: 디지털지점의 금리 높은 적금 (SELECT)
-- 먼저 떠올릴 것: 조건 문장마다 WHERE 한 줄, 정렬은 명세 순서대로
USE bank;

-- 행 수 먼저
-- 예측: 8행 / 실제: 1행 (8)
SELECT COUNT(*) AS account_count
FROM accounts
WHERE branch_id = 8
  AND product_type = '적금'
  AND interest_rate >= 3.5
  AND closed_date IS NULL;

-- 풀이
-- 채점: 통과
-- 예측: 8행 / 실제: 8행
SELECT account_id, interest_rate, opened_date, balance
FROM accounts
WHERE branch_id = 8
  AND product_type = '적금'
  AND interest_rate >= 3.5
  AND closed_date IS NULL
ORDER BY interest_rate DESC, opened_date, account_id;

-- ■ 문제 14-2: 11월 11일, NOV11 쿠폰을 쓰지 않은 주문 (SELECT)
-- 먼저 떠올릴 것: '~이 아닌' 조건이면 NULL 행도 같이 빠지지 않나
USE shop;

-- 행 수 먼저: 그날 완료 주문을 쿠폰별로
-- 예측: 3행 / 실제: 3행
SELECT coupon_code, COUNT(*) AS order_count
FROM orders
WHERE order_date = '2026-11-11'
  AND status = '완료'
GROUP BY coupon_code
ORDER BY coupon_code;

-- 제출 1: <>만 쓰면 쿠폰이 NULL인 주문도 빠집니다(2장)
-- 채점: 틀렸습니다 (행 수)
-- 예측: 28행 / 실제: 1행
SELECT order_id, customer_id, coupon_code, total_amount
FROM orders
WHERE order_date = '2026-11-11'
  AND status = '완료'
  AND coupon_code <> 'NOV11'
ORDER BY total_amount DESC, order_id;

-- 제출 2: 쿠폰을 안 쓴 주문(NULL)을 따로 넣음
-- 채점: 통과
-- 예측: 28행 / 실제: 28행
SELECT order_id, customer_id, coupon_code, total_amount
FROM orders
WHERE order_date = '2026-11-11'
  AND status = '완료'
  AND (coupon_code <> 'NOV11' OR coupon_code IS NULL)
ORDER BY total_amount DESC, order_id;

-- ■ 문제 14-3: 11월에 가장 큰 결제 (SUM, MAX, MIN)
-- 먼저 떠올릴 것: '가장 ~한 행'은 MAX를 서브쿼리로, 같은 값은 모두
USE game;

-- 행 수 먼저: 가장 큰 금액과 그 금액인 결제 수
-- 예측: 1행 / 실제: 1행 (75000, 2)
SELECT amount, COUNT(*) AS purchase_count
FROM purchases
WHERE status = '완료'
  AND purchased_at >= '2026-11-01'
  AND purchased_at < '2026-12-01'
GROUP BY amount
ORDER BY amount DESC
LIMIT 1;

-- 제출 1: 정렬해 한 행만 자르면 같은 금액인 결제가 빠집니다
-- 채점: 틀렸습니다 (행 수)
-- 예측: 2행 / 실제: 1행
SELECT purchase_id, player_id, item_id, amount
FROM purchases
WHERE status = '완료'
  AND purchased_at >= '2026-11-01'
  AND purchased_at < '2026-12-01'
ORDER BY amount DESC, purchase_id
LIMIT 1;

-- 제출 2: 가장 큰 금액을 서브쿼리로 구해 같은 금액을 모두
-- 채점: 통과
-- 예측: 2행 / 실제: 2행
SELECT purchase_id, player_id, item_id, amount
FROM purchases
WHERE status = '완료'
  AND purchased_at >= '2026-11-01'
  AND purchased_at < '2026-12-01'
  AND amount = (SELECT MAX(amount)
                FROM purchases
                WHERE status = '완료'
                  AND purchased_at >= '2026-11-01'
                  AND purchased_at < '2026-12-01')
ORDER BY purchase_id;

-- ■ 문제 14-4: 2026년 동 인구 한 줄 요약 (SUM, MAX, MIN)
-- 먼저 떠올릴 것: '전체를 한 줄로'면 GROUP BY 없이 집계, 결과는 1행
USE civic;

-- 풀이(행 수는 생각만으로 1행)
-- 채점: 통과
-- 예측: 1행 / 실제: 1행 (24, 460342, 31201, 9307)
SELECT COUNT(*) AS dong_count,
       SUM(population) AS total_population,
       MAX(population) AS max_population,
       MIN(population) AS min_population
FROM population
WHERE year = 2026;

-- ■ 문제 14-5: 출생 연대별 고객 수 (GROUP BY)
-- 먼저 떠올릴 것: '~대별'이면 구간 값을 계산한 열로 묶는다
USE bank;

-- 행 수 먼저: 가장 이른 해와 늦은 해 → 1950년대~2000년대 6행
-- 예측: 1행 / 실제: 1행 (1955, 2004)
SELECT MIN(birth_year) AS first_year,
       MAX(birth_year) AS last_year
FROM customers;

-- 풀이: TRUNCATE(…, -1)은 일의 자리를 버립니다(3장)
-- 채점: 통과
-- 예측: 6행 / 실제: 6행
SELECT TRUNCATE(birth_year, -1) AS birth_decade,
       COUNT(*) AS customer_count
FROM customers
GROUP BY birth_decade
ORDER BY birth_decade;

-- 검산(남은 시간에): 연대별 수의 합 = 고객 수
-- 예측: 1행 / 실제: 1행 (300)
SELECT COUNT(*) AS customer_count
FROM customers;

-- ■ 문제 14-6: 11월 민원이 30건 이상인 유형 (GROUP BY)
-- 먼저 떠올릴 것: 묶은 뒤에 거르는 조건은 HAVING
USE civic;

-- 행 수 먼저: 11월 민원 유형 수
-- 예측: 1행 / 실제: 1행 (8)
SELECT COUNT(DISTINCT type_id) AS type_count
FROM complaints
WHERE received_at >= '2026-11-01'
  AND received_at < '2026-12-01';

-- 풀이: 완료 건수는 조건부 집계(4장)
-- 채점: 통과
-- 예측: 4행 / 실제: 4행
SELECT type_id,
       COUNT(*) AS complaint_count,
       SUM(CASE WHEN status = '완료' THEN 1 ELSE 0 END)
         AS done_count
FROM complaints
WHERE received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
GROUP BY type_id
HAVING COUNT(*) >= 30
ORDER BY complaint_count DESC, type_id;

-- ■ 문제 14-7: 배송일이 비어 있는 11월 완료 주문 (IS NULL)
-- 먼저 떠올릴 것: '아직 없는'은 IS NULL(= NULL은 늘 0행)
USE shop;

-- 제출 1: = NULL은 참이 되지 않아 0행
-- 채점: 틀렸습니다 (행 수)
-- 예측: 3행 / 실제: 0행
SELECT order_date, COUNT(*) AS order_count
FROM orders
WHERE status = '완료'
  AND order_date >= '2026-11-01'
  AND order_date < '2026-12-01'
  AND delivered_date = NULL
GROUP BY order_date
ORDER BY order_date;

-- 제출 2: IS NULL
-- 채점: 통과
-- 예측: 3행 / 실제: 3행
SELECT order_date, COUNT(*) AS order_count
FROM orders
WHERE status = '완료'
  AND order_date >= '2026-11-01'
  AND order_date < '2026-12-01'
  AND delivered_date IS NULL
GROUP BY order_date
ORDER BY order_date;

-- ■ 문제 14-8: 비정상 종료가 잦은 플레이어 (IS NULL)
-- 먼저 떠올릴 것: COUNT(열)은 NULL을 세지 않는다
USE game;

-- 풀이: 전체 접속 - 종료 시각이 있는 접속 = 비정상 종료
-- 채점: 통과
-- 예측: 8행 / 실제: 8행
SELECT player_id,
       COUNT(*) AS login_count,
       COUNT(*) - COUNT(logout_at) AS crash_count
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01'
GROUP BY player_id
HAVING COUNT(*) - COUNT(logout_at) >= 2
ORDER BY crash_count DESC, player_id;

-- 검산(남은 시간에): 비정상 종료 횟수별 플레이어 수
-- 예측: 4행 / 실제: 4행
SELECT crash_count, COUNT(*) AS player_count
FROM (
    SELECT player_id,
           SUM(CASE WHEN logout_at IS NULL THEN 1 ELSE 0 END)
             AS crash_count
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
    GROUP BY player_id
) per_player
GROUP BY crash_count
ORDER BY crash_count;

-- ■ 문제 14-9: 거래가 한 번도 없는 입출금 계좌 (JOIN)
-- 먼저 떠올릴 것: '없는 것'은 LEFT JOIN 뒤 오른쪽 키 IS NULL
USE bank;

-- 풀이
-- 채점: 통과
-- 예측: 5행 / 실제: 5행
SELECT a.account_id, a.customer_id, a.opened_date, a.balance
FROM accounts a
LEFT JOIN transactions t ON t.account_id = a.account_id
WHERE a.product_type = '입출금'
  AND a.closed_date IS NULL
  AND t.txn_id IS NULL
ORDER BY a.account_id;

-- 검산(남은 시간에): NOT EXISTS로 센 수(6장)
-- 예측: 1행 / 실제: 1행 (5)
SELECT COUNT(*) AS account_count
FROM accounts a
WHERE a.product_type = '입출금'
  AND a.closed_date IS NULL
  AND NOT EXISTS (SELECT 1
                  FROM transactions t
                  WHERE t.account_id = a.account_id);

-- ■ 문제 14-10: 아이템 분류별 11월 매출 (JOIN)
-- 먼저 떠올릴 것: 열이 다른 표에 있으면 키로 붙이고 행 수를 본다
USE game;

-- 행 수 먼저: 붙이기 전 결제 수와 분류 수
-- 예측: 1행 / 실제: 1행 (577, 5)
SELECT COUNT(*) AS purchase_count,
       COUNT(DISTINCT i.category) AS category_count
FROM purchases p
INNER JOIN items i ON i.item_id = p.item_id
WHERE p.status = '완료'
  AND p.purchased_at >= '2026-11-01'
  AND p.purchased_at < '2026-12-01';

-- 풀이
-- 채점: 통과
-- 예측: 5행 / 실제: 5행
SELECT i.category,
       COUNT(*) AS purchase_count,
       SUM(p.amount) AS total_amount
FROM purchases p
INNER JOIN items i ON i.item_id = p.item_id
WHERE p.status = '완료'
  AND p.purchased_at >= '2026-11-01'
  AND p.purchased_at < '2026-12-01'
GROUP BY i.category
ORDER BY total_amount DESC;

-- 검산(남은 시간에): 붙이지 않고 센 결제 수와 금액
-- 예측: 1행 / 실제: 1행 (577, 3181000)
SELECT COUNT(*) AS purchase_count,
       SUM(amount) AS total_amount
FROM purchases
WHERE status = '완료'
  AND purchased_at >= '2026-11-01'
  AND purchased_at < '2026-12-01';

-- ■ 문제 14-11: 바람개비동 주소 민원 (String, Date)
-- 먼저 떠올릴 것: 적는 방식이 제각각인 글자는 짧은 조각으로 LIKE
USE civic;

-- 풀이
-- 채점: 통과
-- 예측: 12행 / 실제: 12행
SELECT complaint_id,
       DATE_FORMAT(received_at, '%Y-%m-%d') AS received_date,
       TRIM(address) AS address
FROM complaints
WHERE address LIKE '%바람개비%'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
ORDER BY complaint_id;

-- ■ 문제 14-12: 월별 완료 매출 (String, Date)
-- 먼저 떠올릴 것: '월별'은 날짜를 달 글자로 바꾼 값으로 묶는다
USE shop;

-- 행 수 먼저: 주문이 있는 달 수
-- 예측: 1행 / 실제: 1행 (5)
SELECT COUNT(DISTINCT DATE_FORMAT(order_date, '%Y-%m'))
         AS month_count
FROM orders
WHERE status = '완료';

-- 제출 1: 달을 숫자로(MONTH), 정렬 없음
-- 채점: 틀렸습니다 (값)
-- 예측: 5행 / 실제: 5행
SELECT MONTH(order_date) AS order_month,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
GROUP BY order_month;

-- 제출 2: 달 모양은 고쳤는데 정렬이 아직 없음
-- 채점: 틀렸습니다 (정렬)
-- 예측: 5행 / 실제: 5행
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
GROUP BY order_month;

-- 제출 3: 명세대로 최근 달부터
-- 채점: 통과
-- 예측: 5행 / 실제: 5행
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
GROUP BY order_month
ORDER BY order_month DESC;

-- 검산(남은 시간에): 다섯 달의 합 = 완료 주문 수·완료 매출
-- 예측: 1행 / 실제: 1행 (1803, 104072200)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료';

-- ■■ 한 단계 위: 서브쿼리, 윈도우 함수, 빈 구간, 연속 n일

-- ■ 문제 14-13: 지점 평균의 2배 이상인 예금 (서브쿼리)
-- 먼저 떠올릴 것: 비교 기준이 행마다 다르면 그룹 값을 먼저 구해 붙인다
USE bank;

-- 제출 1: 은행 전체 평균과 비교함(지점을 안 봄)
-- 채점: 틀렸습니다 (행 수)
-- 예측: 3행 / 실제: 0행
SELECT account_id, branch_id, balance
FROM accounts
WHERE product_type = '예금'
  AND closed_date IS NULL
  AND balance >= 2 * (SELECT AVG(balance)
                      FROM accounts
                      WHERE product_type = '예금'
                        AND closed_date IS NULL)
ORDER BY balance DESC, account_id;

-- 제출 2: 지점마다 평균을 인라인 뷰로 구해 붙임(6장)
-- 채점: 통과
-- 예측: 3행 / 실제: 3행
SELECT a.account_id,
       a.branch_id,
       a.balance,
       ROUND(b.avg_balance, 0) AS branch_avg
FROM accounts a
INNER JOIN (
    SELECT branch_id, AVG(balance) AS avg_balance
    FROM accounts
    WHERE product_type = '예금'
      AND closed_date IS NULL
    GROUP BY branch_id
) b ON b.branch_id = a.branch_id
WHERE a.product_type = '예금'
  AND a.closed_date IS NULL
  AND a.balance >= 2 * b.avg_balance
ORDER BY a.balance DESC, a.account_id;

-- 검산(남은 시간에): 지점 수와 평균을 구한 계좌 수
-- 예측: 1행 / 실제: 1행 (8, 77)
SELECT COUNT(DISTINCT branch_id) AS branch_count,
       COUNT(*) AS account_count
FROM accounts
WHERE product_type = '예금'
  AND closed_date IS NULL;

-- ■ 문제 14-14: 11월 주문 수 순위 5위까지 (윈도우 함수)
-- 먼저 떠올릴 것: 순위면 동점 규칙부터 — 같은 순위, 다음 번호 건너뜀
USE shop;

-- 행 수 먼저: 주문 수가 같은 고객이 몇 명씩인지(위쪽만)
-- 예측: 5행 / 실제: 5행
SELECT order_count, COUNT(*) AS customer_count
FROM (
    SELECT o.customer_id, COUNT(*) AS order_count
    FROM orders o
    INNER JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.status = '완료'
      AND o.order_date >= '2026-11-01'
      AND o.order_date < '2026-12-01'
    GROUP BY o.customer_id
) per_customer
GROUP BY order_count
ORDER BY order_count DESC
LIMIT 5;

-- 제출 1: 정렬해 5행에서 자름 — 3위 동점 다섯 명 가운데 둘이 잘립니다
-- 채점: 틀렸습니다 (행 수)
-- 예측: 7행 / 실제: 5행
SELECT RANK() OVER (ORDER BY COUNT(*) DESC) AS order_rank,
       o.customer_id,
       c.name,
       COUNT(*) AS order_count
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = '완료'
  AND o.order_date >= '2026-11-01'
  AND o.order_date < '2026-12-01'
GROUP BY o.customer_id, c.name
ORDER BY order_rank, o.customer_id
LIMIT 5;

-- 제출 2: DENSE_RANK는 다음 번호를 잇기 때문에 5위가 더 아래까지
-- 채점: 틀렸습니다 (행 수)
-- 예측: 7행 / 실제: 14행
SELECT order_rank, customer_id, name, order_count
FROM (
    SELECT DENSE_RANK() OVER (ORDER BY COUNT(*) DESC)
             AS order_rank,
           o.customer_id,
           c.name,
           COUNT(*) AS order_count
    FROM orders o
    INNER JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.status = '완료'
      AND o.order_date >= '2026-11-01'
      AND o.order_date < '2026-12-01'
    GROUP BY o.customer_id, c.name
) ranked
WHERE order_rank <= 5
ORDER BY order_rank, customer_id;

-- 제출 3: RANK로 매기고 바깥에서 5위까지(윈도우 함수는 WHERE에
-- 바로 못 써서 인라인 뷰로 감쌉니다, 7장)
-- 채점: 통과
-- 예측: 7행 / 실제: 7행
SELECT order_rank, customer_id, name, order_count
FROM (
    SELECT RANK() OVER (ORDER BY COUNT(*) DESC) AS order_rank,
           o.customer_id,
           c.name,
           COUNT(*) AS order_count
    FROM orders o
    INNER JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.status = '완료'
      AND o.order_date >= '2026-11-01'
      AND o.order_date < '2026-12-01'
    GROUP BY o.customer_id, c.name
) ranked
WHERE order_rank <= 5
ORDER BY order_rank, customer_id;

-- ■ 문제 14-15: 시간대별 소음 민원, 빈 시간 포함 (빈 구간 채우기)
-- 먼저 떠올릴 것: 0건인 구간도 행이 있어야 하면 숫자 줄에 LEFT JOIN
USE civic;

-- 10장 숫자 줄 0~23 그대로(자세한 뜻은 10장)
-- 예측: 24행 / 실제: 24행
WITH RECURSIVE nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 23
)
SELECT n
FROM nums;

-- 제출 1: 민원만 묶으면 민원이 있는 시간만 나옵니다
-- 채점: 틀렸습니다 (행 수)
-- 예측: 24행 / 실제: 15행
SELECT HOUR(received_at) AS received_hour,
       COUNT(*) AS complaint_count
FROM complaints
WHERE type_id = 3
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
GROUP BY received_hour
ORDER BY received_hour;

-- 제출 2: 숫자 줄에 붙였는데 COUNT(*) — 빈 시간도 1로 셉니다
-- 채점: 틀렸습니다 (값)
-- 예측: 24행 / 실제: 24행
WITH RECURSIVE nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 23
)
SELECT nums.n AS received_hour,
       COUNT(*) AS complaint_count
FROM nums
LEFT JOIN complaints c
       ON HOUR(c.received_at) = nums.n
      AND c.type_id = 3
      AND c.received_at >= '2026-11-01'
      AND c.received_at < '2026-12-01'
GROUP BY nums.n
ORDER BY nums.n;

-- 제출 3: 붙은 민원의 번호를 세면 빈 시간은 0
-- 채점: 통과
-- 예측: 24행 / 실제: 24행
WITH RECURSIVE nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 23
)
SELECT nums.n AS received_hour,
       COUNT(c.complaint_id) AS complaint_count
FROM nums
LEFT JOIN complaints c
       ON HOUR(c.received_at) = nums.n
      AND c.type_id = 3
      AND c.received_at >= '2026-11-01'
      AND c.received_at < '2026-12-01'
GROUP BY nums.n
ORDER BY nums.n;

-- 검산(남은 시간에): 24시간의 합 = 11월 소음 민원 수
-- 예측: 1행 / 실제: 1행 (31)
SELECT COUNT(*) AS complaint_count
FROM complaints
WHERE type_id = 3
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01';

-- ■ 문제 14-16: 7일 연속 접속한 플레이어 (연속 n일)
-- 먼저 떠올릴 것: 하루 한 행으로 줄이고, 날짜 - 순번이 같으면 연속
USE game;

-- 행 수 먼저: 11월 접속 행 수
-- 예측: 1행 / 실제: 1행 (4204)
SELECT COUNT(*) AS login_rows
FROM logins
WHERE login_at >= '2026-11-01'
  AND login_at < '2026-12-01';

-- 하루 한 행으로 줄인 (플레이어, 날짜) 수 — 위보다 적으면
-- 하루에 여러 번 접속한 날이 있다는 뜻
-- 예측: 1행 / 실제: 1행 (2864)
SELECT COUNT(*) AS login_days
FROM (
    SELECT DISTINCT player_id, DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
) days;

-- 제출 1: 접속 행마다 순번을 매김 — 같은 날 두 번이면 순번만 늘어
-- 떨어진 날끼리 같은 묶음이 됩니다
-- 채점: 틀렸습니다 (행 수)
-- 예측: 24행 / 실제: 41행
WITH grouped AS (
    SELECT player_id,
           DATE(login_at) AS login_date,
           DATE_SUB(DATE(login_at), INTERVAL ROW_NUMBER() OVER (
               PARTITION BY player_id ORDER BY login_at) DAY)
             AS streak_key
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
),
streaks AS (
    SELECT player_id, COUNT(*) AS streak_days
    FROM grouped
    GROUP BY player_id, streak_key
)
SELECT s.player_id,
       p.nickname,
       MAX(s.streak_days) AS longest_days
FROM streaks s
INNER JOIN players p ON p.player_id = s.player_id
GROUP BY s.player_id, p.nickname
HAVING MAX(s.streak_days) >= 7
ORDER BY longest_days DESC, s.player_id;

-- 제출 2: 먼저 (플레이어, 날짜)를 한 행으로 줄인 뒤 순번
-- 채점: 통과
-- 예측: 24행 / 실제: 24행
WITH login_days AS (
    SELECT DISTINCT player_id, DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
),
grouped AS (
    SELECT player_id,
           login_date,
           DATE_SUB(login_date, INTERVAL ROW_NUMBER() OVER (
               PARTITION BY player_id ORDER BY login_date) DAY)
             AS streak_key
    FROM login_days
),
streaks AS (
    SELECT player_id, COUNT(*) AS streak_days
    FROM grouped
    GROUP BY player_id, streak_key
)
SELECT s.player_id,
       p.nickname,
       MAX(s.streak_days) AS longest_days
FROM streaks s
INNER JOIN players p ON p.player_id = s.player_id
GROUP BY s.player_id, p.nickname
HAVING MAX(s.streak_days) >= 7
ORDER BY longest_days DESC, s.player_id;

-- 검산(남은 시간에): 7일 이상 이어진 묶음 수와 플레이어 수
-- 한 사람이 7일 이상 묶음을 둘 가진 경우가 있습니다
-- 예측: 1행 / 실제: 1행 (25, 24)
WITH login_days AS (
    SELECT DISTINCT player_id, DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at < '2026-12-01'
),
grouped AS (
    SELECT player_id,
           DATE_SUB(login_date, INTERVAL ROW_NUMBER() OVER (
               PARTITION BY player_id ORDER BY login_date) DAY)
             AS streak_key
    FROM login_days
)
SELECT COUNT(*) AS streak_count,
       COUNT(DISTINCT player_id) AS player_count
FROM (
    SELECT player_id, streak_key
    FROM grouped
    GROUP BY player_id, streak_key
    HAVING COUNT(*) >= 7
) long_streaks;

-- ■■ 모의 코테: 5문제·90분 (문제지는 mock.md)
-- 문제마다 검산 1(행 수)은 금방, 검산 2(합계)는 시간이 남을 때만

-- ■ 문제 M1: 끝나지 않은 방문 민원 (SELECT)
-- 먼저 떠올릴 것: 조건 넷을 WHERE 한 줄씩, 정렬 둘
-- 풀이 핵심: 11월은 이상~미만, 날짜는 DATE_FORMAT
USE civic;

-- 검산 1(행 수): 상태별 수에서 '완료'만 빼면 6 + 2
-- 예측: 3행 / 실제: 3행
SELECT status, COUNT(*) AS complaint_count
FROM complaints
WHERE channel = '방문'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
GROUP BY status
ORDER BY status;

-- 풀이
-- 채점: 통과
-- 예측: 8행 / 실제: 8행
SELECT complaint_id,
       DATE_FORMAT(received_at, '%Y-%m-%d') AS received_date,
       type_id,
       status
FROM complaints
WHERE channel = '방문'
  AND status <> '완료'
  AND received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
ORDER BY status, complaint_id;

-- ■ 문제 M2: 지점별 11월 입금 (GROUP BY)
-- 먼저 떠올릴 것: 지점 이름은 계좌를 거쳐 붙이고, 지점마다 한 행
-- 풀이 핵심: 거래 → 계좌 → 지점 INNER JOIN, '입금'만, 번호로 묶기
USE bank;

-- 검산 1(행 수): 지점 수 = 결과 행 수
-- 예측: 1행 / 실제: 1행 (8)
SELECT COUNT(*) AS branch_count
FROM branches;

-- 풀이
-- 채점: 통과
-- 예측: 8행 / 실제: 8행
SELECT b.branch_name,
       COUNT(*) AS deposit_count,
       SUM(t.amount) AS deposit_amount
FROM transactions t
INNER JOIN accounts a ON a.account_id = t.account_id
INNER JOIN branches b ON b.branch_id = a.branch_id
WHERE t.txn_type = '입금'
  AND t.txn_at >= '2026-11-01'
  AND t.txn_at < '2026-12-01'
GROUP BY b.branch_id, b.branch_name
ORDER BY deposit_amount DESC;

-- 검산 2(합계, 오래 걸림): 여덟 지점을 더한 값과 맞춰 볼 전체
-- 예측: 1행 / 실제: 1행 (493, 135735800)
SELECT COUNT(*) AS deposit_count,
       SUM(amount) AS deposit_amount
FROM transactions
WHERE txn_type = '입금'
  AND txn_at >= '2026-11-01'
  AND txn_at < '2026-12-01';

-- ■ 문제 M3: 11월에 산 것이 없는 실버 고객 (JOIN)
-- 먼저 떠올릴 것: '없는 것'은 LEFT JOIN, 오른쪽 조건은 ON에
-- 풀이 핵심: 주문 조건(완료·11월)을 WHERE에 두면 0행
USE shop;

-- 검산 1(행 수): 실버 고객 수 - 11월 완료 주문이 있는 실버 고객 수
-- 예측: 1행 / 실제: 1행 (45, 39)
SELECT COUNT(DISTINCT c.customer_id) AS silver_count,
       COUNT(DISTINCT o.customer_id) AS ordered_count
FROM customers c
LEFT JOIN orders o
       ON o.customer_id = c.customer_id
      AND o.status = '완료'
      AND o.order_date >= '2026-11-01'
      AND o.order_date < '2026-12-01'
WHERE c.grade = '실버';

-- 풀이
-- 채점: 통과
-- 예측: 6행 / 실제: 6행
SELECT c.customer_id, c.name, c.city
FROM customers c
LEFT JOIN orders o
       ON o.customer_id = c.customer_id
      AND o.status = '완료'
      AND o.order_date >= '2026-11-01'
      AND o.order_date < '2026-12-01'
WHERE c.grade = '실버'
  AND o.order_id IS NULL
ORDER BY c.customer_id;

-- ■ 문제 M4: PC 플레이어의 첫 결제 아이템 (윈도우 함수)
-- 먼저 떠올릴 것: '그룹마다 첫 번째 행'은 ROW_NUMBER = 1
-- 풀이 핵심: 시각, 같으면 결제 번호로 순번 → 바깥에서 1번만
USE game;

-- 검산 1(행 수): 결제를 완료한 PC 플레이어 수
-- 예측: 1행 / 실제: 1행 (23)
SELECT COUNT(DISTINCT p.player_id) AS player_count
FROM purchases p
INNER JOIN players pl ON pl.player_id = p.player_id
WHERE pl.platform = 'PC'
  AND p.status = '완료';

-- 풀이: 같은 시각이면 결제 번호가 작은 쪽을 첫 결제로
-- 채점: 통과
-- 예측: 23행 / 실제: 23행
WITH numbered AS (
    SELECT p.player_id,
           p.item_id,
           p.purchased_at,
           ROW_NUMBER() OVER (
               PARTITION BY p.player_id
               ORDER BY p.purchased_at, p.purchase_id
           ) AS purchase_no
    FROM purchases p
    INNER JOIN players pl ON pl.player_id = p.player_id
    WHERE pl.platform = 'PC'
      AND p.status = '완료'
)
SELECT n.player_id,
       DATE_FORMAT(n.purchased_at, '%Y-%m-%d') AS first_date,
       i.item_name
FROM numbered n
INNER JOIN items i ON i.item_id = n.item_id
WHERE n.purchase_no = 1
ORDER BY n.player_id;

-- ■ 문제 M5: 11월 날짜별 계좌이체 주문, 없는 날 포함 (빈 구간)
-- 먼저 떠올릴 것: 날짜 줄(숫자 줄 0~29 + DATE_ADD)에 LEFT JOIN
-- 풀이 핵심: COUNT(주문 번호), 금액 합은 IFNULL(…, 0)
USE shop;

-- 검산 1(행 수): 11월은 30일 → 30행. 쿼리 없이 끝납니다.

-- 풀이: 금액 합이 NULL인 날은 0으로(3장 IFNULL)
-- 채점: 통과
-- 예측: 30행 / 실제: 30행
WITH RECURSIVE nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 29
)
SELECT DATE_ADD('2026-11-01', INTERVAL nums.n DAY) AS order_date,
       COUNT(o.order_id) AS order_count,
       IFNULL(SUM(o.total_amount), 0) AS total_sales
FROM nums
LEFT JOIN orders o
       ON o.order_date = DATE_ADD('2026-11-01', INTERVAL nums.n DAY)
      AND o.status = '완료'
      AND o.pay_method = '계좌이체'
GROUP BY nums.n
ORDER BY order_date;

-- 검산 2(합계, 오래 걸림): 30일을 더한 값과 맞춰 볼 전체
-- 예측: 1행 / 실제: 1행 (41, 2815700)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
  AND pay_method = '계좌이체'
  AND order_date >= '2026-11-01'
  AND order_date < '2026-12-01';
