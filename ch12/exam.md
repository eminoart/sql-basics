# SQLD 실전 1회분 (12장 문제지)

- 50문항, 90분. 1과목 데이터 모델링의 이해 10문항, 2과목 SQL 기본 및
  활용 40문항. 문항마다 2점, 100점 만점.
- 시험에 자주 나오는 유형을 본떠 이 책이 새로 만든 문항입니다.
  기출 문장·보기·데이터를 옮기지 않았습니다.
- 보기는 문항마다 넷(①~④)입니다. 이 책 실전 1회분의 설정입니다.
- 데이터는 8장 Oracle 축소판(`ch08/oracle_setup.sql`)과 문항 안 작은
  표입니다. 문항에 적은 숫자만으로 풀 수 있습니다.
- SQL은 Oracle에서 실행한다고 보고 풉니다.
- 제목에 ■가 붙은 문항(39개)은 실행해서 확인할 수 있는 문항입니다.
  틀리면 `exam_check.sql`에서 같은 번호의 ■ 묶음을 찾아 실행합니다.
- 답은 종이에 번호마다 적습니다. `answers.md`에는 답안지와 함께 정답·
  해설이 있으니 다 푼 뒤에 엽니다.

## 이 책의 배분

세부 항목 이름은 데이터자격검정 SQL 개발자 안내 페이지 그대로입니다.
세부 항목별 문항 수는 공식 배분이 아니라 이 책이 정한 배분입니다.

| 과목 | 주요 항목 | 세부 항목 | 문항 수 | 문항 |
|---|---|---|---|---|
| 1과목 | 데이터 모델링의 이해 | 데이터모델의 이해 | 1 | 12-01 |
| 1과목 | 데이터 모델링의 이해 | 엔터티 | 1 | 12-02 |
| 1과목 | 데이터 모델링의 이해 | 속성 | 1 | 12-03 |
| 1과목 | 데이터 모델링의 이해 | 관계 | 1 | 12-04 |
| 1과목 | 데이터 모델링의 이해 | 식별자 | 1 | 12-05 |
| 1과목 | 데이터 모델과 SQL | 정규화 | 1 | 12-06 |
| 1과목 | 데이터 모델과 SQL | 관계와 조인의 이해 | 1 | 12-07 |
| 1과목 | 데이터 모델과 SQL | 모델이 표현하는 트랜잭션의 이해 | 1 | 12-08 |
| 1과목 | 데이터 모델과 SQL | Null 속성의 이해 | 1 | 12-09 |
| 1과목 | 데이터 모델과 SQL | 본질식별자 vs 인조식별자 | 1 | 12-10 |
| 2과목 | SQL 기본 | 관계형 데이터베이스 개요 | 1 | 12-11 |
| 2과목 | SQL 기본 | SELECT 문 | 2 | 12-12~13 |
| 2과목 | SQL 기본 | 함수 | 5 | 12-14~18 |
| 2과목 | SQL 기본 | WHERE 절 | 3 | 12-19~21 |
| 2과목 | SQL 기본 | GROUP BY, HAVING 절 | 3 | 12-22~24 |
| 2과목 | SQL 기본 | ORDER BY 절 | 2 | 12-25~26 |
| 2과목 | SQL 기본 | 조인 | 2 | 12-27~28 |
| 2과목 | SQL 기본 | 표준 조인 | 2 | 12-29~30 |
| 2과목 | SQL 활용 | 서브쿼리 | 2 | 12-31~32 |
| 2과목 | SQL 활용 | 집합 연산자 | 2 | 12-33~34 |
| 2과목 | SQL 활용 | 그룹 함수 | 2 | 12-35~36 |
| 2과목 | SQL 활용 | 윈도우 함수 | 2 | 12-37~38 |
| 2과목 | SQL 활용 | Top N 쿼리 | 1 | 12-39 |
| 2과목 | SQL 활용 | 계층형 질의와 셀프 조인 | 2 | 12-40~41 |
| 2과목 | SQL 활용 | PIVOT 절과 UNPIVOT절 | 2 | 12-42~43 |
| 2과목 | SQL 활용 | 정규 표현식 | 1 | 12-44 |
| 2과목 | 관리 구문 | DML | 2 | 12-45~46 |
| 2과목 | 관리 구문 | TCL | 2 | 12-47~48 |
| 2과목 | 관리 구문 | DDL | 1 | 12-49 |
| 2과목 | 관리 구문 | DCL | 1 | 12-50 |

합계: 1과목 10문항, 2과목 40문항(SQL 기본 20 · SQL 활용 14 · 관리 구문 6).

---

## 1과목 데이터 모델링의 이해

#### SQLD 실전 12-01

범위: 데이터 모델링의 이해 > 데이터모델의 이해

데이터 모델링 단계에 대한 설명으로 옳지 **않은** 것은?

