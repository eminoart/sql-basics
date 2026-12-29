-- 11장 관리 구문: 테이블을 만들고, 고치고, 되돌리기
-- Workbench study 연결에서 위부터 한 문장씩 실행한다(커서 문장 실행).
-- 바꾸는 것은 모두 sandbox 안이다. bank·shop은 읽기만 한다.
-- 끝나면 ch11_cleanup.sql로 이 장에서 만든 것을 지운다.
-- 처음부터 다시 하려면 ch11_cleanup.sql을 먼저 실행한다.

-- ■ 1절 연습장 sandbox 만들기
-- 예측: 오류 없음 / 실제: 영향 1행
CREATE DATABASE IF NOT EXISTS sandbox;

-- 이 줄 다음부터 모든 문장이 sandbox 안에서 실행됩니다.
-- 예측: 오류 없음 / 실제: 영향 0행
USE sandbox;

-- 안전장치: 키 열을 쓰는 WHERE가 없는 UPDATE·DELETE를 막습니다.
-- Workbench를 다시 열면 꺼지니 열 때마다 실행합니다.
-- 예측: 오류 없음 / 실제: 영향 0행
SET SQL_SAFE_UPDATES = 1;

-- 지금 DB, 안전장치, 자동 커밋
-- 예측: sandbox, 1, 1 / 실제: 1행 (sandbox, 1, 1)
SELECT DATABASE() AS db,
       @@sql_safe_updates AS safe_updates,
       @@autocommit AS autocommit;

-- ■ 2절 테이블 만들기와 제약조건
-- 다온은행 계좌를 옮겨 담을 표. 규칙은 넣기 전에 걸어 둡니다.
-- 예측: 오류 없음 / 실제: 영향 0행
CREATE TABLE accounts (
  account_id    INT          NOT NULL,
  product_type  VARCHAR(10)  NOT NULL,
  balance       BIGINT       NOT NULL DEFAULT 0,
  status        VARCHAR(10)  NOT NULL DEFAULT '정상',
  PRIMARY KEY (account_id),
  CONSTRAINT chk_balance CHECK (balance >= 0)
);

-- 해지하지 않은 계좌만 옮깁니다. status를 빼면 DEFAULT '정상'이 들어갑니다.
-- 예측: 507행 / 실제: 영향 507행
INSERT INTO accounts (account_id, product_type, balance)
SELECT account_id, product_type, balance
FROM bank.accounts
WHERE closed_date IS NULL;

-- 옮긴 계좌 수와 잔액 합(4장 마감 잔액 합계와 같은가)
-- 예측: 507, 2604294400 / 실제: 1행 (507, 2604294400)
SELECT COUNT(*) AS account_count,
       SUM(balance) AS total_balance
FROM accounts;

-- 기본 키: 이미 있는 계좌 번호
-- 예측: 오류 / 실제: 오류 1062
INSERT INTO accounts (account_id, product_type, balance)
VALUES (10213, '입출금', 0);

-- NOT NULL: 상품 종류를 비움
-- 예측: 오류 / 실제: 오류 1048
INSERT INTO accounts (account_id, product_type, balance)
VALUES (99001, NULL, 0);

-- CHECK: 잔액이 음수
-- 예측: 오류 / 실제: 오류 3819
INSERT INTO accounts (account_id, product_type, balance)
VALUES (99001, '입출금', -1);

-- DEFAULT: 잔액과 상태를 빼고 넣기
-- 예측: 1행 / 실제: 영향 1행
INSERT INTO accounts (account_id, product_type)
VALUES (99001, '입출금');

-- 예측: 0과 정상 / 실제: 1행 (99001, 입출금, 0, 정상)
SELECT *
FROM accounts
WHERE account_id = 99001;

-- 9장에서 넘긴 숙제: 새싹마켓 고객과 주문을 옮겨 외래 키 걸기
-- 예측: 오류 없음 / 실제: 영향 0행
CREATE TABLE shop_customers (
  customer_id  INT          NOT NULL,
  name         VARCHAR(20)  NOT NULL,
  grade        VARCHAR(10)  NULL,
  PRIMARY KEY (customer_id)
);

-- 예측: 200행 / 실제: 영향 200행
INSERT INTO shop_customers (customer_id, name, grade)
SELECT customer_id, name, grade
FROM shop.customers;

