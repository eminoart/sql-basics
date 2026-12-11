-- AI 검수 후보 셋의 기준 답(MySQL 8.4, 내 PC 전체 판, 검증용)
-- AI 응답을 받으면 응답 쿼리의 행 수·합계를 이 값과 대 본다.

-- 후보 1: 다온은행 지점·월의 모든 조합 소계(CUBE를 UNION ALL로)
-- 묶음 40(지점 8 × 월 5) + 지점 소계 8 + 월 소계 5 + 총계 1
USE bank;

-- 예측: 54행 / 실제: 54행
SELECT b.branch_name,
       DATE_FORMAT(t.txn_at, '%Y-%m') AS txn_month,
       SUM(t.amount) AS total_amount
FROM transactions t
INNER JOIN accounts a ON a.account_id = t.account_id
INNER JOIN branches b ON b.branch_id = a.branch_id
GROUP BY ROLLUP (b.branch_name, DATE_FORMAT(t.txn_at, '%Y-%m'))
UNION ALL
SELECT NULL,
       DATE_FORMAT(t.txn_at, '%Y-%m'),
       SUM(t.amount)
FROM transactions t
GROUP BY DATE_FORMAT(t.txn_at, '%Y-%m');

-- 총계(위 결과의 총계 줄과 같아야 함)
-- 예측: 1행 / 실제: 1행 (1443459000)
SELECT SUM(amount) AS total_amount
FROM transactions;

-- 후보 2: 동별 인구, 연도(2022~2026)를 열로
USE civic;

-- 예측: 24행 / 실제: 24행
SELECT d.region_name AS dong_name,
       SUM(CASE WHEN p.year = 2022 THEN p.population ELSE 0 END) AS y2022,
       SUM(CASE WHEN p.year = 2023 THEN p.population ELSE 0 END) AS y2023,
       SUM(CASE WHEN p.year = 2024 THEN p.population ELSE 0 END) AS y2024,
       SUM(CASE WHEN p.year = 2025 THEN p.population ELSE 0 END) AS y2025,
       SUM(CASE WHEN p.year = 2026 THEN p.population ELSE 0 END) AS y2026
FROM population p
INNER JOIN regions d ON d.region_id = p.region_id
GROUP BY d.region_name;

-- 연도 열 다섯 개의 합(2026 열 = 기준 숫자 460,342)
-- 예측: 1행 / 실제: 1행 (439816, 444356, 448986, 454440, 460342)
SELECT SUM(CASE WHEN year = 2022 THEN population END) AS y2022,
       SUM(CASE WHEN year = 2023 THEN population END) AS y2023,
       SUM(CASE WHEN year = 2024 THEN population END) AS y2024,
       SUM(CASE WHEN year = 2025 THEN population END) AS y2025,
       SUM(CASE WHEN year = 2026 THEN population END) AS y2026
FROM population;

-- 후보 3: 시–구–동 들여쓰기(본문 2-2와 같음): 29행, 가장 깊은 단계 3
-- 예측: 1행 / 실제: 1행 (29, 3)
WITH RECURSIVE tree (region_id, depth) AS (
  SELECT region_id, 1
  FROM regions
  WHERE parent_id IS NULL
  UNION ALL
  SELECT r.region_id, t.depth + 1
  FROM tree t
  INNER JOIN regions r ON r.parent_id = t.region_id
)
SELECT COUNT(*) AS row_count,
       MAX(depth) AS max_depth
FROM tree;