① 개념 모델링은 업무에서 다룰 대상과 그 관계를 넓게 잡는다.
② 인덱스와 저장 방식은 논리 모델링에서 정한다.
③ 논리 모델링에서 엔터티·속성·식별자를 정하고 정규화한다.
④ 물리 모델링은 쓸 DBMS에 맞춰 자료형을 정한다.

#### SQLD 실전 12-02

범위: 데이터 모델링의 이해 > 엔터티

다온은행 업무 설명이다. 엔터티보다 속성으로 두는 것이 알맞은 것은?

> 고객은 지점(지점명·주소·개설일)에서 계좌를 연다. 계좌에는 상품
> 종류(입출금·적금·예금)와 잔액이 있고, 계좌에서 일어난 입금·출금·
> 이체는 거래로 한 건씩 남긴다.

① 지점 ② 계좌 ③ 거래 ④ 상품 종류

#### SQLD 실전 12-03

범위: 데이터 모델링의 이해 > 속성

다온은행 테이블의 열이다. 파생 속성은?

① `branches.opened_date`(지점 개설일)
② `accounts.account_id`(계좌 일련번호)
③ `transactions.balance_after`(거래 뒤 잔액)
④ `transactions.txn_type`(거래 종류)

#### SQLD 실전 12-04

범위: 데이터 모델링의 이해 > 관계

별빛농장 모델이다(굵은 글씨가 기본 키). (가) 플레이어–밭,
(나) 플레이어–결제 관계로 옳은 것은?

- `players`(**player_id**, nickname)
- `plots`(**player_id**, **plot_no**, crop) — player_id는 players를 가리킴
- `purchases`(**purchase_id**, player_id, item_id) — player_id는 players를 가리킴

① (가) 식별, (나) 비식별
② (가) 비식별, (나) 식별
③ (가) 식별, (나) 식별
④ (가) 비식별, (나) 비식별

#### SQLD 실전 12-05 ■

범위: 데이터 모델링의 이해 > 식별자

별빛농장 수확 기록 `harvests`다. 이 데이터에서 행 하나를 가려내면서
더 줄일 수 없는 속성 묶음을 보기 가운데서 고르면?

| player_id | plot_no | harvest_day | crop |
|---|---|---|---|
| 7 | 1 | 2026-11-01 | 감자 |
| 7 | 2 | 2026-11-01 | 당근 |
| 7 | 1 | 2026-11-03 | 감자 |
| 9 | 1 | 2026-11-01 | 호박 |
| 9 | 2 | 2026-11-02 | 호박 |

① (player_id, plot_no)
② (player_id, harvest_day)
③ (player_id, plot_no, harvest_day)
④ (player_id, plot_no, harvest_day, crop)

#### SQLD 실전 12-06

범위: 데이터 모델과 SQL > 정규화

(가)·(나)가 만족하는 가장 높은 정규형은? 굵은 글씨가 기본 키이고,
함수 종속은 키에 의한 것과 아래에 적은 것만 있다.

- (가) 거래(**txn_id**, account_id, branch_id, amount),
  account_id → branch_id
- (나) 동별 인구(**region_id**, **year**, population, gu_name),
  region_id → gu_name

① (가) 제2정규형, (나) 제1정규형
② (가) 제3정규형, (나) 제1정규형
③ (가) 제2정규형, (나) 제2정규형
④ (가) 제1정규형, (나) 제2정규형

#### SQLD 실전 12-07

범위: 데이터 모델과 SQL > 관계와 조인의 이해

별빛농장 플레이어 3명, 아이템 4가지, 결제 5건이다. 결제 한 건은
플레이어 한 명이 아이템 하나를 산 기록이고, 결제의 플레이어·아이템은
모두 두 표에 있다. 옳지 **않은** 것은?

① 플레이어–아이템은 N:M이고, 결제가 1:N 관계 둘로 푼다.
② 결제와 플레이어를 INNER JOIN하면 5행이다.
③ 플레이어와 아이템을 조인 조건 없이 이으면 12행이다.
④ 플레이어·결제·아이템 셋을 이으면 3 × 4 = 12행이다.

#### SQLD 실전 12-08

범위: 데이터 모델과 SQL > 모델이 표현하는 트랜잭션의 이해

다온은행 이체 한 번은 거래 표에 두 줄(이체출금·이체입금)로 남는다.
옳지 **않은** 것은?

① 두 줄은 함께 저장되거나 함께 취소돼야 한다.
② 두 줄은 서로 다른 계좌의 행이니 따로 커밋해도 된다.
③ 출금 줄만 남으면 두 계좌 잔액의 합이 이체 금액만큼 줄어 보인다.
④ 두 줄을 같은 `transfer_id`로 묶어 두면 짝을 확인할 수 있다.

#### SQLD 실전 12-09 ■