-- 예측: 오류 없음 / 실제: 영향 0행
CREATE TABLE shop_orders (
  order_id      INT          NOT NULL,
  customer_id   INT          NOT NULL,
  status        VARCHAR(10)  NOT NULL,
  total_amount  INT          NOT NULL,
  PRIMARY KEY (order_id)
);

-- 예측: 2003행 / 실제: 영향 2003행
INSERT INTO shop_orders (order_id, customer_id, status, total_amount)
SELECT order_id, customer_id, status, total_amount
FROM shop.orders;

-- 외래 키: 주문의 고객 번호는 고객 표에 있어야 한다
-- 예측: 오류 없음 / 실제: 오류 1452
ALTER TABLE shop_orders
  ADD CONSTRAINT fk_orders_customer
  FOREIGN KEY (customer_id)
  REFERENCES shop_customers (customer_id);

-- 외래 키는 걸리지 않았고 주문은 그대로입니다.
-- 예측: 2003 / 실제: 1행 (2003)
SELECT COUNT(*) AS order_count
FROM shop_orders;

-- 걸리게 하는 주문: 고객 표에 없는 번호(5장의 901~903번)
-- 예측: 3행 / 실제: 3행
SELECT o.customer_id,
       COUNT(*) AS order_count
FROM shop_orders o
LEFT JOIN shop_customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
GROUP BY o.customer_id
ORDER BY o.customer_id;

-- 처음부터 외래 키를 걸어 둔 표로 옮기면? 먼저 비웁니다.
-- (WHERE 없는 DELETE는 안전장치가 막습니다. TRUNCATE는 4절에서 다시)
-- 예측: 오류 없음 / 실제: 영향 0행
TRUNCATE TABLE shop_orders;

-- 빈 표에는 외래 키가 걸립니다.
-- 예측: 오류 없음 / 실제: 영향 0행
ALTER TABLE shop_orders
  ADD CONSTRAINT fk_orders_customer
  FOREIGN KEY (customer_id)
  REFERENCES shop_customers (customer_id);

-- 같은 2,003건을 다시 옮깁니다.
-- 예측: 1995행(8건만 빠짐) / 실제: 오류 1452
INSERT INTO shop_orders (order_id, customer_id, status, total_amount)
SELECT order_id, customer_id, status, total_amount
FROM shop.orders;

-- 8건만 빠졌을까요?
-- 예측: 1995 / 실제: 1행 (0)
SELECT COUNT(*) AS order_count
FROM shop_orders;

-- 처리 방법을 고르기 전에 숫자만 대 봅니다(고르는 일은 업무가 정합니다).
-- 전체 / 옮길 수 있음 / 걸림 / 걸리게 하는 고객 번호 수
-- 예측: 2003, 1995, 8, 3 / 실제: 1행 (2003, 1995, 8, 3)
SELECT COUNT(*) AS all_orders,
       COUNT(c.customer_id) AS can_move,
       COUNT(*) - COUNT(c.customer_id) AS blocked,
       COUNT(DISTINCT o.customer_id)
         - COUNT(DISTINCT c.customer_id) AS unknown_ids
FROM shop.orders o
LEFT JOIN shop_customers c ON c.customer_id = o.customer_id;

-- (주문, 상품) 짝: 9장 보조식별자를 UNIQUE로
-- 예측: 오류 없음 / 실제: 영향 0행
CREATE TABLE shop_order_items (
  order_item_id  INT  NOT NULL,
  order_id       INT  NOT NULL,
  product_id     INT  NOT NULL,
  quantity       INT  NOT NULL,
  PRIMARY KEY (order_item_id),
  CONSTRAINT uq_order_product UNIQUE (order_id, product_id)
);

-- 겹치는 짝이 없으니(9장 0행) 모두 들어갑니다.
-- 예측: 3467행 / 실제: 영향 3467행
INSERT INTO shop_order_items
  (order_item_id, order_id, product_id, quantity)
SELECT order_item_id, order_id, product_id, quantity
FROM shop.order_items;

-- 10002번 주문에 이미 있는 121번 상품 줄을 하나 더
-- 예측: 오류 / 실제: 오류 1062
INSERT INTO shop_order_items
  (order_item_id, order_id, product_id, quantity)
