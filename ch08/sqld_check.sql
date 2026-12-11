-- 8장 SQLD 맛보기 정답 확인(Oracle에서 실행)

-- 8-01 함수: NVL2·DECODE와 빈 문자열
-- 예측: 1행 / 실제: 1행 (B, B, X, NULL)
SELECT NVL2(NULL, 'A', 'B') AS r1,
       NVL2('', 'A', 'B') AS r2,
       DECODE(NULL, NULL, 'X', 'Y') AS r3,
       DECODE('완료', '취소', 'C') AS r4
FROM DUAL;

-- 8-02 Top N 쿼리: ROWNUM 조건 세 가지의 행 수 (orders 43행)
-- (가)
-- 예측: 3행 / 실제: 3행
SELECT order_id FROM orders WHERE ROWNUM <= 3;

-- (나)
-- 예측: 0행 / 실제: 0행
SELECT order_id FROM orders WHERE ROWNUM > 1;

-- (다)
-- 예측: 1행 / 실제: 1행 (10001)
SELECT order_id FROM orders WHERE ROWNUM = 1;

-- 8-03 표준 조인: NATURAL JOIN과 USING의 행 수
-- (가)
-- 예측: 1행 / 실제: 1행 (0)
SELECT COUNT(*) AS row_count
FROM branches
NATURAL JOIN accounts;

-- (나)
-- 예측: 1행 / 실제: 1행 (14)
SELECT COUNT(*) AS row_count
FROM branches
INNER JOIN accounts USING (branch_id);

-- 해설 확인: 두 표에 같은 이름의 열
-- 예측: 2행 / 실제: 2행
SELECT column_name
FROM user_tab_columns
WHERE table_name = 'BRANCHES'
INTERSECT
SELECT column_name
FROM user_tab_columns
WHERE table_name = 'ACCOUNTS'
ORDER BY column_name;