범위: 데이터 모델과 SQL > Null 속성의 이해

계좌 금리 표 `rates`다. 결과로 옳은 것은?

| account_no | interest_rate |
|---|---|
| A | 3 |
| B | NULL |
| C | 2 |
| D | NULL |

```sql
SELECT AVG(interest_rate) AS avg_rate,
       AVG(NVL(interest_rate, 0)) AS avg_nvl,
       SUM(interest_rate) / COUNT(*) AS sum_div_all
FROM rates;
```

① 2.5, 1.25, 1.25
② 2.5, 2.5, 1.25
③ 1.25, 1.25, 1.25
④ NULL, 1.25, 2.5

#### SQLD 실전 12-10

범위: 데이터 모델과 SQL > 본질식별자 vs 인조식별자

다온은행 거래 표는 일련번호 `txn_id`를 기본 키로 쓴다. 옳지 **않은**
것은?

① `txn_id`는 인조식별자다.
② (account_id, txn_at)를 본질식별자 후보로 보려면 같은 계좌·같은
   시각의 거래가 없어야 한다.
③ 같은 거래가 두 번 들어가도 기본 키만으로는 막지 못한다.
④ 인조식별자를 기본 키로 두면 업무 값의 중복도 저절로 막힌다.

---

## 2과목 SQL 기본 및 활용

### SQL 기본

#### SQLD 실전 12-11

범위: SQL 기본 > 관계형 데이터베이스 개요

SQLD 수험서의 분류 기준으로, SQL 문장의 종류를 짝지은 것으로 옳지 **않은** 것은?

① INSERT, MERGE — DML
② GRANT, REVOKE — DCL
③ DELETE, TRUNCATE — DML
④ COMMIT, SAVEPOINT — TCL

#### SQLD 실전 12-12 ■

범위: SQL 기본 > SELECT 문

별빛농장 접속 기기 표 `logins`다. (가)의 결과 행 수와 (나)의 결과
값으로 옳은 것은?

| player_id | device |
|---|---|
| 7 | 폰 |
| 7 | 폰 |
| 7 | NULL |
| 7 | NULL |
| 9 | 태블릿 |
| 9 | 폰 |

```sql
-- (가)
SELECT DISTINCT player_id, device
FROM logins;
-- (나)
SELECT COUNT(DISTINCT device) AS device_kinds
FROM logins;
```

① 4, 2 ② 4, 3 ③ 3, 2 ④ 6, 3

#### SQLD 실전 12-13 ■

범위: SQL 기본 > SELECT 문

Oracle에서 오류가 나는 것은?

```sql
-- ①
SELECT product_name AS "상품 이름"
FROM products;
-- ②
SELECT price * 2 AS double_price
FROM products
ORDER BY double_price;
-- ③
SELECT p.product_name
FROM products p;
-- ④
SELECT price * 2 AS double_price
FROM products
WHERE double_price > 50000;
```

#### SQLD 실전 12-14 ■

범위: SQL 기본 > 함수

Oracle에서 실행한 결과로 옳은 것은?

```sql
SELECT SUBSTR('별빛농장-2026', 3, 2) AS r1,
       LENGTH(TRIM('  씨앗  ')) AS r2,
       '씨앗' || NULL AS r3,
       LENGTH('') AS r4
FROM DUAL;
```

① 농장, 6, NULL, 0
② 농장, 2, 씨앗, NULL
③ 빛농, 2, 씨앗, 0
④ 농장, 2, NULL, NULL

#### SQLD 실전 12-15 ■

범위: SQL 기본 > 함수

Oracle에서 실행한 결과로 옳은 것은?

```sql
SELECT ROUND(-2.5) AS r1,
       TRUNC(-2.5) AS r2,
       CEIL(-2.5) AS r3,
       FLOOR(-2.5) AS r4
FROM DUAL;
```

① -3, -2, -2, -3
② -2, -2, -2, -3
③ -3, -3, -2, -3
④ -3, -2, -3, -2

#### SQLD 실전 12-16 ■

범위: SQL 기본 > 함수

계좌 10078은 개설일 2025-07-03, 해지일 2025-12-05다(둘 다 DATE,
시각은 00:00:00). 결과로 옳은 것은?

```sql
SELECT closed_date - opened_date AS days_open,
       TO_CHAR(opened_date + 7, 'YYYY-MM-DD') AS week_later,
       TO_CHAR(opened_date + 1 / 24, 'HH24:MI') AS hour_later
FROM accounts
WHERE account_id = 10078;
```

① 5, 2025-07-10, 00:00
② 155, 2025-07-09, 01:00
③ 155, 2025-07-10, 01:00
④ 156, 2025-07-10, 00:00

#### SQLD 실전 12-17 ■

범위: SQL 기본 > 함수