VALUES (99001, 10002, 121, 1);

-- ■ 3절 넣고, 고치고, 지우기
-- 바꾸기 전에 같은 WHERE로 먼저 봅니다.
-- 예측: 1행 / 실제: 1행 (99001, 입출금, 0, 정상)
SELECT *
FROM accounts
WHERE account_id = 99001;

-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET status = '휴면'
WHERE account_id = 99001;

-- WHERE를 빠뜨리면 안전장치가 막습니다(모든 계좌가 휴면이 될 뻔).
-- 예측: 오류 / 실제: 오류 1175
UPDATE accounts
SET status = '휴면';

-- 휴면은 여전히 한 계좌
-- 예측: 1 / 실제: 1행 (1)
SELECT COUNT(*) AS dormant_count
FROM accounts
WHERE status = '휴면';

-- 있으면 고치고 없으면 넣기(Oracle MERGE의 짝).
-- 99001은 있으니 상태만 '정상'으로, 99002는 없으니 새로 넣습니다.
-- 예측: 2행 / 실제: 영향 3행
INSERT INTO accounts (account_id, product_type, status)
VALUES (99001, '입출금', '정상'),
       (99002, '적금', '정상') AS new
ON DUPLICATE KEY UPDATE status = new.status;

-- 예측: 2행 / 실제: 2행
SELECT *
FROM accounts
WHERE account_id IN (99001, 99002)
ORDER BY account_id;

-- 지우기 전에도 같은 WHERE로 먼저 셉니다.
-- 예측: 2 / 실제: 1행 (2)
SELECT COUNT(*) AS target_count
FROM accounts
WHERE account_id IN (99001, 99002);

-- 예측: 2행 / 실제: 영향 2행
DELETE FROM accounts
WHERE account_id IN (99001, 99002);

-- 예측: 507 / 실제: 1행 (507)
SELECT COUNT(*) AS account_count
FROM accounts;

-- ■ 4절 트랜잭션: 이체를 묶고 되돌리기
-- 9장 첫 이체(transfer_id 1): 10213 → 10419, 50,000원
-- 예측: 2행 / 실제: 2행
SELECT account_id,
       balance
FROM accounts
WHERE account_id IN (10213, 10419)
ORDER BY account_id;

