-- 11장 6절 Oracle에서 다른 점
-- dbfiddle(Oracle 26ai)이면 문장 하나를 칸 하나에 넣는다
-- (칸을 나눠 둔 판: ch11_oracle_dbfiddle.sql).
-- 8장 oracle_setup.sql 없이 이 파일만으로 된다.
-- Oracle에서는 sandbox 같은 DB를 따로 만들지 않고 내 계정(스키마)에
-- 표를 만든다. 8장에서 넣은 표와 이름이 겹치지 않게 sb_를 붙였다.
-- 끝나면 ch11_oracle_cleanup.sql로 지운다.

-- ■ 6절 Oracle에서 다른 점
-- 다시 실행할 때 앞에서 만든 표를 지웁니다(처음이면 아무 일 없음).
-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE IF EXISTS sb_accounts PURGE;

-- MySQL accounts와 같은 규칙. 자료형 이름과 DEFAULT 자리가 다릅니다.
-- 예측: 오류 없음 / 실제: 영향 0행
CREATE TABLE sb_accounts (
  account_id    NUMBER(10)         NOT NULL,
  product_type  VARCHAR2(10 CHAR)  NOT NULL,
  balance       NUMBER(12)         DEFAULT 0 NOT NULL,
  status        VARCHAR2(10 CHAR)  DEFAULT '정상' NOT NULL,
  CONSTRAINT sb_accounts_pk PRIMARY KEY (account_id),
  CONSTRAINT sb_chk_balance CHECK (balance >= 0)
);

-- 이체할 두 계좌만 넣습니다(다온은행 마감 잔액).
-- 예측: 1행 / 실제: 영향 1행
INSERT INTO sb_accounts (account_id, product_type, balance)
VALUES (10213, '입출금', 1570000);

-- 예측: 1행 / 실제: 영향 1행
INSERT INTO sb_accounts (account_id, product_type, balance)
VALUES (10419, '입출금', 49300);

-- 예측: 오류 없음 / 실제: 영향 0행
COMMIT;

-- 제약조건 오류 번호(MySQL 1062·1048·3819의 짝)
-- 예측: 오류 / 실제: 오류 ORA-00001
INSERT INTO sb_accounts (account_id, product_type, balance)
VALUES (10213, '입출금', 0);

-- 예측: 오류 / 실제: 오류 ORA-01400
INSERT INTO sb_accounts (account_id, product_type, balance)
VALUES (99001, NULL, 0);

-- 예측: 오류 / 실제: 오류 ORA-02290
INSERT INTO sb_accounts (account_id, product_type, balance)
VALUES (99001, '입출금', -1);

-- 두 계좌 합
-- 예측: 1619300 / 실제: 1행 (1619300)
SELECT SUM(balance) AS pair_total
FROM sb_accounts
WHERE account_id IN (10213, 10419);

-- 여는 장면을 Oracle에서: 묶는 문장 없이 두 줄을 차례로
-- 예측: 1행 / 실제: 영향 1행
UPDATE sb_accounts
SET balance = balance - 50000
WHERE account_id = 10213;

-- 예측: 오류 / 실제: 오류 ORA-02290
UPDATE sb_accounts
SET balance = balance - 50000
WHERE account_id = 10419;

-- 예측: 1569300 / 실제: 1행 (1569300)
SELECT SUM(balance) AS pair_total
FROM sb_accounts
WHERE account_id IN (10213, 10419);

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- MySQL(자동 커밋)과 달리 출금 줄이 돌아옵니다.
-- 예측: 1569300 / 실제: 1행 (1619300)
SELECT SUM(balance) AS pair_total
FROM sb_accounts
WHERE account_id IN (10213, 10419);

-- 바르게 두 줄을 실행하고 합을 본 뒤 COMMIT
-- 예측: 1행 / 실제: 영향 1행
UPDATE sb_accounts
SET balance = balance - 50000
WHERE account_id = 10213;

