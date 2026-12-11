-- 10장 SQLD 맛보기 정답 확인(Oracle에서 실행)
-- 문제의 작은 표는 WITH로 문장 안에서 만들어요(새 표가 필요 없음).

-- 10-01 그룹 함수: ROLLUP 인자 순서와 행 수
-- (가)
-- 예측: 1행 / 실제: 1행 (7)
WITH sales (item_type, pay_month, amount) AS (
  SELECT '씨앗', '2026-09', 1000 FROM DUAL UNION ALL
  SELECT '씨앗', '2026-10', 2000 FROM DUAL UNION ALL
  SELECT '씨앗', '2026-10', 500 FROM DUAL UNION ALL
  SELECT '장식', '2026-10', 3000 FROM DUAL UNION ALL
  SELECT '장식', '2026-11', 1500 FROM DUAL
)
SELECT COUNT(*) AS row_count
FROM (SELECT item_type, pay_month, SUM(amount) AS total
      FROM sales
      GROUP BY ROLLUP (item_type, pay_month));

-- (나)
-- 예측: 1행 / 실제: 1행 (8)
WITH sales (item_type, pay_month, amount) AS (
  SELECT '씨앗', '2026-09', 1000 FROM DUAL UNION ALL
  SELECT '씨앗', '2026-10', 2000 FROM DUAL UNION ALL
  SELECT '씨앗', '2026-10', 500 FROM DUAL UNION ALL
  SELECT '장식', '2026-10', 3000 FROM DUAL UNION ALL
  SELECT '장식', '2026-11', 1500 FROM DUAL
)
SELECT COUNT(*) AS row_count
FROM (SELECT item_type, pay_month, SUM(amount) AS total
      FROM sales
      GROUP BY ROLLUP (pay_month, item_type));

-- 10-02 계층형 질의: PRIOR 방향과 결과 순서
-- (가) 주방에서 위로
-- 예측: 3행 / 실제: 3행
WITH categories (cat_id, parent_id, cat_name) AS (
  SELECT 1, NULL, '전체' FROM DUAL UNION ALL
  SELECT 2, 1, '생활' FROM DUAL UNION ALL
  SELECT 3, 1, '의류' FROM DUAL UNION ALL
  SELECT 4, 2, '주방' FROM DUAL UNION ALL
  SELECT 5, 3, '상의' FROM DUAL UNION ALL
  SELECT 6, 2, '욕실' FROM DUAL
)
SELECT cat_name
FROM categories
START WITH cat_id = 4
CONNECT BY cat_id = PRIOR parent_id;

-- (나) 생활에서 아래로, 같은 부모 아래는 이름 순
-- 예측: 3행 / 실제: 3행
WITH categories (cat_id, parent_id, cat_name) AS (
  SELECT 1, NULL, '전체' FROM DUAL UNION ALL
  SELECT 2, 1, '생활' FROM DUAL UNION ALL
  SELECT 3, 1, '의류' FROM DUAL UNION ALL
  SELECT 4, 2, '주방' FROM DUAL UNION ALL
  SELECT 5, 3, '상의' FROM DUAL UNION ALL
  SELECT 6, 2, '욕실' FROM DUAL
)
SELECT cat_name
FROM categories
START WITH cat_id = 2
CONNECT BY PRIOR cat_id = parent_id
ORDER SIBLINGS BY cat_name;

-- 10-03 PIVOT 절: COUNT(*)로 펼친 결과
-- 예측: 3행 / 실제: 3행
WITH txns (channel, txn_type) AS (
  SELECT '앱', '입금' FROM DUAL UNION ALL
  SELECT '앱', '출금' FROM DUAL UNION ALL
  SELECT '앱', '입금' FROM DUAL UNION ALL
  SELECT '창구', '출금' FROM DUAL UNION ALL
  SELECT 'ATM', '출금' FROM DUAL
)
SELECT *
FROM txns
PIVOT (COUNT(*)
       FOR txn_type IN ('입금' AS deposit, '출금' AS withdraw))
ORDER BY channel;

-- 10-04 정규 표현식: REGEXP_SUBSTR의 넷째 인자(몇 번째 덩어리)
-- 예측: 1행 / 실제: 1행 (23, 솔숲구)
SELECT REGEXP_SUBSTR('푸른시 솔숲구 오솔길동 173-23',
                     '[0-9]+', 1, 2) AS r1,
       REGEXP_SUBSTR('푸른시 솔숲구 오솔길동 173-23',
                     '[^ ]+', 1, 2) AS r2
FROM DUAL;