`customers` 41명의 등급은 VIP 5, 골드 5, 실버 17, 일반 13명이고
1명은 NULL이다. 결과로 옳은 것은?

```sql
SELECT COUNT(NULLIF(grade, '실버')) AS not_silver,
       SUM(CASE WHEN NVL(grade, '일반') = '일반'
                THEN 1 ELSE 0 END) AS basic_count
FROM customers;
```

① 24, 13 ② 23, 14 ③ 24, 14 ④ 23, 13

#### SQLD 실전 12-18 ■

범위: SQL 기본 > 함수

상품 40가지 중 5만 원 이상은 2가지, 3만 원 이상 5만 원 미만은
9가지다. 결과로 옳은 것은?

```sql
SELECT CASE WHEN price >= 30000 THEN '중'
            WHEN price >= 50000 THEN '고'
            ELSE '저'
       END AS price_band,
       COUNT(*) AS product_count
FROM products
GROUP BY CASE WHEN price >= 30000 THEN '중'
              WHEN price >= 50000 THEN '고'
              ELSE '저'
         END
ORDER BY price_band;
```

① 고 2 · 저 29 · 중 9
② 고 2 · 저 31 · 중 7
③ 저 29 · 중 9
④ 저 29 · 중 11

#### SQLD 실전 12-19 ■

범위: SQL 기본 > WHERE 절

주문 43건의 `coupon_code`는 NULL 29건, 'WELCOME10' 8건, 그 밖의
코드 6건이다. (가)·(나)의 결과로 옳은 것은?

```sql
-- (가)
SELECT COUNT(*) AS row_count
FROM orders
WHERE coupon_code <> 'WELCOME10';
-- (나)
SELECT COUNT(*) AS row_count
FROM orders
WHERE coupon_code NOT IN ('WELCOME10', NULL);
```

① 35, 35 ② 6, 6 ③ 6, 0 ④ 35, 0

#### SQLD 실전 12-20 ■

범위: SQL 기본 > WHERE 절

쿠폰 코드 표 `codes`의 `code` 값은 'NOV11', 'NOV_11', 'NOVX11',
'NOV1', 'N0V11'(둘째 글자는 숫자 0)이다. (가)·(나)의 결과로 옳은 것은?

```sql
-- (가)
SELECT COUNT(*) AS row_count
FROM codes
WHERE code LIKE 'NOV_1%';
-- (나)
SELECT COUNT(*) AS row_count
FROM codes
WHERE code LIKE 'NOV%1';
```

① 3, 4 ② 1, 4 ③ 3, 3 ④ 2, 4

#### SQLD 실전 12-21 ■

범위: SQL 기본 > WHERE 절

도서는 8가지(2만 원 이상 1가지), 식품은 8가지(2만 원 이상
2가지)다. 결과로 옳은 것은?

```sql
SELECT COUNT(*) AS row_count
FROM products
WHERE category = '도서'
   OR category = '식품'
  AND price >= 20000;
```

① 3 ② 16 ③ 2 ④ 10

#### SQLD 실전 12-22 ■

범위: SQL 기본 > GROUP BY, HAVING 절

새싹마켓 회원 표 `members`다. 결과로 옳은 것은?

| customer_id | city | grade |
|---|---|---|
| 1 | 경기 | 실버 |
| 2 | 경기 | VIP |
| 3 | 경기 | 일반 |
| 4 | 서울 | 골드 |
| 5 | 서울 | NULL |
| 6 | 서울 | 일반 |

```sql
SELECT city,
       COUNT(*) AS member_count
FROM members
WHERE grade <> '일반'
GROUP BY city
HAVING COUNT(*) >= 2
ORDER BY city;
```

① 경기 3 · 서울 3
② 경기 2
③ 경기 2 · 서울 2
④ 결과 없음(0행)

#### SQLD 실전 12-23 ■

범위: SQL 기본 > GROUP BY, HAVING 절

Oracle에서 오류가 나는 것은?

```sql
-- ①
SELECT category, MAX(AVG(price)) AS max_avg_price
FROM products
GROUP BY category;
-- ②
SELECT MAX(AVG(price)) AS max_avg_price
FROM products
GROUP BY category;
-- ③
SELECT COUNT(*) AS product_count
FROM products
HAVING COUNT(*) > 10;
-- ④
SELECT category, AVG(price) AS avg_price
FROM products
GROUP BY category
HAVING MAX(price) > 50000;
```

#### SQLD 실전 12-24 ■

범위: SQL 기본 > GROUP BY, HAVING 절

`orders.status`에는 '완료'·'취소'·'환불'만 있다. (가)·(나)의 결과로
옳은 것은?

```sql
-- (가)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sum
FROM orders
WHERE status = '반품';
-- (나)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sum
FROM orders
WHERE status = '반품'
GROUP BY status;
```