-- 예측: 1행 / 실제: 영향 1행
UPDATE sb_accounts
SET balance = balance + 50000
WHERE account_id = 10419;

-- 예측: 1619300 / 실제: 1행 (1619300)
SELECT SUM(balance) AS pair_total
FROM sb_accounts
WHERE account_id IN (10213, 10419);

-- 예측: 오류 없음 / 실제: 영향 0행
COMMIT;

-- DDL은 앞의 변경까지 확정합니다(Oracle도 같습니다).
-- 예측: 1행 / 실제: 영향 1행
UPDATE sb_accounts
SET balance = balance - 30000
WHERE account_id = 10213;

-- 예측: 오류 없음 / 실제: 영향 0행
ALTER TABLE sb_accounts
  ADD (memo VARCHAR2(50 CHAR));

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 예측: 1619300 / 실제: 1행 (1589300)
SELECT SUM(balance) AS pair_total
FROM sb_accounts
WHERE account_id IN (10213, 10419);

-- 손으로 되돌려 놓고 확정합니다.
-- 예측: 1행 / 실제: 영향 1행
UPDATE sb_accounts
SET balance = balance + 30000
WHERE account_id = 10213;

-- 예측: 오류 없음 / 실제: 영향 0행
COMMIT;

-- MERGE: 있으면 고치고 없으면 넣기(MySQL ON DUPLICATE KEY UPDATE)
-- 먼저 99001을 휴면으로 넣어 둡니다.
-- 예측: 1행 / 실제: 영향 1행
INSERT INTO sb_accounts (account_id, product_type, status)
VALUES (99001, '입출금', '휴면');

-- 예측: 3행(MySQL처럼) / 실제: 영향 2행
MERGE INTO sb_accounts a
USING (SELECT 99001 AS account_id, '입출금' AS product_type,
              '정상' AS status
       FROM DUAL
       UNION ALL
       SELECT 99002, '적금', '정상'
       FROM DUAL) s
   ON (a.account_id = s.account_id)
 WHEN MATCHED THEN
      UPDATE SET a.status = s.status
 WHEN NOT MATCHED THEN
      INSERT (account_id, product_type, status)
      VALUES (s.account_id, s.product_type, s.status);

-- 예측: 2행 / 실제: 2행
SELECT account_id, product_type, balance, status
FROM sb_accounts
WHERE account_id IN (99001, 99002)
ORDER BY account_id;

-- 예측: 오류 없음 / 실제: 영향 0행
COMMIT;

-- DELETE·DROP·TRUNCATE: 무엇이 돌아올까요?
-- 예측: 4 / 실제: 1행 (4)
SELECT COUNT(*) AS account_count
FROM sb_accounts;

-- 예측: 2행 / 실제: 영향 2행
DELETE FROM sb_accounts
WHERE account_id IN (99001, 99002);

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 예측: 4 / 실제: 1행 (4)
SELECT COUNT(*) AS account_count
FROM sb_accounts;

-- DROP한 표는 휴지통(recycle bin)으로 가요(PURGE를 붙이지 않으면).
-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE sb_accounts;

-- 예측: 1행 / 실제: 1행 (SB_ACCOUNTS, DROP)
SELECT original_name, operation
FROM user_recyclebin
WHERE original_name = 'SB_ACCOUNTS';

-- 휴지통에서 꺼냅니다(MySQL에는 없는 기능).
-- 예측: 오류 없음 / 실제: 영향 0행
FLASHBACK TABLE sb_accounts TO BEFORE DROP;

-- 예측: 4 / 실제: 1행 (4)
SELECT COUNT(*) AS account_count
FROM sb_accounts;

-- TRUNCATE는 ROLLBACK으로도, FLASHBACK으로도 돌아오지 않습니다.
-- 예측: 오류 없음 / 실제: 영향 0행
TRUNCATE TABLE sb_accounts;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 예측: 4 / 실제: 1행 (0)
SELECT COUNT(*) AS account_count
FROM sb_accounts;
