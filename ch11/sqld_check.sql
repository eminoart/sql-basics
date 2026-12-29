-- 11장 SQLD 맛보기 정답 확인(Oracle). 문제마다 ■ 묶음.
-- 직접 만든 문제다(공식 기출 아님). 8장 oracle_setup.sql 없이 된다.
-- dbfiddle이면 문장 하나를 칸 하나에 넣는다.
-- 마지막 두 문장이 문제에서 쓴 표를 지운다.

-- ■ 11-01 TCL: COMMIT·SAVEPOINT·ROLLBACK TO 뒤 남는 행
-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE IF EXISTS quiz_tcl PURGE;

-- 예측: 오류 없음 / 실제: 영향 0행
CREATE TABLE quiz_tcl (
  acct_no  NUMBER(5)   PRIMARY KEY,
  bal      NUMBER(10)
);

-- 예측: 1행 / 실제: 영향 1행
INSERT INTO quiz_tcl VALUES (1, 100);

-- 예측: 오류 없음 / 실제: 영향 0행
COMMIT;

-- 예측: 1행 / 실제: 영향 1행
INSERT INTO quiz_tcl VALUES (2, 200);

-- 예측: 오류 없음 / 실제: 영향 0행
SAVEPOINT s1;

-- 예측: 1행 / 실제: 영향 1행
UPDATE quiz_tcl SET bal = bal + 50 WHERE acct_no = 1;

-- 예측: 오류 없음 / 실제: 영향 0행
SAVEPOINT s2;

-- 예측: 1행 / 실제: 영향 1행
DELETE FROM quiz_tcl WHERE acct_no = 2;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK TO SAVEPOINT s1;

-- 예측: 오류 없음 / 실제: 영향 0행
COMMIT;

-- 정답 ②
-- 예측: 2, 300 / 실제: 1행 (2, 300)
SELECT COUNT(*) AS row_count,
       SUM(bal) AS bal_sum
FROM quiz_tcl;

-- ■ 11-02 DDL: 제약조건 위반으로 실패하는 INSERT
-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE IF EXISTS quiz_acct PURGE;

-- 예측: 오류 없음 / 실제: 영향 0행
CREATE TABLE quiz_acct (
  acct_no  NUMBER(5)          PRIMARY KEY,
  owner    VARCHAR2(10 CHAR)  NOT NULL,
  bal      NUMBER(10)         DEFAULT 0 NOT NULL CHECK (bal >= 0)
);

-- 예측: 1행 / 실제: 영향 1행
INSERT INTO quiz_acct VALUES (1, '지안', 1000);

-- 보기 ①
-- 예측: 1행 / 실제: 영향 1행
INSERT INTO quiz_acct (acct_no, owner) VALUES (2, '세린');

-- 보기 ②
-- 예측: 1행 / 실제: 영향 1행
INSERT INTO quiz_acct VALUES (3, '도윤', 0);

-- 보기 ③ 정답: 값을 NULL로 적으면 DEFAULT가 아니라 NULL이 들어갑니다.
-- 예측: 오류 / 실제: 오류 ORA-01400
INSERT INTO quiz_acct VALUES (4, '하늘', NULL);

-- 보기 ④
-- 예측: 1행 / 실제: 영향 1행
INSERT INTO quiz_acct VALUES (5, '지안', 300);

-- 예측: 4, 1300 / 실제: 1행 (4, 1300)
SELECT COUNT(*) AS row_count,
       SUM(bal) AS bal_sum
FROM quiz_acct;

-- ■ 11-03 DDL: DELETE·TRUNCATE·DROP 보기 ④ 확인
-- 예측: 오류 없음 / 실제: 영향 0행
TRUNCATE TABLE quiz_acct;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 커밋 전이어도 TRUNCATE는 돌아오지 않습니다(④가 틀림).
-- 예측: 0 / 실제: 1행 (0)
SELECT COUNT(*) AS row_count
FROM quiz_acct;

-- ■ 11-04 DCL: GRANT 뒤의 ROLLBACK(11-01 끝 상태 2행에서)
-- 예측: 1행 / 실제: 영향 1행
INSERT INTO quiz_tcl VALUES (3, 300);

-- PUBLIC은 모든 사용자. 내 표의 조회 권한을 줍니다.
-- 예측: 오류 없음 / 실제: 영향 0행
GRANT SELECT ON quiz_tcl TO PUBLIC;

-- 예측: 오류 없음 / 실제: 영향 0행
ROLLBACK;

-- 정답 ③: GRANT 앞의 INSERT까지 확정됐습니다.
-- 예측: 3 / 실제: 1행 (3)
SELECT COUNT(*) AS row_count
FROM quiz_tcl;

-- 예측: 오류 없음 / 실제: 영향 0행
REVOKE SELECT ON quiz_tcl FROM PUBLIC;

-- 문제에서 쓴 표 지우기
-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE quiz_tcl PURGE;

-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE quiz_acct PURGE;