① (가) 1행(0, 0), (나) 0행
② (가) 0행, (나) 0행
③ (가) 1행(0, NULL), (나) 0행
④ (가) 1행(0, NULL), (나) 1행(0, NULL)

#### SQLD 실전 12-25 ■

범위: SQL 기본 > ORDER BY 절

계좌 14개 중 금리가 있는 것은 10004(3.10)와 10020(2.90)뿐이고
나머지는 NULL이다. 번호가 가장 작은 계좌 셋은 10001·10002·10003이다.
Oracle에서 실행한 결과의 `account_id`로 옳은 것은?

```sql
SELECT account_id, interest_rate
FROM accounts
ORDER BY interest_rate DESC, account_id
FETCH FIRST 3 ROWS ONLY;
```

① 10004, 10020, 10001
② 10001, 10002, 10003
③ 10020, 10004, 10001
④ 10004, 10020, 10078

#### SQLD 실전 12-26 ■

범위: SQL 기본 > ORDER BY 절

Oracle에서 오류가 나는 것은?

```sql
-- ①
SELECT category, COUNT(*) AS cnt
FROM products
GROUP BY category
ORDER BY cnt;
-- ②
SELECT category, COUNT(*)
FROM products
GROUP BY category
ORDER BY 2 DESC;
-- ③
SELECT product_name
FROM products
ORDER BY price;
-- ④
SELECT category, COUNT(*)
FROM products
GROUP BY category
ORDER BY price;
```

#### SQLD 실전 12-27 ■

범위: SQL 기본 > 조인

상품 40가지의 가격은 6,900원부터 89,000원까지이고, 6만 원 이상은
1가지다. 가격대 표 `bands`로 이은 결과의 행 수, 곧 `row_count` 값은?

| band | low_price | high_price |
|---|---|---|
| 저 | 0 | 19999 |
| 중 | 20000 | 39999 |
| 고 | 40000 | 59999 |

```sql
SELECT COUNT(*) AS row_count
FROM products p
INNER JOIN bands b
        ON p.price BETWEEN b.low_price AND b.high_price;
```

① 40 ② 120 ③ 39 ④ 3

#### SQLD 실전 12-28 ■

범위: SQL 기본 > 조인

주문 10021의 `total_amount`는 129,200원이고, 주문상품은 4줄이다.
결과로 옳은 것은?

```sql
SELECT COUNT(*) AS row_count,
       SUM(o.total_amount) AS amount_sum
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_id = 10021;
```

① 4, 516,800
② 4, 129,200
③ 1, 129,200
④ 1, 516,800

#### SQLD 실전 12-29 ■

범위: SQL 기본 > 표준 조인

지점 8곳 중 계좌가 있는 지점은 5곳이다. 계좌 14개는 모두 그 5곳 가운데
한 지점에 속하며, 그중 예금 계좌는 1개다. (가)·(나)의 결과로 옳은 것은?

```sql
-- (가)
SELECT COUNT(*) AS row_count
FROM branches b
LEFT OUTER JOIN accounts a
             ON a.branch_id = b.branch_id
            AND a.product_type = '예금';
-- (나)
SELECT COUNT(*) AS row_count
FROM branches b
FULL OUTER JOIN accounts a
             ON a.branch_id = b.branch_id;
```

① 1, 14 ② 8, 14 ③ 1, 17 ④ 8, 17

#### SQLD 실전 12-30 ■

범위: SQL 기본 > 표준 조인

Oracle에서 오류가 나는 것은?

```sql
-- ①
SELECT COUNT(*) AS row_count
FROM branches
CROSS JOIN accounts;
-- ②
SELECT b.branch_name, a.account_id
FROM branches b
CROSS JOIN accounts a ON a.branch_id = b.branch_id;
-- ③
SELECT branch_name, account_id
FROM branches
INNER JOIN accounts USING (branch_id);
-- ④
SELECT b.branch_name, a.account_id
FROM branches b
LEFT OUTER JOIN accounts a ON a.branch_id = b.branch_id;
```

### SQL 활용

#### SQLD 실전 12-31 ■

범위: SQL 활용 > 서브쿼리

별빛농장 아이템 표 `items`다. (가)·(나)의 결과로 옳은 것은?

| item_name | category | price |
|---|---|---|
| 당근 씨앗 | 씨앗 | 100 |
| 감자 씨앗 | 씨앗 | 300 |
| 기본 비료 | 비료 | 1000 |
| 고급 비료 | 비료 | 2000 |
| 특급 비료 | 비료 | 3000 |
| 황금 물뿌리개 | 도구 | 5000 |

```sql
-- (가)
SELECT COUNT(*) AS row_count
FROM items i
WHERE i.price > (SELECT AVG(s.price)
                 FROM items s
                 WHERE s.category = i.category);
-- (나)
SELECT COUNT(*) AS row_count
FROM items i
WHERE i.price > (SELECT AVG(s.price)
                 FROM items s);
```