-- 두 계좌 합: 이체 앞뒤로 같아야 합니다.
-- 예측: 1619300 / 실제: 1행 (1619300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- 여는 장면: 묶지 않고 두 줄을 차례로
-- 출금 줄
-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance - 50000
WHERE account_id = 10213;

-- 입금 줄(출금 줄을 복사해 번호만 바꾸고 -를 +로 안 바꿈)
-- 예측: 1행 / 실제: 오류 3819
UPDATE accounts
SET balance = balance - 50000
WHERE account_id = 10419;

-- 예측: 1619300 / 실제: 1행 (1569300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- 되돌려 볼까요?
-- 예측: 되돌아감 / 실제: 영향 0행
ROLLBACK;

-- 예측: 1619300 / 실제: 1행 (1569300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- 자동 커밋이라 출금 줄은 이미 확정됐습니다. 손으로 되돌려 놓습니다.
-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance + 50000
WHERE account_id = 10213;

-- 예측: 1619300 / 실제: 1행 (1619300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- 이번에는 묶습니다. 같은 실수를 그대로 해 봅니다.
-- 예측: 오류 없음 / 실제: 영향 0행
START TRANSACTION;

-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance - 50000
WHERE account_id = 10213;

-- 예측: 오류 / 실제: 오류 3819
UPDATE accounts
SET balance = balance - 50000
WHERE account_id = 10419;

-- 묶음 안에서는 출금만 보입니다.
-- 예측: 1569300 / 실제: 1행 (1569300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 예측: 1619300 / 실제: 1행 (1619300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- 바르게 묶어서 확정합니다.
-- 예측: 오류 없음 / 실제: 영향 0행
START TRANSACTION;

-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance - 50000
WHERE account_id = 10213;

-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance + 50000
WHERE account_id = 10419;

-- 합을 맞춘 뒤에 COMMIT
-- 예측: 1619300 / 실제: 1행 (1619300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- 예측: 오류 없음 / 실제: 영향 0행
COMMIT;

-- 예측: 1520000, 99300 / 실제: 2행
SELECT account_id,
       balance
FROM accounts
WHERE account_id IN (10213, 10419)
ORDER BY account_id;

-- SAVEPOINT: 한 묶음 안에서 일부만 되돌리기
-- 예측: 오류 없음 / 실제: 영향 0행
START TRANSACTION;

-- 첫 이체 10,000원
-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance - 10000
WHERE account_id = 10213;

-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance + 10000
WHERE account_id = 10419;

-- 예측: 오류 없음 / 실제: 영향 0행
SAVEPOINT first_done;

-- 둘째 이체 20,000원(이것만 취소할 것입니다)
-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance - 20000
WHERE account_id = 10213;

-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance + 20000
WHERE account_id = 10419;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK TO SAVEPOINT first_done;

-- 예측: 오류 없음 / 실제: 영향 0행
COMMIT;

-- 예측: 1510000, 109300 / 실제: 2행
SELECT account_id,
       balance
FROM accounts
WHERE account_id IN (10213, 10419)
ORDER BY account_id;

-- DDL은 묶음을 확정해 버립니다.
-- 예측: 오류 없음 / 실제: 영향 0행
START TRANSACTION;

-- 출금 줄만 실행한 상태에서
-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance - 30000
WHERE account_id = 10213;

-- 메모 열을 더합니다(ALTER는 DDL).
-- 예측: 오류 없음 / 실제: 영향 0행
ALTER TABLE accounts
  ADD COLUMN memo VARCHAR(50) NULL;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 예측: 1619300 / 실제: 1행 (1589300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- ALTER 앞의 출금이 확정됐습니다. 손으로 되돌려 놓습니다.
-- 예측: 1행 / 실제: 영향 1행
UPDATE accounts
SET balance = balance + 30000
WHERE account_id = 10213;

-- 예측: 1619300 / 실제: 1행 (1619300)
SELECT SUM(balance) AS pair_total
FROM accounts
WHERE account_id IN (10213, 10419);

-- DELETE·TRUNCATE·DROP: 묶어 두면 무엇이 돌아올까요?
-- 예측: 3467 / 실제: 1행 (3467)
SELECT COUNT(*) AS item_count
FROM shop_order_items;

-- 예측: 오류 없음 / 실제: 영향 0행
START TRANSACTION;

-- 예측: 2행 / 실제: 영향 2행
DELETE FROM shop_order_items
WHERE order_id = 10002;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 예측: 3467 / 실제: 1행 (3467)
SELECT COUNT(*) AS item_count
FROM shop_order_items;

-- 예측: 오류 없음 / 실제: 영향 0행
START TRANSACTION;

-- TRUNCATE는 DDL입니다(안전장치도 막지 않습니다).
-- 예측: 오류 없음 / 실제: 영향 0행
TRUNCATE TABLE shop_order_items;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 예측: 3467 / 실제: 1행 (0)
SELECT COUNT(*) AS item_count
FROM shop_order_items;

-- 예측: 오류 없음 / 실제: 영향 0행
START TRANSACTION;

-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE shop_order_items;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 예측: 3467 / 실제: 오류 1146
SELECT COUNT(*) AS item_count
FROM shop_order_items;

-- ■ 5절 권한과 뷰
-- 0장 create_user.sql이 study에게 준 권한
-- 예측: 6행 / 실제: 6행
SHOW GRANTS;

-- 상품 종류별 잔액을 보는 쿼리를 뷰로 저장합니다(6장).
-- 예측: 오류 없음 / 실제: 영향 0행
CREATE VIEW balance_by_type AS
SELECT product_type,
       COUNT(*) AS account_count,
       SUM(balance) AS total_balance
FROM accounts
GROUP BY product_type;

-- 뷰는 표처럼 SELECT 합니다. 이체를 몇 번 했어도 합은 그대로입니다.
-- 예측: 3행 / 실제: 3행
SELECT *
FROM balance_by_type
ORDER BY product_type;

-- 6절(Oracle에서 다른 점)은 ch11_oracle.sql에서 합니다.
-- 다 했으면 ch11_cleanup.sql로 이 장에서 만든 것을 지웁니다.