① 2, 3 ② 3, 2 ③ 2, 2 ④ 1, 3

#### SQLD 실전 12-32 ■

범위: SQL 활용 > 서브쿼리

Oracle에서 오류가 나는 것은? (상품 분류는 다섯 가지다)

```sql
-- ①
SELECT product_name
FROM products
WHERE price = (SELECT MAX(price) FROM products);
-- ②
SELECT product_name
FROM products
WHERE price IN (SELECT MAX(price)
                FROM products
                GROUP BY category);
-- ③
SELECT product_name
FROM products
WHERE price = (SELECT MAX(price)
               FROM products
               GROUP BY category);
-- ④
SELECT product_name
FROM products
WHERE price > ALL (SELECT price
                   FROM products
                   WHERE category = '도서');
```

#### SQLD 실전 12-33 ■

범위: SQL 활용 > 집합 연산자

새싹마켓 10월 쿠폰 표 `oct`와 11월 쿠폰 표 `nov`다(열은
`coupon_code` 하나). (가)~(다)의 결과 행 수로 옳은 것은?

- `oct`: 'WELCOME10', 'WELCOME10', 'FALL2026', NULL, 'VIPONLY'
- `nov`: 'FALL2026', NULL, 'NOV11'

```sql
-- (가)
SELECT coupon_code FROM oct
MINUS
SELECT coupon_code FROM nov;
-- (나)
SELECT coupon_code FROM oct
INTERSECT
SELECT coupon_code FROM nov;
-- (다)
SELECT coupon_code FROM oct
UNION ALL
SELECT coupon_code FROM nov;
```

① 3, 1, 8 ② 2, 2, 8 ③ 2, 1, 6 ④ 3, 2, 6

#### SQLD 실전 12-34 ■

범위: SQL 활용 > 집합 연산자

Oracle에서 오류가 나는 것은?

```sql
-- ①
SELECT customer_id FROM customers
UNION
SELECT customer_id FROM orders
ORDER BY customer_id;
-- ②
SELECT city AS place FROM customers
UNION
SELECT region FROM branches
ORDER BY place;
-- ③
SELECT customer_id FROM customers
MINUS
SELECT customer_id FROM orders;
-- ④
SELECT customer_id, name FROM customers
UNION
SELECT customer_id FROM orders;
```

#### SQLD 실전 12-35 ■

범위: SQL 활용 > 그룹 함수

주문의 결제 수단은 3가지이고, (결제 수단, 상태) 조합은 6가지다.
결과는?

```sql
SELECT COUNT(*) AS row_count
FROM (SELECT pay_method, status, COUNT(*) AS order_count
      FROM orders
      GROUP BY ROLLUP (pay_method, status));
```

① 10 ② 13 ③ 9 ④ 6

#### SQLD 실전 12-36 ■

범위: SQL 활용 > 그룹 함수

계좌가 있는 지점의 지역은 4곳, 계좌 상품 종류는 3가지, (지역, 상품
종류) 조합은 6가지다. (가)·(나)의 결과로 옳은 것은?

```sql
-- (가)
SELECT COUNT(*) AS row_count
FROM (SELECT b.region, a.product_type, COUNT(*) AS account_count
      FROM accounts a
      INNER JOIN branches b ON b.branch_id = a.branch_id
      GROUP BY CUBE (b.region, a.product_type));
-- (나)
SELECT COUNT(*) AS row_count
FROM (SELECT b.region, a.product_type, COUNT(*) AS account_count
      FROM accounts a
      INNER JOIN branches b ON b.branch_id = a.branch_id
      GROUP BY GROUPING SETS (b.region, a.product_type));
```

① 11, 7 ② 14, 7 ③ 14, 8 ④ 12, 8

#### SQLD 실전 12-37 ■

범위: SQL 활용 > 윈도우 함수

별빛농장 일별 결제 표 `sales`다. 결과의 `running_sum`을 위에서부터
적은 것은?

| sale_day | amount |
|---|---|
| 2026-11-01 | 1000 |
| 2026-11-02 | 500 |
| 2026-11-02 | 300 |
| 2026-11-03 | 200 |

```sql
SELECT sale_day,
       amount,
       SUM(amount) OVER (ORDER BY sale_day) AS running_sum
FROM sales
ORDER BY sale_day, amount DESC;
```

① 1000, 1500, 1800, 2000
② 1000, 500, 300, 200
③ 2000, 2000, 2000, 2000
④ 1000, 1800, 1800, 2000

#### SQLD 실전 12-38 ■

범위: SQL 활용 > 윈도우 함수

계좌 10017의 거래는 시각 순으로 아래 넷이다. 결과의 `diff`를
위에서부터 적은 것은?

| txn_id | balance_after |
|---|---|
| 2139 | 620000 |
| 2235 | 600000 |
| 3666 | 584600 |
| 4435 | 484600 |

```sql
SELECT txn_id,
       balance_after,
       balance_after - LAG(balance_after)
           OVER (ORDER BY txn_at) AS diff
FROM transactions
WHERE account_id = 10017
ORDER BY txn_at;
```

① 0, -20000, -15400, -100000
② 620000, -20000, -15400, -100000
③ NULL, -20000, -15400, -100000
④ -20000, -15400, -100000, NULL

#### SQLD 실전 12-39 ■

범위: SQL 활용 > Top N 쿼리

주문 43건의 `total_amount`를 작은 순서로 놓으면 6,900, 12,900,
15,800, 15,800, 16,000, …이다. (가)~(다)의 결과 행 수로 옳은 것은?

```sql
-- (가)
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount
FETCH FIRST 3 ROWS ONLY;
-- (나)
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount
FETCH FIRST 3 ROWS WITH TIES;
-- (다)
SELECT order_id, total_amount
FROM (SELECT order_id, total_amount
      FROM orders
      ORDER BY total_amount)
WHERE ROWNUM <= 3
  AND total_amount = 15800;
```

① 3, 4, 2 ② 3, 3, 2 ③ 3, 4, 1 ④ 3, 3, 1

#### SQLD 실전 12-40 ■

범위: SQL 활용 > 계층형 질의와 셀프 조인

푸른시 `regions`는 시 → 구 → 동이 `parent_id`로 이어진다. 강물구(20)
아래에 동이 6곳 있고, 조약돌동(203)은 강물구 아래, 강물구는
푸른시(1) 아래다. (가)·(나)의 결과 행 수로 옳은 것은?

```sql
-- (가)
SELECT LEVEL, region_name
FROM regions
START WITH region_id = 20
CONNECT BY PRIOR region_id = parent_id;
-- (나)
SELECT LEVEL, region_name
FROM regions
START WITH region_id = 203
CONNECT BY region_id = PRIOR parent_id;
```

① 6, 3 ② 7, 1 ③ 7, 3 ④ 29, 3

#### SQLD 실전 12-41 ■

범위: SQL 활용 > 계층형 질의와 셀프 조인

`regions` 29행은 시 1곳(`parent_id`가 NULL), 구 4곳, 동 24곳이고,
`region_level` 값은 각각 '시'·'구'·'동'이다.
(가)·(나)의 결과로 옳은 것은?

```sql
-- (가)
SELECT COUNT(*) AS row_count
FROM regions c
INNER JOIN regions p ON p.region_id = c.parent_id;
-- (나)
SELECT COUNT(*) AS row_count
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
       AND region_level <> '구';
```

① 29, 25 ② 28, 1 ③ 28, 25 ④ 29, 1

#### SQLD 실전 12-42 ■

범위: SQL 활용 > PIVOT 절과 UNPIVOT절

`population`에서 동 201~206은 동마다 2024~2026년 3행씩, 모두
18행이다. `households`(세대 수)는 18행이 모두 다르다. (가)·(나)의
결과 행 수로 옳은 것은?

```sql
-- (가)
SELECT *
FROM (SELECT region_id, year, population
      FROM population
      WHERE region_id BETWEEN 201 AND 206)
PIVOT (SUM(population) FOR year IN (2024, 2025, 2026))
ORDER BY region_id;
-- (나)
SELECT *
FROM (SELECT region_id, year, population, households
      FROM population
      WHERE region_id BETWEEN 201 AND 206)
PIVOT (SUM(population) FOR year IN (2024, 2025, 2026))
ORDER BY region_id, households;
```

① 6, 6 ② 18, 18 ③ 3, 6 ④ 6, 18

#### SQLD 실전 12-43 ■

범위: SQL 활용 > PIVOT 절과 UNPIVOT절

별빛농장 계절별 수확 표 `crops`다. (가)·(나)의 결과 행 수로 옳은
것은?

| player_id | spring | summer | fall |
|---|---|---|---|
| 7 | 3 | NULL | 5 |
| 9 | NULL | 2 | 4 |

```sql
-- (가)
SELECT player_id, season, harvest
FROM crops
UNPIVOT (harvest FOR season IN (spring, summer, fall))
ORDER BY player_id, season;
-- (나)
SELECT player_id, season, harvest
FROM crops
UNPIVOT INCLUDE NULLS
    (harvest FOR season IN (spring, summer, fall))
ORDER BY player_id, season;
```

① 4, 6 ② 6, 6 ③ 4, 4 ④ 6, 4

#### SQLD 실전 12-44 ■

범위: SQL 활용 > 정규 표현식

결과로 옳은 것은?

```sql
SELECT REGEXP_SUBSTR('FALL2026-NOV11', '[A-Z]+', 1, 2) AS r1,
       REGEXP_COUNT('FALL2026-NOV11', '[0-9]+') AS r2,
       REGEXP_REPLACE('FALL2026-NOV11', '[0-9]', '') AS r3
FROM DUAL;
```

① FALL, 6, FALL-NOV
② NOV, 6, FALLNOV
③ NOV, 2, FALL-NOV
④ NOV, 6, FALL-NOV

### 관리 구문

#### SQLD 실전 12-45

범위: 관리 구문 > DML

Oracle의 DML에 대한 설명으로 옳지 **않은** 것은?

① INSERT … SELECT로 여러 행을 한 번에 넣을 수 있다.
② UPDATE에 WHERE가 없으면 모든 행이 바뀐다.
③ DELETE로 모든 행을 지워도 테이블 구조는 남는다.
④ MERGE는 조건에 맞는 행은 UPDATE하고, 맞지 않는 행은 DELETE한다.

#### SQLD 실전 12-46 ■

범위: 관리 구문 > DML

장바구니 표 `exam_cart`(기본 키 `product_id`)에 (101, 수량 1),
(110, 수량 2) 두 행이 있다. MERGE 뒤 SELECT의 결과로 옳은 것은?

```sql
MERGE INTO exam_cart c
USING (SELECT 110 AS product_id, 3 AS quantity FROM DUAL
       UNION ALL
       SELECT 125, 1 FROM DUAL) s
   ON (c.product_id = s.product_id)
 WHEN MATCHED THEN
      UPDATE SET c.quantity = c.quantity + s.quantity
 WHEN NOT MATCHED THEN
      INSERT (product_id, quantity)
      VALUES (s.product_id, s.quantity);

SELECT COUNT(*) AS row_count,
       SUM(quantity) AS quantity_sum
FROM exam_cart;
```

① 2, 6 ② 3, 7 ③ 3, 5 ④ 4, 7

#### SQLD 실전 12-47 ■

범위: 관리 구문 > TCL

빈 테이블 `exam_tcl`(열 `n` 하나)에 Oracle에서 차례로 실행했다. 마지막
SELECT의 결과로 옳은 것은?

```sql
INSERT INTO exam_tcl VALUES (1);
SAVEPOINT sp_a;
INSERT INTO exam_tcl VALUES (2);
SAVEPOINT sp_b;
INSERT INTO exam_tcl VALUES (3);
ROLLBACK TO SAVEPOINT sp_a;
INSERT INTO exam_tcl VALUES (4);
COMMIT;
SELECT COUNT(*) AS row_count, SUM(n) AS n_sum FROM exam_tcl;
```

① 1, 1 ② 3, 7 ③ 2, 5 ④ 4, 10

#### SQLD 실전 12-48 ■

범위: 관리 구문 > TCL

Oracle에서 차례로 실행했다. 마지막 SELECT의 결과(`row_count`)는?

```sql
CREATE TABLE exam_ddl (n NUMBER(5));
INSERT INTO exam_ddl VALUES (10);
INSERT INTO exam_ddl VALUES (20);
CREATE TABLE exam_tmp (x NUMBER(5));
INSERT INTO exam_ddl VALUES (30);
ROLLBACK;
SELECT COUNT(*) AS row_count FROM exam_ddl;
```

① 2 ② 0 ③ 3 ④ 1

#### SQLD 실전 12-49 ■

범위: 관리 구문 > DDL

아래 테이블을 만들고 (1, '토끼', 20)을 넣었다. ①부터 차례로 실행할 때
오류가 나는 것은?

```sql
CREATE TABLE exam_member (
  member_id  NUMBER(5)          PRIMARY KEY,
  nickname   VARCHAR2(10 CHAR)  UNIQUE,
  age        NUMBER(3)          CHECK (age >= 14)
);
```

① `INSERT INTO exam_member VALUES (2, NULL, 30);`
② `INSERT INTO exam_member VALUES (3, NULL, NULL);`
③ `INSERT INTO exam_member VALUES (4, '곰', 14);`
④ `INSERT INTO exam_member VALUES (NULL, '여우', 15);`

#### SQLD 실전 12-50

범위: 관리 구문 > DCL

Oracle 객체 권한에 대한 설명으로 옳지 **않은** 것은? (A, B, C는
사용자)

① `GRANT SELECT ON orders TO B`를 받은 B는 orders를 조회할 수 있다.
② A가 WITH GRANT OPTION으로 B에게 준 권한을 회수해도, B가 C에게 준
   권한은 남는다.
③ 롤(ROLE)에 권한을 모아 주면 여러 사용자의 권한을 한 번에 관리할
   수 있다.
④ WITH GRANT OPTION으로 받은 사용자는 그 권한을 다른 사용자에게 줄
   수 있다.
